#!/usr/bin/env zsh
# Setup script for application shortcuts in macOS Dock
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

PROFILE="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROFILES_DIR="${SCRIPT_DIR}/../profiles"

if [[ -z "${PROFILE}" ]]; then
  printf "\x1b[31mError: No profile specified.\x1b[0m\n"
  exit 1
fi

# Read dock apps from common + profile dock.txt files
apps=()
for dock_file in "${PROFILES_DIR}/common/dock.txt" "${PROFILES_DIR}/${PROFILE}/dock.txt"; do
  if [[ -f "${dock_file}" ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      # Skip empty lines and comments
      [[ -z "$line" || "$line" == \#* ]] && continue
      apps+=("$line")
    done < "${dock_file}"
  fi
done

launchservices_path="/System/Library/Frameworks/CoreServices.framework"
launchservices_path+="/Versions/A/Frameworks/LaunchServices.framework"
launchservices_path+="/Versions/A/Support/lsregister"

printf "Parsing launchservices dump for application paths...\n"
path_dump=$( "${launchservices_path}" -dump | grep -o "/.*\.app" | \
  grep -v -E "Backups|Caches|TimeMachine|Temporary|/Volumes/" | uniq | sort )

# Remove all persistent icons from macOS Dock
defaults write com.apple.dock persistent-apps -array

for app_name in "${apps[@]}"; do
  # Adds an application to macOS Dock
  app_path=$(printf "${path_dump}" | grep "${app_name}.app" | head -n1)

  if open -Ra "${app_path}"; then
    defaults write com.apple.dock persistent-apps -array-add \
    "<dict>
      <key>tile-data</key>
      <dict>
        <key>file-data</key>
        <dict>
          <key>_CFURLString</key>
          <string>${app_path}</string>
          <key>_CFURLStringType</key>
          <integer>0</integer>
        </dict>
      </dict>
    </dict>"
    printf "Added to dock: %s\n" "${app_name}"
  else
    printf "ERROR: %s not found.\n" "${app_name}" 1>&2
  fi
done

killall Dock
