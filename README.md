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
- A window that fills a half, a quarter or the whole of a screen (tiled by
  macOS, by Origami or by another tool) needs a slightly longer movement before
  it lets go, so a stray touch does not knock it out of place.
- With Stage Manager showing recent apps at the side, snapped windows leave
  that strip uncovered.

## Permissions

<p align="center"><img src="docs/media/onboarding-2.png" alt="The first-launch window asking for Accessibility access" width="420"></p>

Origami needs one permission: **Accessibility** (System Settings › Privacy &
Security › Accessibility). macOS requires it before any app may move or resize
windows that belong to other apps. There is no narrower permission for this.

The walkthrough takes you to the right pane, and Origami notices as soon as you
flip the switch. You do not have to relaunch it.

From macOS 27.3 the setting is called **System & App Protection Override**, and
macOS no longer offers to add an app for you. There the walkthrough lists the
steps instead: open that pane, add Origami with the + button (or drag it in;
**Reveal Origami in Finder** shows you where it is), and choose **Override
System Protections**. Origami still carries on by itself once access is on.

What Origami does with that access:

- Finds the window under the pointer and reads its position and size.
- Sets that window's position and size, and optionally raises it.
- Reads finger positions from the trackpad while your modifier keys are held.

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
| Bring window to front | Raise the window you are moving. Turn it off to rearrange background windows without changing focus. |
| Gesture indicator | The small on-screen label shown during a gesture. On a MacBook with a notch it can appear in the notch instead: choose Automatic, Floating only or Off. |
| Haptic feedback | A light tap on Force Touch trackpads, for example when a window reaches a snap zone. |
| Ignored apps | Apps Origami leaves alone. Useful for games, virtual machines and remote-desktop clients. |
| Open at login | Start Origami when you log in. |
| Update automatically | Download and install new versions in the background. |

The menu also has **Pause Origami**, for when you want it out of the way for a
while, and **How It Works**, which reopens the practice step.

### Shortcuts

Origami adds four actions to the Shortcuts app: **Pause Origami**, **Resume
Origami**, **Toggle Origami** and **Get Origami Status**. Use them from
Shortcuts, Spotlight or a Focus automation, for example to pause Origami while
a game or a presentation is running. They work in the background and never
bring Origami to the front.

## FAQ

**Which macOS versions are supported?**
macOS 13 Ventura and later, on Apple silicon and Intel.

**Does it work with an external trackpad?**
Yes. Built-in trackpads and Magic Trackpads are supported, including several at
once, and a trackpad connected after launch is picked up without a restart.
Origami needs a multi-touch trackpad; a mouse on its own is not enough yet (see
the [roadmap](ROADMAP.md)).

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

**Does it work with Stage Manager and with macOS window tiling?**
Yes, as far as macOS allows: neither has an interface other apps can use, so
Origami goes by what it can observe. Moving or resizing a window that macOS has
tiled takes it out of its tile, as dragging it would. The thumbnails in the
Stage Manager strip are not windows Origami can move. Origami's own **Snap to
edges** is separate from the tiling built into macOS.

**Can I pause Origami automatically?**
Yes. Use the **Pause Origami** and **Resume Origami** actions in the Shortcuts
app, for instance in a Focus automation.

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
