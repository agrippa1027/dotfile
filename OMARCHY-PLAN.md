# An Omarchy-inspired macOS desktop

Updated: 2026-11-08 · Status: proposed roadmap

Current desktop: the native macOS workspace menu is active. Custom status panels
were removed. Panel proposals below are deferred; system controls use macOS.

**Goal:** a fast keyboard-driven desktop where windows, menus, panels and daily
tools feel like one system.

Keep yabai, skhd, the native workspace menu, Ghostty and the current Hubbamax appearance.
Follow the [desktop rules](read.md), especially **no Python in desktop execution
paths**. This document plans future work; it does not activate these features.

## At a glance

| Group                 | Outcome                                            | Priority       |
| --------------------- | -------------------------------------------------- | -------------- |
| 1. Foundation         | Responsive windows and reliable monitor recovery   | First          |
| 2. Navigation         | One entry point for apps, actions and help         | Next           |
| 3. Controls           | Panels work comfortably with keyboard and pointer  | Next           |
| 4. Appearance         | Shared theme, spacing and motion across surfaces   | After controls |
| 5. Daily tools        | Consistent capture, clipboard and media workflows  | Incremental    |
| 6. Deeper integration | Add system controls where macOS supports them well | Later          |

Work through one milestone at a time. Each should be usable and reviewable on
its own. Avoid combining a new launcher, theme system and window-manager patch
into one change.

## What already exists

| Area            | Current implementation                                             | Remaining verification or gap                                                                                  |
| --------------- | ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------- |
| Tiling          | Directional focus/swaps, Option-drag placement, native resize work | Historical resize notes cover one display; identify the running build before relying on those notes            |
| Workspaces      | Stable labels, app routing, ordered Spaces and monitor movement    | Startup/restart label recovery and physical docking still need a focused lifecycle check                       |
| Tile motion     | 0.18-second `ease_out_cubic`; rapid swaps passed on both monitors  | Sleep/wake is user-confirmed; no matching new full-system log entry was observed; physical hotplug is untested |
| Desktop helpers | Space ordering and display/brightness helpers ported to C          | Add a check that prevents Python from returning to runtime paths                                               |
| Bar and panels  | Calendar, audio, display, network, Bluetooth and battery           | Keyboard navigation and outside-click dismissal remain open                                                    |
| Daily workflow  | App hotkeys, scratchpad, tmux session launcher and daily log       | Unified searchable menu and discoverable shortcut help                                                         |
| Appearance      | Hubbamax colors, shared popup controls, fixed workspace slots      | Coordinated theme changes and a complete visual consistency pass                                               |

Sources for local status: [window milestones](yabai/MILESTONES.md),
[tile transition checks](yabai/TILE-TRANSITIONS.md),
[workspace menu behavior](spaces-menubar/README.md) and
[shortcut reference](skhd/README.md). Historical build notes are evidence for
those builds, not proof of the currently installed binary's identity.

---

## 1. Foundation — fast and predictable

-- not now

### 1.1 Prevent runtime regressions

**Outcome:** a configuration change cannot silently reintroduce interpreter
startup into a frequent desktop action.

- Inventory startup commands, hotkeys, yabai signals, panel callbacks and timers.
- Add a runtime check for Python calls, shebangs and known indirect wrappers;
  keep manual test/maintenance tooling outside its scope.
- Record an idle CPU/memory baseline and action latency for workspace switching
  and opening the display panel. Keep mock startup timings separate from live
  end-to-end measurements.
- Check that closed panels stop their timers and repeated reloads leave one Lua loop.

**Done when:** the active runtime paths are accounted for, the check catches a
deliberate forbidden example, and measurements have reproducible commands.

### 1.2 Finish window and monitor verification


**Outcome:** tiling survives normal use, docking and sleep without losing windows.

- Identify the installed yabai binary and its matching source before native work.
- Recheck drag/drop and resize on both displays with two disposable windows.
- Test rapid swaps, moving a tile between monitors, and reconnecting the external
  monitor. Preserve existing Space labels and assignments.
- Capture a real system sleep/wake cycle and repeat interaction checks afterward.
- Retain the immediate animation-duration `0.0` recovery path.

**Done when:** test windows and ordinary apps settle correctly, no proxy overlays
remain, the daemon responds, and lifecycle evidence records the actual events.

---

## 2. Navigation — one place to start

### 2.1 A unified desktop menu

**Outcome:** one shortcut opens a searchable entry point for daily actions.

- Raycast is installed at `/Applications/Raycast.app`. Inspect its current
  bindings and configuration, then evaluate reusing it before adding another
  launcher or background service. Installation alone does not verify features
  or indicate which extensions are configured.
- Group entries into Apps, Windows, Panels, Capture, Appearance and System.
- Start with existing actions: terminal, browser, editor, daily log, scratchpad,
  panel toggles and lock screen.
- Add a bar entry point that opens the same menu.
- Preserve Command+Space and native application shortcuts unless a replacement
  binding is explicitly chosen. Pick bindings after checking the existing map.

**Done when:** an action is searchable, keyboard-selectable and cancellable;
the menu opens on the intended monitor and returns focus correctly.

### 2.2 Searchable shortcut help

**Outcome:** the desktop can explain its own controls.

- Present the existing shortcut reference in categories.
- Keep one source of truth for bindings and displayed labels.
- Show actual macOS keys and mark actions that require tiled windows.

**Done when:** help agrees with skhd and opens without taking over normal app keys.

---

## 3. Controls — complete the panels

### 3.1 Keyboard navigation and dismissal

**Outcome:** a panel can be opened, operated and closed without a mouse.

- Add a display-panel shortcut consistent with existing panel toggles.
- Add focus state, Tab/Shift+Tab navigation, activation and panel-local Escape.
- Give sliders predictable arrow-key steps and lists clear selection feedback.
- Intercept navigation only while a panel owns interaction; return it on close.
- Investigate outside-click dismissal in the existing native popup engine.

**Done when:** keyboard focus is visible, disabled actions are skipped, Escape
returns focus, and no keys or timers remain captured after dismissal/reload.

### 3.2 Short feedback for volume and brightness

**Outcome:** changing a level gives immediate, brief visual feedback.

- Prototype one compact on-screen indicator using the existing bar/engine.
- Reuse current volume events and verified brightness results.
- Place it on the display receiving the interaction, coalesce repeated updates,
  and hide it automatically. Avoid duplicating a native indicator unnecessarily.

**Done when:** repeated keys update one indicator, it never takes application
focus, and closing it leaves no polling task or overlay behind.

---

## 4. Appearance — one visual language

### 4.1 Consolidate the current theme

**Outcome:** the existing Hubbamax desktop looks intentionally coordinated.

- Audit bar, popups, Ghostty, tmux and Zed for inconsistent colors and spacing.
- Define shared palette roles, text hierarchy, borders and selected/disabled states.
- Keep the current fonts and palette as the first theme; avoid a simultaneous redesign.
- Inspect readability, focus contrast and popup placement on both displays.

**Done when:** the same state looks consistent across panels and text remains
readable over the current wallpaper and transparency settings.

### 4.2 Coordinated theme and wallpaper selection

**Outcome:** one explicit action applies a coherent theme with a reliable undo.

- Define a small theme manifest consumed by adapters for existing tools.
- Validate generated configs before reloading and restore the prior theme if an
  adapter fails. Preserve unrelated editor and terminal preferences.
- Add wallpaper selection, then a second theme to prove the structure works.
- Use shell for bounded orchestration and native helpers where needed; no Python.

**Done when:** switching and restoring themes works repeatedly with open apps,
both monitors and no growing process count. Document app-specific limitations.

---

## 5. Daily tools — fewer interruptions

Deliver these separately, reusing native macOS capabilities and installed tools
before considering additional applications.

| Milestone               | First useful outcome                                                                 | Verification                                                                               |
| ----------------------- | ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------ |
| Capture                 | A single menu for region, window and full-screen capture; then recording             | Correct target monitor, predictable save/clipboard destination and cancellation            |
| Clipboard               | One shortcut to existing history, if available; otherwise evaluate an implementation | Native copy/paste stays intact; no duplicate history service or surprise clipboard polling |
| Media                   | Small now-playing display with play/pause and track actions where supported          | Correct active player; hidden/idle behavior; source changes do not affect the wrong app    |
| Notifications and Focus | Convenient access to native notifications and Focus settings                         | Clear actual state and useful fallback when macOS exposes no supported direct control      |

Choose the underlying tool after inspecting current installations and supported
APIs. Do not promise a complete replacement for macOS notification history,
authentication UI or the lock screen. Keep the existing native lock shortcut.

---

## 6. Deeper integration — only after the core feels finished

These are candidates, not commitments. Investigate one working slice before
building a full interface.

| Candidate         | Sensible first step                                           | Boundary to establish                                                         |
| ----------------- | ------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Display modes     | Select a supported resolution/refresh rate for one exact UUID | Safe mode list, recovery if the display disappears, and BetterDisplay support |
| Network joining   | Show available networks and hand off authentication           | Supported scan API and visible macOS credential prompts                       |
| Bluetooth pairing | Keep status/actions consistent and open native pairing        | BLE and passkey limitations of the installed backend                          |
| Power controls    | Surface supported power settings alongside battery state      | Actual hardware support, permissions and verified readback                    |
| Per-app audio     | Establish whether a suitable native backend already exists    | Driver/dependency cost and reliable app identity; defer if disproportionate   |

Use existing Settings links while an action lacks a dependable backend. Adding
controls should improve the workflow enough to justify their maintenance cost.

## How each milestone ships

1. State one visible outcome and record the current behavior.
2. Choose configuration, an existing native API or the smallest native change.
3. Implement the complete slice with a restore path.
4. Run focused checks, then exercise the actual interaction on this Mac.
5. Record evidence and limitations; mark proposed, implemented and verified separately.
6. Commit the milestone on request, keeping unrelated user edits out.

**Recommended first implementation:** 1.1, the runtime inventory and regression
check. Then finish 1.2 before expanding the desktop. The unified menu is the
next substantial user-facing addition.

## Omarchy references

The feature groups above adapt the reference to the existing macOS stack.
They do not assume Linux components such as Hyprland or Quickshell can replace
macOS services directly.

- [Official hotkeys and action groups](https://github.com/omacom/omarchy/blob/quattro/manual/07-hotkeys.md)
  — navigation, panels, capture, clipboard and appearance workflows.
- [Official shell source](https://github.com/omacom/omarchy/tree/quattro/shell)
  — implementation reference for shared shell surfaces and panel behavior.
- [Official top-bar manual](https://omarchy.org/manual/the-top-bar/)
  — the integrated bar/menu/feedback experience.

References reviewed on 2026-11-05. Select and pin a reference revision when a
specific implementation milestone starts; avoid mixing screenshots and behavior
from different Omarchy releases.
