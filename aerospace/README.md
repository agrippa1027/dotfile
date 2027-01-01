# Updating this Mac’s AeroSpace build

Run these commands as your normal macOS user with AeroSpace open. Save your work before installing. The installer briefly quits and reopens the window manager.

| Command | What it does |
| --- | --- |
| `~/.config/aerospace/update install` | Install the already tested build on this Mac, without fetching or compiling again. |
| `~/.config/aerospace/update` | Check the latest official GitHub release. If needed, apply the patches in a fresh checkout, test, build, sign and install. |
| `~/.config/aerospace/update build` | Rebuild and retest even if this version is installed. Leave the running app alone. |
| `~/.config/aerospace/update verify` | Verify the staged app signature, patch version, config and custom move flags. |
| `~/.config/aerospace/update rollback` | Reinstall the most recent backup made by this updater. |
| `aerospace --version` | Compare the installed CLI and running app versions. |

## First install from Homebrew

With the current AeroSpace cask, Homebrew Python and Apple’s Command Line Tools installed, start the stock app with its bundled settings. Approve Accessibility access and wait for the app to start before running the updater.

```sh
open -g /Applications/AeroSpace.app --args --config-path /Applications/AeroSpace.app/Contents/Resources/default-config.toml
~/.config/aerospace/update
```

The updater checks the app and CLI signatures, builds both executables locally, then switches the Homebrew CLI symlink to the app’s bundled CLI. Keep the original cask installed for rollback. Restoring the stock app also restores its CLI link and starts that session with its bundled config. The stock app cannot parse the custom move flags. A cask upgrade or reinstall can overwrite the patched app.

## What carries forward

- `patches/01-tiles.patch` carries the changes from `304e3e3f` and `8acc0e3b`. It also saves intentional empty corners with the 0.23 window tree.
- `patches/02-geometry.patch` carries `c874ed37`, refreshing display bounds after wake and display changes.
- `patches/03-startup.patch` retiles windows missing from a saved layout, preserves macOS permission decisions and limits automatic requests to once per build. Use the AeroSpace menu to ask again.
- `patches/LocalConfigTest.swift` checks a temporary copy of the current config with the new parser. `auto-grid.sh` and the live config stay in place.

The first port targets [v0.23.0-Beta](https://github.com/nikitabobko/AeroSpace/releases/tag/v0.23.0-Beta) at `fa7f7c087344477ddf13810760977c7b93fccb6b`. The version suffix identifies the local patches. The hash printed after the version identifies the upstream source.

## Recovery and maintenance

If a patch conflicts or tests fail, the updater stops before replacing the installed app. Check which upstream file changed, adjust the affected patch on a fresh checkout, then run `update build` again. For new patches, use `git diff --text` for generated Swift help so Git can apply it even when unrelated help text changes. Remove a local change when upstream provides the same behavior and retain its regression tests.

Staged builds are saved as `build.zip` under `~/.config/.aerospace-build/` and are ignored by Git. Backups live under `~/Library/Application Support/AeroSpace/Backups/before-update-*/`. Each contains a verified `AeroSpace.original.zip` and a window snapshot. Use `update rollback` to restore the archive. Keeping the bundles compressed prevents Spotlight from launching an older copy. If the new app fails its startup check, the installer attempts to restore the previous one. Each ad-hoc build has a new signature. If prompted, approve only `/Applications/AeroSpace.app` in System Settings → Privacy & Security → Device Control and Data Access (Accessibility on older systems). The installer waits up to two minutes for startup.

The first restart from 0.22 can lose custom splits. The installer tries to restore workspace assignments, floating state, fullscreen and focus for identifiable windows. Later 0.23 restarts can restore the tree for surviving windows within the same login session.
