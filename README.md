# macOS dotfiles

This checkout lives at `~/.config` on Apple silicon. Apps read their own directories directly. Only `~/.zshrc` needs a symlink.

## Setup

1. Install Apple’s Command Line Tools and Homebrew under `/opt/homebrew`. Back up any existing `~/.zshrc`.
2. Run `~/.config/scripts/bootstrap.sh`. It installs the core tools, links Zsh and clones missing copies of Zinit and the [Daily Log plugin](https://github.com/agrippa1027/daily-log.nvim).
3. Follow [AeroSpace setup](aerospace/README.md#first-install-from-homebrew) for the custom tiling commands. Grant AeroSpace and skhd Accessibility access, then run `skhd --start-service`.
4. Open a new terminal and Neovim to finish plugin setup. Run `~/.config/scripts/check-configs.sh` with AeroSpace running.

Keep private exports in `zsh/secrets.zsh` with permissions `600`. It is optional. Run `scripts/macos-defaults.sh` only to change system preferences and restart Finder, the Dock and SystemUIServer.

## Everyday use

- [Keyboard shortcuts and Daily Log](skhd/README.md) cover app launchers, workspace controls and journal keys. [Stremio](stremio/README.md) has a separate tiled launcher.
- Edit `borders/appearance.conf` and run `borders/bordersrc check` to validate it. Run `borders/bordersrc` to apply it.
- Open a new shell for Zsh changes. Use **Ctrl-Space r** to reload tmux. Restart Neovim after editing plugin specs.
- `scripts/perf-audit.sh` measures warm shell startup and prints a process, disk and power snapshot.
- `scripts/backup-dotfiles.sh --dry-run` lists the files included in a backup. Omit `--dry-run` to save an archive, manifest and checksum under `~/.config-backups`. The backup excludes credentials, journals, fonts, wallpapers and build caches.
