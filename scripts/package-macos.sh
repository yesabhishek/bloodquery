#!/bin/sh
# Put an app built by scripts/macos.sh in a drag-to-install disk image.
# Usage: sh scripts/package-macos.sh BloodQuery.app OUTPUT_STEM
#
# With these variables set the app and image are signed with Developer ID,
# notarized and stapled. Without them the output is named OUTPUT_STEM-unsigned.dmg.
#   MACOS_CERTIFICATE_BASE64    Developer ID Application identity (.p12)
#   MACOS_CERTIFICATE_PASSWORD  its export password
#   APPLE_API_KEY_BASE64        App Store Connect API key (.p8)
#   APPLE_API_KEY_ID, APPLE_API_ISSUER_ID
set -eu
app=$1
stem=$2
entitlements=$(cd "$(dirname "$0")" && pwd)/drivers.entitlements
work=$(mktemp -d)
keychain="$work/signing.keychain-db"
cleanup() {
    security delete-keychain "$keychain" 2>/dev/null || true
    rm -rf "$work"
}
trap cleanup EXIT

identity=
given=0
for value in "${MACOS_CERTIFICATE_BASE64:-}" "${MACOS_CERTIFICATE_PASSWORD:-}" \
    "${APPLE_API_KEY_BASE64:-}" "${APPLE_API_KEY_ID:-}" "${APPLE_API_ISSUER_ID:-}"; do
    test -z "$value" || given=$((given + 1))
done
if [ "$given" != 0 ]; then
    test "$given" = 5 || { echo "Set all five signing variables or none. Only $given are set." >&2; exit 1; }
    umask 077
    printf '%s' "$MACOS_CERTIFICATE_BASE64" | base64 -D > "$work/identity.p12"
    printf '%s' "$APPLE_API_KEY_BASE64" | base64 -D > "$work/key.p8"
    password=$(uuidgen)
    security create-keychain -p "$password" "$keychain"
    security set-keychain-settings -t 3600 "$keychain"
    security unlock-keychain -p "$password" "$keychain"
    security import "$work/identity.p12" -k "$keychain" -P "$MACOS_CERTIFICATE_PASSWORD" -T /usr/bin/codesign >/dev/null
    security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" >/dev/null
    # codesign only builds the certificate chain from keychains on the search list.
    eval "security list-keychains -d user -s \"\$keychain\" $(security list-keychains -d user | tr '\n' ' ')"
    identity=$(security find-identity -v -p codesigning "$keychain" | awk '/"Developer ID Application: /{print $2; exit}')
    test -n "$identity" || { echo "No valid Developer ID Application identity in the certificate." >&2; exit 1; }
    umask 022
    codesign --force --sign "$identity" --keychain "$keychain" --timestamp --options runtime \
        --entitlements "$entitlements" "$app"
fi
codesign --verify --strict --verbose=2 "$app"

out="$stem.dmg"
test -n "$identity" || out="$stem-unsigned.dmg"
mkdir "$work/image"
ditto "$app" "$work/image/BloodQuery.app"
ln -s /Applications "$work/image/Applications"
hdiutil create -quiet -volname BloodQuery -srcfolder "$work/image" -format UDZO -ov "$out"

if [ -n "$identity" ]; then
    codesign --sign "$identity" --keychain "$keychain" --timestamp "$out"
    xcrun notarytool submit "$out" --key "$work/key.p8" --key-id "$APPLE_API_KEY_ID" \
        --issuer "$APPLE_API_ISSUER_ID" --wait --timeout 20m --output-format plist > "$work/result.plist"
    plutil -p "$work/result.plist"
    test "$(plutil -extract status raw "$work/result.plist")" = Accepted
    xcrun stapler staple "$out"
    xcrun stapler validate "$out"
    spctl --assess --type open --context context:primary-signature --verbose=2 "$out"
fi
echo "Built $out"
