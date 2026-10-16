# XDG
export XDG_CONFIG_HOME="$HOME/.config"

# Editor (Ctrl+G en Claude Code, git, etc.)
export EDITOR=nvim
export VISUAL=nvim

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

# Zsh completion system
autoload -U compinit
compinit -i

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Mejor UX de completions
zstyle ':completion:*' menu select
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# eza (reemplazo moderno de ls)
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --icons --level=2'

# Abrir Finder en un directorio (por defecto el actual): finder, finder ., finder ~/Downloads
finder() { open "${1:-.}"; }


# Carapace (mejor integrado)
export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
source <(carapace _carapace zsh)

# Better Vi mode
source $(brew --prefix)/opt/zsh-vi-mode/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
export ZVM_VI_EDITOR=nvim
export ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BEAM
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
bindkey '^ ' autosuggest-accept
. "$HOME/.atuin/bin/env"
zvm_vi_yank () {
  zvm_yank
  printf %s "${CUTBUFFER}" | xclip -sel c
  zvm_exit_visual_mode
}

# fzf y fzf-tab deben cargarse después de zsh-vi-mode
source <(fzf --zsh)
source ~/.config/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh
bindkey '^[[Z' reverse-menu-complete

# Starship prompt
eval "$(starship init zsh)"

# Syntax highlighting
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh

eval "$(atuin init zsh --disable-up-arrow)"

function rogrp_history_keybindings() {
  bindkey '^R' atuin-search
  bindkey '^r' atuin-search
  bindkey -M viins '^R' atuin-search-viins
  bindkey -M viins '^r' atuin-search-viins
  bindkey -M vicmd '^R' atuin-search-vicmd
  bindkey -M vicmd '^r' atuin-search-vicmd

  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down
  bindkey -M viins '^[[A' history-substring-search-up
  bindkey -M viins '^[[B' history-substring-search-down
  bindkey -M viins '^[OA' history-substring-search-up
  bindkey -M viins '^[OB' history-substring-search-down
  bindkey -M vicmd '^[[A' history-substring-search-up
  bindkey -M vicmd '^[[B' history-substring-search-down
  bindkey -M vicmd '^[OA' history-substring-search-up
  bindkey -M vicmd '^[OB' history-substring-search-down
}

function zvm_after_lazy_keybindings() {
  rogrp_history_keybindings
}

autoload -Uz add-zsh-hook add-zle-hook-widget
rogrp_history_keybindings
zvm_after_lazy_keybindings_commands+=(rogrp_history_keybindings)
add-zsh-hook precmd rogrp_history_keybindings
add-zle-hook-widget line-init rogrp_history_keybindings
export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/share/google-cloud-sdk/bin:$PATH"

export CLOUDSDK_PYTHON="/opt/homebrew/bin/python3.12"

# Added by Antigravity IDE
export PATH="/Users/rogrp/.antigravity-ide/antigravity-ide/bin:$PATH"
# Added by Antigravity CLI installer
export PATH="/Users/rogrp/.local/bin:$PATH"
