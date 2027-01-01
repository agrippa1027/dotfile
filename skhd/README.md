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

Open **⌘ ⌥ ⇧ L** and press **+** to create a project by name. Press **P** to pick a journal with the arrow keys and **Enter**. All three shortcuts remember your selection across launches. Press **s** from a project agenda to return to the global journal. While editing, **Ctrl-P** saves the current note and opens the project list.

The global journal lives in `~/Log`, with separate journals under `~/Log/projects/`. Each dated Markdown file holds the day’s plan, tasks and log. Use **Plan** for time blocks such as `09:30–10:00 Review notes`, **To-do** for actions, and **Log** for timestamped notes about what happened. Schedule a task on the date you intend to do it. Earlier open tasks stay visible in today’s agenda, so you can finish them in place.

- **⌘ ⇧ L** starts a timestamped draft ready to type. An untouched draft creates no entry.
- **⌘ ⌥ L** opens today at the latest entry in normal mode.
- **⌘ ⌥ ⇧ L** opens the calendar, selected day, unfinished work from prior dates, and the next seven days. Dates with a dot have a plan or open task.
- **Esc** returns to normal mode and keeps the log open. Press **q** in normal mode or **⌘ W** in the popup to save and dismiss it. **Ctrl-S** saves in place. **Ctrl-G** saves and returns to the agenda for that day. **Ctrl-C** leaves insert mode for normal Vim editing. Inside a note, Space toggles a checkbox in normal mode.
- The editor checks for changes on disk before writing. If a save conflicts, the draft stays open. Use `:SaveCopy` in normal mode to save a separate draft for comparison.

### Calendar and agenda

| Key | Action |
| --- | --- |
| Arrow keys or h/j/k/l | Move by day or week |
| [ or ] | Previous or next month |
| t / g | Today / jump to YYYY-MM-DD, tomorrow or a weekday |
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

The Neovim plugin lives in `~/dev/daily-log.nvim`. LazyVim loads it on demand with `:Agenda`, `:Log`, `:LogProjects` and the other [Daily Log commands](https://github.com/agrippa1027/daily-log.nvim#commands). Press **q** in normal mode to save and return to your previous buffer. In the Mac popup, **q** or **⌘ W** saves and closes the dedicated terminal.

The launcher uses the same Lua plugin in a dedicated, floating Ghostty window with AeroSpace. It loads Hubbamax directly and extends the sidebar background into the terminal padding. The launcher starts Ghostty directly when installed in /Applications and caches window offsets per display. Using another shortcut while the popup is open switches the view in that window. Closing the popup exits Neovim immediately. Your ordinary Neovim and Ghostty shortcuts use their usual settings.
