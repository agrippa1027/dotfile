# Stremio without a title bar

Press **⌃ ⌥ ⇧ M** or run `~/.config/stremio/launch` to start Stremio Desktop 5 in an ordinary AeroSpace tile. The main window uses the space normally occupied by the title and traffic lights. Use **⌃ ⌥ F** for native fullscreen.

The launch method sets the appearance for that session. If Stremio is already running, the shortcut brings it forward. Use **⌘ Q** to quit before changing modes. Opening the original app from Applications after quitting restores its standard title bar. The existing **⌃ ⌥ M** fullscreen shortcut is unchanged.

## How it works

The launcher builds a small AppKit library with the macOS Command Line Tools and loads it only for this launch of `/Applications/Stremio.app`. It leaves the signed app on disk intact. The library handles the main window identified by `StremioMainWindow`, preserves its outer frame, and hides the three standard buttons. It removes the launch variable before Stremio starts its child processes.

Tested on Stremio 5.1.33 for Apple silicon and macOS 27.2.1. This is an unofficial customization. If an update changes the window name or which libraries the app accepts, use the original app. No changes to system security settings are needed.

## Offscreen checks

Run these from this folder to check frame preservation, hidden buttons, secondary windows, focus events and fullscreen restoration. These checks use AppKit alone and work without Stremio installed.

```sh
./launch --build
clang -Wall -Wextra -Werror -fobjc-arc -framework AppKit WindowTest.m -o .build/WindowTest
.build/WindowTest
```
