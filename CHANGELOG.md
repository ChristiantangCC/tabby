# Changelog

## 0.3.1

- New dark app icon: the tabby cat now sits on a dark graphite background instead of purple, so it fits in better in Finder, the Dock and Settings.

## 0.3.0

- Window snapping: move the frontmost window of any app to the left, right, top or bottom half of its screen, or make it fill the screen (menu bar and Dock stay visible; not macOS full screen). Set a shortcut for each in Settings → Windows.
- Press a half again to move the window to the next screen in that direction; press Fill screen again to move it to the next screen.

## 0.2.6

- Closing an app's last window from the switcher now also quits apps that hide that window instead of closing it (like Claude), and does so in about a quarter of a second instead of two.

## 0.2.5

- Closing an app's last window from the switcher now quits apps that only hide themselves when closed (like Discord), so they don't keep showing up.

## 0.2.4

- Close a window straight from the switcher: hover a tile (or select it) and click the × in its corner. The switcher stays open on the rest.

## 0.2.3

- Switching to a full-screen window now also works when the same app has a window on your current Space (like normal Chrome next to a full-screen Chrome stream). Tabby briefly takes the window out of full screen and puts it back.
- From inside a full-screen app, windows on the desktop behind it (like Claude next to the full-screen stream) now show up in the switcher.
- Windows an app still reports after closing them no longer show up as empty tiles.
- Full-screen windows of apps like Chrome are found more reliably.

## 0.2.2

- Windows are listed in the order you last used them, across all screens, however you switched (Tabby, a click, the Dock or ⌘Tab).
- Switching to a full-screen window now moves to its Space and brings it forward, instead of just selecting it.

## 0.2.1

- Full-screen windows (the green button, like a maximised stream) now show up in the switcher, and switching to one jumps to its Space.

## 0.2.0

- The selected window's real position on screen is outlined and left undimmed while you tab. Turn it off in Settings → Layout.

## 0.1.0

The first release.

- Hold ⌥ and tap Tab to see every window as a live thumbnail; let go to switch.
- Six layouts: Thumbnails, Cover Flow, Deck, Orbit, Spotlight and Time Machine.
- Light, dark or system theme, glass/solid/frameless surface, accent colour, size and animation speed.
- Rebind the shortcut in Settings.
- Tabby checks GitHub for new releases and tells you when one is out.
