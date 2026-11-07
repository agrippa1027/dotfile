#!/bin/bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
make -C "$root"
# Generate with plutil to preserve paths containing spaces.
agent="$HOME/Library/LaunchAgents/local.spaces-menubar.plist"
mkdir -p "$(dirname "$agent")"
/usr/bin/plutil -create xml1 "$agent"
/usr/bin/plutil -insert Label -string local.spaces-menubar "$agent"
/usr/bin/plutil -insert ProgramArguments -json '["placeholder"]' "$agent"
/usr/bin/plutil -replace ProgramArguments.0 -string "$root/runtime/spaces-menubar" "$agent"
/usr/bin/plutil -insert RunAtLoad -bool true "$agent"
/usr/bin/plutil -insert ProcessType -string Interactive "$agent"
/usr/bin/plutil -insert StandardErrorPath -string "$HOME/Library/Logs/spaces-menubar.err.log" "$agent"
/usr/bin/plutil -lint "$agent"
domain="gui/$(id -u)"
launchctl bootout "$domain/local.spaces-menubar" 2>/dev/null || true
launchctl bootstrap "$domain" "$agent"
