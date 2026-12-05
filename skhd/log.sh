#!/usr/bin/env bash
# Open a timestamped daily entry in the floating Zed Log workspace.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

log_dir="${LOG_DIR:-$HOME/Log}"
zed_bin="${ZED_BIN:-/usr/local/bin/zed}"
aerospace="${AEROSPACE_BIN:-/opt/homebrew/bin/aerospace}"
log_window_id() {
  "$aerospace" list-windows --monitor all --app-bundle-id dev.zed.Zed --json \
    --format '%{window-id} %{window-title}' |
    jq -r 'first(.[] | select(."window-title" | test("^Log( —|$)")) | ."window-id") // empty'
}

bring_log_window_here() {
  local id=$1
  "$aerospace" layout --window-id "$id" floating
  "$aerospace" move-node-to-workspace --window-id "$id" -- "$workspace"
  "$aerospace" focus --window-id "$id"
}

# Ignore overlapping key repeats while the window is opening.
lock_dir="${TMPDIR:-/tmp}/zed-log-$UID.lock"
mkdir "$lock_dir" 2>/dev/null || exit 0
trap 'rmdir "$lock_dir"' EXIT

# Capture the destination before activating Zed changes workspace focus.
workspace=$("$aerospace" list-workspaces --focused)
window_id=$(log_window_id)
if [[ -n "$window_id" ]]; then
  bring_log_window_here "$window_id"
fi

mkdir -p "$log_dir"
# One date invocation keeps filename, title and time consistent across midnight.
IFS='|' read -r day stamp day_number month year < <(date '+%Y-%m-%d|%H:%M|%d|%B|%Y')
file="$log_dir/$day.md"
day_number=$((10#$day_number))
case "$day_number" in
  11|12|13) suffix=th ;;
  *1) suffix=st ;;
  *2) suffix=nd ;;
  *3) suffix=rd ;;
  *) suffix=th ;;
esac
if [[ ! -s "$file" ]]; then
  printf '# %s%s %s %s\n' "$day_number" "$suffix" "$month" "$year" >> "$file"
fi
printf '\n\n## %s\n\n' "$stamp" >> "$file"
line=$(awk 'END { print NR }' "$file")

if [[ -n "$window_id" ]]; then
  # Focus first: --add targets that workspace and keeps Log as the project root.
  "$zed_bin" -a "$file:$line:1"
else
  "$zed_bin" -n "$log_dir" "$file:$line:1"
fi

for ((attempt = 0; attempt < 50; attempt++)); do
  window_id=$(log_window_id)
  [[ -n "$window_id" ]] && break
  sleep 0.1
done
if [[ -z "$window_id" ]]; then
  printf 'Entry created in %s, but the Zed Log window was not found.\n' "$file" >&2
  exit 1
fi
bring_log_window_here "$window_id"
