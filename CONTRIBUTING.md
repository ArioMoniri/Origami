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
