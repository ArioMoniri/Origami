# Security policy

Origami holds the Accessibility permission, which lets it control other apps'
windows. A flaw in it matters more than a flaw in an ordinary utility, so
reports are taken seriously.

## Supported versions

Security fixes are made for the latest release. Origami updates itself, so the
latest release is what nearly everyone runs.

| Version | Supported |
|---|---|
| Latest 2.x release | Yes |
| 1.0 (2017, upstream) | No |

## Reporting a vulnerability

Please do not open a public issue or pull request for a security problem.

Report it privately through GitHub:

1. Go to the repository's
   [Security Advisories page](https://github.com/ArioMoniri/Origami/security/advisories/new).
2. Choose **Report a vulnerability** and describe what you found.

A useful report includes the Origami version, the macOS version, what an
attacker could do, and steps to reproduce it.

## What to expect

- An acknowledgement within a week. This is a volunteer project, so please be
  patient if it takes a few days.
- A discussion in the private advisory about impact and a fix.
- A fixed release, followed by a published advisory that credits you unless you
  would rather not be named.

## In scope

- Anything that lets another process or a crafted input make Origami act on
  windows it should not, or run code.
- Problems in the update path: feed handling, signature checks, downgrade.
- Problems in the release pipeline that could let a build differ from the
  source.
- Any behaviour that contradicts [PRIVACY.md](PRIVACY.md).

## Out of scope

- Attacks that need an attacker who already has Accessibility access or
  administrator rights on the Mac.
- Vulnerabilities in macOS itself; please report those to Apple.
- Vulnerabilities in Sparkle; please report those to the
  [Sparkle project](https://github.com/sparkle-project/Sparkle/security). If
  Origami uses Sparkle in an unsafe way, that is in scope here.
