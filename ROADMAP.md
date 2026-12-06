# Roadmap

Origami does one thing: continuous, direct pinch-to-resize and drag-to-move for
any window. The plan is to make that feel right before adding breadth.

This is a statement of intent, not a schedule. Items move when someone works on
them. If you want to pick one up, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Now: 2.0

Ticked items are in the 2.0 development branch.

- [x] Rebuilt on a current toolchain (Swift 5, macOS 12+, universal binary)
- [x] Gesture maths rewritten as a tested, self-contained engine: no jumps when a
      finger lands or lifts, slow movements are no longer rounded away
- [x] Built-in and Magic Trackpads, several at once, with hot-plug
- [x] Guided onboarding with a practice step that works before any permission is granted
- [x] Live Accessibility permission detection, with no relaunch
- [x] Configurable modifier keys
- [x] Separate move and resize sensitivity
- [x] Pause from the menu bar
- [x] Ignored apps
- [x] Launch at login
- [x] Gesture indicator (HUD) with live window size
- [x] Optional snap to edges on release: halves, quarters, maximise
- [x] Aspect-locked resize with Shift
- [x] Haptic feedback on Force Touch trackpads
- [x] Signed, notarized DMG and silent Sparkle updates
- [ ] Bring the private multi-touch bridge fully up to date: corrected
      declarations, clean stop and release of devices
- [ ] Resilient window updates: writes off the main thread with a short timeout,
      so an unresponsive app cannot stall Origami
- [ ] Multi-display checks on real hardware: mixed scale factors, displays
      arranged on every side, dragging across displays. The coordinate
      handling is now unit-tested for displays on every side, and dragging
      across stacked displays is fixed; a second display has still not been
      tried
- [x] Onboarding for the reworked permission flow in macOS 27.3: manual steps
      and a button to reveal the app in Finder. Written from beta reports;
      still to be checked against the shipping release

## Next

- [x] Single-axis resize (width only or height only), as an option
- [x] Mouse fallback: hold the modifier keys and drag with the mouse, for Macs
      without a trackpad, as an option
- [x] Homebrew cask (tap served from this repository)
- [x] Gesture indicator in the notch on MacBooks that have one
- [ ] Notch indicator checked on real hardware: every notched model and
      display scaling, and a notched display beside an external one
- [x] Localisation with String Catalogs: German, French, Spanish, Italian,
      Japanese, Simplified Chinese, Turkish, Persian and Arabic. The
      translations are machine-drafted and not yet reviewed by native speakers,
      and no one has yet checked the layouts in these languages
- [ ] Translations reviewed by native speakers, and the interface checked for
      truncation and right-to-left layout in each language
- [ ] Richer snap targets with a preview outline (for example thirds)

## Later

- [x] Shortcuts and App Intents: pause, resume, toggle and status
- [ ] A Shortcuts action to snap the front window
- [x] Stage Manager and native-tiling awareness. There is no public API for
      either, so this is best effort: snapped windows keep clear of the Stage
      Manager strip, and a tiled window only leaves its tile on a deliberate
      gesture. Not yet tried on hardware
- [x] Three-finger gestures, as an option: swipe to fill a half or the whole
      screen, and to put the window back
- [ ] More three-finger gestures, such as throwing a window to the next display
- [ ] A reduced Mac App Store edition that delegates one-shot snapping to
      Shortcuts. It could not do continuous resize, and it is only worth
      building if store presence turns out to matter

## Not planned

- A Mac App Store release of the full app. The sandbox does not allow moving
  other apps' windows; the [README](README.md#faq) explains.
- Becoming a tiling window manager. Other tools already do that well.

## How Origami compares

Origami is small and deliberately narrow. Several of the tools below do far more
than it does, and they combine well with it. Details and prices were checked in
December 2026 and will drift; treat prices as approximate and check each
project's own site.

| | How you use it | Continuous pinch-to-resize | Price | Source | Distribution |
|---|---|---|---|---|---|
| **Origami** | Hold modifier keys, then drag one finger to move or pinch two fingers to resize the window under the pointer | Yes, all four edges independently | Free | Open, GPL-3.0 | Direct download |
| [Swish](https://highlyopinionated.co/swish/) | Trackpad and Magic Mouse gestures on title bars, the Dock and the menu bar: swipe to snap to grids, pinch to close, swipe between screens | No; gestures select snap targets | About $16, with a trial; also in Setapp | Closed | Direct download |
| [Loop](https://github.com/MrKai77/Loop) | Hold a trigger key for a radial menu; also trackpad swipe and magnify gestures, with haptics | No; gestures select snap targets | Free | Open, GPL-3.0 | Direct download, Homebrew |
| [Rectangle](https://github.com/rxhanson/Rectangle) | Keyboard shortcuts and drag-to-edge snapping | No | Free (Rectangle Pro is paid) | Open, MIT | Direct download, Homebrew |
| [BetterTouchTool](https://folivora.ai) | A general input configurator for trackpad, mouse and keyboard; includes window snapping, and moving or resizing windows by holding a modifier and moving the pointer | Not as a pinch; resize follows pointer movement | About $15 for two years of updates, or about $25 lifetime | Closed | Direct download, Setapp |
| Built-in tiling (macOS 15 and later) | Drag to a screen edge, the green-button menu, or keyboard shortcuts | No | Included with macOS | Closed | Part of macOS |

Where each fits:

- If you want keyboard-driven halves and thirds, Rectangle or the built-in
  tiling cover it, and both work alongside Origami.
- If you want a large gesture vocabulary, Swish and Loop go much further than
  Origami does.
- If you want to remap everything, BetterTouchTool is the tool for that.
- Origami is for people who want to grab a window wherever the pointer happens
  to be and shape it freely with their fingers.
