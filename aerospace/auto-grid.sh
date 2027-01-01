#!/bin/zsh -f
# Arrivals 1..4: full, side by side, stack on the right, split the lower right.
# Already-running configurations may still launch this script with /bin/bash.
if [[ -z ${ZSH_VERSION:-} ]]; then exec /bin/zsh -f "$0" "$@"; fi
set -eu

wm=/opt/homebrew/bin/aerospace
mode=${1:-detected}
id=${AEROSPACE_WINDOW_ID:-}
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
case $mode in
    send|follow)
        [[ ${2:-} == [0-9] ]] || exit 1
        # Capture the selected window before waiting behind any other arrivals.
        if [[ -z $id ]]; then
            id=$("$wm" list-windows --focused --format '%{window-id}') || exit 0
        fi
        ;;
    detected) ;;
    *) exit 1 ;;
esac
[[ $id == <-> ]] || exit 0

# Hold the lock through both the snapshot and the single layout request.
zmodload zsh/system
lock=${TMPDIR:-/tmp}/aerospace-arrivals-$UID.lock
: >> "$lock"
zsystem flock -t 5 -i 0.005 "$lock"

windows=$("$wm" list-windows --all --format '%{window-id}|%{workspace}|%{window-layout}|%{window-is-fullscreen}|%{workspace-root-container-layout}')
rows=("${(@f)windows}")
# Match only the exact ID in the first field, even if focus changed while waiting.
entry=${(M)rows:#$id\|*}
[[ -n $entry ]] || exit 0
IFS='|' read -r _ ws layout fullscreen root <<< "$entry"

actions=()
if [[ $mode != detected ]]; then
    [[ $ws != "$2" ]] || exit 0
    ws=$2
    move="move-node-to-workspace --window-id $id"
    if [[ $mode == follow ]]; then move+=" --focus-follows-window"; fi
    actions+=("$move $ws")
fi

apply() {
    if (( ${#actions} )); then "$wm" eval "${(j: && :)actions}"; fi
    exit 0
}

case $ws in ''|*[!a-zA-Z0-9_]*|scratch) apply ;; esac
case $layout:$fullscreen in h_tiles:false|v_tiles:false) ;; *) apply ;; esac

# Count only other tiles at the destination. Leave fullscreen and accordion layouts alone.
h=0 v=0
for row in "${rows[@]}"; do
    [[ $row == <->"|$ws|"* && $row != "$entry" ]] || continue
    IFS='|' read -r other _ kind full orientation <<< "$row"
    [[ $kind != floating ]] || continue
    [[ $full == false ]] || apply
    case $kind in
        h_tiles) h=$((h+1)) ;;
        v_tiles) v=$((v+1)) ;;
        *) apply ;;
    esac
    single=$other
    root=$orientation
done

case $h:$v in
    0:0)
        if [[ $mode != detected ]]; then actions+=("move --window-id $id --reset-tile"); fi
        ;;
    1:0|0:1)
        if [[ $root != h_tiles ]]; then actions+=("layout --workspace $ws --root h_tiles"); fi
        actions+=("move --window-id $single --reset-tile" "move --window-id $id --to-edge right")
        ;;
    2:0|1:2)
        [[ $root == h_tiles ]] || apply
        actions+=("move --window-id $id --to-edge right" "join-with --window-id $id left")
        if (( v == 2 )); then
            actions+=("(swap --window-id $id down || true)" "join-with --window-id $id up")
        fi
        ;;
    *) apply ;;
esac
if (( h + v )); then actions+=("balance-sizes --workspace $ws"); fi
apply
