#!/usr/bin/env zsh
# Additional configs for macOS after package installation
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

# Trigger exit on interrupt
ctrlc() {
  printf "Exiting...\n"
  exit
}
trap ctrlc INT

PROFILE="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROFILES_DIR="${SCRIPT_DIR}/../profiles"
COMMON_DIR="${SCRIPT_DIR}/../common"

if [[ -z "${PROFILE}" ]]; then
  printf "\x1b[31mError: No profile specified.\x1b[0m\n"
  exit 1
fi

# Ask for the administrator password upfront
sudo --validate

# Keep-alive: update existing `sudo` time stamp until script has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Navigate to current directory
cd "$(dirname "${0}")" || exit

# Add brew to path in case it isn't already
export PATH="/opt/homebrew/bin:$PATH"

###############################################################################
# Personalization                                                             #
###############################################################################

user_picture="${COMMON_DIR}/images/profile.png"
user_wallpaper="${COMMON_DIR}/images/wallpaper.jpg"
ff_profiles_dir="${HOME}/Library/Application Support/Firefox/Profiles"

# Set desktop wallpaper
printf 'Setting desktop wallpaper...\n'
cp "${user_wallpaper}" "${HOME}"/Pictures/wallpaper.jpg
osascript -e "tell application \"Finder\" to set desktop picture to \
  \"${HOME}/Pictures/wallpaper.jpg\" as POSIX file"

# Set profile picture
# https://apple.stackexchange.com/questions/117530#367667
{
  printf 'Setting user profile picture...\n'
  cp "${user_picture}" "${HOME}/Pictures/profile.png"

  # Delete old profile picture
  dscl . delete "${HOME}" JPEGPhoto 2>/dev/null
  dscl . delete "${HOME}" Picture 2>/dev/null

  attrs="dsRecTypeStandard:Users 2 dsAttrTypeStandard:RecordName "
  attrs+="externalbinary:dsAttrTypeStandard:JPEGPhoto"
  mappings="0x0A 0x5C 0x3A 0x2C"
  tmpfile="dsimport.tmp"

  printf "%s %s \n%s:%s" "${mappings}" "${attrs}" "${USERNAME}" \
    "${HOME}/Pictures/profile.png" > "${tmpfile}"
  sudo /usr/bin/dsimport "${tmpfile}" /Local/Default M; rm "${tmpfile}"
}

# Set default browser to Firefox using native macOS approach
printf 'Setting default browser...\n'

# First, ensure Firefox is registered as a browser by opening it briefly
open -a "Firefox" --background 2>/dev/null && sleep 2

# Use swift to set default browser natively
/usr/bin/swift - <<'SWIFT_EOF'
import Foundation
import CoreServices
import UniformTypeIdentifiers

// Set Firefox as default browser for http and https
let firefoxBundleID = "org.mozilla.firefox" as CFString

LSSetDefaultHandlerForURLScheme("http" as CFString, firefoxBundleID)
LSSetDefaultHandlerForURLScheme("https" as CFString, firefoxBundleID)
LSSetDefaultRoleHandlerForContentType(UTType.html.identifier as CFString, .viewer, firefoxBundleID)

print("Default browser set to Firefox")
SWIFT_EOF

# Set Finder sidebar favorites using native LSSharedFileList API
# Compiles a small Objective-C tool on-the-fly
printf 'Setting favorites in Finder sidebar...\n'

sidebar_tool="${COMMON_DIR}/bin/sidebar"

# Configure sidebar favorites
"${sidebar_tool}" remove Documents
"${sidebar_tool}" add home "file://${HOME}"
"${sidebar_tool}" add Desktop "file://${HOME}/Desktop"
"${sidebar_tool}" add Downloads "file://${HOME}/Downloads"
"${sidebar_tool}" add Applications file:///Applications
"${sidebar_tool}" add AirDrop nwnode://domain-AirDrop

# Cleanup
printf 'Finder sidebar configured.\n'

# Copy Firefox user.js to all default profiles (check profile-specific first, then common)
printf "Setting user.js file for default Firefox profiles...\n"
user_js=""
if [[ -f "${PROFILES_DIR}/${PROFILE}/user.js" ]]; then
  user_js="${PROFILES_DIR}/${PROFILE}/user.js"
elif [[ -f "${PROFILES_DIR}/common/user.js" ]]; then
  user_js="${PROFILES_DIR}/common/user.js"
fi

if [[ -n "${user_js}" ]]; then
  for profile in "${ff_profiles_dir}"/*default*; do
    if [[ -d "${profile}" ]]; then
      cp "${user_js}" "${profile}/"
      printf "Found profile: %s\n" "${profile}"
    fi
  done
fi
