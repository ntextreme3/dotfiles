export VISUAL=vim
export EDITOR="$VISUAL"

# To let gpg key work on WSL
export GPG_TTY=$(tty)

# pending: https://github.com/anthropics/claude-code/issues/85776
export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1
