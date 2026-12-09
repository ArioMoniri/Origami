<div align="center">

<img src="docs/media/icon.png" width="112" alt="Origami icon">

# Origami

**Resize any Mac window the way you zoom a photo.**<br>
Hold <kbd>⌥</kbd> <kbd>⌘</kbd> and pinch on the trackpad to resize the window under the pointer, or drag one finger to move it. No clicking, no hunting for edges.

<a href="https://github.com/ArioMoniri/Origami/releases/latest/download/Origami.dmg"><img src="docs/media/buttons/download-dmg.svg" height="48" alt="Download the Mac DMG"></a>&nbsp;
<a href="#homebrew"><img src="docs/media/buttons/homebrew.svg" height="48" alt="Install with Homebrew"></a>&nbsp;
<a href="https://github.com/ArioMoniri/Origami/releases"><img src="docs/media/buttons/releases.svg" height="48" alt="All versions on GitHub"></a>

[![Latest release](https://img.shields.io/github/v/release/ArioMoniri/Origami?label=latest&color=2ea043)](https://github.com/ArioMoniri/Origami/releases/latest)
![macOS 12 or later](https://img.shields.io/badge/macOS-12%20Monterey%20or%20later-555)
![Apple silicon and Intel](https://img.shields.io/badge/Apple%20silicon%20%2B%20Intel-universal-555)
[![CI](https://github.com/ArioMoniri/Origami/actions/workflows/ci.yml/badge.svg)](https://github.com/ArioMoniri/Origami/actions/workflows/ci.yml)
[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-555)](LICENSE)

Free and open source. Signed and notarized by Apple. Updates itself.

<img src="docs/media/demo.gif" width="720" alt="A TextEdit window being moved, then resized, with Option and Command held, then set to 800 × 500 by typing the size">

</div>

## What it does

| Hold | Do this on the trackpad | Result |
|---|---|---|
| <kbd>⌥</kbd> <kbd>⌘</kbd> | Drag **one finger** | Moves the window under the pointer |
| <kbd>⌥</kbd> <kbd>⌘</kbd> | Pinch or spread **two fingers** | Resizes it; each edge follows the nearest finger |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>⇧</kbd> | Pinch or spread | Resizes and keeps the aspect ratio |
| <kbd>⌥</kbd> <kbd>⌘</kbd> | Swipe **three fingers** (optional) | Left or right fills that half, up fills the screen, down puts the window back |
| <kbd>⌥</kbd> <kbd>⌘</kbd> | Drag with the **mouse** (optional) | Left button moves the window, right button resizes it from the nearest corner |
| No keys | Drag with the **middle button**, or **hold the right button** still for a moment and drag (optional) | Moves the window; started near a corner or edge, resizes from there. Hold right button works with any mouse, including Magic Mouse |
| | Click the size shown after a resize, or choose **Resize Window To** in the menu | Sets an exact size: type a width and a height, or pick a preset |
| A shortcut you record (optional) | Point at a window and press it | Opens the same panel for that window, ready for typing |

You never click, and you never aim for a title bar or an edge: Origami acts on
whichever window the pointer is over. Keep one finger still and only the other
side of the window moves. Slide both fingers together and it moves without
changing size.

Origami lives in the menu bar and has no Dock icon. Each feature is described
step by step in the [user guide](docs/GUIDE.md).

<p align="center"><img src="docs/media/exact-size.png" width="270" alt="The Set Exact Size panel: width and height fields, a lock for the proportions and size presets"></p>

## Install

**Requirements:** macOS 12 Monterey or later, on Apple silicon or Intel, with a
built-in trackpad or a Magic Trackpad. Every
published version stays available on the [releases page](https://github.com/ArioMoniri/Origami/releases).

### Download

Or install with [Homebrew](#homebrew).

1. Download [Origami.dmg](https://github.com/ArioMoniri/Origami/releases/latest/download/Origami.dmg), which is always the newest version ([release notes](https://github.com/ArioMoniri/Origami/releases/latest)).
2. Open it and drag Origami to Applications.
3. Launch it. A short walkthrough lets you try the gestures, then asks for the
   one permission it needs.

The app is signed, notarized by Apple, and updates itself.

### Homebrew

```bash
brew tap ariomoniri/origami https://github.com/ArioMoniri/Origami
brew trust ariomoniri/origami   # current Homebrew only; skip if the command does not exist
brew install --cask origami
```

Upgrade later with `brew upgrade --cask origami`, or let Origami update itself.

## First launch

<table>
<tr>
<td align="center"><img src="docs/media/onboarding-1.png" width="270" alt="Practice step"></td>
<td align="center"><img src="docs/media/onboarding-2.png" width="270" alt="Accessibility step"></td>
<td align="center"><img src="docs/media/settings-preview.png" width="270" alt="Gestures settings: keys to hold and speed"></td>
</tr>
<tr>
<td align="center"><sub>1. Practise on a sample sheet</sub></td>
<td align="center"><sub>2. Allow Accessibility, once</sub></td>
<td align="center"><sub>3. Adjust it in Settings</sub></td>
</tr>
</table>

Origami needs one permission, **Accessibility**, because macOS requires it
before any app may move another app's windows. The walkthrough opens the right
pane in System Settings and continues by itself the moment you flip the switch.
No relaunch.

<details>
<summary><b>What Origami does and does not do with that access</b></summary>

<br>

| It does | It does not |
|---|---|
| Find the window under the pointer and read its position and size | Read window contents or record the screen |
| Set that window's position and size, and optionally raise it | Log keystrokes |
| Read finger positions while your keys are held | Collect, store or send any data about you |

The only network request is the update check, which fetches a small feed file
from GitHub. Details in [PRIVACY.md](PRIVACY.md). The release builds are produced
from this source by the public workflow described in
[docs/RELEASING.md](docs/RELEASING.md).

</details>

## Settings

Open **Settings…** from the menu-bar icon. The menu also has **Pause Origami**,
**Turn Off in "App"** for the app you were just in (**Turn Back On in "App"**
once it is ignored), **Resize Window To** with your size presets and
**Custom Size…**, and **How It Works**, which reopens the practice step. Every
setting has an info button (ⓘ) that opens its steps beside it; the same steps
are in the [user guide](docs/GUIDE.md).

<details>
<summary><b>All settings</b></summary>

<br>

| Setting | What it does |
|---|---|
| Keys to hold | The modifier combination that arms Origami. <kbd>⌥</kbd><kbd>⌘</kbd> by default. |
| Move speed, Resize speed | How far a window travels for a given finger movement, set separately. |
| Snap to edges | Releasing a window against an edge fills that half, a corner that quarter, the top the whole screen. Off by default. |
| Resize one direction at a time | A pinch that runs mostly along one direction changes only the width or only the height. Off by default. |
| Three-finger swipes | With the keys held, swipe left or right for a half, up to fill the screen, down to put the window back. Off by default. |
| Use with a mouse | Drag windows with a mouse. **Drag with** picks how: **Modifier keys** (hold the keys, left-drag moves, right-drag resizes from the nearest corner; the default), **Middle button** (no keys: middle-drag moves, or resizes when started near a corner or edge), or **Hold right button** (no keys, any mouse including Magic Mouse: hold the right button still for a moment, then drag). Clicks, right-clicks and scrolling keep working; trackpad gestures always need the keys. Off by default. |
| Window sizes | The presets offered under **Resize Window To** and in the exact-size panel. Starts with 1280 × 800, 1440 × 900, 1512 × 982, 1920 × 1080, 1024 × 768, iPhone and iPad; add, rename and remove your own. |
| Exact size shortcut | A keyboard shortcut you record that opens the exact-size panel for the window under the pointer, from any app. None by default; <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>S</kbd> is suggested. |
| Bring window to front | Raise the window you are moving. Turn it off to rearrange background windows. |
| Gesture indicator | A small label with the live window size. On a MacBook with a notch it can appear in the notch: Automatic, Floating only or Off. |
| Haptic feedback | A light tap on Force Touch trackpads, for example at a snap zone. |
| Ignored apps | Apps Origami leaves alone: games, virtual machines, remote-desktop clients. **Turn Off in "App"** in the menu adds the app you were just in. |
| Open at login | Start Origami when you log in. |
| Check for updates automatically | Look for a new version once a day and show a banner when there is one. On by default. Off: Origami only looks when you click **Check Now**. |
| Update automatically | Install new versions in the background; a banner under the menu bar icon says when one is ready, and a What's New window opens after the update. Off: the banner announces a new version and waits for you. |

</details>

## How it works

```mermaid
flowchart LR
    K["Hold ⌥ ⌘"] --> A{Armed}
    T["Trackpad touches"] --> A
    A -->|1 finger| M["Move"]
    A -->|2 fingers| R["Resize"]
    M --> W["Window under the pointer<br>(Accessibility API)"]
    R --> W
    W --> H["Indicator: notch or floating label"]
```

Touches are read only while your keys are held. A small engine turns finger
movement into a change of position and size, and that change is applied to the
window through the macOS Accessibility API on a background queue, so a slow app
never makes the gesture stutter.

## FAQ

<details>
<summary><b>Does it work with an external trackpad?</b></summary>

Yes. Built-in trackpads and Magic Trackpads are supported, several at once, and
one connected after launch is picked up without a restart. The touch surface
of a Magic Mouse works the same way: with the keys held, slide one finger to
move, pinch to resize; without the keys it only scrolls. Any mouse can also drag
windows once **Use with a mouse** is switched on in Settings.

</details>

<details>
<summary><b>Which Macs and macOS versions are supported?</b></summary>

macOS 12 Monterey or later, on Apple silicon and Intel: the download is one
universal app for both. Two things differ by version:

| | macOS 12 | macOS 13 and later |
| --- | --- | --- |
| Shortcuts actions | Not offered | Available |
| Open at login | A launch agent in `~/Library/LaunchAgents` | A login item, listed under System Settings › General › Login Items |

After an upgrade from macOS 12, Origami replaces its launch agent with the login
item the next time it starts. Origami was built and tested on macOS 26. Earlier
versions are supported by the build but have not been run by the maintainers, so
reports from them are welcome in the [issues](https://github.com/ArioMoniri/Origami/issues).

</details>

<details>
<summary><b>Why is it not on the Mac App Store?</b></summary>

It cannot be. The store requires the App Sandbox, and a sandboxed app is not
allowed to move other apps' windows. Origami also reads finger positions through
a system framework with no public API. Most window utilities ship outside the
store for the same reasons. That framework is undocumented, so a future macOS
could change it; if that happens, expect an update or a note in the
[changelog](CHANGELOG.md).

</details>

<details>
<summary><b>The gesture does nothing. What should I check?</b></summary>

That Origami is switched on under System Settings › Privacy & Security ›
Accessibility, that it is not paused, and that the app you are pointing at is
not in the ignored list. Full-screen windows cannot be moved or resized. If the
switch is on and Origami still says access is off, an entry from the original
Origami or an earlier build is usually in the way: after ten seconds of waiting,
the walkthrough and Settings › General offer **Reset and Ask Again** and
**Restart Origami**. More in [SUPPORT.md](SUPPORT.md).

</details>

<details>
<summary><b>Can I pause Origami from Shortcuts or a Focus?</b></summary>

Yes, on macOS 13 or later. The Shortcuts app has **Pause Origami**, **Resume Origami**, **Toggle
Origami**, **Get Origami Status** and **Set Window Size**. They run in the background and never bring
Origami to the front.

</details>

<details>
<summary><b>How do I grant access on macOS 27.3 or later?</b></summary>

macOS no longer offers to add an app for you there. The walkthrough lists the
steps: open Privacy & Security › System & App Protection Override, add Origami
with the + button (**Reveal Origami in Finder** shows where it is), and choose
**Override System Protections**. Origami continues by itself once access is on.

</details>

<details>
<summary><b>Does it work with Stage Manager and macOS window tiling?</b></summary>

Yes, as far as macOS allows; neither has an interface for other apps. Snapped
windows leave the Stage Manager strip uncovered, and a window that fills a half,
a quarter or the whole screen needs a slightly longer movement before it leaves
its place.

</details>

<details>
<summary><b>Does it work across several displays?</b></summary>

Yes. Windows can be dragged between displays on any side, including past the
menu bar and Dock between stacked displays, and snapping uses the display the
window is on.

</details>

<details>
<summary><b>Why does the indicator float instead of sitting in the notch?</b></summary>

The notch is used only on the built-in display of a MacBook that has one. On an
external display, or while an app is in full screen, the floating label is used.

</details>

<details>
<summary><b>Which languages does it speak?</b></summary>

English, German, French, Spanish, Italian, Japanese, Simplified Chinese,
Turkish, Persian and Arabic. Everything but English is a machine-drafted
translation that no native speaker has reviewed yet; corrections are welcome,
see [Translating](CONTRIBUTING.md#translating).

</details>

<details>
<summary><b>How do I uninstall it or revoke its access?</b></summary>

Quit Origami from its menu and move it to the Trash, or run
`brew uninstall --cask origami`. To revoke access only, switch it off under
Privacy & Security › Accessibility. [SUPPORT.md](SUPPORT.md#removing-origami-completely)
shows how to remove its preferences file.

</details>

## Build from source

<details>
<summary><b>Commands</b></summary>

<br>

You need a recent Xcode and [Homebrew](https://brew.sh).

```bash
git clone https://github.com/ArioMoniri/Origami.git
cd Origami
brew install xcodegen create-dmg
make project   # generates Origami.xcodeproj
make build     # Debug build
make test      # unit tests
make dmg       # Release build packaged as a DMG in build/
```

A build you sign yourself has a different signature from the released app, so
macOS asks for the Accessibility permission again. To try gestures without a
trackpad, launch with `-OrigamiDemo YES`. More in [CONTRIBUTING.md](CONTRIBUTING.md).

</details>

## More

- [User guide](docs/GUIDE.md)
- [Roadmap](ROADMAP.md) and how Origami compares with other window tools
- [Changelog](CHANGELOG.md)
- [Contributing](CONTRIBUTING.md), [Code of Conduct](CODE_OF_CONDUCT.md), [Security](SECURITY.md)

## Credits

- [Kenty Wang](https://github.com/kentywang) wrote the original
  [Origami](https://github.com/kentywang/Origami) in 2017. The idea, and the
  name, are his. This repository is a fork that continues that work.
- [Keith Smiley](https://github.com/keith) wrote
  [ModMove](https://github.com/keith/ModMove), the app the original Origami was
  built on. Its licence is kept in [ModMoveLicense](ModMoveLicense).
- [Johan Nordberg](https://github.com/jnordberg) worked out how to read raw
  multi-touch data from the trackpad, and built
  [FingerMgmt](https://github.com/jnordberg/FingerMgmt), a visualiser for that
  data that was used for tuning and debugging.
- Updates are delivered with [Sparkle](https://sparkle-project.org).

## Licence

[GNU General Public License, version 3](LICENSE). Copyright © 2026 Ariorad
Moniri and the Origami contributors; © 2017 Kenty Wang for the original Origami.
Includes MIT-licensed code from ModMove. [NOTICE](NOTICE) has the full list.
