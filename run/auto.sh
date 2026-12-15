#!/usr/bin/env zsh
# Run automated setup scripts
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

PROFILE="$1"

if [[ -z "${PROFILE}" ]]; then
  printf "\x1b[31mError: No profile specified.\x1b[0m\n"
  exit 1
fi

# Launch brew automation
printf "\n\x1b[33m### Install packages from Homebrew\x1b[0m\n\n"
../scripts/brew.sh "${PROFILE}"

# Launch font automation
printf "\n\x1b[33m### Install fonts\x1b[0m\n\n"
../scripts/font.sh

# Launch system settings automation
printf "\n\x1b[33m### Apply automated system settings\x1b[0m\n\n"
../scripts/macos.sh "${PROFILE}"

# Launch icon automation
printf "\n\x1b[33m### Set application icons\x1b[0m\n\n"
../scripts/icon.sh "${PROFILE}"

# Launch dock automation
printf "\n\x1b[33m### Set macOS dock\x1b[0m\n\n"
../scripts/dock.sh "${PROFILE}"

# Launch dotfiles automation
printf "\n\x1b[33m### Install dotfiles\x1b[0m\n\n"
../scripts/dot.sh

# Launch post-install automation
printf "\n\x1b[33m### Set various post-install tweaks\x1b[0m\n\n"
../scripts/post.sh "${PROFILE}"

printf "\n\x1b[32mDone with automated setup.\x1b[0m\n\n"
