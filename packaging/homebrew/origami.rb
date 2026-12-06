# Homebrew cask template for Origami.
#
# Copy this file to Casks/origami.rb in a tap repository (for example
# ArioMoniri/homebrew-tap), then for each version you want new installs to
# start from, set `version` and `sha256`. The SHA-256 of the DMG is printed in
# the summary of the Release workflow run; or run:
#
#   shasum -a 256 Origami-<version>.dmg
#
# Install with:  brew install --cask ariomoniri/tap/origami

cask "origami" do
  version "2.0.0"
  sha256 "REPLACE_WITH_THE_SHA256_OF_THE_DMG"

  url "https://github.com/ArioMoniri/Origami/releases/download/v#{version}/Origami-#{version}.dmg"
  name "Origami"
  desc "Pinch on the trackpad to resize any window"
  homepage "https://github.com/ArioMoniri/Origami"

  livecheck do
    url :url
    strategy :github_latest
  end

  # Origami updates itself with Sparkle.
  auto_updates true
  depends_on macos: ">= :ventura"

  app "Origami.app"

  uninstall quit: "com.ariomoniri.Origami"

  zap trash: [
    "~/Library/Caches/com.ariomoniri.Origami",
    "~/Library/HTTPStorages/com.ariomoniri.Origami",
    "~/Library/Preferences/com.ariomoniri.Origami.plist",
  ]
end
