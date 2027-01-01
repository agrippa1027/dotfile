#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--dry-run]\n' "${0##*/}"
}

case "$#:${1:-}" in
  0:|1:--dry-run) ;;
  1:-h|1:--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

# Keep the archive relative to $HOME. Only include shareable files in
# directories where apps also write account details or credentials.
cd "$HOME"
items=(
  .config/.gitignore .config/README.md
  .config/.zshrc .config/zsh/{aliases,exports,interactive,nvm}.zsh
  .config/starship.toml .config/ghostty .config/tmux
  .config/aerospace .config/borders .config/skhd .config/stremio
  .config/btop/{btop.conf,themes} .config/fastfetch .config/firefox
  .config/gh/config.yml .config/git/ignore .config/nvim .config/yazi
  .config/opencode/{cli.json,opencode.jsonc,tui.json,themes}
  .config/zed/{settings,keymap}.json .config/scripts
)
for item in "${items[@]}"; do
  if [[ ! -e "$item" ]]; then
    printf 'Required backup path is missing: %s\n' "$item" >&2
    exit 1
  fi
done

backup_dir="${DOTFILES_BACKUP_DIR:-$HOME/.config-backups}"
archive="$backup_dir/omarchy-macos-$(date +%Y%m%d-%H%M%S)-$$.tar.gz"
if [[ ${1:-} == --dry-run ]]; then
  printf 'Would create: %s\nIncluded paths:\n' "$archive"
  printf '  %s\n' "${items[@]}"
  exit 0
fi

umask 077
mkdir -p "$backup_dir"
# Publish the archive only after tar has finished and read it back.
pending=$(mktemp "$backup_dir/.backup.XXXXXXXX")
trap 'rm -f "$pending"' EXIT
COPYFILE_DISABLE=1 tar -czf "$pending" \
  --exclude=.DS_Store --exclude=__pycache__ --exclude='*.pyc' --exclude='*.log' \
  --exclude=.build --exclude=.config/tmux/plugins "${items[@]}"
tar -tzf "$pending" > "$archive.manifest.txt"
mv "$pending" "$archive"
shasum -a 256 "$archive" > "$archive.sha256"

printf 'Backup created: %s\nManifest: %s.manifest.txt\nChecksum: %s.sha256\n' \
  "$archive" "$archive" "$archive"
