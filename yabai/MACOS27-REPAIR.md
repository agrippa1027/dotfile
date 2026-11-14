# macOS 27.2 repair — 2026-11-08

Installed binary: `yabai-v7.1.25-301907cfc916`, arm64, signed with the existing
`yabai-cert` identity and identifier `com.asmvik.yabai`.
Source: `~/dev/yabai`, local base `ddeb3cf` plus the source-only compatibility
diff from upstream `2d743f4` through AhsanFazal/yabai `ad8d5ad`.
Existing resize/drag changes, Apple Silicon build settings and the macOS 26.6
Space-creation signature fix were preserved. Source changes are uncommitted.

The previous payload's version gate rejected macOS 27. The update also changed
Dock signatures and the current-Space selector; accepting the version alone
would not repair it. Reloading the old addition exited 1; Space focus commands
returned successfully but did not switch. The earlier skhd Secure Keyboard Entry
error was from login, and its service subsequently recovered.

Installed the signed binary, refreshed the hash-pinned sudoers rule using
`setup-scripting-addition.sh --refresh`, reloaded the Dock payload, restarted
yabai/skhd and reloaded the full configuration.

Verified live:

- `sudo -n /opt/homebrew/bin/yabai --load-sa` exits 0.
- All eleven synthetic Option workspace shortcuts select their visible labeled
  Spaces across the two detected displays.
- A temporary empty Space was created on display 2, identified by its new ID,
  and destroyed successfully. Existing Spaces were retained.
- Focus returned to the original terminal window.
- Physical keyboard input, sleep/wake, display hotplug and moving Spaces between
  displays were not independently tested in this repair.

## Follow-up: cross-display focus and label recovery

The first repair verified visibility of labeled Spaces but missed an identity
mismatch: `ws-9` named an empty external desktop, while the existing terminal
desktop (native Space ID 5) on the built-in display was unlabeled. Corrected
`ws-9` to refer to that existing desktop without moving its window. External
`ws-4` retained native Space ID 52 and its Stremio window.

`setup-spaces.sh` now saves `{uuid,label}` associations atomically under
`~/.local/state/yabai/workspace-labels.json` and restores missing labels by
native UUID before allocating defaults. Live labels take precedence. Native
Space indices may change as ordering is restored; UUIDs retain their identity.

Fetched both origin and official upstream on 2026-11-08. Both master branches
remain at `dd84572`; merging upstream reported already up to date. Kept the
newer local compatibility changes and existing customizations.

Verified after a full yabai service restart: Option+4 focuses external `ws-4`
while built-in `ws-9` stays visible; Option+9 focuses terminal window 181 on
built-in `ws-9` while external `ws-4` stays visible. Both native Space IDs,
app memberships, and the complete set of existing Space IDs were preserved.
No Spaces were added or removed in this follow-up.

Before-state snapshots and the previous setup script are in
`~/.config-backups/yabai-space-labels-20261108/`.

The previous binary is backed up at
`~/.config-backups/yabai-before-macos27-fix-20261108/yabai`.
To restore it, stop yabai, copy that binary to `/opt/homebrew/bin/yabai`, run
`sudo bash ~/.config/yabai/setup-scripting-addition.sh --refresh`, then start
yabai again. That older binary has the macOS 27 compatibility failure.
