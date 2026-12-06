<p align="center"><img src="docs/media/banner.png" alt="Origami: windows that follow your fingers" width="100%"></p>

<h1><img src="docs/media/logo.svg" alt="" height="28"> Origami</h1>

Move and resize any Mac window from the trackpad: hold two keys, then drag or pinch.

![Diagram: hold Option and Command, drag one finger to move a window, pinch two fingers to resize it](docs/media/hero.gif)

Watch the [30-second launch video](docs/media/launch.mp4).

![Origami moving and resizing a window with trackpad gestures](docs/media/demo.gif)

[![CI](https://github.com/ArioMoniri/Origami/actions/workflows/ci.yml/badge.svg)](https://github.com/ArioMoniri/Origami/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/ArioMoniri/Origami?label=release)](https://github.com/ArioMoniri/Origami/releases/latest)
[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue)](LICENSE)
![macOS 13+](https://img.shields.io/badge/macOS-13%2B-lightgrey)

macOS has gestures for Spaces, Mission Control and zooming photos, but resizing a
window still means aiming at a thin edge and dragging. Origami lets you do it the
way you zoom a photo. The window's four edges follow your two fingers, so you can
grow it in every direction at once, or pull out just one side.

Origami lives in the menu bar and has no Dock icon.

## Install

1. Download [Origami-2.0.0.dmg](https://github.com/ArioMoniri/Origami/releases/download/v2.0.0/Origami-2.0.0.dmg)
   (or pick a version from the [releases page](https://github.com/ArioMoniri/Origami/releases/latest)).
2. Open it and drag Origami to Applications.
3. Launch Origami. A short walkthrough lets you practise the gestures, then asks
   for the one permission it needs.

The app is signed and notarized, a universal binary (Apple silicon and Intel),
and keeps itself up to date.

Or with Homebrew:

```bash
brew tap ariomoniri/origami https://github.com/ArioMoniri/Origami
```

```bash
brew trust ariomoniri/origami
```

```bash
brew install --cask origami
```

The `brew trust` step is needed on current Homebrew, which does not load casks
from a third-party tap until you trust it. Older Homebrew versions do not have
that command; skip it there.

## Usage

<table>
<tr>
<td align="center" width="50%"><img src="docs/media/move.svg" alt="One finger dragging a window outline" width="240"></td>
<td align="center" width="50%"><img src="docs/media/pinch.svg" alt="Two fingers spreading while a window outline grows" width="240"></td>
</tr>
<tr>
<td align="center">Hold <kbd>⌥ Option</kbd> + <kbd>⌘ Command</kbd> and drag with <b>one finger</b> to move the window under the pointer.</td>
<td align="center">Hold <kbd>⌥ Option</kbd> + <kbd>⌘ Command</kbd> and pinch or spread <b>two fingers</b> to resize it.</td>
</tr>
</table>

A few details:

- You do not need to click, or aim at a title bar or an edge. Origami acts on
  whichever window is under the pointer.
- When resizing, the left and right edges follow your leftmost and rightmost
  finger, and the top and bottom edges follow your highest and lowest finger.
  Keep one finger still and only the other side moves. Slide both fingers
  together and the window moves without changing size.
- Add <kbd>⇧ Shift</kbd> while resizing to keep the window's aspect ratio.
- With **Snap to edges** switched on, letting go of a window at the left or right
  screen edge fills that half, a corner fills that quarter, and the top edge
  fills the screen.
- A small indicator shows what is happening, including the live window size
  while you resize. You can turn it off.

Three more gestures are available in Settings › Gestures. All are off until you
switch them on:

- **Resize one direction at a time.** A pinch that runs mostly left and right
  changes only the width; mostly up and down, only the height. A diagonal pinch
  still resizes both ways, and Shift still keeps the aspect ratio.
- **Three-finger swipes.** While holding the keys, swipe three fingers left or
  right to fill that half of the screen, up to fill the screen, and down to put
  the window back where it was before the swipe. If macOS already uses
  three-finger swipes for Mission Control or for switching spaces, both will
  respond; set those to four fingers in System Settings › Trackpad › More
  Gestures.
- **Use with a mouse.** While holding the keys, drag with the left button to
  move the window under the pointer, and with the right button to resize it
  from the nearest corner. Origami keeps the drag from the app under the
  pointer; a plain click with the keys held still reaches it.

## Permissions

<p align="center"><img src="docs/media/onboarding-2.png" alt="The first-launch window asking for Accessibility access" width="420"></p>

Origami needs one permission: **Accessibility** (System Settings › Privacy &
Security › Accessibility). macOS requires it before any app may move or resize
windows that belong to other apps. There is no narrower permission for this.

The walkthrough takes you to the right pane, and Origami notices as soon as you
flip the switch. You do not have to relaunch it.

What Origami does with that access:

- Finds the window under the pointer and reads its position and size.
- Sets that window's position and size, and optionally raises it.
- Reads finger positions from the trackpad while your modifier keys are held.
- Only if you switch on **Use with a mouse**: watches mouse button presses and
  drags, to tell when you drag with the modifier keys held. Other events pass
  through untouched.

What it does not do:

- It does not read window contents, record the screen, or log keystrokes.
- It does not collect, store or send any data about you. There is no analytics
  and no crash reporting.
- It makes no network requests other than the update check, which fetches a
  small feed file from GitHub. See [PRIVACY.md](PRIVACY.md).

Accessibility is a broad permission, and you should be picky about what you give
it to. The source is all here, and the release builds are produced from it by
the public workflow described in [docs/RELEASING.md](docs/RELEASING.md).

## Settings

<p align="center">
<img src="docs/media/settings-gestures.png" alt="The Gestures tab of Settings: keys to hold, speed, snapping and ignored apps" width="320">
<img src="docs/media/menu.png" alt="The menu bar menu, with Pause, Ignore, How It Works and Settings" width="260">
</p>

Open **Settings…** from the menu-bar icon.

| Setting | What it does |
|---|---|
| Keys to hold | The modifier combination that arms Origami. <kbd>⌥</kbd><kbd>⌘</kbd> by default; change it if that clashes with your shortcuts. |
| Move speed, Resize speed | How far a window travels for a given finger movement, set separately for each gesture. |
| Snap to edges | Fill a half, a quarter or the whole screen when a window is released against an edge. Off by default. |
| Resize one direction at a time | A pinch that runs mostly along one direction changes only the width or only the height. Off by default. |
| Three-finger swipes | With the keys held, swipe left or right for a half, up to fill the screen, down to put the window back. Off by default. |
| Use with a mouse | With the keys held, left-drag moves the window under the pointer and right-drag resizes it from the nearest corner. Off by default. |
| Bring window to front | Raise the window you are moving. Turn it off to rearrange background windows without changing focus. |
| Gesture indicator | The small on-screen label shown during a gesture. On a MacBook with a notch it can appear in the notch instead: choose Automatic, Floating only or Off. |
| Haptic feedback | A light tap on Force Touch trackpads, for example when a window reaches a snap zone. |
| Ignored apps | Apps Origami leaves alone. Useful for games, virtual machines and remote-desktop clients. |
| Open at login | Start Origami when you log in. |
| Update automatically | Download and install new versions in the background. |

The menu also has **Pause Origami**, for when you want it out of the way for a
while, and **How It Works**, which reopens the practice step.

## FAQ

**Which macOS versions are supported?**
macOS 13 Ventura and later, on Apple silicon and Intel.

**Does it work with an external trackpad?**
Yes. Built-in trackpads and Magic Trackpads are supported, including several at
once, and a trackpad connected after launch is picked up without a restart.
Pinching needs a multi-touch trackpad. With only a mouse, switch on **Use with a
mouse** in Settings › Gestures to move and resize by dragging with the keys
held.

**Why is it not on the Mac App Store?**
It cannot be. The App Store requires apps to be sandboxed, and a sandboxed app is
not allowed to move other apps' windows; Apple's developer support has confirmed
there is no entitlement or supported workaround for window managers. Origami
also reads raw finger positions through a system framework that has no public
API, which the store's rules do not allow. Most window utilities ship outside
the store for the same reasons. The trade-off is real: that framework is
undocumented and Apple could change it in a future macOS release. If that
happens, expect an update or a note in the [changelog](CHANGELOG.md).

**The gesture does nothing. What should I check?**
Make sure Origami is switched on under Privacy & Security › Accessibility, that
it is not paused, and that the app you are pointing at is not in the ignored
list. Windows in full screen cannot be moved or resized. More in [SUPPORT.md](SUPPORT.md).

**Why does the indicator sometimes float instead of sitting in the notch?**
The notch is used only for windows on the built-in display of a MacBook that
has one. On an external display, or while an app is in full screen, the
floating label is shown instead. To always use the floating label, set
**Gesture indicator** to **Floating only** in Settings › General.

**How do I uninstall it or revoke its access?**
Quit Origami from its menu and move it to the Trash. To revoke access without
uninstalling, switch Origami off (or select it and press the minus button) in
System Settings › Privacy & Security › Accessibility. If you enabled **Open at
login**, it also appears under General › Login Items, where you can remove it.
Origami keeps only a small preferences file; [SUPPORT.md](SUPPORT.md#removing-origami-completely)
shows how to delete it.

## Building from source

You need a Mac with a recent Xcode and [Homebrew](https://brew.sh).

```sh
git clone https://github.com/ArioMoniri/Origami.git
cd Origami
brew install xcodegen && make project && make build
```

`make project` generates the Xcode project; see the [Makefile](Makefile) for the
other targets. A build you sign yourself has a different signature from the
released app, so macOS will ask for the Accessibility permission again.
[CONTRIBUTING.md](CONTRIBUTING.md) covers this and how to work without a trackpad.

## Roadmap

What is done, what is next, and how Origami compares with other window tools:
[ROADMAP.md](ROADMAP.md).

## Contributing

Bug reports, fixes and ideas are welcome. Start with
[CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).
For anything security-related, please follow [SECURITY.md](SECURITY.md) instead
of opening a public issue.

## Acknowledgments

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

Origami is free software under the [GNU General Public License, version 3](LICENSE).
It includes MIT-licensed code from ModMove. [NOTICE](NOTICE) lists the copyright
holders and third-party components.
