# Getting help

## First, the usual suspects

**Nothing happens when I hold the keys and touch the trackpad.**

- Open the Origami menu. If it says access is off, choose the option to grant
  it, or switch Origami on in System Settings › Privacy & Security ›
  Accessibility.
- Check that Origami is not paused.
- Check that the app under the pointer is not in **Settings › Ignored apps**.
- Check **Settings › Keys to hold**. Origami responds to that combination
  only.
- Windows in full screen cannot be moved or resized, and a few windows (some
  dialogs and system panels) cannot be moved by any app.
- A window that fills a half, a quarter or the whole of a screen needs a
  slightly longer movement before it starts to follow.
- On macOS 27.3 and later the setting is under Privacy & Security › System &
  App Protection Override, and Origami has to be added with the + button.
  **How It Works** in the Origami menu shows the steps while access is off.

**Origami is switched on in Accessibility but still says access is off.**

The switch you turned on probably belongs to another Origami. The list can keep
a row for the original Origami (version 1, from 2017) after that app has been
deleted, and for a build with a different signature; both are shown as
"Origami", and neither gives access to this app.

After about ten seconds of waiting, onboarding and Settings › General offer two
buttons:

- **Reset and Ask Again** removes Origami's entries from the list, the
  original Origami's included (it has the same bundle identifier), and asks
  macOS again, so this copy is added as a new row. Turn that row on.
- **Restart Origami** quits and reopens the app, for when the switch is on for
  the right row and macOS has not applied it yet.

To do the same by hand: select each Origami row in the Accessibility list,
remove it with the minus button, then grant access again from Origami's menu.
In Terminal, `tccutil reset Accessibility com.kentywang.Origami` removes every
row for Origami, the original app's included.

**The window resizes too fast or too slowly.**

Adjust **Move speed** and **Resize speed** in Settings.

**A window will not resize, or stops at a certain size.**

Some windows have a fixed or minimum size set by their app. Origami can move
them but cannot make them smaller than the app allows.

**It does not respond to my Magic Trackpad.**

Disconnect and reconnect the trackpad, or pause and resume Origami. If that
fixes it, please report it as a bug: it should be picked up automatically.

**⌥⌘ clashes with a shortcut I use.**

Choose a different combination in **Settings › Keys to hold**.

## Removing Origami completely

1. Quit Origami from its menu and move it from Applications to the Trash.
2. In System Settings › Privacy & Security › Accessibility, select Origami and
   press the minus button.
3. If it is listed under System Settings › General › Login Items, remove it
   there. On macOS 12, **Open at login** is a launch agent instead: switch it
   off in Origami's settings before quitting, or delete
   `~/Library/LaunchAgents/com.kentywang.Origami.login.plist`.
4. To delete its preferences, run this in Terminal **before** moving the app to
   the Trash:

   ```sh
   defaults delete "$(osascript -e 'id of app "Origami"')"
   ```

## Asking a question or reporting a problem

- **Bugs and feature requests:** open an issue using the
  [issue forms](https://github.com/kentywang/Origami/issues/new/choose). Search
  existing issues first.
- **Security problems:** do not open an issue. Follow [SECURITY.md](SECURITY.md).
- **Conduct concerns:** see the [Code of Conduct](CODE_OF_CONDUCT.md).

A good bug report says which Origami version (menu › About Origami), which
macOS version, which Mac and trackpad, and what you did, expected and saw.

### Sending diagnostics or a crash report

Origami never sends anything by itself, so a report reaches the maintainers
only if you attach it.

1. Open **Settings › General › Diagnostics**.
2. Press **Report a Problem…**. Origami says what is about to happen, then
   your browser opens a new issue with your Origami version, macOS version,
   Mac model and settings already filled in. Read it and change whatever you
   like.
3. If Origami crashed, it also shows the newest crash report in Finder. Drag
   that file into the **Diagnostics and crash report** box of the issue if
   you are happy to share it.
4. For a problem that is not a crash, press **Copy Diagnostics** and paste
   into the same box. This adds the list of Origami's recent events (when
   your keys were held, when a move or resize started and ended, errors from
   macOS), which usually shows what went wrong.
5. Describe what happened and submit the issue. Nothing is sent before that.

After a crash, a banner under the menu bar icon says **Origami quit
unexpectedly last time**. **Report on GitHub…** there does steps 2 and 3;
**View Report** opens the report so you can read it first; **Dismiss** closes
the banner for good.

The reports are plain text. A crash report describes Origami's own code and
names your Mac's model, your macOS version and the folder Origami was opened
from. Origami's list of events never contains window titles, app names, typed
text or finger positions. [PRIVACY.md](PRIVACY.md) lists exactly what is kept,
where, and for how long. **Delete All** removes everything.

If Origami will not open at all, the reports macOS wrote are in
`~/Library/Logs/DiagnosticReports/` (files starting with `Origami`), and
Origami's own are in `~/Library/Application Support/Origami/Diagnostics/`.

Origami is maintained by volunteers. There is no guaranteed response time, but
clear reports get answered faster.
