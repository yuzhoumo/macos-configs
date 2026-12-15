# Profile config for work machine
# Author: Yuzhou "Joe" Mo (@yuzhoumo)
# License: GNU GPLv3

brew install powershell
az extension add --name azure-devops

VERSION="${1:-*}"
HOME_DIR="$HOME"
CDP_ROOT_PATH="$HOME_DIR/.local/share/cdp"
DEST_PATH="$CDP_ROOT_PATH/cdecli"
ORG_URL="https://dev.azure.com/microsoft/"

az artifacts universal download \
    --organization "https://dev.azure.com/microsoft/" \
    --feed "CloudDevEnv-Internal" \
    --name "clouddevenv-osx-arm64"
    --version "${1:-*}"

unzip -o "$CDP_ROOT_PATH"/*.zip -d "$DEST_PATH"
rm -f "$CDP_ROOT_PATH"/*.zip

chmod +x "$DEST_PATH/cde"
codesign --force --deep --sign - "$DEST_PATH/cde"
