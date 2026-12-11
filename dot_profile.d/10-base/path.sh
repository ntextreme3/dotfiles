if [ -d "$HOME/bin" ]; then
  path_prepend "$HOME/bin"
fi

if [ -d "$HOME/.local/bin" ]; then
  path_prepend "$HOME/.local/bin"
fi

# Includes starship and other crates
path_prepend "$HOME/.cargo/bin"

# Go binaries. `go env GOPATH` won't work here because mise isn't active yet.
path_prepend "$HOME/go/bin"
