#!/bin/bash
set -euo pipefail

# Check where the toggle landed before opening another terminal.
state=$(/opt/homebrew/bin/aerospace eval \
  'workspace --auto-back-and-forth scratch && list-workspaces --focused && list-windows --workspace scratch --count')
if [[ $state == $'scratch\n0' ]]; then
  exec /usr/bin/open -na Ghostty --args --title=Scratchpad
fi
