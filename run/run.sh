#!/usr/bin/env zsh
# Interactive setup script for macOS
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

# Navigate to current directory
cd "$(dirname "${0}")" || exit

PROFILE="$1"
PROFILES_DIR="../profiles"

# Validate profile argument
if [[ -z "${PROFILE}" ]]; then
  printf "\n\x1b[31mError: No profile specified.\x1b[0m\n"
  printf "Usage: ./run.sh <profile>\n\n"
  printf "Available profiles:\n"
  for p in "${PROFILES_DIR}"/*; do
    [[ -d "$p" && "$(basename "$p")" != "common" ]] && printf "  - %s\n" "$(basename "$p")"
  done
  printf "\n"
  exit 1
fi

if [[ ! -d "${PROFILES_DIR}/${PROFILE}" || "${PROFILE}" == "common" ]]; then
  printf "\n\x1b[31mError: Profile '%s' not found.\x1b[0m\n" "${PROFILE}"
  printf "Available profiles:\n"
  for p in "${PROFILES_DIR}"/*; do
    [[ -d "$p" && "$(basename "$p")" != "common" ]] && printf "  - %s\n" "$(basename "$p")"
  done
  printf "\n"
  exit 1
fi

printf "\n\x1b[33mWelcome to Joe's interactive setup script for macOS!\x1b[0m\n\n"
printf "Profile: \x1b[36m%s\x1b[0m\n\n" "${PROFILE}"
printf "This script will guide you through manual setup steps and launch\n"
printf "automated configurations for system settings and personalization.\n"
printf "\nPress ENTER to continue to automated setup..." && read

# Run all automated configurations
printf "\nLaunching automated setup...\n"
./auto.sh "${PROFILE}"

# Set volume to 50% and alert user
osascript -e 'set volume output volume 50' && say "Automated setup complete."

# Run interactive guide for manually configured settings
printf "\nPress ENTER to continue to manual setup..." && read
./manual.sh

printf "\n\x1b[32mSetup complete. Please restart your computer.\x1b[0m\n\n"
