# Skribly Homebrew tap

Homebrew cask for [Skribly Agent](https://agent.skribly.pl/), a desktop IDE built around AI coding agents
(source: [skribly/agent](https://github.com/skribly/agent), MIT).

```bash
brew install --cask skribly/tap/skribly-agent
```

## Why this opens without a warning

Skribly Agent is a free open-source project and is not signed with an Apple Developer ID (that costs money);
the app carries an ad-hoc signature only. A browser download gets the `com.apple.quarantine` flag, and macOS then
says it "could not verify" the app. This cask removes that flag after install (`postflight_steps` in
[`Casks/skribly-agent.rb`](Casks/skribly-agent.rb)), so the first start shows no dialog. The download is checked
against the SHA-256 in the cask, which comes from the release's `SHA256SUMS.txt`.

The app updates itself (`auto_updates true`); `brew upgrade --cask --greedy skribly-agent` also works.

## Uninstall

```bash
brew uninstall --cask skribly-agent          # the app
brew uninstall --zap --cask skribly-agent    # the app and its data in ~/Library
```

## How the cask stays current

`.github/workflows/bump.yml` runs every 6 hours and by hand (`gh workflow run bump.yml -R skribly/homebrew-tap`):
`node scripts/bump.mjs` reads the latest full release of `skribly/agent`, takes both macOS zip hashes from its
`SHA256SUMS.txt`, commits the new version, and a macOS job installs the cask into a temporary folder, checks that no
quarantine flag is left and the signature verifies, and uninstalls it.

Windows: [skribly/scoop-bucket](https://github.com/skribly/scoop-bucket). Linux and the one-line installers:
[agent.skribly.pl](https://agent.skribly.pl/download/).
