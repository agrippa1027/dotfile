# Native workspace menu bar

Active on `feat/native-spaces-menubar`, branched from `main` on 2026-11-08.
This replaces the SketchyBar desktop on this branch; the older Omarchy roadmap
and SketchyBar source are retained as historical material.

The native macOS status item shows `1 2 3 4 5 6 7 8 9 0 a`, with brackets around
the focused workspace. Click it to see each workspace's display, layout and apps,
or select an entry to switch Spaces. App and Space events refresh the item;
yabai signals cover window and display changes. No polling or runtime Python.
The status item belongs to the native menu bar; macOS controls its placement
and replication across displays. Command-drag it to reposition it.

Build with `make -C ~/.config/spaces-menubar`. Run
`~/.config/spaces-menubar/install.sh` to install/restart its login agent.
Quit Spaces exits until the next login or installer run. The installer intentionally
does not immediately restart an app explicitly quit from its menu.

## Migration and verification

- skhd's service was running, but the installed yabai binary did not match its
  passwordless sudo rule. The user ran `sudo bash ~/.config/yabai/setup-scripting-addition.sh`;
  subsequent `sudo -n yabai --load-sa` succeeded.
- Restored missing labels with the existing Space setup helper. No Spaces were
  deleted; existing label and monitor assignments were retained.
- Real skhd key injection passed Option+1, 2, 6, 0, A, next and previous before
  and after stopping SketchyBar. Original focus was restored after each run.
- Six workspace helper tests passed. The native menu item compiled without
  warnings. Accessibility inspection verified all eleven numbers and menu entries
  containing real display/layout/app information.
- `external_bar` verified as `off:0:0`. The native menu bar was changed from
  auto-hidden to visible. The old SketchyBar panel and toggle bindings were removed.
- Full configuration checks passed desktop configuration, Ghostty, tmux and shell
  checks, then stopped at an unrelated missing Docker shell completion.
- Moving/swapping/resizing disposable windows, physical docking and sleep/wake
  have not been exercised in this migration. Login startup is configured but a
  real logout/login has not been tested.

The branch retains the current stable-label shortcut helper, Space ordering C
helper and yabai behavior so switching from the older `main` does not regress
workspace routing or tile motion. Other configuration comes from `main`.

## Recovery

The previous branch is `feat/omarchy-panels`. The pre-migration working tree
(including untracked files) is saved in the stash named
`Before native Spaces migration 2026-11-08`. Original README, Zed settings and
local instruction/roadmap files were also copied back unchanged onto this branch.
Migration files are committed separately from the preserved user edits.

Additional copies of the old desktop files and SketchyBar launch agent are in
`~/.config-migration-backup-20261108/`. SketchyBar's binary and source are retained
for recovery; its login agent is removed from `~/Library/LaunchAgents` and its
service is stopped. Restoring the old desktop requires stopping the
`local.spaces-menubar` agent, restoring the old yabai/skhd files and SketchyBar
agent, and reloading those services. The previous native menu-bar auto-hide
setting was `true`.

AppKit references: [NSStatusBar](https://developer.apple.com/documentation/appkit/nsstatusbar)
and [Space change notifications](https://developer.apple.com/documentation/appkit/nsworkspace/activespacedidchangenotification).
