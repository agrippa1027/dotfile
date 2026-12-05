# shellcheck source-path=SCRIPTDIR/..

[[ -x /opt/homebrew/bin/brew ]] || {
  print -u2 'Homebrew is required; run ~/.config/scripts/bootstrap.sh'
  return 1
}
eval "$(/opt/homebrew/bin/brew shellenv)"

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
required_shell_files=(
  "$ZINIT_HOME/zinit.zsh"
  /opt/homebrew/opt/fzf/shell/completion.zsh
  /opt/homebrew/opt/fzf/shell/key-bindings.zsh

  "$HOME/.config/zsh/exports.zsh"
  "$HOME/.config/zsh/aliases.zsh"
  "$HOME/.config/zsh/interactive.zsh"
  "$HOME/.config/zsh/nvm.zsh"
)
for required_shell_file in "${required_shell_files[@]}"; do
  [[ -r "$required_shell_file" ]] || {
    print -u2 "Required shell file is missing: $required_shell_file"
    return 1
  }
done

for required_shell_command in starship zoxide; do
  command -v "$required_shell_command" >/dev/null 2>&1 || {
    print -u2 "Required shell command is missing: $required_shell_command"
    return 1
  }
done

source "$ZINIT_HOME/zinit.zsh"
zinit light zsh-users/zsh-completions

fpath=("$HOME/.zsh/completions" $fpath)
autoload -Uz compinit
if [[ ! -f "${ZDOTDIR:-$HOME}/.zcompdump" || "${ZDOTDIR:-$HOME}/.zcompdump" -ot "${ZDOTDIR:-$HOME}/.zshrc" ]]; then
  compinit
else
  compinit -C
fi

source /opt/homebrew/opt/fzf/shell/completion.zsh
source /opt/homebrew/opt/fzf/shell/key-bindings.zsh

zinit light Aloxaf/fzf-tab
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl

source "$HOME/.config/zsh/interactive.zsh"

source "$HOME/.config/zsh/aliases.zsh"

if [[ -r "$HOME/.config/zsh/secrets.zsh" ]]; then
  source "$HOME/.config/zsh/secrets.zsh"
fi

source "$HOME/.config/zsh/exports.zsh"
source "$HOME/.config/zsh/nvm.zsh"

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting

eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
