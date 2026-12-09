# Origami user guide

Origami moves and resizes the window under the pointer while you hold a set of
modifier keys. This guide goes through each feature in the order it appears in
Settings. The steps say ⌥ ⌘ (Option and Command), which are the keys Origami
starts with; if you have chosen others, hold those instead.

The same steps are in the app: every setting has an info button (ⓘ) that opens
them next to the control.

- [The basics: move and resize](#the-basics-move-and-resize)
- [Keys to hold](#keys-to-hold)
- [Speed](#speed)
- [Snap to screen edges](#snap-to-screen-edges)
- [Resize one direction at a time](#resize-one-direction-at-a-time)
- [Three-finger swipes](#three-finger-swipes)
- [Use with a mouse](#use-with-a-mouse)
- [Set exact size](#set-exact-size)
- [Exact size shortcut](#exact-size-shortcut)
- [Ignored apps](#ignored-apps)
- [Gesture indicator](#gesture-indicator)
- [Bring window to front](#bring-window-to-front)
- [Haptic feedback](#haptic-feedback)
- [Updates](#updates)
- [The menu bar icon](#the-menu-bar-icon)
- [Accessibility access](#accessibility-access)

## The basics: move and resize

1. Put the pointer over any window. It does not have to be the front one, and
   you do not have to aim for its title bar or its edge.
2. Hold ⌥ ⌘.
3. Slide **one finger** on the trackpad: the window moves.
4. Put **two fingers** down and pinch or spread them: the window resizes.

The touch surface of a Magic Mouse works too: hold ⌥ ⌘ and slide one finger
on it to move, or pinch with two fingers to resize.

Let go of the keys and the trackpad is an ordinary trackpad again, and a Magic
Mouse only scrolls: a hand resting on it never moves a window. **How It
Works** in the Origami menu opens a practice sheet where you can try this
without touching a real window.

## Keys to hold

*Settings › Gestures › Hold to activate*

1. Click the key caps to choose the keys that start Origami. At least two are
   needed, so that it does not trigger while you type.
2. Hold them with the pointer over a window, then touch the trackpad.

Choose keys you do not already hold for other shortcuts. Origami acts only
while they are held. The keys can also be changed on the first page of **How It
Works**: click the key caps there.

## Speed

*Settings › Gestures › Speed*

1. Drag **Move** or **Resize** towards **Fast** and the window travels further
   for the same finger movement.
2. Hold ⌥ ⌘ over the test area under the sliders to try the new speed.

**Slow** gives finer control. The two speeds are set separately.

## Snap to screen edges

*Settings › Gestures › Snap to screen edges*

1. Hold ⌥ ⌘ and move a window with one finger.
2. Take the pointer to a screen edge to fill that half, or to a corner for that
   quarter.
3. Lift your finger to drop the window there.

Nothing snaps unless the pointer itself reaches the edge, so a window can still
sit near an edge without snapping.

## Resize one direction at a time

*Settings › Gestures › Resize one direction at a time*

1. Hold ⌥ ⌘ and put two fingers on the trackpad.
2. Pinch or spread mostly sideways: only the width changes.
3. Pinch or spread mostly up and down: only the height changes.

A diagonal pinch still changes both.

## Three-finger swipes

*Settings › Gestures › Three-finger swipes*

1. Hold ⌥ ⌘ with the pointer over a window.
2. Swipe left or right with three fingers to fill that half of the screen.
3. Swipe up to fill the screen, or down to put the window back where it was.

Swipes count only while the keys are held, so the three-finger gestures of
macOS keep working.

## Use with a mouse

*Settings › Gestures › Use with a mouse*

This setting is for a Mac without a trackpad, or for when your hand is
already on the mouse. **Drag with** chooses one of three ways.

**Modifier keys** (the default)

1. Hold ⌥ ⌘.
2. Press the **left** mouse button on any window and drag: the window moves.
3. Press the **right** button and drag: the corner nearest the pointer follows,
   and the opposite corner stays where it is.

The mouse does this only while the keys are held, so ordinary clicks and
right-clicks are unaffected.

**Middle button** (no keys)

1. Press the **middle** button (often the wheel) on a window and drag: the
   window moves.
2. Start the drag near a corner or an edge (the outer quarter of the window):
   that corner or edge follows the pointer, and the opposite one stays put.
3. A middle click without dragging still works as usual, for example to open
   a link in a new tab.

**Hold right button** (no keys, works with any mouse, including Magic Mouse)

1. Press the **right** button on a window and hold it still for a moment
   (about a third of a second).
2. Then drag: the window moves. Start near a corner or an edge to resize from
   there. The gesture indicator shows as soon as the hold is long enough.
3. A quick right-click still opens the menu as usual. So does a right-click
   that moves straight away, and right-drags in apps keep working.

In every mode, scrolling is never affected: a scroll while a button is down
cancels the hold and never moves a window. Full-screen windows, the Dock, the
menu bar, the desktop and ignored apps are left alone, and Pause turns it off.
Trackpad gestures always need the keys, so scrolling, zooming and the system
gestures keep working on the trackpad. Apps that use a middle-drag or a
right-drag themselves can be added to the ignored apps.

## Set exact size

*Settings › Gestures › Window sizes*

To give a window a size in numbers:

1. Hold ⌥ ⌘ and resize a window. When you lift your fingers, the size stays on
   screen for two seconds, with a pencil beside it. Click it.
2. Type a width and a height in points (Tab moves between the fields), or
   click one of the sizes under the fields.
3. Press Return to apply, or Esc to cancel.

Or, without resizing first: open the Origami menu, choose **Resize Window To**
and pick a size, or **Custom Size…** for the same panel. From the menu the size
goes to the window Origami last moved or resized, or else to the front window
of the app you were in.

- The lock keeps the window's proportions: type one number and the other
  follows.
- The window's top-left corner stays where it is. If the new size would run off
  the screen, the window is moved back by just enough, and a size larger than
  the screen is reduced to fit it.
- The smallest size is 100 × 60. An app may have its own limits; when it does
  not allow the size, Origami shows the size it accepted.
- **Add Current Size to Presets** saves what is in the fields. The list is in
  Settings › Gestures › Window sizes, where sizes can be named, removed and
  added by typing, for example, `1280 × 800` or `1280x800`.

## Exact size shortcut

*Settings › Gestures › Window sizes › Exact size shortcut*

A keyboard shortcut of your own that opens the **Set Exact Size** panel from
any app. None is set until you record one.

To record it:

1. Click the field beside **Exact size shortcut** (it says **Record
   Shortcut**), or reach it with Tab and press Space.
2. Press the keys: one key together with at least one of ⌃, ⌥ or ⌘. Esc
   cancels, and Delete removes the shortcut. **Use ⌃⌥⌘S** sets the suggested
   one with a click.

To use it:

1. Point at a window and press the shortcut. The panel opens over the top of
   that window with its width and height filled in.
2. Type a width, press Tab, type a height, and press Return. The keyboard goes
   back to the app you were in.
3. Esc, or the shortcut again, closes the panel without changing anything.

- With no window under the pointer (the desktop, the menu bar, an
  [ignored app](#ignored-apps), a full-screen window), the panel is for the
  front window of the app you are in.
- While Origami is paused, or before it has
  [Accessibility access](#accessibility-access), the panel opens only to say
  so.
- A key alone, or with only ⇧, cannot be a shortcut: you would type it by
  accident. The keys you hold for gestures need another key added.
- Settings warns, in orange, when the keys already do something in macOS or in
  most apps (⌘Q, ⌘W, ⌘Tab, ⌘Space, ⌃ with an arrow key and the like): as
  Origami's shortcut they would stop doing that everywhere. It also says so
  when macOS does not accept the keys because another app holds them.
- The clear button (✕) removes the shortcut. Once set, it is shown beside
  **Custom Size…** in the menu, and in the tooltip of the size you can click
  after a resize.

On macOS 13 or later the Shortcuts app also has **Set Window Size**, with a
width and a height, which acts like a size chosen from the menu.

## Ignored apps

*Settings › Gestures › Ignored apps*

1. Click the add button (+) and choose an app.
2. Origami then does nothing while the pointer is over that app's windows.
3. To undo, select the app and click the remove button (−).

This is useful for apps that use the same keys themselves.

The Origami menu offers a shortcut for the app you were just in: **Turn Off in
"App"** adds it to this list, and **Turn Back On in "App"** takes it off again.
The row is not shown for System Settings, the login window or background apps.

## Gesture indicator

*Settings › General › Show gesture indicator*

1. Hold ⌥ ⌘ and move or resize a window.
2. A small label shows the window's size until you let go.

On a Mac whose display has a notch the setting is a menu: **Automatic** shows
the size in the notch on that display and as a floating label on others,
**Floating only** always uses the label, and **Off** shows nothing.

## Bring window to front

*Settings › General › Bring window to front*

1. Hold ⌥ ⌘ over a window that is behind others.
2. With the setting on, the window comes to the front as the gesture starts.
   With it off, the window moves or resizes where it is, behind the others.

Off is handy for arranging a background window without leaving the app you are
working in.

## Haptic feedback

*Settings › General › Haptic feedback*

1. Hold ⌥ ⌘ and touch the trackpad over a window.
2. The trackpad gives a light tap when Origami takes hold of the window, and
   when the window reaches a snap position.

Only trackpads with Force Touch can tap. A mouse never does.

## Updates

*Settings › General › Check for updates automatically, Update automatically*

With **Check for updates automatically** on (the default), Origami looks for
a new version once a day. Turn it off and Origami only looks when you click
**Check Now**; **Update automatically** is then greyed out, because there is
nothing for it to download by itself.

1. With **Update automatically** on, a new version downloads in the
   background and is installed when you quit Origami. When it is ready, a
   banner under the menu bar icon says **Origami 2.2.0 is available**, with
   the first lines of what changed. **Install and Relaunch** installs it at
   once; **Later** leaves it for the next time you quit. If the download
   fails, the banner says the version is available instead, as in step 2.
2. With it off, the same banner appears when a new version is found, and
   nothing is downloaded until you choose **Install Update…**
3. After an update, the **What's New** window opens once, in front of
   your other windows but without taking the keyboard. It lists what
   changed, grouped into New, Improved, Fixed, Removed and Security.
   **Continue** closes it; **View on GitHub** opens the release page.

Each new version is announced by the banner once, by itself, even when
Origami is in the background. The banner never takes the keyboard, and it
stays until you choose one of its buttons, so it is still there when you
come back to your Mac. Its **Release Notes** button opens the same What's New window for
the new version, with **Install Update…** as its main button. Until you
have dealt with an update, the first row of the Origami menu brings it
back; after an update that row is **What's New in Origami**, until you have
closed the window once. Settings › About › **What's New** opens it at any
time. **Check Now** in Settings looks for a new version straight
away. Every update is signed, and Origami checks the signature before
installing it.

## Diagnostics

*Settings › General › Diagnostics*

Origami keeps a short list of its own recent events and any crash reports
macOS wrote for it. They stay on your Mac: Origami sends nothing.

1. **Crash reports** shows how many are kept. **Show in Finder** selects the
   newest one.
2. **Copy Diagnostics** puts your Origami and macOS versions, your Mac model,
   your settings and the recent events on the clipboard, ready to paste into
   a bug report.
3. **Report a Problem…** opens a new issue on GitHub with a short summary
   filled in, and shows the newest crash report in Finder so you can drag it
   in. Nothing is sent until you submit the issue there.

If Origami crashed, the next time it opens a banner under the menu bar icon
says **Origami quit unexpectedly last time**, once per crash. **View Report**
opens the report, **Report on GitHub…** starts a bug report as in step 3, and
**Dismiss** closes it. Like the update banner it never takes the keyboard; it
goes away by itself, and a row in the Origami menu brings it back until you have
dismissed or reported it.

Origami never records window titles, app names, what you type or where your
fingers are. At most 10 reports are kept, for 30 days, and **Delete All**
removes them and the list of events at once. [PRIVACY.md](../PRIVACY.md) has
the details.

## The menu bar icon

Origami has no Dock icon. Its menu, at the right of the menu bar, shows:

- a new version, when there is one (see [Updates](#updates));
- that Origami quit unexpectedly, until you dismiss it (see
  [Diagnostics](#diagnostics));
- whether Origami is on and which keys to hold;
- **Pause Origami**, to switch it off until you resume (hold ⌥ for **Pause for
  1 Hour**);
- **Resize Window To**, see [Set exact size](#set-exact-size); your
  [shortcut](#exact-size-shortcut), if you have recorded one, is shown beside
  **Custom Size…**;
- **How It Works**, the practice sheet;
- **Settings…**

## Accessibility access

macOS asks for Accessibility access before any app can move or resize other
apps' windows, and only lets you turn it on in System Settings › Privacy &
Security › Accessibility. Origami opens that list for you and continues by
itself once its switch is on.

If the switch is on and Origami still says access is off, an older Origami is
probably still in the list. See [SUPPORT.md](../SUPPORT.md) for the two buttons
that fix this.
