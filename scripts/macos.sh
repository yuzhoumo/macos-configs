#!/usr/bin/env zsh
# Configuration script for macOS (Updated for macOS Tahoe 26.x)
# Original Author: Yuzhou "Joe" Mo (@yuzhoumo)
# Updated: February 2026
# License: GNU GPLv3
# 2026-02-02: Updated for macOS 26.2 Tahoe

PROFILE="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROFILES_DIR="${SCRIPT_DIR}/../profiles"

if [[ -z "${PROFILE}" ]]; then
  printf "\x1b[31mError: No profile specified.\x1b[0m\n"
  exit 1
fi

# Load profile config
source "${PROFILES_DIR}/${PROFILE}/config.sh"

# Close any open System Settings panes, to prevent them from overriding
# settings we're about to change
osascript -e 'tell application "System Settings" to quit' 2>/dev/null

# Ask for the administrator password upfront
sudo --validate

# Keep-alive: update existing `sudo` time stamp until script has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
printf "Configuring system settings for profile: %s\n" "${PROFILE}"

###############################################################################
# Privacy & Security                                                          #
###############################################################################

# Limit ad tracking
defaults write com.apple.AdLib forceLimitAdTracking -bool true
defaults write com.apple.AdLib personalizedAdsMigrated -bool false
defaults write com.apple.AdLib allowIdentifierForAdvertising -bool false
defaults write com.apple.AdLib allowApplePersonalizedAdvertising -bool false

# Disable the crash reporter
defaults write com.apple.CrashReporter DialogType -string "none"

# Disable geocode suggestions
defaults write com.apple.suggestions SuggestionsAllowGeocode -bool false

# Disable Siri suggestions
defaults write com.apple.suggestions AppCanShowSiriSuggestionsBlacklist -array \
  "com.apple.AppStore" \
  "com.apple.iCal" \
  "com.apple.AddressBook" \
  "com.apple.FaceTime" \
  "com.apple.mail" \
  "com.apple.Maps" \
  "com.apple.iChat" \
  "com.apple.MobileSMS" \
  "com.apple.news" \
  "com.apple.Notes" \
  "com.apple.Photos" \
  "com.apple.podcasts" \
  "com.apple.reminders" \
  "com.apple.Safari"

# Disable Siri analytics
defaults write com.apple.suggestions SiriCanLearnFromAppBlacklist -array \
  "com.apple.AppStore" \
  "com.apple.iCal" \
  "com.apple.AddressBook" \
  "com.apple.FaceTime" \
  "com.apple.mail" \
  "com.apple.Maps" \
  "com.apple.iChat" \
  "com.apple.MobileSMS" \
  "com.apple.news" \
  "com.apple.Notes" \
  "com.apple.Photos" \
  "com.apple.podcasts" \
  "com.apple.reminders" \
  "com.apple.Safari"

# Disable Ask Siri
defaults write com.apple.assistant.support "Assistant Enabled" -bool false

# Hide Siri in menu bar
defaults write com.apple.Siri StatusMenuVisible -bool false

# Enable firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw \
  --setglobalstate on > /dev/null

# Enable stealth mode
sudo /usr/libexec/ApplicationFirewall/socketfilterfw \
  --setstealthmode on > /dev/null

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Disable handoff between Mac and nearby iCloud devices
defaults write ~/Library/Preferences/ByHost/com.apple.coreservices.useractivityd.plist \
  ActivityAdvertisingAllowed -bool false

###############################################################################
# Display & Power                                                             #
###############################################################################

# Sleep the display after 15 minutes
sudo pmset -a displaysleep 15

# Disable machine sleep while charging
sudo pmset -c sleep 0

# Set machine sleep to 20 minutes on battery
sudo pmset -b sleep 20

# Hibernation mode
# 0: Disable hibernation (speeds up entering sleep mode)
# 3: Copy RAM to disk so the system state can still be restored in case of a
#    power failure.
sudo pmset -a hibernatemode 0

###############################################################################
# Language & Input                                                            #
###############################################################################

# Enable tap to click for this user and for the login screen
# System Settings > Trackpad > Tap to Click
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true

# Enable trackpad three finger drag
# System Settings > Accessibility > Pointer Control > Trackpad Options... > Dragging style
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerDrag -bool true
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true

# Disable lookup & data detectors (three finger tap)
# System Preferences > Trackpad > Lookup & data detectors
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerTapGesture -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerTapGesture -int 0

# Disable "natural" (Lion-style) scrolling
# System Settings > Trackpad > Scroll & Zoom > Natural scrolling
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
# System Settings > Keyboard > Keyboard navigation
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2

# Set a blazingly fast keyboard repeat rate, and make it happen more quickly
defaults write NSGlobalDomain InitialKeyRepeat -int 20
defaults write NSGlobalDomain KeyRepeat -int 1

# Disable automatic capitalization as it's annoying when typing code
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

# Disable smart dashes as they're annoying when typing code
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Disable automatic period substitution as it's annoying when typing code
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false

# Disable smart quotes as they're annoying when typing code
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Disable autocorrect
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# Disable press-and-hold for keys in favor of key repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

###############################################################################
# General Tweaks                                                              #
###############################################################################

# Set computer name (as done via System Settings > General > About > Name)
sudo scutil --set ComputerName "${HOSTNAME}"
sudo scutil --set HostName "${HOSTNAME}"
sudo scutil --set LocalHostName "${HOSTNAME}"
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "${HOSTNAME}"

# Show battery percentage in menu bar
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

# Show Bluetooth icon in menu bar
defaults -currentHost write com.apple.controlcenter Bluetooth -int 2

# Jump to the spot that's clicked in scroll bar
defaults write NSGlobalDomain AppleScrollerPagingBehavior -int 1

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Disable shadow in screenshots
defaults write com.apple.screencapture disable-shadow -bool true

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Increase window resize speed for Cocoa applications
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Disable the startup chime on boot
sudo nvram StartupMute=%01

###############################################################################
# Finder                                                                      #
###############################################################################

# Allow quitting Finder via Cmd + Q; doing so will also hide desktop icons
defaults write com.apple.finder QuitMenuItem -bool true

# Don't automatically empty trash after 30 days
defaults write com.apple.finder FXRemoveOldTrashItems -bool false

# Don't show recent tags
defaults write com.apple.finder ShowRecentTags -bool false

# Disable window animations and Get Info animations
defaults write com.apple.finder DisableAllAnimations -bool true

# Set Home as the default location for new Finder windows
# For other paths, use `PfLo` and `file:///full/path/here/`
defaults write com.apple.finder NewWindowTarget -string "PfVo"
defaults write com.apple.finder NewWindowTargetPath -string "file:///"

# Show icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Display full POSIX path as Finder window title
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Enable spring loading for directories
defaults write NSGlobalDomain com.apple.springing.enabled -bool true

# Show item info near icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c \ "Set :DesktopViewSettings:IconViewSettings:show ItemInfo true" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null /usr/libexec/PlistBuddy -c \
  "Set :FK_StandardViewSettings:IconViewSettings:showItemInfo true" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :StandardViewSettings:IconViewSettings:showItemInfo true" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null

# Show item info to the bottom of the icons on the desktop
/usr/libexec/PlistBuddy -c \
  "Set DesktopViewSettings:IconViewSettings:labelOnBottom true" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null

# Set item text size to 10 on the desktop and in other icon views
/usr/libexec/PlistBuddy -c \
  "Set DesktopViewSettings:IconViewSettings:textSize 10" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :FK_StandardViewSettings:IconViewSettings:textSize 10" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :StandardViewSettings:IconViewSettings:textSize 10" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null

# Enable snap-to-grid for icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c \
  "Set :DesktopViewSettings:IconViewSettings:arrangeBy grid" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :FK_StandardViewSettings:IconViewSettings:arrangeBy grid" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :StandardViewSettings:IconViewSettings:arrangeBy grid" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null

# Set grid spacing for icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c \
  "Set :DesktopViewSettings:IconViewSettings:gridSpacing 1" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :FK_StandardViewSettings:IconViewSettings:gridSpacing 1" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :StandardViewSettings:IconViewSettings:gridSpacing 1" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null

# Set the size of icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c \
  "Set :DesktopViewSettings:IconViewSettings:iconSize 64" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :FK_StandardViewSettings:IconViewSettings:iconSize 64" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null
/usr/libexec/PlistBuddy -c \
  "Set :StandardViewSettings:IconViewSettings:iconSize 64" \
  /Library/Preferences/com.apple.finder.plist 2>/dev/null

# Use list view in all Finder windows by default
# Four-letter codes for the other view modes: icnv, clmv, glyv
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Show the ~/Library folder
chflags nohidden ~/Library && xattr -d com.apple.FinderInfo ~/Library 2>/dev/null

# Show the /Volumes folder
sudo chflags nohidden /Volumes

# Expand the following File Info panes:
# "General", "Open with", and "Sharing & Permissions"
defaults write com.apple.finder FXInfoPanesExpanded -dict \
  General -bool true \
  OpenWith -bool true \
  Privileges -bool true

###############################################################################
# Dock                                                                        #
###############################################################################

# Set the icon size of Dock items to 42 pixels
defaults write com.apple.dock tilesize -int 42

# Change minimize/maximize window effect
defaults write com.apple.dock mineffect -string "scale"

# Don't animate opening applications from the Dock
defaults write com.apple.dock launchanim -bool false

# Don't automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Don't show recent applications in Dock
defaults write com.apple.dock show-recents -bool false

# Disable the Launchpad gesture (pinch with thumb and three fingers)
defaults write com.apple.dock showLaunchpadGestureEnabled -int 0

# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true

# Make Dock vertical
defaults write com.apple.dock orientation -string left

###############################################################################
# Applications                                                                #
###############################################################################

# Activity Monitor: Show the main window when launching
defaults write com.apple.ActivityMonitor OpenMainWindow -bool true

# Activity Monitor: Visualize CPU usage in the Dock icon
defaults write com.apple.ActivityMonitor IconType -int 5

# Activity Monitor: Show all processes
defaults write com.apple.ActivityMonitor ShowCategory -int 0

# Messages: Disable automatic emoji substitution (i.e. use plain text smileys)
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticEmojiSubstitutionEnablediMessage" -bool false

# Messages: Disable smart quotes as it's annoying for messages that contain code
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticQuoteSubstitutionEnabled" -bool false

# Messages: Disable continuous spell checking
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "continuousSpellCheckingEnabled" -bool false

# Photos: Prevent from opening automatically when devices are plugged in
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

# Terminal: Only use UTF-8 in Terminal.app
defaults write com.apple.Terminal StringEncodings -array 4

# Terminal: Disable the annoying line marks
defaults write com.apple.Terminal ShowLineMarks -int 0

# Terminal: Enable Secure Keyboard Entry in Terminal.app
# See: https://security.stackexchange.com/a/47786/8918
defaults write com.apple.Terminal SecureKeyboardEntry -bool true

# TextEdit: Use plain text mode for new documents
defaults write com.apple.TextEdit RichText -int 0

# TextEdit: Open and save files as UTF-8
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Time Machine: Prevent prompting to use new hard drives as backup volume
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

###############################################################################
# Kill affected applications                                                  #
###############################################################################

for app in "Activity Monitor" \
  "Calendar" \
  "cfprefsd" \
  "Contacts" \
  "Dock" \
  "Mail" \
  "Messages" \
  "Photos" \
  "Safari" \
  "SystemUIServer" \
  "iCal"; do
  killall "${app}" &> /dev/null
done

# Trigger settings activation
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

printf "Done. Some of these changes require a restart to take effect.\n"
