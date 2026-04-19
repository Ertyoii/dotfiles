# Dotfiles

This repo keeps my zsh config in one small, shareable place.

## Layout

- `zsh/.zshrc` for interactive shell config
- `zsh/.zprofile` for login-shell PATH setup
- `zsh/.p10k.zsh` for the Powerlevel10k prompt

## How it is loaded

The files in `$HOME` are tiny loader stubs:

- `~/.zshrc` loads `~/dotfiles/zsh/.zshrc`
- `~/.zprofile` loads `~/dotfiles/zsh/.zprofile`
- `~/.p10k.zsh` loads `~/dotfiles/zsh/.p10k.zsh`

This keeps the real config versioned in one place while staying compatible with normal zsh startup behavior.
