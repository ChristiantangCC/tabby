<div align="center">

# Tabby

**A fast, good-looking ⌥Tab window switcher for macOS.**

Hold ⌥, tap Tab, see every window as a live picture, let go to switch. That's the whole app.

[![CI](https://github.com/ChristiantangCC/tabby/actions/workflows/ci.yml/badge.svg)](https://github.com/ChristiantangCC/tabby/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![macOS 14+](https://img.shields.io/badge/platform-macOS%2014%2B-lightgrey)

<img src="assets/grid.png" alt="Tabby's Thumbnails layout: a glass panel of window thumbnails, one highlighted" width="860">

</div>

## Why

macOS's own ⌘Tab switches between apps, not windows. Tools like AltTab fix that, but grow a settings screen for every edge case. Tabby does one thing: switch windows, quickly, and look nice doing it.

## Install

1. Download **[Tabby.zip](https://github.com/ChristiantangCC/tabby/releases/latest/download/Tabby.zip)** from the latest release, unzip it and move **Tabby** to Applications.
2. Open it. macOS will say it can't verify the developer, because Tabby is signed with my own certificate rather than a paid Apple one.
3. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to Tabby. You only do this once.
4. Grant the two permissions Tabby asks for:
   - **Accessibility:** to catch the shortcut and focus windows
   - **Screen Recording:** to draw window thumbnails

   Settings → General has a **Grant…** button for each.

Every release is signed with the same certificate, so updates keep both permissions. Tabby checks for new releases once a day and shows **Update available** in its menu and in Settings. You can turn that off in Settings → General.

## Layouts

Six ways to lay out your windows. Pick one in Settings → Layout.

| | |
| --- | --- |
| <img src="assets/grid.png" alt="Thumbnails layout" width="420"><br>**Thumbnails**: a grid of live pictures, each tile in its window's real shape | <img src="assets/coverFlow.png" alt="Cover Flow layout" width="420"><br>**Cover Flow**: a 3D shelf with reflections that flips past as you tab |
| <img src="assets/deck.png" alt="Deck layout" width="420"><br>**Deck**: windows fanned out like a hand of cards; the selected one lifts up | <img src="assets/orbit.png" alt="Orbit layout" width="420"><br>**Orbit**: windows circle a large preview of the selected one |
| <img src="assets/spotlight.png" alt="Spotlight layout" width="420"><br>**Spotlight**: one huge preview with a small strip of the rest | <img src="assets/timeMachine.png" alt="Time Machine layout" width="420"><br>**Time Machine**: windows stacked into the distance over a starfield |

### See where you're going

While you tab, the selected window's real spot on screen stays bright and gets an accent outline, so you know exactly which window you'll land on. Turn it off in Settings → Layout.

<img src="assets/highlight.png" alt="The switcher open over a dimmed desktop, with the selected window's real position outlined in blue" width="860">

The screenshots use made-up apps. Run `.build/release/Tabby --demo -layout deck` to see the same demo.

## Window snapping

Move the frontmost window of any app to the left, right, top or bottom half of its screen, or make it fill the screen (the menu bar and Dock stay visible; it isn't macOS full screen). Set a shortcut for each in Settings → Windows; none are set until you record one.

Press a half again to move the window to the next screen in that direction (left half again → right half of the screen to the left). Press Fill screen again to move it to the next screen.

## Settings

- **Layout:** one of the six above, plus size, animation speed, window titles and the on-screen highlight
- **Appearance:** light, dark or system; glass, solid or frameless surface; accent colour; dim the screen behind
- **Shortcut:** ⌥Tab by default. Click it in Settings and press a new one.
- **Windows:** a shortcut for each window-snapping action.

While the switcher is open: ⇧ goes backwards, arrow keys move, esc cancels, and releasing the modifier switches.

## Small and light

| | |
| --- | --- |
| **Download** | 1.3 MB zipped |
| **App** | 3.9 MB, universal (Intel + Apple Silicon) |
| **Memory, idle** | ~15 MB |
| **Memory, after switching** | ~36 MB, including cached thumbnails |
| **Dependencies** | None. Only Apple frameworks. |

Measured on Apple Silicon with macOS 26, using `footprint`.

### Next to AltTab

Both apps on the same Mac, same windows, same five ⌥Tab presses, one app running at a time:

| | Tabby 0.2.3 | AltTab 11.9 |
| --- | --- | --- |
| **Memory, idle** | 15 MB | 54 MB |
| **Memory, after five switches** | 36 MB | 82 MB |
| **Highest during those switches** | 47 MB | 183 MB |
| **App size** | 3.9 MB | 13 MB |

## How it compares

| | Switches windows | Looks like | Price | Open source | App size |
| --- | :---: | --- | --- | :---: | --- |
| **Tabby** | ✅ | Live thumbnails, 6 layouts | Free | ✅ MIT | 3.9 MB |
| [AltTab](https://alt-tab.app) 11.9 | ✅ | Live thumbnails; app icons and titles styles in Pro | Free, Pro $9.99 | ✅ GPL-3.0 | 13 MB |
| [Witch](https://manytricks.com/witch/) 4.7 | ✅ | Window list | $14 | ❌ | — |
| [Contexts](https://contexts.co) 3.9 | ✅ | Window list and sidebar | $9.99 | ❌ | — |
| [HyperSwitch](https://bahoom.com/hyperswitch) 0.3 | ✅ | Live thumbnails | Free (beta) | ❌ | — |
| macOS ⌘Tab | ❌ apps only | App icons | Built in | ❌ | — |

Pick something else if you need more than switching. AltTab, Witch and Contexts all add window search, multiple shortcuts, per-app exceptions, and windows from other Spaces. Tabby leaves those out on purpose.

Prices and versions are from each developer's site, October 2026. App sizes are measured on disk; both Tabby and AltTab ship universal (Intel + Apple Silicon) apps.

## How it works

- Windows are listed through the Accessibility API, in parallel per app, starting the moment you press ⌥ so the list is usually ready before Tab lands.
- Thumbnails come from ScreenCaptureKit, captured only as large as the layout draws them.
- A window is focused with the same window-server calls AltTab and yabai use, so the exact window comes forward, not just its app.

Tabby shows windows on the current Space plus full-screen windows. From inside a full-screen app it also shows the desktop behind it on that screen. Other desktops are left out on purpose.

Switching to a full-screen window is instant, with one exception. macOS refuses to move to a full-screen Space while the **same app** also has a window on your current Space, for example a normal Chrome window next to a full-screen Chrome stream. In that case Tabby briefly takes the window out of full screen and puts it straight back, which lands you on it about a second later.

## Development

### Build from source

You need the Swift toolchain (Swift 5.10+), from Xcode or the command line tools.

```sh
git clone https://github.com/ChristiantangCC/tabby.git
cd tabby
./scripts/build.sh
```

This builds `build/Tabby.app`, signs it (with your Apple Development certificate if you have one, otherwise ad-hoc) and copies it to `/Applications`. Pass `INSTALL=0` to skip the copy, or `ARCHS="arm64 x86_64"` for a universal build. Run the tests with `swift test`; CI runs them on every push and pull request. With an ad-hoc signature, macOS forgets both permissions after every rebuild.

### Releasing

Bump `CFBundleShortVersionString` in `Resources/Info.plist`, add a matching `## <version>` section to `CHANGELOG.md`, and push to main. CI builds a universal app, signs it and publishes `Tabby.zip` as a GitHub release.

## License

[MIT](LICENSE)
