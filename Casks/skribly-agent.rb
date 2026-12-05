cask "skribly-agent" do
  arch arm: "arm64", intel: "x64"

  version "1.1.0"
  sha256 arm:   "ab38c16217990752d6bc6f3b16bfc10fb121c4636df5e2d9119ffeb3d0115001",
         intel: "f11b1aa142b20a7992d2c9583559b08f6cd04063fdc9483f0168f30129b5818a"

  url "https://github.com/skribly/agent/releases/download/v#{version}/Skribly-#{version}-#{arch}-mac.zip",
      verified: "github.com/skribly/agent/"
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
