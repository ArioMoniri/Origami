# Privacy

Origami collects no data. There are no accounts, no analytics, no telemetry and
no crash reporting. Nothing about you, your windows or how you use your Mac
leaves your computer.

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

## The Accessibility permission

Accessibility access lets an app control other apps, which is why macOS guards
it. Origami uses it only to find the window under the pointer, read and set its
frame, and optionally raise it. It does not log keystrokes, take screenshots or
inspect the contents of other apps.

## The one network request: update checks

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
