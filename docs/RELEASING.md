# Releasing Origami

Origami is distributed directly: a Developer ID signed, notarized DMG on GitHub
Releases, with automatic updates through [Sparkle 2](https://sparkle-project.org).
There is no Mac App Store build ([why](#why-not-the-mac-app-store)).

Once the one-time setup below is done, a release is one command:

```sh
git tag v2.0.0 && git push --tags
```

Everything else happens in `.github/workflows/release.yml`.

- [One-time setup](#one-time-setup)
- [Cutting a release](#cutting-a-release)
- [Building a DMG on your own Mac](#building-a-dmg-on-your-own-mac)
- [Homebrew cask](#homebrew-cask)
- [Troubleshooting](#troubleshooting)
- [Why not the Mac App Store](#why-not-the-mac-app-store)

## One-time setup

You need a Mac with Xcode for steps 2 and 4. Budget about an hour, plus
however long Apple takes to approve the enrolment.

At the end you will have stored seven secrets and one variable in GitHub:

| Name | Kind | What it is |
|---|---|---|
| `DEVELOPER_ID_P12_BASE64` | secret | Developer ID Application certificate and private key (`.p12`), base64 |
| `DEVELOPER_ID_P12_PASSWORD` | secret | The password you chose when exporting that `.p12` |
| `APPLE_TEAM_ID` | secret | Your 10-character Apple Team ID |
| `ASC_API_KEY_P8_BASE64` | secret | App Store Connect API key (`.p8`), base64 |
| `ASC_API_KEY_ID` | secret | That key's Key ID |
| `ASC_API_ISSUER_ID` | secret | The Issuer ID shown above the key list |
| `SPARKLE_ED_PRIVATE_KEY` | secret | Sparkle's EdDSA private key, as exported by `generate_keys -x` |
| `SPARKLE_ED_PUBLIC_KEY` | **variable** | Sparkle's EdDSA public key (not secret; it is compiled into the app) |

If any of them is missing, the release workflow stops in its first step with
an error that names the missing one. It never falls back to an unsigned build.

### 1. Enrol in the Apple Developer Program

1. Go to <https://developer.apple.com/programs/enroll/> and enrol. It costs
   US$99 a year. Individual enrolment is enough.
2. Wait for the confirmation email, then sign in at
   <https://developer.apple.com/account> and accept the licence agreement.
3. On that page, under **Membership details**, note your **Team ID** (ten
   letters and digits, for example `ABCDE12345`). This is `APPLE_TEAM_ID`.

Enrolment is required for Developer ID signing and notarization even though
Origami is not sold on the App Store. It cannot be automated. Apple updates
the agreement from time to time; until the Account Holder accepts the new
version, notarization fails, so that is the first thing to check when a
release that used to work stops working.

### 2. Create the Developer ID Application certificate and export it

Only the Account Holder of the team can create this certificate.

1. Open Xcode, then **Xcode > Settings > Accounts**. Add your Apple ID if it
   is not listed.
2. Select your team, click **Manage Certificates…**, click **+** and choose
   **Developer ID Application**. Xcode creates the certificate and stores it,
   with its private key, in your login keychain.
3. Open **Keychain Access**, select the **login** keychain and the **My
   Certificates** category.
4. Find **Developer ID Application: Your Name (TEAMID)**. Click the disclosure
   triangle to confirm that a private key sits underneath it. If there is no
   private key, the certificate was created on another Mac and cannot be
   exported from this one.
5. Right-click the certificate and choose **Export "Developer ID
   Application: …"**. Choose the format **Personal Information Exchange
   (.p12)**, save it as `~/Desktop/DeveloperID.p12`, and set a strong
   password when asked. That password is `DEVELOPER_ID_P12_PASSWORD`.
6. Copy the base64 form to the clipboard. This is `DEVELOPER_ID_P12_BASE64`:

   ```sh
   base64 -i ~/Desktop/DeveloperID.p12 | pbcopy
   ```

The certificate is valid for five years. Apps signed with it keep working
after it expires, but you need a new one (and to update the two secrets) to
sign new releases.

### 3. Create an App Store Connect API key

The notary service is driven with this key, so no Apple ID password or
two-factor code is needed on CI.

1. Go to <https://appstoreconnect.apple.com/access/integrations/api>
   (**Users and Access > Integrations > App Store Connect API**). The first
   time, the Account Holder has to click **Request Access**.
2. On the **Team Keys** tab click **+**. Name it `Origami notarization` and
   give it the **Developer** role, which is the least privileged role that can
   notarize.
3. Click **Download API Key**. You can download the file only once. It is
   called `AuthKey_XXXXXXXXXX.p8`.
4. From the same page copy:
   - the **Key ID** in the key's row: `ASC_API_KEY_ID`
   - the **Issuer ID** above the table: `ASC_API_ISSUER_ID`
5. Copy the base64 form of the key file. This is `ASC_API_KEY_P8_BASE64`:

   ```sh
   base64 -i ~/Downloads/AuthKey_XXXXXXXXXX.p8 | pbcopy
   ```

### 4. Generate the Sparkle update keys

Sparkle signs every update with an EdDSA key. The app refuses updates that
are not signed by the key whose public half it was built with.

1. Get Sparkle's tools. Either download `Sparkle-2.x.y.tar.xz` from
   <https://github.com/sparkle-project/Sparkle/releases> and unpack it, or run
   `make build` in this repository and use the copy Xcode downloaded:

   ```sh
   cd build/DerivedData/SourcePackages/artifacts/sparkle/Sparkle
   ```

2. Generate the key pair:

   ```sh
   ./bin/generate_keys
   ```

   The private key is stored in your login keychain. The command prints the
   public key, a 44-character base64 string, inside a `SUPublicEDKey` snippet.
   That string is `SPARKLE_ED_PUBLIC_KEY`. Running the command again prints it
   again; it does not create a new key.

3. Export the private key and copy it. This is `SPARKLE_ED_PRIVATE_KEY`; paste
   it exactly as it is, without base64-encoding it again:

   ```sh
   ./bin/generate_keys -x ~/Desktop/sparkle_private_key.txt
   pbcopy < ~/Desktop/sparkle_private_key.txt
   ```

**Keep a backup of this private key** in a password manager. If it is lost,
installed copies of Origami can never be updated again; users would have to
download a new build by hand. If it leaks, anyone who can also tamper with the
download could push an update, so treat it like a password.

### 5. Store everything in GitHub

Open <https://github.com/ArioMoniri/Origami/settings/secrets/actions>
(**Settings > Secrets and variables > Actions**).

- On the **Secrets** tab, click **New repository secret** once for each of the
  seven secrets in the table above. The name must match exactly; paste the
  value and click **Add secret**.
- On the **Variables** tab, click **New repository variable**, name it
  `SPARKLE_ED_PUBLIC_KEY`, and paste the public key from step 4.

The same thing from a terminal with the [GitHub CLI](https://cli.github.com),
which avoids the clipboard:

```sh
cd /path/to/Origami

base64 -i ~/Desktop/DeveloperID.p12            | gh secret set DEVELOPER_ID_P12_BASE64
gh secret set DEVELOPER_ID_P12_PASSWORD        # prompts for the value
gh secret set APPLE_TEAM_ID                    # prompts
base64 -i ~/Downloads/AuthKey_XXXXXXXXXX.p8    | gh secret set ASC_API_KEY_P8_BASE64
gh secret set ASC_API_KEY_ID                   # prompts
gh secret set ASC_API_ISSUER_ID                # prompts
gh secret set SPARKLE_ED_PRIVATE_KEY < ~/Desktop/sparkle_private_key.txt

gh variable set SPARKLE_ED_PUBLIC_KEY --body "PASTE_THE_PUBLIC_KEY_HERE"
```

Then delete the working copies. The certificate and the Sparkle key stay in
your keychain; keep the `.p8` only in your password manager.

```sh
rm ~/Desktop/DeveloperID.p12 ~/Desktop/sparkle_private_key.txt ~/Downloads/AuthKey_*.p8
```

## Cutting a release

1. Make sure `master` is green in the **CI** workflow and contains everything
   you want to ship.
2. Tag and push. The tag is the version, prefixed with `v`:

   ```sh
   git checkout master && git pull
   git tag v2.0.0 && git push --tags
   ```

   Without a local checkout, push a branch named `release/v2.0.0` at the commit to
   release instead (GitHub's branch menu can create it). The workflow then creates
   the tag itself, and deletes the branch once the release is published.


3. Watch the **Release** workflow under the repository's **Actions** tab. It
   takes roughly ten to fifteen minutes, most of it waiting for Apple's notary
   service. It:
   1. checks that every secret and the variable are present;
   2. imports the certificate into a temporary keychain, which is deleted at
      the end of the run;
   3. runs the unit tests;
   4. checks that `SPARKLE_ED_PUBLIC_KEY` really is the public half of
      `SPARKLE_ED_PRIVATE_KEY`;
   5. builds the universal Release app, signs it with Developer ID and the
      hardened runtime, and packages `Origami-2.0.0.dmg`;
   6. notarizes the DMG and staples the ticket to it;
   7. generates `appcast.xml`, signed with the Sparkle key, with the release
      notes embedded in it;
   8. creates the GitHub Release with those notes, GitHub's list of merged
      pull requests under them, and both files.
4. Open the release, tidy the notes if you like, download the DMG
   and check it once on a real Mac:

   ```sh
   spctl --assess --type open --context context:primary-signature -v ~/Downloads/Origami-2.0.0.dmg
   # expected: accepted, source=Notarized Developer ID
   ```

Things worth knowing:

- **The release notes come from `CHANGELOG.md`.** Before tagging, rename the
  `## [Unreleased]` heading to `## [2.0.0] - <date>` (and start a new, empty
  Unreleased section). The workflow runs `scripts/release-notes.py 2.0.0`,
  which prints that section; if there is none it uses what is under
  Unreleased, and if that is empty too the run stops before anything is
  built. The notes are used twice: as the body of the GitHub Release, and,
  as HTML, in `appcast.xml`. The app's update banner shows the first few list
  items from the feed ("Origami 2.0.0 is available" and, after the update,
  "Updated to 2.0.0"), so put what matters most to users first and keep the
  first lines of each entry readable on their own. Try it with
  `python3 scripts/release-notes.py 2.0.0` and
  `open -a Origami --args -OrigamiPreviewUpdate available` (or `installed`,
  `ready`), which shows the banner with sample text.

- **The version comes from the tag**, not from `project.yml`. Keeping
  `MARKETING_VERSION` in `project.yml` in step is good manners for local
  builds, but the release does not depend on it.
- **The build number is the commit count** of the tagged commit. Sparkle
  compares build numbers, not version strings, so each release must be tagged
  on a commit with more history than the previous one. Tagging forward on
  `master` always satisfies that; rewriting history can break it.
- **How users get the update.** The app reads its feed from
  `https://github.com/ArioMoniri/Origami/releases/latest/download/appcast.xml`,
  which GitHub redirects to the `appcast.xml` of the newest release. Publishing
  the release is therefore what ships the update. Deleting a bad release, or
  marking it as a pre-release, withdraws it.
- **Pre-releases.** A tag with a suffix, such as `v2.1.0-beta.1`, is published
  as a GitHub pre-release. Pre-releases are not "latest", so existing users
  are not offered them.
- **Re-running.** If the workflow fails, fix the cause and re-run it from the
  Actions tab; if the release already exists, its files are replaced. To redo
  a tag from scratch, delete the release and the tag, then tag again:

  ```sh
  gh release delete v2.0.0 --yes
  git push --delete origin v2.0.0 && git tag -d v2.0.0
  ```

## Building a DMG on your own Mac

```sh
brew install xcodegen create-dmg
make dmg
```

With nothing else set, this gives an ad-hoc signed DMG in `build/` that is
good for looking at the layout, but Gatekeeper will not open it on another
Mac. For a real one, with the certificate from step 2 in your keychain:

```sh
export DEVELOPER_ID_IDENTITY="Developer ID Application: Your Name (ABCDE12345)"
export ASC_API_KEY_PATH=~/keys/AuthKey_XXXXXXXXXX.p8
export ASC_API_KEY_ID=XXXXXXXXXX
export ASC_API_ISSUER_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
export SPARKLE_ED_PUBLIC_KEY="the public key from step 4"
export BUILD_NUMBER="$(git rev-list --count HEAD)"
make dmg
```

`scripts/build-dmg.sh` documents every variable at the top of the file.

The DMG window background is drawn by `scripts/dmg/make-background.py`
(`make background`, needs `pip install Pillow`). Commit the two PNGs it
writes. If you change the window size or icon positions, change them in both
that script and `scripts/build-dmg.sh`.

The script also gives the `.dmg` file itself Origami's icon. Finder stores a
file's custom icon in extended attributes, which are not part of the file's
contents, so the icon is visible on the Mac that built it but not on a copy
downloaded from GitHub. What every user sees is the icon of the mounted
volume and the window background.

## Homebrew cask

`Casks/origami.rb` in this repository is the cask, and the repository itself
is the tap: users run `brew tap ariomoniri/origami https://github.com/ArioMoniri/Origami`
then `brew trust ariomoniri/origami` (current Homebrew) and `brew install --cask origami`.

After a release, set `version` in that file, and set `sha256` to the value
printed in the summary of the Release workflow run.

Because Origami updates itself, the cask declares `auto_updates true` and
only needs touching when you want new installs to start from a newer version.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `Missing secret` / `Missing variable` error in the first step | The named secret or variable is not set, or is set on an environment or organisation the workflow cannot see. Add it as a *repository* secret or variable. |
| `Certificate import failed` | `DEVELOPER_ID_P12_PASSWORD` is not the password of the `.p12`. |
| `No Developer ID identity` | The `.p12` has the certificate but not its private key (export it from **My Certificates**, with the key showing underneath), the certificate is a different kind (it must be *Developer ID Application*, not *Apple Development* or *Apple Distribution*), it belongs to a team other than `APPLE_TEAM_ID`, or it has expired or been revoked. |
| Notarization fails with HTTP 401 or 403 | Wrong `ASC_API_KEY_ID` or `ASC_API_ISSUER_ID`, a revoked key, or a new Apple Developer agreement waiting to be accepted at <https://developer.apple.com/account>. |
| Notarization status `Invalid` | The workflow prints Apple's log, which lists each offending file. The usual causes are a binary that was not signed with the hardened runtime and a secure timestamp. |
| `Sparkle key mismatch` | The variable is not the public half of the secret. The error prints the public key that matches; update the variable only if the *secret* is the key that earlier releases were signed with. |
| `create-dmg failed 3 times` | Finder scripting timed out on the runner. Re-run the job. |
| Users are not offered the update | The release is a draft or a pre-release, or its build number is not higher than the installed one. |

## Why not the Mac App Store

It is not possible to ship Origami there. The app would be rejected before a
reviewer ever saw it, for three independent reasons:

1. **The sandbox is mandatory, and checked at upload.** A developer who
   submitted an unsandboxed window manager in October 2025 got the validation
   error "App sandbox not enabled", and the accessibility entitlement they
   tried was refused as unsupported.
   <https://developer.apple.com/forums/thread/805556>
2. **A sandboxed app cannot move or resize other apps' windows.** Apple's
   Developer Technical Support was asked in November 2026 whether a sandboxed
   app can manage other apps' windows with the user's consent, whether an
   entitlement exists for it, and whether any supported architecture exists
   for the Mac App Store. The answers were that it is prevented, that there is
   no entitlement, and that there is no such architecture, with the
   recommendation to "distribute it directly, using Developer ID signing".
   <https://developer.apple.com/forums/thread/854711>
   Developers also report that inside the sandbox the Accessibility prompt
   never appears and the app cannot be added to the list by hand.
   <https://developer.apple.com/forums/thread/810677>
3. **Origami reads the trackpad through a private framework.** Raw multitouch
   data comes from `MultitouchSupport.framework`. App Review guideline 2.5.1
   allows public APIs only, and the framework does not work in the sandbox
   (the [OpenMultitouchSupport](https://github.com/Kyome22/OpenMultitouchSupport)
   README says so plainly). We have not found a rejection notice that names
   this framework, so where exactly it would fail is unconfirmed; the first two
   reasons already settle the question.

Window managers that are on the store, such as Magnet, are not using a trick.
They were first published before sandboxing became a requirement and are
exempt for that reason, which is not something a new app can obtain (same DTS
thread as reason 1).

The one sandbox-compatible route is to hand each move to Apple's Shortcuts
window actions. A developer who shipped a tiler that way measured about 0.6
seconds to place four windows, which is fine for one-shot tiling and far too
slow for a resize that follows your fingers.
<https://blakecrosley.com/blog/window-manager-mac-app-store-sandbox>

The honest costs of going direct:

- The Apple Developer Program fee is still due, for Developer ID and
  notarization.
- There is no store listing or store search; discovery is the README, the
  Homebrew cask and word of mouth.
- The app depends on a private framework. It has been stable for many years
  and notarization does not object to it (notarization looks for malware, not
  for private API use), but Apple can change it in any macOS release without
  notice.
- Apple is tightening the Accessibility permission that every window manager
  relies on (see the macOS 27.3 notes at
  <https://developer.apple.com/news/?id=oqng0zjk>). That affects all apps of
  this kind, however they are distributed.
