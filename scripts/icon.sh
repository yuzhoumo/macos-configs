#!/usr/bin/env zsh
# Set application icons to match Big Sur style
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

PROFILE="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROFILES_DIR="${SCRIPT_DIR}/../profiles"

if [[ -z "${PROFILE}" ]]; then
  printf "\x1b[31mError: No profile specified.\x1b[0m\n"
  exit 1
fi

# Read app icons from common + profile icons.txt files
apps=()
for icons_file in "${PROFILES_DIR}/common/icons.txt" "${PROFILES_DIR}/${PROFILE}/icons.txt"; do
  if [[ -f "${icons_file}" ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      # Skip empty lines and comments
      [[ -z "$line" || "$line" == \#* ]] && continue
      apps+=("$line")
    done < "${icons_file}"
  fi
done

# Ask for the administrator password upfront
sudo --validate

# Keep-alive: update existing `sudo` time stamp until script has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

icon_dir="${SCRIPT_DIR}/../common/icons"
for app_name in "${apps[@]}"; do
  printf "Setting app icon: %s\n" "${app_name}"

  # Get name of icon to replace and add .icns extension if it does not have one
  app_info="/Applications/${app_name}.app/Contents/Info"
  icon_name=$( defaults read "${app_info}" CFBundleIconFile 2>/dev/null )
  
  if [[ -z "${icon_name}" ]]; then
    printf "SKIP: %s not found or missing icon info.\n" "${app_name}"
    continue
  fi
  
  [[ "${icon_name: -5}" != ".icns" ]] && icon_name+=".icns"

  # Overwrite with preferred icon, and touch file to update icon db
  if [[ -f "${icon_dir}/${app_name}.icns" ]]; then
    sudo cp "${icon_dir}/${app_name}.icns" \
      "/Applications/${app_name}.app/Contents/Resources/${icon_name}" && \
      sudo touch "/Applications/${app_name}.app"
  else
    printf "SKIP: Icon file not found for %s\n" "${app_name}"
  fi
done
