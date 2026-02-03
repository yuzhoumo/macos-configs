#!/usr/bin/env zsh
# Installation script for Homebrew packages
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

set -e # Exit if any command fails

# Trigger exit on interrupt
ctrlc() {
  printf "Exiting...\n"
  exit
}
trap ctrlc INT

# Ask for the administrator password upfront
sudo --validate

# Keep-alive: update existing `sudo` time stamp until `brew.sh` has finished
while true; do sudo --non-interactive true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Check to see if Homebrew is installed, and install it if it is not
command -v brew >/dev/null 2>&1 || /bin/bash -c \
  "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Add brew to path in case it isn't already
export PATH="/opt/homebrew/bin:$PATH"

# Pre-install tasks
brew analytics off

printf "Upgrading any already-installed formulae...\n"
brew upgrade

printf "Installing packages from Brewfile...\n"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
brew bundle --file="${SCRIPT_DIR}/../assets/files/Brewfile" --verbose

# Disable "Are you sure you want to open..." dialog on installed casks
printf "Disabling Gatekeeper quarantine on all installed applications...\n"
sudo xattr -dr com.apple.quarantine /Applications 2>/dev/null

printf "Cleanup brew...\n"
brew cleanup
