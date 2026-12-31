# Skribly Homebrew tap

Two packages:

- [Skribly Agent](https://agent.skribly.pl/), a desktop IDE built around AI coding agents
  (source: [skribly/agent](https://github.com/skribly/agent), MIT);
- [agent-skills](https://skills.skribly.pl/), portable skills for AI coding agents with one installer
  (source: [skribly/agent-skills](https://github.com/skribly/agent-skills), MIT). It needs only Node, which Homebrew
  installs with it.

```bash
brew install --cask skribly/tap/skribly-agent
brew install skribly/tap/agent-skills
```

`agent-skills install --target all` puts the skills where your agents look for them. After
`brew upgrade agent-skills`, `agent-skills sync` refreshes the ones they already have.

## Why Skribly Agent opens without a warning

Skribly Agent is a free open-source project and is not signed with an Apple Developer ID (that costs money);
the app carries an ad-hoc signature only. A browser download gets the `com.apple.quarantine` flag, and macOS then
says it "could not verify" the app. This cask removes that flag after install (`postflight_steps` in
[`Casks/skribly-agent.rb`](Casks/skribly-agent.rb)), so the first start shows no dialog. The download is checked
against the SHA-256 in the cask, which comes from the release's `SHA256SUMS.txt`.

The app updates itself (`auto_updates true`); `brew upgrade --cask --greedy skribly-agent` also works.

## Uninstall

```bash
brew uninstall --cask skribly-agent          # the app
brew uninstall --zap --cask skribly-agent    # the app, its data in ~/Library and the command ~/.local/bin/skribly
agent-skills uninstall --target all          # the skills your agents have, before the next line
brew uninstall agent-skills
```

`--zap` leaves the rest of `~/.skribly` where it is on purpose: `~/.skribly/worktrees` can hold work of yours that is
not pushed yet, and other Skribly tools keep their files there too. Look inside before you delete it.

## How the packages stay current

`.github/workflows/bump.yml` looks for a new release of both packages every 6 hours, and by hand
(`gh workflow run bump.yml -R skribly/homebrew-tap -f package=agent-skills`). `package.yml` does the work for one
package, and nothing reaches people before it was tried:

1. **look**: `node scripts/bump.mjs <package>` reads the latest full release. The hashes of the app come from its
   `SHA256SUMS.txt`, the hash of agent-skills is counted from the archive of the tag.
2. **trial**: only when there is a new version, once a week and by hand. A macOS job writes the new version in its own
   checkout and runs `scripts/trial.sh`: install, check (no quarantine flag and a valid signature for the app,
   `brew test` for agent-skills), uninstall.
3. **publish**: writes the same version on `main`, and only when the file is byte for byte the one that passed.
4. **verdict**: red when the trial failed. When GitHub had no macOS runner to give, it is a warning and the next run
   tries again.

The scripts have tests without a network: `node --test`.

Windows: [skribly/scoop-bucket](https://github.com/skribly/scoop-bucket). Linux and the one-line installers:
[agent.skribly.pl](https://agent.skribly.pl/download/).
