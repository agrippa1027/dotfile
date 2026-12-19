#!/bin/bash
# Arrivals 1..4: full, side by side, stack on the right, split the lower right.
# Called by on-window-detected (no args) or by a send/follow workspace binding.
set -eu
a=/opt/homebrew/bin/aerospace
if [ "${1:-}" != locked ]; then
    id=${AEROSPACE_WINDOW_ID:-}
    if [ "$#" -gt 0 ] && [ -z "$id" ]; then
        id=$("$a" list-windows --focused --format '%{window-id}') || exit 0
    fi
    case "$id" in ''|*[!0-9]*) exit 0 ;; esac
    # Capture the window before waiting. Kernel locking also survives a failed run.
    exec /usr/bin/lockf -k -t 5 "${TMPDIR:-/tmp}/aerospace-arrivals-$UID.lock" \
        /bin/bash "$0" locked "$id" "$@"
fi
id=$2
shift 2
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
case "$id" in ''|*[!0-9]*) exit 1 ;; esac
windows=$("$a" list-windows --all --format '%{window-id}|%{workspace}|%{window-layout}|%{window-is-fullscreen}|%{workspace-root-container-layout}')
entry=$(printf '%s\n' "$windows" | awk -F '|' -v id="$id" '$1==id {print; exit}')
[ -n "$entry" ] || exit 0
IFS='|' read -r _ source layout fullscreen root <<< "$entry"
ws=$source
commands=
case "${1:-detected}" in
    send|follow)
        ws=$2
        case "$ws" in [0-9]) ;; *) exit 1 ;; esac
        [ "$source" != "$ws" ] || exit 0
        commands="move-node-to-workspace --window-id $id"
        if [ "$1" = follow ]; then commands="$commands --focus-follows-window"; fi
        commands="$commands $ws"
        ;;
    detected) ;;
    *) exit 1 ;;
esac
# Use the AeroSpace command language for one layout pass, even for a background send.
append() { commands="${commands:+$commands && }$1"; }
apply() {
    if [ -n "$commands" ]; then "$a" eval "$commands"; fi
    exit 0
}
case "$ws" in ''|*[!a-zA-Z0-9_]*|scratch) apply ;; esac
case "$layout:$fullscreen" in h_tiles:false|v_tiles:false) ;; *) apply ;; esac

# Count only the other tiles on the destination. list-windows sorts by app name.
h=0 v=0
single=
while IFS='|' read -r other space kind full orientation; do
    [ "$space" = "$ws" ] && [ "$other" != "$id" ] || continue
    [ "$kind" != floating ] || continue
    [ "$full" = false ] || apply
    case "$other" in ''|*[!0-9]*) apply ;; esac
    case "$kind" in
        h_tiles) h=$((h+1)); single=$other ;;
        v_tiles) v=$((v+1)); single=$other ;;
        *) apply ;; # Leave accordion workspaces alone.
    esac
    root=$orientation
done <<< "$windows"

case "$h:$v" in
    0:0)
        # A new workspace starts with one full tile.
        if [ "$source" != "$ws" ]; then append "move --window-id $id --reset-tile"; fi
        ;;
    1:0|0:1)
        if [ "$root" != h_tiles ]; then append "layout --workspace $ws --root h_tiles"; fi
        # The second window takes the real split, replacing any solo half reservation.
        append "move --window-id $single --reset-tile"
        append "move --window-id $id --to-edge right"
        append "balance-sizes --workspace $ws"
        ;;
    2:0)
        [ "$root" = h_tiles ] || apply
        # Put the arrival after the rightmost window even if the left one had focus.
        append "move --window-id $id --to-edge right"
        append "join-with --window-id $id left"
        append "balance-sizes --workspace $ws"
        ;;
    1:2)
        [ "$root" = h_tiles ] || apply
        # Join the stack, move to its bottom if needed, then split that row horizontally.
        append "move --window-id $id --to-edge right"
        append "join-with --window-id $id left"
        append "(swap --window-id $id down || true)"
        append "join-with --window-id $id up"
        append "balance-sizes --workspace $ws"
        ;;
esac
apply
