# Hubbamax yabai desktop

The desktop uses yabai for native macOS Spaces, skhd for global shortcuts,
and the native macOS menu bar for workspace status.
The AeroSpace app was uninstalled; `~/.config/aerospace/aerospace.toml` remains
unchanged from the start of this migration.

## Appearance and workspaces

- 10px window gaps, side and bottom padding; 2px top padding after yabai's
  menu-bar reservation; no external bar reservation.
- The native workspace menu brackets the focused Space and lists apps on each Space.
- Focused windows: 100% opacity; inactive: 96%, transitioning over 0.15 seconds.
  Firefox and video players (IINA, Stremio, VLC, mpv, QuickTime Player) stay at
  100% opacity even when unfocused, so video content does not become transparent.
- Window animations use 0.18-second eased transitions. Set their duration to 0.0
  if a display lifecycle problem recurs.
- Shadows on floating windows; tiled windows have no shadows.
- New numbered Spaces default to the largest display; Space a defaults to the other
  display. Existing workspaces retain their locations. Space 9 is currently the
  terminal desktop on the built-in display; Space 4 is on the external display.
  Shortcuts focus the display that owns the requested Space.
  Native Space UUIDs are saved in `~/.local/state/yabai/workspace-labels.json`
  and restored after yabai restarts. `setup-spaces.sh --arrange` explicitly moves
  numbered Spaces to the largest display; normal startup preserves placement.
- Firefox/Chrome → 1, Zed → 2, Obsidian → 3, calibre → 4, Bruno → 6,
  Discord → 7, regular Ghostty terminals → 9 (and follow focus). The scratchpad
  remains separate. Finder, settings, messaging, and utility dialogs float.

Internal labels use `ws-1` through `ws-9`, `ws-0`, and `ws-a` because yabai rejects
purely numeric labels. The bar and shortcuts translate these to their short names.
Command+A stays Select All; Option+A focuses Space a.

See [the shortcut reference](../skhd/README.md) and [native workspace menu](../spaces-menubar/README.md).

## Services and permissions

```sh
yabai --start-service
skhd --start-service
```

Both binaries require Accessibility permission. Window animations also require
yabai in Screen & System Audio Recording. Keep “Displays have separate Spaces”
enabled and automatic Space rearrangement disabled in Mission Control settings.
Keep “Show Items” → “On Desktop” enabled too: hiding desktop items prevents
yabai from focusing an empty monitor. `macos-defaults.sh` preserves this setting.

On this Mac's macOS 27.2 (26B123), the installed custom build is
`yabai-v7.1.25-301907cfc916`, built from `~/dev/yabai` with the existing native
resize/drag changes and the macOS 27 compatibility changes from
[AhsanFazal/yabai at ad8d5ad](https://github.com/AhsanFazal/yabai/commit/ad8d5adfdc39c76399599ae79a264f2525f6ca5e).
The prior build rejected macOS 27 in its scripting addition; its Space focus
commands returned without switching. SIP remained partially disabled.
See [the repair record](MACOS27-REPAIR.md) before replacing this build.

After a yabai upgrade, refresh its hash-pinned sudoers entry:

```sh
sudo bash ~/.config/yabai/setup-scripting-addition.sh --refresh
yabai --restart-service
```

This validates the sudoers file before installing it, authorizes only
`/opt/homebrew/bin/yabai --load-sa`, and refreshes the injected payload.
It briefly restarts the Dock. A changed binary may need its macOS privacy
permissions granted again. Configuration reload is Option+Control+Shift+R.

## Restore the previous window manager

The original configuration archive and AeroSpace checksum are in
`~/.config-backups/before-yabai-20261024-234801/`.
To switch back, stop yabai/skhd, reinstall AeroSpace and launch it with its
archived configuration.
Stopping yabai doesn't remove native Spaces or close your applications.
