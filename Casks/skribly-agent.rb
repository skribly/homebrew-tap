cask "skribly-agent" do
  arch arm: "arm64", intel: "x64"

  version "1.3.0"
  sha256 arm:   "1cf42de610640c532e5bd8049564202774f089c21c73cd4e9c782987a9027834",
         intel: "4ef023f964015955df34a52fce10a1813dd7a73206d7aff95f5016bd756f1458"

  url "https://github.com/skribly/agent/releases/download/v#{version}/Skribly-#{version}-#{arch}-mac.zip"
  name "Skribly Agent"
  desc "Desktop IDE built around AI coding agents"
  homepage "https://agent.skribly.pl/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :monterey

  app "Skribly Agent.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/Skribly Agent.app"],
        writable_paths: ["{{appdir}}/Skribly Agent.app"]
  end

  zap trash: [
    "~/.local/bin/skribly",
    "~/.skribly/control.json",
    "~/Library/Application Support/Skribly Agent",
    "~/Library/Caches/pl.dawidolko.skribly.agent",
    "~/Library/HTTPStorages/pl.dawidolko.skribly.agent",
    "~/Library/Preferences/pl.dawidolko.skribly.agent.plist",
    "~/Library/Saved Application State/pl.dawidolko.skribly.agent.savedState",
  ]

  caveats <<~EOS
    Skribly Agent is not signed with an Apple Developer ID; it carries an ad-hoc signature.
    This cask removes the quarantine flag after install, so macOS opens it without the
    "could not verify" dialog. The app updates itself and checks the SHA-512 of every update.
  EOS
end
