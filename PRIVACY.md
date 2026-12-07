# Privacy

Origami collects no data. There are no accounts, no analytics and no telemetry,
and no crash report is ever sent by the app. Nothing about you, your windows or
how you use your Mac leaves your computer. Crash reports and a short log of
Origami's own activity are kept on your Mac, for you, and are described under
[Diagnostics](#diagnostics-kept-on-your-mac) below.

## What stays on your Mac

- **Settings.** Your modifier keys, sensitivity, toggles and the list of ignored
  apps (stored as bundle identifiers, such as `com.apple.Safari`) are kept in
  the standard macOS preferences for Origami. They are never transmitted.
- **Trackpad input.** While your modifier keys are held, Origami reads finger
  positions from the trackpad to work out how to move the window. They are used
  in memory for that calculation and then discarded. They are not recorded.
- **Mouse input, only with "Use with a mouse" switched on.** Origami then
  watches mouse button presses and drags so that it can tell when you drag
  with the modifier keys held. Like finger positions, they are used in memory
  and discarded; every other event passes through untouched. With the setting
  off, which is the default, Origami does not watch the mouse at all.
- **Window information.** Origami reads the position and size of the window
  under the pointer, and which app owns it, so that it can move the window and
  honour the ignored list. It does not read window titles, text, or anything
  else on screen.
- **Stage Manager and Dock settings.** Origami reads whether Stage Manager is
  on, whether it shows recent apps, and which edge the Dock is on, so that
  snapped windows keep clear of the Stage Manager strip. These are read from
  your macOS preferences when a gesture needs them and are not stored.
- **Shortcuts.** The Pause, Resume, Toggle and Status actions run inside
  Origami on your Mac. They change or report the pause setting and nothing
  else.

## Diagnostics, kept on your Mac

So that a crash can be understood, Origami keeps a few small files in
`~/Library/Application Support/Origami/Diagnostics/`. Origami never sends
them, or anything from them, anywhere. They leave your Mac only if you
yourself put them in a bug report.

**What is stored**

- **Recent events** (`breadcrumbs.log`): the last 200 lines of Origami's own
  activity, each a time and a few fixed words, such as `[input] gesture began
  kind=move` or `[permissions] trusted=1`. The complete list of what can be
  written is: launch (with Origami's version and build number) and quit;
  pause and resume; whether a trackpad is present; that your keys were pressed
  or released; that a move, resize or swipe started or ended, and which of
  those it was; that a window could not be found or stopped answering, with
  the error number macOS gave; changes to Accessibility access and the
  buttons you pressed to grant or reset it; update events with the version
  number; and that a crash report was found or stored. The same lines go to
  the macOS unified log, where Console can show them.
- **Crash reports** (`Reports/`): a copy of each crash report that macOS
  itself wrote for Origami in `~/Library/Logs/DiagnosticReports/`; the name,
  reason and call stack of an error Origami could not handle; and the crash
  and hang diagnostics macOS hands to Origami through MetricKit. These
  describe Origami's own code at the moment it failed. Like every macOS crash
  report they also name your Mac's model and macOS version, and the folder
  Origami was opened from, which includes your account name if that folder
  is inside your home folder. **View Report** opens a report so you can read
  it before deciding whether to share it.

**What Origami never writes down**

Window titles, the names or identifiers of your apps, anything you type,
finger or pointer positions, window positions and sizes, and the contents of
your ignored-apps list. The event list cannot hold them: its entries are built
from a fixed list of events that have no room for free text or coordinates,
and tests in the source check this.

**For how long**

At most 10 reports are kept, none for longer than 30 days; older ones are
deleted when Origami starts. The event list only ever holds its last 200 lines.
**Settings › General › Diagnostics › Delete All** removes every report and the
event list at once. The reports macOS keeps in
`~/Library/Logs/DiagnosticReports/` are its own; Origami reads them and does
not delete them.

**What you can do with them**

- **Copy Diagnostics** puts a summary on your clipboard: Origami's version and
  build, the macOS version, your Mac's model identifier and processor type,
  your Origami settings (for the ignored apps and the size presets, only how
  many there are) and the recent events. Nothing is sent; you decide where to
  paste it.
- **Report a Problem…** and **Report on GitHub…** open GitHub's new-issue page
  in your browser with the short summary (no events) written into the form,
  and show the crash report in Finder. Origami first tells you this is about
  to happen. Nothing is submitted until you press the button on GitHub, and
  you can read and edit everything, or close the page, before that. A crash
  report is only shared if you drag it into the issue yourself. Issues on
  GitHub are public.

After a crash, Origami tells you once, with a banner under the menu bar icon,
that a report was saved.

## The Accessibility permission

Accessibility access lets an app control other apps, which is why macOS guards
it. Origami uses it only to find the window under the pointer, read and set its
frame, and optionally raise it. It does not log keystrokes, take screenshots or
inspect the contents of other apps.

## The one network request: update checks

Nothing described above uses the network. Finding, keeping and showing crash
reports all happen on your Mac.

Origami uses [Sparkle](https://sparkle-project.org) to keep itself up to date.

- **What is requested:** a small feed file (`appcast.xml`) listing available
  versions, and, when a newer version exists, the update itself. Both are
  hosted on GitHub.
- **When:** shortly after launch and then about once a day.
- **What is sent:** an ordinary HTTPS request. As with any web request, GitHub
  sees your IP address and a user-agent string containing the app name and
  version. Origami does not enable Sparkle's optional system profiling, so no
  hardware or usage details are attached.
- **Integrity:** updates are verified against a signing key built into the app
  before they are installed.
- **Turning it off:** switch off **Update automatically** in Settings. You can
  then update by downloading a release yourself.

GitHub's handling of those requests is covered by the
[GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

## Checking for yourself

Origami is open source, so every claim here can be verified in the code. If you
find something that contradicts this page, treat it as a bug and report it as
described in [SECURITY.md](SECURITY.md).

## Changes

Changes to this page are recorded in the repository history and noted in the
[changelog](CHANGELOG.md).
