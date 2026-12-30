# Keybindings
bindkey -v
KEYTIMEOUT=10
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line
bindkey '^K' kill-line
bindkey '^U' backward-kill-line

# History
HISTSIZE=5000
HISTFILE="$HOME/.zsh_history"
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styles
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -G $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls -G $realpath'

# Hubbamax fuzzy finder. Unselected cells inherit the terminal background.
_hubbamax_fzf_color='--color=fg:#bcbcbc,fg+:#dadada,bg:-1,bg+:#303030,preview-bg:-1,gutter:-1,hl:#5fafd7,hl+:#87afaf,info:#9e9e9e,prompt:#87afaf,pointer:#87afaf,marker:#d7af87,spinner:#87afaf,header:#9e9e9e,border:#767676,separator:#767676,scrollbar:#767676'
export FZF_DEFAULT_OPTS="--border=sharp --preview-border=sharp $_hubbamax_fzf_color"
zstyle ':fzf-tab:*' fzf-flags --border=none --preview-border=sharp "$_hubbamax_fzf_color"
unset _hubbamax_fzf_color
