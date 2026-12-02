#!/bin/bash
set -euo pipefail

: "${HS2_SIGN_IDENTITY:?Set HS2_SIGN_IDENTITY to your Apple Development signing identity}"
: "${HS2_DEVELOPMENT_TEAM:?Set HS2_DEVELOPMENT_TEAM to the team for that identity}"

cd "$(dirname "$0")/.."
build_dir="${HS2_BUILD_DIR:-"$PWD/build/local"}"
version="$(git describe --tags --abbrev=0)"
build_number="$(git rev-list --count HEAD)"

xcodebuild build \
    -project 'Hammerspoon 2.xcodeproj' -scheme Release -configuration Release \
    -destination "platform=macOS,arch=$(uname -m)" \
    -derivedDataPath "$build_dir/DerivedData" \
    -clonedSourcePackagesDirPath "$build_dir/SourcePackages" \
    -onlyUsePackageVersionsFromResolvedFile -skipPackageUpdates \
    CODE_SIGN_STYLE=Manual CODE_SIGN_ENTITLEMENTS= CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
    ENABLE_CODE_COVERAGE=NO \
    DEVELOPMENT_TEAM="$HS2_DEVELOPMENT_TEAM" CODE_SIGN_IDENTITY="$HS2_SIGN_IDENTITY" \
    MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="$build_number"

app="$build_dir/DerivedData/Build/Products/Release/Hammerspoon 2.app"
codesign --verify --strict --deep "$app"
if ! codesign --display --verbose=4 "$app" 2>&1 | grep -Fx "TeamIdentifier=$HS2_DEVELOPMENT_TEAM" >/dev/null; then
    echo "The app was not signed by the expected development team." >&2
    exit 1
fi

for code in "$app" "$app"/Contents/MacOS/* "$app"/Contents/XPCServices/*.xpc; do
    entitlements="$(codesign --display --entitlements - "$code" 2>&1)"
    if [[ "$entitlements" == *com.apple.security.get-task-allow* ]]; then
        echo "Debugging entitlement present in $code." >&2
        exit 1
    fi
done

if [[ -e "$app/Contents/Frameworks/Sparkle.framework" ]] ||
    plutil -extract SUFeedURL raw "$app/Contents/Info.plist" >/dev/null 2>&1; then
    echo "This build contains an updater. Review the fork patches before installing it." >&2
    exit 1
fi

printf '\nVerified %s from commit %s\n' "$app" "$(git rev-parse HEAD)"
