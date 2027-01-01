#!/usr/bin/env bash
set -euo pipefail

die() { printf '%s\n' "$*" >&2; exit 1; }

config="$HOME/.config"
[[ -f "$config/.zshrc" && "$config/scripts/bootstrap.sh" -ef "$0" ]] ||
  die "Place the dotfiles in $config before running bootstrap."
if [[ -e "$HOME/.zshrc" || -L "$HOME/.zshrc" ]]; then
  [[ "$HOME/.zshrc" -ef "$config/.zshrc" ]] ||
    die "Back up your unmanaged ~/.zshrc before running bootstrap."
fi

[[ -x /opt/homebrew/bin/brew ]] || die "Install Homebrew for Apple silicon from https://brew.sh"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

brew install git gh neovim tmux yazi btop fastfetch fzf ripgrep fd starship zoxide \
  nvm docker go python lua stylua mupdf poppler asmvik/formulae/skhd felixkratz/formulae/borders
brew install --cask font-maple-mono-nf
[[ -d /Applications/Ghostty.app ]] || brew install --cask ghostty
[[ -d /Applications/Zed.app ]] || brew install --cask zed
[[ -d /Applications/Firefox.app ]] || brew install --cask firefox
# Reinstalling the cask can replace the patched app and break tiled moves.
[[ -d /Applications/AeroSpace.app ]] || brew install --cask nikitabobko/tap/aerospace

mkdir -p "$HOME/.nvm" "$HOME/dev"
zinit_home="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
[[ -f "$zinit_home/zinit.zsh" ]] ||
  git clone https://github.com/zdharma-continuum/zinit.git "$zinit_home"
[[ -d "$HOME/dev/daily-log.nvim/lua/daily-log" ]] ||
  git clone https://github.com/agrippa1027/daily-log.nvim.git "$HOME/dev/daily-log.nvim"

[[ -e "$HOME/.zshrc" ]] || ln -s "$config/.zshrc" "$HOME/.zshrc"

if ! aerospace move --help | grep -q -- '--reset-tile'; then
  echo "Follow $config/aerospace/README.md to install the patched AeroSpace build."
fi
echo "Grant AeroSpace and skhd Accessibility access, then run skhd --start-service."
echo "Open a new terminal, then run $config/scripts/check-configs.sh."
