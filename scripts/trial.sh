#!/usr/bin/env bash
# Installs one package of this tap from the checkout, checks it and uninstalls it. It runs on a throwaway macOS runner
# before a new version is published. `brew tap` clones the checkout, so a change that is not committed yet is committed
# here first, on the runner only. Usage: scripts/trial.sh <skribly-agent|agent-skills>, in the root of the checkout.
set -euo pipefail

name=${1:?which package}
export HOMEBREW_NO_AUTO_UPDATE=1
if ! git diff --quiet; then
  git -c user.name=trial -c user.email=trial@localhost commit --quiet --all --message "trial of $name"
fi
brew tap skribly/tap "$PWD"

case "$name" in
  skribly-agent)
    apps="${RUNNER_TEMP:?}/Applications"
    app="$apps/Skribly Agent.app"
    brew install --cask --appdir="$apps" skribly/tap/skribly-agent
    if xattr -r "$app" | grep -q com.apple.quarantine; then
      echo "::error::quarantine flag left"
      exit 1
    fi
    codesign --verify --deep --strict "$app"
    brew uninstall --cask skribly/tap/skribly-agent
    if [ -e "$app" ]; then
      echo "::error::the app is still there after the uninstall"
      exit 1
    fi
    ;;
  agent-skills)
    brew install --formula skribly/tap/agent-skills
    brew test skribly/tap/agent-skills
    brew uninstall --formula skribly/tap/agent-skills
    ;;
  *)
    echo "unknown package: $name" >&2
    exit 2
    ;;
esac
