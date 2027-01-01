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
| ⌘ ⇧ L | Capture a timestamped entry in the floating Neovim window |
| ⌘ ⌥ ⇧ L | Open the calendar and agenda in the same window |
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
| ⌃ ⌥ ⇧ M | Launch [Stremio without its title bar](../stremio/README.md) in a normal AeroSpace tile. Quit Stremio first when switching launch modes. |
| ⌥ S | Open the scratch workspace or return to the previous workspace |
| ⌃ ⌥ S | Float the focused window and send it to the scratch workspace |
| ⌥ = / ⌥ − | Grow / shrink window width |
| ⌥ ⇧ = / ⌥ ⇧ − | Grow / shrink window height |
| ⌃ ⌥ ⇧ R | Reload the AeroSpace config |

## Daily Log

The three Log shortcuts share a floating Ghostty window. [The launcher](log.sh) starts Neovim with [a minimal config](log.lua) and the local [Daily Log plugin](https://github.com/agrippa1027/daily-log.nvim) at `~/dev/daily-log.nvim`. A second shortcut switches views in the same window. Closing the popup exits its editor.

Open **⌘ ⌥ ⇧ L** and press **+** to create a project by name. Press **P** to pick a journal with the arrow keys and **Enter**. All three shortcuts remember your selection across launches. Press **s** from a project agenda to return to the global journal. While editing, **Ctrl-P** saves the current note and opens the project list.

The global journal lives in `~/Log`, with named projects under `~/Log/projects/`. Projects bound to a repository store their notes in that repository's `.daily-log/` directory. Each dated Markdown file holds the day’s plan, tasks and log. Earlier open tasks stay visible in today’s agenda. A dot marks a day with a plan or open task.

- **Esc** leaves insert mode. In normal mode, **Esc** saves and returns to the agenda. **Space** toggles a checkbox.
- **Ctrl-S** saves in place. **Ctrl-G** saves and selects your entry in the agenda.
- **q** in normal mode or **⌘ W** saves and closes the popup. An untouched draft creates no entry.
- The editor checks for changes on disk before writing. If a save conflicts, the draft stays open. Use `:SaveCopy` in normal mode to save a separate draft for comparison.

### Calendar and agenda

| Key | Action |
| --- | --- |
| Arrow keys or h/j/k/l | Move by day or week |
| [ or ] | Previous or next month |
| t / g | Today / jump to YYYY-MM-DD, a weekday or an offset like +3 or -1w |
| Enter or a | Add a task on the selected date. Return continues the checklist. |
| p / o | Add a plan line / open the daily file |
| L / H | Write a log for the selected date / jump to recent entries |
| P / + | Choose a journal / create a named project |
| ? / Esc | Show shortcuts / go back |
| Tab | Switch between dates and agenda rows |
| j / k or ↓ / ↑ | Select the next or previous agenda row |
| Space / Enter on a row | Toggle its checkbox / open the source line |
| r | Refresh from disk |

Click a date to select it, double-click to add a task, or click a checkbox to change it. Only YYYY-MM-DD.md files feed the agenda. Older timestamps and other Markdown files, including TODO.md, stay in their original locations. Calendar entries are local notes and do not schedule notifications.

In ordinary Neovim, LazyVim loads the same plugin on demand with `:Agenda`, `:Log`, `:LogProjects` and the other [Daily Log commands](https://github.com/agrippa1027/daily-log.nvim#commands). Press **q** in normal mode to save and return to your previous buffer.
