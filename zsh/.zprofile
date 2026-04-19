if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Canonical login-shell PATH and env setup.
typeset -U path PATH
export GOPATH="${GOPATH:-$HOME/go}"
path=(
  "$GOPATH/bin"
  "$HOME/bin"
  "$path[@]"
)

# Added by Obsidian
path+=("/Applications/Obsidian.app/Contents/MacOS")
