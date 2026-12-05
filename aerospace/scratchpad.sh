#!/usr/bin/env bash
set -euo pipefail

aerospace=/opt/homebrew/bin/aerospace
current=$("$aerospace" list-workspaces --focused)
if [[ "$current" == scratch ]]; then
  "$aerospace" workspace-back-and-forth
  exit
fi

windows=$("$aerospace" list-windows --workspace scratch --count)
if [[ "$windows" == 0 ]]; then
  /usr/bin/open -na Ghostty --args --title=Scratchpad
fi
"$aerospace" workspace scratch
