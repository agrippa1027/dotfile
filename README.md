# Active macOS configuration

Start with the [desktop rules](read.md) and the grouped
[Omarchy roadmap](OMARCHY-PLAN.md). Python must not be introduced into desktop
configuration loading, startup/reloads, hotkeys, hooks or panel runtime paths.

The desktop uses yabai, skhd and a native macOS workspace menu. Ghostty, tmux,
Zed, Firefox, Zsh/Starship, Git/GitHub settings, fonts and wallpapers remain.
Existing desktop appearance, workspace monitor assignments and editor settings
are preserved. See the [shortcut reference](skhd/README.md),
[workspace setup](yabai/README.md) and [workspace menu](spaces-menubar/README.md).

## Cleanup on 2026-11-05

Removed the confirmed unused configurations for AeroSpace, JankyBorders, nnn,
gitui, btop, OpenCode, Yazi, Neofetch, Wireshark and ytmdl. Zed's nnn task,
launcher and two key bindings were removed with the retired shell/bootstrap,
backup and verification references. Applications and external credential stores
were not uninstalled or erased.

The native menu bar shows all eleven workspace numbers, highlights the focused
Space, and lists its apps and display. The retired custom bar and plugins have
been removed. yabai reserves no additional screen area for an external bar.

The managed Zsh config preserves the current shell aliases, removes OpenCode's
PATH entry and duplicate pnpm initialization, and keeps NVM lazy loading and
cached completion. `~/.zshrc` now links to this managed config. Its previous
separate copy is preserved at
`~/.config-backups/config-cleanup-20261105-020747/zshrc`.
Shell secrets remain outside Git.

## Verification

```sh
scripts/check-configs.sh
scripts/backup-dotfiles.sh --dry-run
```

The checker validates the remaining tool configs and shortcuts and loads tmux
in an isolated server. Workspace helper tests are in `skhd/tests/`; native menu
verification and lifecycle limitations are in [its README](spaces-menubar/README.md).
Bootstrap installs only the remaining core stack; it does not restore retired
applications. Git history retains the removed tracked configs.

Current migration checks passed: six workspace helper tests, native compilation,
and seven real workspace shortcuts across both monitors. Full configuration
checks stop at an unrelated missing Docker shell completion.
