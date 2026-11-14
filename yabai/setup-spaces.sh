#!/bin/bash
# Idempotently label existing desktops before creating new ones. Never destroys Spaces.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/bin:/bin"
case "${1:-}" in ''|--arrange) ;; *) exit 2 ;; esac
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
make -s -C "$script_dir"

# yabai labels live in daemon memory. Recover their native Space UUIDs before
# choosing defaults, so a restart cannot redirect a shortcut to an empty desktop.
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/yabai"
label_file="$state_dir/workspace-labels.json"
if [[ -f "$label_file" ]]; then
  jq -e 'type == "array" and all(.[];
    (.uuid | type == "string") and (.label | test("^ws-([0-9]|a)$"))) and
    ((map(.uuid) | unique | length) == length) and
    ((map(.label) | unique | length) == length)' "$label_file" >/dev/null
  spaces=$(yabai -m query --spaces)
  while IFS=$'\t' read -r index native_label; do
    [[ -n "$index" ]] || continue
    yabai -m space "$index" --label "$native_label"
  done < <(jq -r --slurpfile saved "$label_file" '
    . as $live | $saved[0][] as $entry |
    select(all($live[]; .label != $entry.label)) |
    $live[] | select(.uuid == $entry.uuid and .label == "" and
      .["is-native-fullscreen"] == false) |
    [.index, $entry.label] | @tsv' <<< "$spaces")
fi

displays=$(yabai -m query --displays)
# The larger external monitor hosts the numbered workspaces; the laptop gets a.
primary=$(jq -r 'max_by(.frame.w * .frame.h).index' <<< "$displays")
secondary=$(jq -r --argjson primary "$primary" 'map(select(.index != $primary)) | .[0].index // $primary' <<< "$displays")

for label in 1 2 3 4 5 6 7 8 9 0 a; do
  native_label="ws-$label"
  spaces=$(yabai -m query --spaces)
  display=$primary
  [[ "$label" != a ]] || display=$secondary
  existing=$(jq -r --arg label "$native_label" 'first(.[] | select(.label == $label and .["is-native-fullscreen"] == false)) // empty' <<< "$spaces")
  if [[ -n "$existing" ]]; then
    if [[ "${1:-}" == --arrange && "$(jq -r .display <<< "$existing")" != "$display" ]]; then
      yabai -m space "$(jq -r .index <<< "$existing")" --display "$display"
    fi
    continue
  fi
  index=$(jq -r --argjson display "$display" '[.[] | select(.display == $display and .label == "" and .["is-native-fullscreen"] == false)] | sort_by(.index) | .[0].index // empty' <<< "$spaces")
  if [[ -z "$index" ]]; then
    yabai -m space --create "$display"
    # Space creation notifications can arrive after the command returns.
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      spaces=$(yabai -m query --spaces)
      index=$(jq -r --argjson display "$display" '[.[] | select(.display == $display and .label == "" and .["is-native-fullscreen"] == false)] | sort_by(.index) | .[-1].index // empty' <<< "$spaces")
      [[ -z "$index" ]] || break
      sleep 0.1
    done
  fi
  [[ -n "$index" ]] || { printf 'No native Space available for label %s\n' "$label" >&2; exit 1; }
  yabai -m space "$index" --label "$native_label"
done

# Labels are stable; native Mission Control positions are not.
"$script_dir/runtime/order-spaces"

mkdir -p "$state_dir"
candidate=$(mktemp "$state_dir/workspace-labels.XXXXXX")
trap 'rm -f "$candidate"' EXIT
yabai -m query --spaces | jq '[.[] |
  select(.["is-native-fullscreen"] == false and
    (.label | test("^ws-([0-9]|a)$"))) | {uuid, label}]' > "$candidate"
mv "$candidate" "$label_file"
