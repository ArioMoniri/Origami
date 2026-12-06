# Homebrew cask for Origami, served from this repository as a tap:
#
#   brew tap ariomoniri/origami https://github.com/ArioMoniri/Origami
#   brew trust ariomoniri/origami      (current Homebrew only)
#   brew install --cask origami
#
# After a release, set `version` and `sha256` (the SHA-256 is printed in the
# summary of the Release workflow run).

cask "origami" do
  version "2.1.1"
  sha256 "48eb000930ef2f046cd953de15a77e4b281f729bcd9cd5ad1d89e3e260ec1dfa"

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
  depends_on macos: ">= :monterey"

  app "Origami.app"

  uninstall quit: "com.ariomoniri.Origami"

  zap trash: [
    "~/Library/Caches/com.ariomoniri.Origami",
    "~/Library/HTTPStorages/com.ariomoniri.Origami",
    "~/Library/LaunchAgents/com.ariomoniri.Origami.login.plist",
    "~/Library/Preferences/com.ariomoniri.Origami.plist",
  ]
end
