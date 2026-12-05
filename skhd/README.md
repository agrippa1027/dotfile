# macOS keyboard shortcuts

AeroSpace handles tiling and workspaces from `~/.config/aerospace/aerospace.toml`.
Open its menu-bar item to see and switch workspaces. The app starts at login.
skhd handles the app launchers and screen lock from `~/.config/skhd/skhdrc`.
Both apps use macOS Accessibility permissions.

| Shortcut | Action |
| --- | --- |
| ⌘ Return | Open Ghostty on workspace 9 |
| ⌘ ⌥ Return | Open Ghostty with the persistent tmux Work session on workspace 9 |
| ⌘ ⇧ Return | Firefox |
| ⌘ ⇧ F | Finder |
| ⌘ ⇧ E | Zed |
| ⌘ ⇧ L | Append a timestamp to today's log and open it in a floating Zed window |
| ⌘ ⇧ N | Neovim terminal when installed, otherwise Zed |
| ⌘ ⇧ A | ChatGPT website |
| ⌃ ⌥ L | Lock the screen |
| ⌥ H/J/K/L | Focus a window in that direction |
| ⌥ ⇧ H/J/K/L | Swap tiled windows |
| ⌥ 1…9, 0, A | Switch to the named workspace |
| ⌥ ⇧ 1…9, 0 | Move the focused window and follow it |
| ⌃ ⌥ ⇧ 1…9, 0 | Move the focused window and stay here |
| ⌥ N / ⌥ P | Next / previous workspace |
| ⌥ Escape or ⌥ Tab | Previously focused workspace |
| ⌥ ⇧ Tab | Move the current workspace to the next monitor |
| ⌃ ⌥ Tab / ⌃ ⌥ ⇧ Tab | Next / previous monitor |
| ⌥ T | Toggle floating. Drag a floating window by its title bar. |
| ⌥ F | Toggle AeroSpace fullscreen |
| ⌃ ⌥ F | Toggle macOS fullscreen |
| ⌥ S | Open the scratch workspace or return to the previous workspace |
| ⌃ ⌥ S | Float the focused window and send it to the scratch workspace |
| ⌥ = / ⌥ − | Grow / shrink window width |
| ⌥ ⇧ = / ⌥ ⇧ − | Grow / shrink window height |
| ⌃ ⌥ ⇧ R | Reload the AeroSpace config |

The daily log launcher creates `~/Log/YYYY-MM-DD.md` when needed and appends a
timestamp in local time. It brings the existing floating Log window to the
current workspace or opens the Log folder in Zed. Save edits before pressing
the shortcut again so Zed can reload the appended timestamp from disk.
