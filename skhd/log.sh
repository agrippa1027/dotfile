#!/usr/bin/env bash
# Open a daily plan or timestamped entry in the floating Zed Log workspace.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

log_dir="${LOG_DIR:-$HOME/Log}"
zed_bin="${ZED_BIN:-/usr/local/bin/zed}"
aerospace="${AEROSPACE_BIN:-/opt/homebrew/bin/aerospace}"
script_dir=${BASH_SOURCE[0]%/*}
window_format='%{window-id} %{window-title} %{workspace} %{window-layout}'

select_log_window() {
  jq -r 'first(.[] | select(."window-title" | test("^Log( —|$)")) |
    [."window-id", .workspace, ."window-layout"] | @tsv) // empty'
}

bring_log_window_here() {
  local id window_workspace window_layout
  IFS=$'\t' read -r id window_workspace window_layout <<< "$1"
  if [[ "$window_layout" != floating ]]; then
    "$aerospace" layout --window-id "$id" floating
  fi
  if [[ "$window_workspace" == "$workspace" ]]; then
    "$aerospace" focus --window-id "$id"
  else
    "$aerospace" move-node-to-workspace --window-id "$id" --focus-follows-window -- "$workspace"
  fi
}

# Ignore overlapping key repeats while the window is opening.
lock_dir="${TMPDIR:-/tmp}/zed-log-$UID.lock"
mkdir -m 700 "$lock_dir" 2>/dev/null || exit 0
cleanup() {
  if [[ -n ${picker_pid:-} ]]; then
    kill "$picker_pid" 2>/dev/null || true
    wait "$picker_pid" 2>/dev/null || true
  fi
  if [[ -p ${selection:-} ]]; then
    unlink "$selection"
  fi
  rmdir "$lock_dir"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

log_window() {
  "$aerospace" list-windows --monitor all --app-bundle-id dev.zed.Zed --json \
    --format "$window_format" | select_log_window
}

if [[ ${1:-} == --open-day ]]; then
  workspace=$("$aerospace" list-workspaces --focused)
  if [[ $# == 1 ]]; then
    selection="$lock_dir/selected-date"
    mkfifo "$selection"
    /usr/bin/osascript -l JavaScript "$script_dir/pick-log-date.js" "$script_dir/log-calendar.html" > "$selection" &
    picker_pid=$!
    # Read the selected date while the picker still owns application focus.
    if ! IFS= read -r selected_day < "$selection"; then
      status=0
      wait "$picker_pid" || status=$?
      picker_pid=
      exit "$status"
    fi
    set -- --open-day "$selected_day"
  fi
  entry=$(python3 "$script_dir/log-day.py" "$log_dir" "$@")
  window=$(log_window)
else
  # Read the destination and existing Log window in one AeroSpace request.
  state=$("$aerospace" eval -- "list-workspaces --focused && list-windows --monitor all --app-bundle-id dev.zed.Zed --json --format '$window_format'")
  workspace=${state%%$'\n'*}
  window=$(select_log_window <<< "${state#*$'\n'}")
  entry=$(python3 "$script_dir/log-day.py" "$log_dir" "$@")
fi

if [[ -z "$window" ]]; then
  # Open the project and file together without activating another Zed window.
  file=${entry%:*:*}
  /usr/bin/open -g -b dev.zed.Zed "${file%/*}" "$file"
  for ((attempt = 0; attempt < 100; attempt++)); do
    window=$(log_window)
    [[ -n "$window" ]] && break
    sleep 0.05
  done
  if [[ -z "$window" ]]; then
    printf 'Daily file saved at %s, but the Zed Log window was not found.\n' "$file" >&2
    exit 1
  fi
fi

# --add uses the focused window and keeps Log as the project root.
bring_log_window_here "$window"
"$zed_bin" -a "$entry"
