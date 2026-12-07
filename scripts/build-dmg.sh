#!/usr/bin/env bash
#
# Build Origami (Release, universal) and package it as a designed DMG.
#
#   scripts/build-dmg.sh
#
# With no environment set this produces an ad-hoc signed, un-notarized DMG in
# build/, which is enough to check the layout locally. Signing and
# notarization switch on when their credentials are present:
#
#   DEVELOPER_ID_IDENTITY   Signing identity, e.g.
#                           "Developer ID Application: Jane Doe (ABCDE12345)"
#                           or the certificate's SHA-1 hash. Unset: ad-hoc.
#   SIGNING_KEYCHAIN        Keychain that holds the identity (optional; CI).
#   ASC_API_KEY_PATH        Path to the App Store Connect API key (.p8).
#   ASC_API_KEY_ID          Its key ID.
#   ASC_API_ISSUER_ID       Its issuer ID. All three present: notarize + staple.
#
#   VERSION                 Marketing version (default: from project.yml).
#   BUILD_NUMBER            CFBundleVersion; must increase every release.
#   SPARKLE_ED_PUBLIC_KEY   Sparkle EdDSA public key baked into Info.plist.
#   APPCAST_URL             Sparkle update feed baked into Info.plist, e.g.
#                           https://github.com/OWNER/REPO/releases/latest/download/appcast.xml
#                           The app checks for updates only when both this
#                           and SPARKLE_ED_PUBLIC_KEY are set.
#
#   REQUIRE_SIGNING=1       Fail instead of falling back to ad-hoc signing.
#   REQUIRE_NOTARIZATION=1  Fail instead of skipping notarization.
#   SKIP_BUILD=1            Reuse the app from a previous run.
#
# Needs: Xcode, xcodegen and create-dmg (brew install xcodegen create-dmg).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

APP_NAME="Origami"
SCHEME="Origami"
BUILD_DIR="$ROOT/build"
DERIVED_DATA="$BUILD_DIR/DerivedData"
APP_PATH="$DERIVED_DATA/Build/Products/Release/$APP_NAME.app"
STAGING_DIR="$BUILD_DIR/dmg-root"
DMG_ASSETS="$ROOT/scripts/dmg"
ENTITLEMENTS="$ROOT/Origami/Resources/Origami.entitlements"

# Window layout, in points. Must match scripts/dmg/make-background.py.
# The window is 28 pt taller than the picture: that is the title bar.
WINDOW_WIDTH=680
WINDOW_HEIGHT=448
ICON_SIZE=128
APP_ICON_X=180
APP_ICON_Y=232
APPLICATIONS_X=500
APPLICATIONS_Y=232

IDENTITY="${DEVELOPER_ID_IDENTITY:-}"
REQUIRE_SIGNING="${REQUIRE_SIGNING:-0}"
REQUIRE_NOTARIZATION="${REQUIRE_NOTARIZATION:-0}"

log()  { printf '\n==> %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "'$1' not found. $2"
}

# --------------------------------------------------------------------------
# Preflight
# --------------------------------------------------------------------------

[[ "$(uname -s)" == "Darwin" ]] || die "this script needs macOS (Xcode, hdiutil, Finder)."

need xcodebuild "Install Xcode and run: sudo xcode-select -s /Applications/Xcode.app"
need create-dmg "Install it with: brew install create-dmg"

if [[ -z "$IDENTITY" ]]; then
  [[ "$REQUIRE_SIGNING" != "1" ]] \
    || die "DEVELOPER_ID_IDENTITY is not set and REQUIRE_SIGNING=1. Refusing to make an unsigned DMG."
  warn "DEVELOPER_ID_IDENTITY is not set: the app will be ad-hoc signed. Fine for a local look, not for distribution."
fi

NOTARIZE=0
if [[ -n "${ASC_API_KEY_PATH:-}" && -n "${ASC_API_KEY_ID:-}" && -n "${ASC_API_ISSUER_ID:-}" ]]; then
  [[ -f "$ASC_API_KEY_PATH" ]] || die "ASC_API_KEY_PATH does not point to a file."
  [[ -n "$IDENTITY" ]] || die "notarization needs a Developer ID signature: set DEVELOPER_ID_IDENTITY."
  NOTARIZE=1
elif [[ "$REQUIRE_NOTARIZATION" == "1" ]]; then
  for name in ASC_API_KEY_PATH ASC_API_KEY_ID ASC_API_ISSUER_ID; do
    [[ -n "${!name:-}" ]] || die "$name is not set and REQUIRE_NOTARIZATION=1. Refusing to make an un-notarized DMG."
  done
else
  warn "ASC_API_KEY_PATH / ASC_API_KEY_ID / ASC_API_ISSUER_ID are not all set: skipping notarization."
fi

VERSION="${VERSION:-$(sed -n 's/^ *MARKETING_VERSION: *"\{0,1\}\([^"]*\)"\{0,1\} *$/\1/p' project.yml | head -n 1)}"
[[ -n "$VERSION" ]] || die "could not determine the version; set VERSION."
BUILD_NUMBER="${BUILD_NUMBER:-}"

DMG_PATH="$BUILD_DIR/$APP_NAME-$VERSION.dmg"

# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------

if [[ "${SKIP_BUILD:-0}" == "1" ]]; then
  log "Skipping build (SKIP_BUILD=1)"
else
  if [[ ! -d "$APP_NAME.xcodeproj" || project.yml -nt "$APP_NAME.xcodeproj/project.pbxproj" ]]; then
    need xcodegen "Install it with: brew install xcodegen"
    log "Generating $APP_NAME.xcodeproj"
    xcodegen generate
  fi

  log "Building $APP_NAME $VERSION (Release, universal)"
  build_settings=("MARKETING_VERSION=$VERSION")
  [[ -z "$BUILD_NUMBER" ]] || build_settings+=("CURRENT_PROJECT_VERSION=$BUILD_NUMBER")
  [[ -z "${SPARKLE_ED_PUBLIC_KEY:-}" ]] || build_settings+=("ORIGAMI_SPARKLE_PUBLIC_KEY=$SPARKLE_ED_PUBLIC_KEY")
  [[ -z "${APPCAST_URL:-}" ]] || build_settings+=("ORIGAMI_APPCAST_URL=$APPCAST_URL")
  # An ad-hoc signed app has no Team ID, so under the hardened runtime library
  # validation would refuse to load the embedded Sparkle framework. Unsigned
  # local builds therefore drop the hardened runtime; Developer ID builds keep
  # it (and get it again, explicitly, when re-signed below).
  [[ -n "$IDENTITY" ]] || build_settings+=("ENABLE_HARDENED_RUNTIME=NO")

  xcodebuild \
    -project "$APP_NAME.xcodeproj" \
    -scheme "$SCHEME" \
    -configuration Release \
    -destination "generic/platform=macOS" \
    -derivedDataPath "$DERIVED_DATA" \
    build \
    "${build_settings[@]}"
fi

[[ -d "$APP_PATH" ]] || die "build product not found at $APP_PATH"

EXECUTABLE="$APP_PATH/Contents/MacOS/$APP_NAME"
ARCHS="$(lipo -archs "$EXECUTABLE")"
note "architectures: $ARCHS"
[[ "$ARCHS" == *arm64* && "$ARCHS" == *x86_64* ]] \
  || warn "the app is not universal (found: $ARCHS)."

# --------------------------------------------------------------------------
# Sign with Developer ID
# --------------------------------------------------------------------------

sign() {
  local args=(--force --sign "$IDENTITY" --timestamp)
  [[ -z "${SIGNING_KEYCHAIN:-}" ]] || args+=(--keychain "$SIGNING_KEYCHAIN")
  codesign "${args[@]}" "$@"
}

if [[ -n "$IDENTITY" ]]; then
  log "Signing with Developer ID"

  # Sparkle ships helper executables inside its framework. Sign them one by
  # one, innermost first, as Sparkle's documentation prescribes; --deep is
  # wrong here because Downloader.xpc carries its own entitlements.
  SPARKLE="$APP_PATH/Contents/Frameworks/Sparkle.framework"
  if [[ -d "$SPARKLE" ]]; then
    SPARKLE_VERSION_DIR="$SPARKLE/Versions/$(readlink "$SPARKLE/Versions/Current")"
    if [[ -d "$SPARKLE_VERSION_DIR/XPCServices/Installer.xpc" ]]; then
      sign --options runtime "$SPARKLE_VERSION_DIR/XPCServices/Installer.xpc"
    fi
    if [[ -d "$SPARKLE_VERSION_DIR/XPCServices/Downloader.xpc" ]]; then
      sign --options runtime --preserve-metadata=entitlements \
        "$SPARKLE_VERSION_DIR/XPCServices/Downloader.xpc"
    fi
    sign --options runtime "$SPARKLE_VERSION_DIR/Autoupdate"
    sign --options runtime "$SPARKLE_VERSION_DIR/Updater.app"
    sign --options runtime "$SPARKLE"
  else
    warn "Sparkle.framework is not embedded in the app."
  fi

  # Anything else embedded (there is nothing today, but keep it correct).
  if [[ -d "$APP_PATH/Contents/Frameworks" ]]; then
    while IFS= read -r -d '' item; do
      [[ "$item" == "$SPARKLE" ]] || sign --options runtime "$item"
    done < <(find "$APP_PATH/Contents/Frameworks" -mindepth 1 -maxdepth 1 \
               \( -name '*.framework' -o -name '*.dylib' \) -print0)
  fi

  sign --options runtime --entitlements "$ENTITLEMENTS" "$APP_PATH"

  codesign --verify --deep --strict --verbose=2 "$APP_PATH"
  if codesign --display --entitlements - --xml "$APP_PATH" 2>/dev/null | grep -q "get-task-allow"; then
    die "the signed app carries get-task-allow; notarization would reject it."
  fi
fi

# --------------------------------------------------------------------------
# DMG contents and artwork
# --------------------------------------------------------------------------

log "Preparing DMG contents"
rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"
ditto "$APP_PATH" "$STAGING_DIR/$APP_NAME.app"

# Volume icon: the app's own icon. actool writes AppIcon.icns into the bundle;
# fall back to building one from the asset catalog's PNGs.
VOLUME_ICON="$APP_PATH/Contents/Resources/AppIcon.icns"
if [[ ! -f "$VOLUME_ICON" ]]; then
  note "AppIcon.icns not in the bundle; building one from the asset catalog"
  ICONSET_SRC="$ROOT/Origami/Resources/Assets.xcassets/AppIcon.appiconset"
  ICONSET="$BUILD_DIR/AppIcon.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  sips -z 16 16     "$ICONSET_SRC/16x16.png"     --out "$ICONSET/icon_16x16.png"      >/dev/null
  sips -z 32 32     "$ICONSET_SRC/32x32.png"     --out "$ICONSET/icon_16x16@2x.png"   >/dev/null
  sips -z 32 32     "$ICONSET_SRC/32x32.png"     --out "$ICONSET/icon_32x32.png"      >/dev/null
  sips -z 64 64     "$ICONSET_SRC/64x64.png"     --out "$ICONSET/icon_32x32@2x.png"   >/dev/null
  sips -z 128 128   "$ICONSET_SRC/128x128.png"   --out "$ICONSET/icon_128x128.png"    >/dev/null
  sips -z 256 256   "$ICONSET_SRC/256x256.png"   --out "$ICONSET/icon_128x128@2x.png" >/dev/null
  sips -z 256 256   "$ICONSET_SRC/256x256.png"   --out "$ICONSET/icon_256x256.png"    >/dev/null
  sips -z 512 512   "$ICONSET_SRC/512x512.png"   --out "$ICONSET/icon_256x256@2x.png" >/dev/null
  sips -z 512 512   "$ICONSET_SRC/512x512.png"   --out "$ICONSET/icon_512x512.png"    >/dev/null
  sips -z 1024 1024 "$ICONSET_SRC/1024x1024.png" --out "$ICONSET/icon_512x512@2x.png" >/dev/null
  VOLUME_ICON="$BUILD_DIR/$APP_NAME.icns"
  iconutil --convert icns --output "$VOLUME_ICON" "$ICONSET"
fi

# Finder only draws a sharp Retina background from one TIFF that holds both
# the 1x and the 2x representation.
BACKGROUND="$DMG_ASSETS/background.tiff"
[[ -f "$DMG_ASSETS/background.png" && -f "$DMG_ASSETS/background@2x.png" ]] \
  || die "missing $DMG_ASSETS/background.png or background@2x.png (run scripts/dmg/make-background.py)."
tiffutil -cathidpicheck \
  "$DMG_ASSETS/background.png" "$DMG_ASSETS/background@2x.png" \
  -out "$BACKGROUND"

# --------------------------------------------------------------------------
# Create the DMG
# --------------------------------------------------------------------------

log "Creating $(basename "$DMG_PATH")"

# create-dmg lays the window out by scripting Finder, which sometimes fails
# with "Can't get disk" on a busy or freshly booted machine. Retry.
attempt=1
max_attempts=3
until
  rm -f "$DMG_PATH" "$BUILD_DIR"/rw.*.dmg
  create-dmg \
    --volname "$APP_NAME" \
    --volicon "$VOLUME_ICON" \
    --background "$BACKGROUND" \
    --window-pos 200 120 \
    --window-size "$WINDOW_WIDTH" "$WINDOW_HEIGHT" \
    --icon-size "$ICON_SIZE" \
    --text-size 13 \
    --icon "$APP_NAME.app" "$APP_ICON_X" "$APP_ICON_Y" \
    --hide-extension "$APP_NAME.app" \
    --app-drop-link "$APPLICATIONS_X" "$APPLICATIONS_Y" \
    --no-internet-enable \
    "$DMG_PATH" \
    "$STAGING_DIR"
do
  if (( attempt >= max_attempts )); then
    die "create-dmg failed $max_attempts times."
  fi
  warn "create-dmg failed (attempt $attempt of $max_attempts); retrying."
  attempt=$(( attempt + 1 ))
  # Detach anything a failed attempt left mounted.
  for volume in /Volumes/dmg.*; do
    if [[ -d "$volume" ]]; then
      hdiutil detach "$volume" -force >/dev/null 2>&1 || true
    fi
  done
  sleep 5
done

[[ -f "$DMG_PATH" ]] || die "create-dmg did not produce $DMG_PATH"

if [[ -n "$IDENTITY" ]]; then
  log "Signing the DMG"
  sign "$DMG_PATH"
  codesign --verify --verbose=2 "$DMG_PATH"
fi

# --------------------------------------------------------------------------
# Notarize and staple
# --------------------------------------------------------------------------

if [[ "$NOTARIZE" == "1" ]]; then
  log "Submitting to the Apple notary service (this usually takes a few minutes)"
  NOTARY_RESULT="$BUILD_DIR/notarization.json"
  notary_auth=(--key "$ASC_API_KEY_PATH" --key-id "$ASC_API_KEY_ID" --issuer "$ASC_API_ISSUER_ID")

  # notarytool can exit 0 for a rejected submission, so read the status.
  xcrun notarytool submit "$DMG_PATH" "${notary_auth[@]}" \
    --wait --timeout 45m --output-format json > "$NOTARY_RESULT" || true

  SUBMISSION_ID="$(plutil -extract id raw -o - "$NOTARY_RESULT" 2>/dev/null || true)"
  STATUS="$(plutil -extract status raw -o - "$NOTARY_RESULT" 2>/dev/null || true)"
  note "submission: ${SUBMISSION_ID:-unknown}  status: ${STATUS:-unknown}"

  if [[ "$STATUS" != "Accepted" ]]; then
    if [[ -n "$SUBMISSION_ID" ]]; then
      xcrun notarytool log "$SUBMISSION_ID" "${notary_auth[@]}" >&2 || true
    else
      cat "$NOTARY_RESULT" >&2 || true
    fi
    die "notarization did not succeed (status: ${STATUS:-no response}). If the log is empty, check that the API key is valid and that the latest Apple Developer agreement has been accepted."
  fi

  log "Stapling the notarization ticket"
  xcrun stapler staple "$DMG_PATH"
  xcrun stapler validate "$DMG_PATH"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG_PATH"
fi

# --------------------------------------------------------------------------
# Custom icon on the .dmg file itself
# --------------------------------------------------------------------------
#
# Done last because nothing may rewrite the DMG after stapling. The icon is
# stored in the file's resource fork and Finder info (extended attributes),
# not in the image data, so the signature and the stapled ticket are
# untouched. Extended attributes do not survive an HTTP download: the icon
# shows on this Mac and on copies made by Finder/AirDrop/zip, but a DMG
# downloaded from GitHub gets the generic icon. The mounted volume's icon
# (--volicon above) is what downloaders see.

log "Setting the DMG file's icon"
if xcrun swift "$DMG_ASSETS/set-file-icon.swift" "$VOLUME_ICON" "$DMG_PATH"; then
  if [[ -n "$IDENTITY" ]] && ! codesign --verify "$DMG_PATH" 2>/dev/null; then
    warn "the custom file icon upset the DMG signature; removing the icon."
    xattr -d com.apple.ResourceFork "$DMG_PATH" 2>/dev/null || true
    xattr -d com.apple.FinderInfo "$DMG_PATH" 2>/dev/null || true
    codesign --verify --verbose=2 "$DMG_PATH"
  fi
else
  warn "could not set the DMG file icon (cosmetic only)."
fi

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------

SHA256="$(shasum -a 256 "$DMG_PATH" | awk '{print $1}')"

log "Done"
note "dmg:       $DMG_PATH"
note "sha256:    $SHA256"
note "signed:    $([[ -n "$IDENTITY" ]] && echo "Developer ID" || echo "ad-hoc (not for distribution)")"
note "notarized: $([[ "$NOTARIZE" == "1" ]] && echo yes || echo no)"

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "dmg_path=$DMG_PATH"
    echo "dmg_name=$(basename "$DMG_PATH")"
    echo "sha256=$SHA256"
  } >> "$GITHUB_OUTPUT"
fi
