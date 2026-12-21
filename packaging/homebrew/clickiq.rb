# Homebrew cask template, filled at release: the Release workflow sets `version`
# and `sha256` (the SHA-256 of ClickIQ-macOS.dmg as listed in SHA256SUMS) and
# attaches the filled clickiq.rb to the release. The zero placeholder below
# never matches a real download, so an unfilled cask fails closed.
cask "clickiq" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/nikrai007/clickiq/releases/download/v#{version}/ClickIQ-macOS.dmg",
      verified: "github.com/nikrai007/clickiq/"
  name "ClickIQ"
  desc "Open-source voice and screen agent that clicks and types in your apps"
  homepage "https://clickiq.run/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "ClickIQ.app"

  zap trash: [
    "~/.config/clickiq",
    "~/.clickiq",
    "~/Library/Application Support/ClickIQ",
    "~/Library/Logs/ClickIQ",
    "~/Library/Preferences/ai.clickiq.app.plist",
  ]

  caveats <<~EOS
    ClickIQ is not notarized yet. The first time you open it, macOS blocks it:
    open System Settings > Privacy & Security and click Open Anyway.
  EOS
end
