#!/bin/bash
# Makes BloodPanel.app and its disk image in release/out:  release/mac.sh
# To sign it and have Apple check it, which a release needs:
#   SIGN="Developer ID Application: NAME (TEAM)" NOTARY=PROFILE release/mac.sh
# PROFILE is what `xcrun notarytool store-credentials PROFILE` saved in the keychain.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood | head -1)
out=release/out/mac; app=$out/BloodPanel.app; dmg=release/out/BloodPanel-macos-arm64.dmg
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
rm -rf "$out" "$dmg"; mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

blood build -o "$app/Contents/MacOS/bloodpanel"
sed "s/VERSION/$version/" release/Info.plist > "$app/Contents/Info.plist"
plutil -lint -s "$app/Contents/Info.plist"

# The Mac expects room around an icon. The smallest ones are drawings of their own, and need every pixel.
icons=$work/BloodPanel.iconset; mkdir "$icons"
sed 's/width="512" height="512" viewBox="0 0 512 512"/width="1024" height="1024" viewBox="-62 -62 636 636"/' assets/logo/icon.svg > "$work/icon.svg"
grep -q 'viewBox="-62' "$work/icon.svg"
sips -s format png "$work/icon.svg" --out "$work/big.png" > /dev/null
cp assets/logo/icon-16.png "$icons/icon_16x16.png"
cp assets/logo/icon-32.png "$icons/icon_16x16@2x.png"; cp assets/logo/icon-32.png "$icons/icon_32x32.png"
for spec in 64:32x32@2x 128:128x128 256:128x128@2x 256:256x256 512:256x256@2x 512:512x512 1024:512x512@2x; do
    sips -z "${spec%%:*}" "${spec%%:*}" "$work/big.png" --out "$icons/icon_${spec#*:}.png" > /dev/null
done
iconutil -c icns "$icons" -o "$app/Contents/Resources/BloodPanel.icns"

# The licences of everything in the program, which have to come with it.
blood=${BLOOD_HOME:-$HOME/.blood}/toolchains/v$(sed -n 's/^ *toolchain: "\(.*\)"/\1/p' package.blood)
for file in LICENSE "$blood"/{LICENSE,THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt}; do cat "$file"; printf '\n\n========\n\n'; done > "$app/Contents/Resources/LICENSES.txt"

# Without a certificate it only runs on this Mac.
if [ -n "${SIGN:-}" ]; then codesign --force --options runtime --timestamp --sign "$SIGN" "$app"
else codesign --force --options runtime --sign - "$app"; fi
codesign --verify --strict "$app"

mkdir "$work/disk"; cp -R "$app" "$work/disk/"; ln -s /Applications "$work/disk/Applications"
hdiutil create -quiet -volname BloodPanel -srcfolder "$work/disk" -fs HFS+ -format UDZO "$dmg"
if [ -n "${SIGN:-}" ]; then codesign --timestamp --sign "$SIGN" "$dmg"; fi
if [ -n "${NOTARY:-}" ]; then
    xcrun notarytool submit "$dmg" --keychain-profile "$NOTARY" --wait
    xcrun stapler staple "$dmg"
    spctl --assess --type open --context context:primary-signature "$dmg"
fi
echo "BloodPanel $version: $dmg"
shasum -a 256 "$dmg"
