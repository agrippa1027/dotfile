# Keep search paths stable across nested shells.
typeset -U PATH path FPATH fpath
if [[ $HOMEBREW_PREFIX != /opt/homebrew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi
path=(/opt/homebrew/bin /opt/homebrew/sbin $path)

ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
source "$ZINIT_HOME/zinit.zsh" || return
zinit light-mode for zsh-users/zsh-completions

# Recheck the completion index when config or completion directories change.
fpath=("$HOME/.zsh/completions" /opt/homebrew/share/zsh/site-functions $fpath)
autoload -Uz compinit
() {
  local dump=${ZDOTDIR:-$HOME}/.zcompdump entry
  for entry in "${ZDOTDIR:-$HOME}/.zshrc" $fpath; do
    if [[ $entry -nt $dump ]]; then
      compinit && touch -c "$dump"
      return
    fi
  done
  compinit -C
}

# fzf restores ZLE options even for headless interactive commands.
[[ -t 0 ]] || unsetopt zle
source /opt/homebrew/opt/fzf/shell/completion.zsh
source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
zinit light-mode for Aloxaf/fzf-tab
zinit is-snippet for OMZL::git.zsh OMZP::git OMZP::sudo OMZP::aws
zinit cdreplay -q

zsh_config="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
source "$zsh_config/interactive.zsh"
source "$zsh_config/aliases.zsh"
[[ ! -r "$zsh_config/secrets.zsh" ]] || source "$zsh_config/secrets.zsh"
source "$zsh_config/exports.zsh"
source "$zsh_config/nvm.zsh"
unset zsh_config

eval "$(zoxide init zsh)"
eval "$(starship init zsh --print-full-init)"
# No right prompt is configured. Skip the second Starship process on redraw.
RPROMPT=

# All widgets are registered by the first prompt. Wrap them just once.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
zinit light-mode for zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting
