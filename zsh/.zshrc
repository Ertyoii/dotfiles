if [[ -n "${__ERTYOII_ZSHRC_LOADED:-}" ]]; then
  return
fi
typeset -g __ERTYOII_ZSHRC_LOADED=1

if [[ -n "${ZSH_STARTUP_PROFILE:-}" ]]; then
  zmodload zsh/zprof
fi

typeset -g DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}"

# ============================
# Powerlevel10k instant prompt
# (must be at the very top)
# ============================
typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
typeset -gi _P10K_HAS_TTY=0
if [[ -o interactive ]] && { [[ -t 0 ]] || [[ -t 1 ]] || [[ -t 2 ]]; }; then
  _P10K_HAS_TTY=1
fi

if [[ -o interactive ]]; then
  # -----------
  # Zinit setup
  # -----------
  ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
  if [[ -r "${ZINIT_HOME}/zinit.zsh" ]]; then
    source "${ZINIT_HOME}/zinit.zsh"
  fi

  if (( $+functions[zinit] )); then
    # Unalias 'zi' so zoxide's interactive mode can use it
    unalias zi 2>/dev/null

    # -------------------
    # Plugins & Snippets
    # -------------------

    # Theme: Powerlevel10k
    if (( _P10K_HAS_TTY )); then
      zinit ice depth=1
      zinit light romkatv/powerlevel10k
    fi

    # Core plugins
    # Keep this list short and predictable: completion UI, suggestions, and highlighting.
    zinit ice lucid
    zinit light zsh-users/zsh-completions
    zinit ice lucid
    zinit light Aloxaf/fzf-tab
    zinit ice lucid
    zinit light zsh-users/zsh-autosuggestions

    # OMZ git support
    # - OMZL::git.zsh provides shared helper functions used by git-aware plugins/themes.
    # - OMZP::git provides the familiar git aliases such as gst, gl, gc, etc.
    zinit ice lucid
    zinit snippet OMZL::git.zsh
    zinit ice lucid
    zinit snippet OMZP::git
    zinit ice lucid
    zinit snippet OMZP::sudo

    # Initialize completion the Zinit way (enables plugin-provided comps)
    zicompinit
    zicdreplay -q

    # Recommended to load last so it doesn't get overridden
    zinit ice lucid
    zinit light zsh-users/zsh-syntax-highlighting

    # -------------------
    # Prompt customization
    # -------------------
    if (( _P10K_HAS_TTY )); then
      [[ -f "${DOTFILES_ZSH_DIR}/.p10k.zsh" ]] && source "${DOTFILES_ZSH_DIR}/.p10k.zsh"
    fi
  fi

  # ----------
  # Keybindings
  # ----------
  bindkey -e
  bindkey '^p' history-search-backward
  bindkey '^n' history-search-forward
  bindkey '^[w' kill-region
  if (( $+widgets[autosuggest-accept] )); then
    bindkey '^ ' autosuggest-accept
  fi

  # -------
  # History
  # -------
  HISTSIZE=5000
  HISTFILE="$HOME/.zsh_history"
  SAVEHIST=$HISTSIZE
  HISTDUP=erase
  setopt appendhistory sharehistory
  setopt hist_ignore_space hist_ignore_all_dups hist_save_no_dups hist_ignore_dups hist_find_no_dups
  setopt inc_append_history extended_history hist_reduce_blanks

  # ------------------
  # Completion behavior
  # ------------------
  # Keep completion permissive and low-friction without adding heavy matching rules.
  zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
  [[ -n "$LS_COLORS" ]] && zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
  zstyle ':completion:*' menu no
  zstyle ':completion:*' squeeze-slashes true
  zstyle ':completion:*' special-dirs true
  if command -v gls >/dev/null 2>&1; then
    _ls_color_cmd='gls --color=auto'
    _ls_preview_cmd='gls --color=always'
  elif ls --color -d . >/dev/null 2>&1; then
    _ls_color_cmd='ls --color=auto'
    _ls_preview_cmd='ls --color=always'
  else
    _ls_color_cmd='ls -G'
    _ls_preview_cmd='ls -G'
  fi
  zstyle ':fzf-tab:complete:cd:*' fzf-preview "${_ls_preview_cmd} \$realpath"
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview "${_ls_preview_cmd} \$realpath"

  # -----------------------
  # Autosuggestion behavior
  # -----------------------
  # Prefer history-backed suggestions for predictable results and low overhead.
  ZSH_AUTOSUGGEST_STRATEGY=(history)
  ZSH_AUTOSUGGEST_USE_ASYNC=1

  # -------
  # Aliases
  # -------
  alias ls="${_ls_color_cmd}"
  if command -v nvim >/dev/null 2>&1; then
    alias vim='nvim'
  fi
  alias c='clear'

  # --------------
  # zoxide
  # --------------
  if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init --cmd cd zsh)"
  fi
fi

# Always dedupe PATH if shell inherited overlapping entries.
typeset -U path PATH
unset _P10K_HAS_TTY
unset DOTFILES_ZSH_DIR

if [[ -n "${ZSH_STARTUP_PROFILE:-}" ]]; then
  zprof
fi
