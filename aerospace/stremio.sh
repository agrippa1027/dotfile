#!/bin/zsh -f
# Open the installed Stremio shell in native fullscreen. Normal launches stay tiled.
set -eu
wm=/opt/homebrew/bin/aerospace
bundle=com.westbridge.stremio5-mac
/usr/bin/open -b "$bundle"
# Let AeroSpace register the main window. Never toggle a different app or a dialog.
for attempt in {1..40}; do
    state=$("$wm" list-windows --focused --format '%{app-bundle-id} %{window-id} %{window-title}' 2>/dev/null) || state=''
    if [[ $state == "$bundle "<->" Stremio"* ]]; then
        id=${${state#* }%% *}
        exec "$wm" macos-native-fullscreen --window-id "$id" on
    fi
    /bin/sleep 0.2
done
exit 1
