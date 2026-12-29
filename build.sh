#!/bin/bash
# Builds a release binary and wraps it in build/KeyCream.app with its resources.
# Optional environment:
#   UNIVERSAL=1    build for both Apple Silicon and Intel
#   VERSION=1.2.3  CFBundleShortVersionString of the built app
#   BUILD_NUMBER=7 CFBundleVersion of the built app
#   SIGN_IDENTITY  codesign identity; defaults to a Developer ID Application certificate
#                  from the keychain if there is one, "-" forces an ad-hoc signature
#   APP_STORE=1    build the sandboxed copy for the Mac App Store, ad-hoc signed for a local try
#   PROVISIONING_PROFILE=file  with APP_STORE=1: sign for the store with an "Apple Distribution"
#                  certificate and also make build/KeyCream.pkg, the file to upload
set -euo pipefail
cd "$(dirname "$0")"

ARCH_FLAGS=()
if [[ "${UNIVERSAL:-0}" == "1" ]]; then
    ARCH_FLAGS=(--arch arm64 --arch x86_64)
fi
BUILD_FLAGS=(-c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"})
APP_STORE="${APP_STORE:-0}"
if [[ "$APP_STORE" == "1" ]]; then
    # A build folder of its own, so the two variants never share compiled files.
    BUILD_FLAGS+=(-Xswiftc -DAPP_STORE --scratch-path .build/app-store)
fi
swift build "${BUILD_FLAGS[@]}"
BIN="$(swift build "${BUILD_FLAGS[@]}" --show-bin-path)/KeyCream"

APP=build/KeyCream.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/KeyCream"
cp Info.plist "$APP/Contents/Info.plist"
cp -R Resources/SoundPacks "$APP/Contents/Resources/"
cp -R Resources/Localization/*.lproj "$APP/Contents/Resources/"
cp Resources/Icons/MenuBarIconTemplate.png Resources/Icons/MenuBarIconTemplate@2x.png "$APP/Contents/Resources/"

if [[ -n "${VERSION:-}" ]]; then
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
fi
if [[ -n "${BUILD_NUMBER:-}" ]]; then
    plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$APP/Contents/Info.plist"
fi

ICONSET=build/AppIcon.iconset
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
    sips -z $size $size Resources/Icons/AppIcon-1024.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) Resources/Icons/AppIcon-1024.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$ICONSET"

if [[ "$APP_STORE" == "1" ]]; then
    # A universal build names the oldest supported macOS as its SDK, and the store refuses old SDKs.
    MIN_MACOS=$(plutil -extract LSMinimumSystemVersion raw Info.plist)
    EXECUTABLE="$APP/Contents/MacOS/KeyCream"
    xcrun vtool -set-build-version macos "$MIN_MACOS" "$(xcrun --sdk macosx --show-sdk-version)" -replace -output "$EXECUTABLE" "$EXECUTABLE"

    # App Store Connect reads the Xcode and SDK versions from keys Xcode would have written.
    if XCODE=$(xcodebuild -version 2>/dev/null); then
        XCODE_VERSION=$(awk '/^Xcode/ { split($2, v, "."); printf "%02d%d%d", v[1], v[2], v[3] }' <<< "$XCODE")
        SDK_VERSION=$(xcrun --sdk macosx --show-sdk-version)
        SDK_BUILD=$(xcrun --sdk macosx --show-sdk-build-version)
        set_key() { plutil -replace "$1" -string "$2" "$APP/Contents/Info.plist"; }
        set_key DTXcode "$XCODE_VERSION"
        set_key DTXcodeBuild "$(awk '/^Build version/ { print $3 }' <<< "$XCODE")"
        set_key DTSDKName "macosx$SDK_VERSION"
        set_key DTSDKBuild "$SDK_BUILD"
        set_key DTPlatformName macosx
        set_key DTPlatformVersion "$SDK_VERSION"
        set_key DTPlatformBuild "$SDK_BUILD"
        set_key DTCompiler com.apple.compilers.llvm.clang.1_0
        set_key BuildMachineOSBuild "$(sw_vers -buildVersion)"
    fi

    ENTITLEMENTS=build/AppStore.entitlements
    cp AppStore.entitlements "$ENTITLEMENTS"
    if [[ -z "${PROVISIONING_PROFILE:-}" ]]; then
        codesign --force --options runtime --entitlements "$ENTITLEMENTS" --sign - "$APP"
        echo "Built $APP (App Store copy, ad-hoc signed)"
        exit
    fi

    identity() { security find-identity -v | awk -F'"' -v name="$1" 'index($2, name) == 1 { print $2; exit }'; }
    APP_IDENTITY=$(identity "Apple Distribution: ")
    PKG_IDENTITY=$(identity "3rd Party Mac Developer Installer: ")
    if [[ -z "$APP_IDENTITY" || -z "$PKG_IDENTITY" ]]; then
        echo "Needs an Apple Distribution and a Mac Installer Distribution certificate in the keychain." >&2
        exit 1
    fi

    # TestFlight only accepts a build whose signature names the app and team of its profile.
    PROFILE=build/profile.plist
    security cms -D -i "$PROVISIONING_PROFILE" -o "$PROFILE"
    TEAM=$(plutil -extract TeamIdentifier.0 raw "$PROFILE")
    BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP/Contents/Info.plist")
    plutil -insert 'com\.apple\.application-identifier' -string "$TEAM.$BUNDLE_ID" "$ENTITLEMENTS"
    plutil -insert 'com\.apple\.developer\.team-identifier' -string "$TEAM" "$ENTITLEMENTS"
    cp "$PROVISIONING_PROFILE" "$APP/Contents/embedded.provisionprofile"
    # A profile downloaded in a browser is quarantined, which App Store Connect rejects.
    xattr -cr "$APP"

    codesign --force --options runtime --timestamp --entitlements "$ENTITLEMENTS" --sign "$APP_IDENTITY" "$APP"
    productbuild --component "$APP" /Applications --sign "$PKG_IDENTITY" build/KeyCream.pkg
    echo "Built build/KeyCream.pkg (signed by $APP_IDENTITY)"
    exit
fi

if [[ -z "${SIGN_IDENTITY:-}" ]]; then
    SIGN_IDENTITY=$(security find-identity -v -p codesigning | awk -F'"' '/Developer ID Application/ { print $2; exit }')
fi
if [[ -z "$SIGN_IDENTITY" || "$SIGN_IDENTITY" == "-" ]]; then
    # Input Monitoring is granted per ad-hoc signature, so every rebuild needs re-granting.
    codesign --force --sign - "$APP"
    echo "Built $APP (ad-hoc signed)"
elif [[ "$SIGN_IDENTITY" == "Developer ID Application"* ]]; then
    # Notarization requires the hardened runtime and a secure timestamp.
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
    echo "Built $APP (signed by $SIGN_IDENTITY)"
else
    # Any other certificate, such as a self-signed one, can't be notarized but keeps Input Monitoring across builds.
    codesign --force --sign "$SIGN_IDENTITY" "$APP"
    echo "Built $APP (signed by $SIGN_IDENTITY, not notarizable)"
fi
