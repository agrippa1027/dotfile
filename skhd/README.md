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
| ⌘ ⌥ L | Open today's Log at the latest entry |
| ⌘ ⇧ L | Append a timestamp to today's log and open it in a floating Zed window |
| ⌘ ⌥ ⇧ L | Open a date's plan and to-do list |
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
| ⌃ ⌥ M | Open Stremio in macOS fullscreen. Use ⌃ ⌥ F to return to tiling. |
| ⌥ S | Open the scratch workspace or return to the previous workspace |
| ⌃ ⌥ S | Float the focused window and send it to the scratch workspace |
| ⌥ = / ⌥ − | Grow / shrink window width |
| ⌥ ⇧ = / ⌥ ⇧ − | Grow / shrink window height |
| ⌃ ⌥ ⇧ R | Reload the AeroSpace config |

Each `~/Log/YYYY-MM-DD.md` file has **Plan**, **To-do**, and **Log** sections.
Use Markdown checkboxes (`- [ ]` and `- [x]`) for tasks. To schedule a task,
open its date and add it under **To-do**. Move unfinished tasks to another
day's list when you want to carry them forward.

⌘ ⌥ ⇧ L opens a calendar with today selected. Pick a day and press Return
or click **Open** to jump to **To-do**. Click the month arrows to browse or
**Today** to return to the current date. Press Escape to dismiss the calendar.
⌘ ⌥ L opens today's **Log** without adding an entry, and ⌘ ⇧ L adds a local
timestamp. All three shortcuts bring the floating Zed Log window to your
current workspace. Save edits before logging an entry or opening a date in
the planner so Zed can reload file changes from disk.
