# mise manages node (and any other runtimes); see ~/.config/mise/config.toml.
if [ -x "$HOME/.local/bin/mise" ]; then
  eval "$("$HOME/.local/bin/mise" activate bash)"
fi
