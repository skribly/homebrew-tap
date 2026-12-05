cask "skribly-agent" do
  arch arm: "arm64", intel: "x64"

  version "1.2.0"
  sha256 arm:   "4ba84760abd392df9f5d58103b9ac006e3eb95c56d3c10770f7de401f0d9c0b5",
         intel: "513b433b8ca87fc20363daad14840e1461a2948dd0e695f9ded5515eed6dccd7"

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
