# Tests for dot_profile.d/load.sh and its callers, dot_profile and dot_bashrc
#
# Shells start from `env -i` and source the files directly rather than as
# login shells, so the host's /etc/profile can't change the result.
#
# Run: prek run bats --all-files

SRC="$BATS_TEST_DIRNAME/.."
SHELLS=(/bin/sh /bin/bash)

setup() {
  H="$BATS_TEST_TMPDIR/home"
  mkdir -p "$H/.profile.d"
  ln -s "$SRC/dot_profile.d/load.sh" "$H/.profile.d/load.sh"
}

# Write a file into a chezmoi layer: chezmoi layer $1, file $2, body $3.
layer() {
  mkdir -p "$H/.profile.d/$1"
  printf '%s\n' "$3" >"$H/.profile.d/$1/$2"
}

# Run script $3 in shell $1 with only HOME and PATH=$2 set; prints its output.
in_shell() {
  env -i HOME="$H" PATH="$2" "$1" -c "$3"
}

LOAD='. "$HOME/.profile.d/load.sh"; printf "%s\n" "$PATH"'

# Fail unless PATH $1 has entry $2 exactly once.
assert_once() {
  local n
  n=$(tr ':' '\n' <<<"$1" | grep -cxF -- "$2" || true)
  [ "$n" -eq 1 ] || { echo "expected $2 once in $1, got $n"; return 1; }
}

# Fail unless PATH $1 has $2 before $3 (both present once).
assert_before() {
  assert_once "$1" "$2"
  assert_once "$1" "$3"
  local i=0 e a b
  while IFS= read -r e; do
    i=$((i + 1))
    [ "$e" = "$2" ] && a=$i
    [ "$e" = "$3" ] && b=$i
  done < <(tr ':' '\n' <<<"$1")
  [ "$a" -lt "$b" ] || { echo "expected $2 before $3 in $1"; return 1; }
}

# path_prepend moves a dir to the front, whatever PATH held before.
prepends() {
  local seed=$1 dir=$2 want=$3 sh out
  layer 10-a p.sh "path_prepend '$dir'"
  for sh in "${SHELLS[@]}"; do
    out=$(in_shell "$sh" "$seed" "$LOAD")
    [ "$out" = "$want" ] || { echo "$sh: got '$out', want '$want'"; return 1; }
  done
}

bats_test_function --description "path_prepend: dir absent" -- prepends "/a:/b" /n "/n:/a:/b"
bats_test_function --description "path_prepend: dir already first" -- prepends "/n:/a" /n "/n:/a"
bats_test_function --description "path_prepend: dir in the middle" -- prepends "/a:/n:/b" /n "/n:/a:/b"
bats_test_function --description "path_prepend: dir last" -- prepends "/a:/n" /n "/n:/a"
bats_test_function --description "path_prepend: dir repeated" -- prepends "/n:/a:/n" /n "/n:/a"
bats_test_function --description "path_prepend: empty PATH" -- prepends "" /n "/n"
bats_test_function --description "path_prepend: dir with spaces" -- prepends "/a:/x y" "/x y" "/x y:/a"
bats_test_function --description "path_prepend: dir with glob chars" -- prepends "/gx:/g*" "/g*" "/g*:/gx"

@test "a later chezmoi layer shadows an earlier one" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  layer 50-b p.sh 'path_prepend "$HOME/b"'
  for sh in "${SHELLS[@]}"; do
    assert_before "$(in_shell "$sh" /usr/bin:/bin "$LOAD")" "$H/b" "$H/a"
  done
}

@test "a later file in the same chezmoi layer wins" {
  layer 50-b 90-last.sh 'path_prepend "$HOME/last"'
  layer 50-b 10-first.sh 'path_prepend "$HOME/first"'
  for sh in "${SHELLS[@]}"; do
    assert_before "$(in_shell "$sh" /usr/bin:/bin "$LOAD")" "$H/last" "$H/first"
  done
}

@test "a dir already on PATH is moved, not duplicated" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  for sh in "${SHELLS[@]}"; do
    assert_before "$(in_shell "$sh" "/usr/bin:$H/a:/bin" "$LOAD")" "$H/a" /usr/bin
  done
}

@test "loading twice leaves PATH as one load does" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  layer 50-b p.sh 'path_prepend "$HOME/b"'
  local once twice
  for sh in "${SHELLS[@]}"; do
    once=$(in_shell "$sh" /usr/bin:/bin "$LOAD")
    twice=$(in_shell "$sh" /usr/bin:/bin ". \"\$HOME/.profile.d/load.sh\"; $LOAD")
    assert_once "$once" "$H/a"
    assert_once "$once" "$H/b"
    [ "$once" = "$twice" ]
  done
}

@test "without chezmoi layers PATH is unchanged" {
  for sh in "${SHELLS[@]}"; do
    [ "$(in_shell "$sh" /usr/bin:/bin "$LOAD")" = /usr/bin:/bin ]
  done
}

@test "only .sh files are loaded" {
  layer 10-a notes.txt 'path_prepend "$HOME/bad"'
  for sh in "${SHELLS[@]}"; do
    [ "$(in_shell "$sh" /usr/bin:/bin "$LOAD")" = /usr/bin:/bin ]
  done
}

@test "path_prepend is not left defined" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  for sh in "${SHELLS[@]}"; do
    run in_shell "$sh" /usr/bin:/bin '. "$HOME/.profile.d/load.sh"; command -v path_prepend || :'
    [ -z "$output" ]
  done
}

@test "PATH and PROFILE_D_PATH reach child processes from an env without PATH" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  local out
  for sh in "${SHELLS[@]}"; do
    out=$(env -i HOME="$H" "$sh" -c '. "$HOME/.profile.d/load.sh"; /usr/bin/env')
    grep -qx "PATH=$H/a:.*" <<<"$out" || { echo "$sh: $out"; return 1; }
    grep -qx "PROFILE_D_PATH=$H/a" <<<"$out" || { echo "$sh: $out"; return 1; }
  done
}

# Link the real 10-base chezmoi layer and create the optional dirs it looks for.
real_base() {
  ln -s "$SRC/dot_profile.d/10-base" "$H/.profile.d/10-base"
  mkdir -p "$H/bin" "$H/.local/bin"
}

@test "10-base chezmoi layer puts go, cargo, ~/.local/bin, ~/bin in that order" {
  real_base
  local out
  for sh in "${SHELLS[@]}"; do
    out=$(in_shell "$sh" /usr/bin:/bin "$LOAD")
    assert_before "$out" "$H/go/bin" "$H/.cargo/bin"
    assert_before "$out" "$H/.cargo/bin" "$H/.local/bin"
    assert_before "$out" "$H/.local/bin" "$H/bin"
    assert_before "$out" "$H/bin" /usr/bin
  done
}

@test "10-base chezmoi layer skips ~/bin and ~/.local/bin when they don't exist" {
  real_base
  rmdir "$H/bin" "$H/.local/bin"
  local out
  for sh in "${SHELLS[@]}"; do
    out=$(in_shell "$sh" /usr/bin:/bin "$LOAD")
    ! grep -qxF "$H/bin" < <(tr ':' '\n' <<<"$out")
    ! grep -qxF "$H/.local/bin" < <(tr ':' '\n' <<<"$out")
  done
}

@test ".profile lets a higher chezmoi layer shadow ~/.local/bin" {
  real_base
  ln -s "$SRC/dot_profile" "$H/.profile"
  layer 50-b p.sh 'path_prepend "$HOME/override"'
  for sh in "${SHELLS[@]}"; do
    assert_before "$(in_shell "$sh" /usr/bin:/bin '. "$HOME/.profile"; printf "%s\n" "$PATH"')" \
      "$H/override" "$H/.local/bin"
  done
}

# Source .bashrc in bash with PATH=$1 and PROFILE_D_PATH=$2 (unset if empty);
# $3 is -i for an interactive shell. Prints the resulting PATH.
bashrc() {
  ln -sf "$SRC/dot_bashrc" "$H/.bashrc"
  local marker=()
  [ -n "$2" ] && marker=(PROFILE_D_PATH="$2")
  env -i HOME="$H" PATH="$1" "${marker[@]}" /bin/bash --norc ${3:-} \
    -c '. "$HOME/.bashrc"; printf "%s\n" "$PATH"' 2>/dev/null
}

@test ".bashrc loads chezmoi layers in an interactive shell" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  assert_once "$(bashrc /usr/bin:/bin "" -i)" "$H/a"
}

@test ".bashrc loads chezmoi layers in a non-interactive shell" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  assert_once "$(bashrc /usr/bin:/bin "")" "$H/a"
}

@test ".bashrc reloads when a recorded dir is missing from PATH" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  assert_once "$(bashrc /usr/bin:/bin "$H/a" -i)" "$H/a"
}

@test ".bashrc keeps PATH as is when every recorded dir is present" {
  layer 10-a p.sh 'path_prepend "$HOME/a"'
  [ "$(bashrc "/venv:$H/a:/usr/bin:/bin" "$H/a" -i)" = "/venv:$H/a:/usr/bin:/bin" ]
}

@test "00-env.sh leaves PATH alone" {
  run env -i HOME="$H" PATH=/usr/bin:/bin /bin/bash --norc -c \
    ". '$SRC/dot_bashrc.d/10-base/00-env.sh'; printf '%s\n' \"\$PATH\""
  [ "$output" = /usr/bin:/bin ]
}
