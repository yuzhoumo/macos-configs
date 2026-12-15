#!/usr/bin/env zsh
# Install fonts
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
fonts_dir="${SCRIPT_DIR}/../common/fonts"
install_location="$HOME/Library/Fonts"

fonts=$( find "${fonts_dir}" -name '*.[o,t]tf' )

printf "\nCopying fonts...\n\n%s\n" "${fonts}"
printf "%s" "${fonts}" | xargs -I % cp "%" "${install_location}/"
printf "\nFonts have been installed\n"
