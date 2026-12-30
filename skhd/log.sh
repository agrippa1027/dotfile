#!/bin/bash
# A dedicated Neovim process owns the floating window and its draft.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
# skhd invokes the absolute path. Resolve relative paths only for manual runs.
base=${0%/*}
[[ $base == /* ]] || base=$(cd "$(dirname "$0")" && pwd)
notes=${LOG_DIR:-"$HOME/Log"}
mode=capture
case "${1:-}" in
  --open-log) mode=latest ;;
  --open-day) mode=agenda; [[ -z ${2:-} ]] || mode=todo ;;
  "") ;;
  *) echo 'Usage: log.sh [--open-log | --open-day [DATE]]' >&2; exit 2 ;;
esac
day=${2:-today}
if [[ ! $day =~ ^[a-zA-Z0-9-]+$ ]]; then
  echo 'Use YYYY-MM-DD, today, tomorrow or a weekday.' >&2
  exit 2
fi

# Private path per notes directory. Repeated shortcuts reuse the same editor.
runtime="${TMPDIR:-/tmp}/daily-log-$UID"
[[ -d "$runtime" ]] || (umask 077 && mkdir -p "$runtime")
[[ -O "$runtime" && ! -L "$runtime" ]] || exit 1
chmod 700 "$runtime"
# Build the window positioning helper only when needed.
helper="$runtime/hide"
if [[ ! -x "$helper" || "$base/log-hide.m" -nt "$helper" ]]; then
  if /usr/bin/clang -fobjc-arc -Os -framework AppKit -framework ApplicationServices \
     "$base/log-hide.m" -o "$helper.$$"; then
    mv "$helper.$$" "$helper"
  fi
fi
screen_format='%{monitor-appkit-nsscreen-screens-id}'
key=$(cksum <<<"$notes")
socket="$runtime/${key%% *}.sock"
if [[ -S "$socket" ]]; then
  if pid=$(nvim --server "$socket" --remote-expr "v:lua.daily_log_open('$mode','$day')" 2>&1) && [[ $pid =~ ^[0-9]+$ ]]; then
    # A just-started editor may still be identifying its terminal.
    [[ $pid == 0 ]] && exit 0
    # Only move or focus the existing Daily Log window.
    state=$(aerospace eval -- "list-monitors --focused --format '$screen_format' && list-workspaces --focused && list-windows --monitor all --pid $pid --format '%{window-id} %{workspace} %{window-title}'")
    screen=${state%%$'\n'*}
    state=${state#*$'\n'}
    workspace=${state%%$'\n'*}
    read -r window_id previous title <<< "${state#*$'\n'}"
    [[ "$window_id" =~ ^[0-9]+$ && "$title" == 'Daily Log' ]] || exit 1
    if [[ "$workspace" != "$previous" ]]; then
      aerospace move-node-to-workspace --window-id "$window_id" --focus-follows-window -- "$workspace"
    else
      aerospace focus --window-id "$window_id"
    fi
    "$helper" "$pid" center "$screen" || true
    exit 0
  fi
fi
# Stop duplicate launches between open(1) and Neovim's first frame.
if ! mkdir "$socket.opening" 2>/dev/null; then
  [[ $(( $(date +%s) - $(stat -f %m "$socket.opening") )) -ge 5 ]] || exit 0
  rmdir "$socket.opening" && mkdir "$socket.opening" || exit 0
fi

# Avoid starting AppKit for the same display geometry on every launch.
window_offset() {
  local screen display cache saved_display
  read -r screen display < <(
    aerospace list-monitors --focused --format "$screen_format %{monitor-name}"
  ) || screen=0
  [[ $screen =~ ^[0-9]+$ ]] || screen=0
  cache="$runtime/offset-$screen"

  if [[ $screen != 0 && -f "$cache" && "$cache" -nt "$helper" &&
        "$cache" -nt /Library/Preferences/com.apple.windowserver.displays.plist &&
        "$cache" -nt "$HOME/Library/Preferences/com.apple.dock.plist" ]] &&
     read -r left top saved_display < "$cache" &&
     [[ $saved_display == "$display" && $left =~ ^-?[0-9]+$ && $top =~ ^-?[0-9]+$ ]]; then
    return 0
  fi

  [[ -x "$helper" ]] || return 1
  read -r left top < <("$helper" offset "$screen") || return 1
  if [[ $screen != 0 && ! -L "$cache" ]]; then
    printf '%s %s %s\n' "$left" "$top" "$display" > "$cache" || true
  fi
}

position=()
if window_offset; then
  position=("--window-position-x=$left" "--window-position-y=$top")
fi
args=(
  --title="Daily Log" --initial-window=true --window-save-state=never --quit-after-last-window-closed=true
  ${position[@]+"${position[@]}"} --window-width=96 --window-height=28 --window-padding-color=extend-always
  --font-size=15 --working-directory="$HOME" --abnormal-command-exit-runtime=0
  --shell-integration=none --keybind=super+w=csi:24~
  -e /usr/bin/env "LOG_DIR=$notes" "LOG_MODE=$mode" "LOG_DAY=$day" "LOG_SOCKET=$socket"
  "LOG_INIT=$base/log.lua"
  /opt/homebrew/bin/nvim -n -i NONE -u NONE --noplugin --listen "$socket" -c 'lua dofile(vim.env.LOG_INIT)'
)

# Launch a dedicated instance without waiting for Launch Services.
ghostty=/Applications/Ghostty.app/Contents/MacOS/ghostty
if [[ -x "$ghostty" ]]; then
  "$ghostty" "${args[@]}" </dev/null >/dev/null 2>&1 &
else
  exec /usr/bin/open -na Ghostty --args "${args[@]}"
fi
