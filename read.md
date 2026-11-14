# Desktop rules — read before changing this configuration

This repository builds an Omarchy-inspired macOS desktop with yabai, skhd and
a native workspace menu bar. Responsiveness, predictable behavior and low idle resource usage
are requirements.

Implementation roadmap: [OMARCHY-PLAN.md](OMARCHY-PLAN.md).

## 1. No Python in desktop execution paths

**Do not introduce Python into desktop configuration loading, startup, reloads,
hotkeys, event hooks, menu actions, panel refreshes or background polling.**
This includes indirect calls through shell wrappers, subprocesses, launch agents
and scripts with a Python shebang. Moving the interpreter call into another
file does not satisfy this rule.

Use the existing program's native implementation or a compiled helper for
repeated work. Prefer C for this repository's native helpers. Rust is acceptable
when its dependencies and build requirements are justified. Keep menu UI logic in its native AppKit process. Small shell commands are acceptable
for simple glue; avoid process chains in frequent event handlers.

Python is not inherently slow for every workload. The avoidable cost here is
starting an interpreter and importing modules repeatedly for small desktop
actions. Measure the complete interaction before claiming an improvement.

### Current examples

| Work | Required path |
| --- | --- |
| Space ordering | `yabai/runtime/order-spaces`, compiled from C |
| Pointer movement, tile dragging and resizing | Native yabai event handlers |
| Workspace menu rendering | `spaces-menubar/runtime/spaces-menubar`, compiled Objective-C/AppKit |

Existing Python tests and manually invoked diagnostics/installers are separate
from runtime configuration. Their presence is not permission to add Python to
the desktop paths above. Do not rewrite unrelated tests merely to remove their
language, and do not add new Python configuration helpers or desktop automation.

## 2. Prefer events and bounded work

- Reuse existing services instead of adding another resident daemon by default.
- Prefer events to polling; poll only where needed and stop panel telemetry on close.
- Coalesce event bursts and reject stale asynchronous results.
- Bound command duration, output size, retries and retained memory.
- Keep hardware changes explicit. Opening a panel must not change a device setting.
- Use stable identifiers and structured arguments for external commands.

## 3. Verify behavior before tuning appearance

Start window-manager experiments with disposable windows, then ordinary apps.
Check rapid repeated actions, both monitors and correct cleanup. Display and
animation changes also require display lifecycle and real sleep/wake checks.
Separate user-reported verification from independently captured evidence.

Record what was tested, what remains unverified and how to restore the prior
behavior. Configuration, source-code changes, macOS Reduce Motion and opacity
are separate decisions. Do not change global preferences to hide a local bug.

## 4. Preserve the user's desktop

Keep existing workspace identities, monitor assignments, app memberships and
native application shortcuts. Restore temporary test windows, focus and layouts.
Preserve unrelated working-tree changes. Reuse the current Hubbamax palette and
fonts unless the user asks to change them.

## 5. Work in small milestones

One visible outcome per milestone. Use configuration when it already supports
the desired behavior; change native source when evidence calls for it. Build
helpers before activating their callers. Check relevant behavior and document
limitations before claiming completion. Plans do not authorize installing apps,
changing global preferences or implementing every proposed feature at once.
