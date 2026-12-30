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
# The same short-lived helper handles initial placement, recall and dismissal.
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
    # AeroSpace restores the hidden app when focusing it by window ID.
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
screen=$(aerospace list-monitors --focused --format "$screen_format" || true)
position=()
if [[ -x "$helper" ]] && read -r left top < <("$helper" offset "${screen:-0}"); then
  position=("--window-position-x=$left" "--window-position-y=$top")
fi
exec /usr/bin/open -na Ghostty --args --title="Daily Log" --initial-window=true --window-save-state=never --quit-after-last-window-closed=true \
  ${position[@]+"${position[@]}"} --window-width=96 --window-height=28 --window-padding-color=extend-always --font-size=15 --working-directory="$HOME" \
  --abnormal-command-exit-runtime=0 --shell-integration=none --keybind=super+w=csi:24~ \
  -e /usr/bin/env "LOG_DIR=$notes" "LOG_MODE=$mode" "LOG_DAY=$day" "LOG_SOCKET=$socket" "LOG_HIDE=$runtime/hide" \
  "LOG_INIT=$base/log.lua" /opt/homebrew/bin/nvim -n -i NONE -u NONE --noplugin --listen "$socket" \
  -c 'lua dofile(vim.env.LOG_INIT)'
