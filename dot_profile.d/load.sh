# Builds PATH from every chezmoi layer's files in ~/.profile.d. ~/.profile and
# ~/.bashrc both source this, so each chezmoi source dir can add to PATH by
# dropping in a file, without editing a startup file another one owns.
#
# dash may run ~/.profile, so this file and every chezmoi layer's files must be
# POSIX sh.

# Put $1 first in PATH and drop any other copy. PROFILE_D_PATH lists every
# directory added, so ~/.bashrc can check that PATH still has them all.
path_prepend() {
  _pp=":$PATH:"
  while case $_pp in *":$1:"*) true ;; *) false ;; esac; do
    _pp="${_pp%%":$1:"*}:${_pp#*":$1:"}"
  done
  _pp="${_pp#:}"
  _pp="${_pp%:}"
  PATH="$1${_pp:+:$_pp}"
  case ":$PROFILE_D_PATH:" in
    *":$1:"*) ;;
    *) PROFILE_D_PATH="${PROFILE_D_PATH:+$PROFILE_D_PATH:}$1" ;;
  esac
  unset _pp
}

PROFILE_D_PATH=
for _f in "$HOME"/.profile.d/*/*.sh; do
  [ -r "$_f" ] || continue
  . "$_f"
done
unset _f
unset -f path_prepend
export PATH PROFILE_D_PATH
