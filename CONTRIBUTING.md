# Contributing to Origami

Thanks for taking the time. Origami is a small app with a narrow purpose, which
makes it a good project to contribute to: you can hold most of it in your head.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to help

- Report a bug, with the details listed in [SUPPORT.md](SUPPORT.md).
- Test on hardware the maintainers lack: Intel Macs, Magic Trackpads, unusual
  display arrangements, new macOS betas.
- Pick something from the [roadmap](ROADMAP.md).
- Improve the documentation.

For anything larger than a small fix, open an issue first so the approach can
be agreed before you spend time on it.

## Setup

You need a Mac with a recent Xcode and [Homebrew](https://brew.sh). The app
itself runs on macOS 12 or later: anything newer than macOS 12 has to sit behind
`if #available` or `@available` with a fallback, and the compiler rejects it
otherwise.

```sh
git clone https://github.com/ArioMoniri/Origami.git
cd Origami
brew install xcodegen && make project && make build
```

`make project` generates `Origami.xcodeproj` with XcodeGen. The project file is
generated, so do not edit or commit it; change the XcodeGen spec instead. The
[Makefile](Makefile) lists the other targets.

### Accessibility permission during development

macOS ties the Accessibility grant to the app's code signature. A locally built
copy is signed differently from the released app, and sometimes differently
from your previous build, so the grant can go stale: Origami appears switched
on in System Settings while macOS still refuses it. Select Origami in the
Accessibility list, remove it with the minus button, and grant access again.

### Testing without a trackpad

Launch the app with the `-OrigamiDemo YES` argument to run it in demo mode,
which drives the gesture pipeline from scripted touch input instead of a real
trackpad. Use it on a Mac without a trackpad, in a virtual machine, or when you
need repeatable input for a screenshot.

```sh
open -a Origami --args -OrigamiDemo YES
```

The update banner has no feed to read in a local build. To see it with sample
text, launch with `-OrigamiPreviewUpdate available`, `ready` or `installed`.

The crash report banner can be seen without a crash: launch with
`-OrigamiPreviewCrashReport YES`. To make a real report, a Debug build
crashes two seconds after launch with `-OrigamiCrashNow YES` (or
`-OrigamiCrashNow exception` for an uncaught Objective-C exception); open
Origami again a few seconds later and the banner appears. The argument is
compiled out of Release builds.

In Xcode, add `-OrigamiDemo YES` under Product › Scheme › Edit Scheme… › Run ›
Arguments.

Demo mode is for exercising the interface. Changes to gesture feel still need a
real trackpad before they are merged; say in your pull request what you tested
on.

## Tests

The gesture maths, snapping and settings are covered by unit tests in
`OrigamiTests/`. Run them with ⌘U in Xcode. They need no trackpad and no
permissions.

If you change the gesture engine, add or update a test. If you fix a bug in it,
add a test that fails without your fix.

## Logging and diagnostics

Origami has one log, `Diagnostics`, and one rule for it: it records what
Origami did, never what the user was doing it to.

```swift
Diagnostics.log(.gestureBegan(.resize))
Diagnostics.log(.accessibilityError(.move, code: result.rawValue))
```

Each call writes to the unified log (`os.Logger`, subsystem
`com.ariomoniri.Origami`, categories `app`, `input`, `windows`, `permissions`
and `updates`; watch them in Console or with
`log stream --predicate 'subsystem == "com.ariomoniri.Origami"'`) and adds a
line to the rolling list of the last 200 events in
`~/Library/Application Support/Origami/Diagnostics/breadcrumbs.log`, which
**Copy Diagnostics** includes.

- Log at the points that explain a failure afterwards: a state change, the
  start and end of something, an error from macOS with its number. Not every
  frame of a gesture; a repeat of the previous event is only counted.
- What can be logged is the closed list `DiagnosticEvent` in `Origami/Core`.
  To log something new, add a case there, with a category and a message made
  of fixed words, and add it to the samples in `DiagnosticsTests`.
- A case may carry switches, numbers, values from a fixed list (an `enum`)
  and a `DiagnosticVersion`. It may **not** carry a `String`, a point, a size
  or a rectangle: no window titles, no app names or bundle identifiers, no
  typed text, no finger or window coordinates. `DiagnosticsTests` fails if a
  case does. Do not add a way to pass text, and do not use `print`, `NSLog`
  or a `Logger` of your own.
- Nothing in this area may open a network connection. Reports leave the Mac
  only when the user attaches them to an issue.
- If you change what is stored, update [PRIVACY.md](PRIVACY.md) in the same
  pull request.

## Translating

Origami's text lives in `Origami/Resources`: the String Catalog
`Localizable.xcstrings` for the app, and one `AppShortcuts.strings` in each
language's `.lproj` folder for the phrases that run its Shortcuts actions (a
catalog for those needs macOS 14). English is the source language. The others
are German, French, Spanish, Italian, Japanese, Simplified Chinese,
Turkish, Persian and Arabic.

**Every translation was drafted by machine and none has been reviewed by a
native speaker.** Nobody has yet seen the app running in these languages
either, so text that is too long for its window, and mistakes in the
right-to-left layout for Persian and Arabic, are still to be found. If you
speak one of these languages, a correction is one of the most useful things
you can send. A pull request that fixes a single word is welcome.

To correct or add a translation, open the catalog in Xcode, or edit the JSON
directly. Then:

- Use the names macOS itself uses in that language for System Settings (System
  Preferences on macOS 12, which has its own strings), Privacy & Security,
  Accessibility, the trackpad, the menu bar and the modifier keys. macOS has no
  Persian localisation, so the Persian text keeps those names in English.
- Leave "Origami" and the key glyphs (⌥ ⌘ ⇧ ⌃ fn) as they are.
- Keep every placeholder (`%@`, `%lld`, `%.2f`, `${applicationName}`). To change
  their order, number them: `%2$@ … %1$lld`. In Persian and Arabic a `%@` that
  stands for key glyphs or a version number is wrapped in the invisible
  characters U+2066 and U+2069, so it is not reordered inside right-to-left
  text; keep them around it.
- Keep it short and plain, with no exclamation marks. The walkthrough window is
  520 points wide and the settings window 460.
- The names of the panes in the steps for macOS 27.3 come from reports about
  the betas. They are unverified in every language, English included.

Run `python3 scripts/check-strings.py` before you commit. It checks that every
string has every language, that nothing is empty and that no placeholder was
lost; CI runs it, and the unit tests make the same checks.

If you change or add text in the code, add its key to the catalog with all
nine translations. Text passed to `Text`, `Button` and the like, and to
`String(localized:)`, is looked up automatically; an interpolation becomes
`%@` (text), `%lld` (whole number) or the specifier you gave. A plain `String`
handed to AppKit is not looked up, so wrap it in `String(localized:)`.

To add a language, add it to the catalog, give it an `AppShortcuts.strings`,
and add it to `CFBundleLocalizations` in `Origami/Resources/Info.plist` and to
the language lists in `scripts/check-strings.py` and
`OrigamiTests/LocalizationTests.swift`.

## Branches and pull requests

1. Fork the repository and create a branch from `master`. Name it for what it
   does, for example `fix-magic-trackpad-reconnect`.
2. Keep each pull request to one change. Small pull requests are reviewed
   sooner.
3. Write plain, descriptive commit messages: a short summary line in the
   imperative ("Fix jump when a second finger lands"), then a body if the
   reason is not obvious.
4. Make sure the app builds and the tests pass.
5. Add a line to the Unreleased section of [CHANGELOG.md](CHANGELOG.md) if
   users would notice the change.
6. Open the pull request against `master` and fill in the template.

CI builds the app and runs the tests on every pull request.

## Code style

- Swift, following the
  [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/).
  Match the surrounding code.
- Every source file starts with `// SPDX-License-Identifier: GPL-3.0-or-later`.
- Code in `Origami/Core` stays pure: Foundation and CoreGraphics only, with no
  AppKit, no clocks and no global state. That is what keeps it testable.
- Do not force-unwrap values that come from the system, the trackpad or other
  apps.
- Calls into other apps through the Accessibility API can fail or hang. Check
  their results.
- Comments explain why, not what.
- User-facing text is short and plain. No exclamation marks.
- The interface must work with VoiceOver, keyboard navigation and Reduce
  Motion.

## Licensing of contributions

Origami is licensed under the GNU GPL, version 3 ([LICENSE](LICENSE)). By
submitting a contribution you agree that it is licensed under the same terms,
and you confirm that you have the right to submit it.

If you bring in code from elsewhere, it must be under a GPL-compatible licence,
and you must add it to [NOTICE](NOTICE).

## Releases

Maintainers cut releases. The process is described in
[docs/RELEASING.md](docs/RELEASING.md).
