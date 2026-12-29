#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
version=$(awk -F'"' '/^    version:/{print $2; exit}' package.blood)
# 0.1.3 becomes build 1003. Builds up to v0.1.2 were numbered by hand and ended at 3.
build=$(echo "$version" | awk -F. '/^[0-9]+\.[0-9]+\.[0-9]+$/ && $2 < 1000 && $3 < 1000 {print $1 * 1000000 + $2 * 1000 + $3}')
test -n "$build" || { echo "Cannot derive a build number from version '$version'." >&2; exit 1; }
blood build
app=${BQ_APP_PATH:-BloodQuery.app}
root="$app/Contents"
mkdir -p "$root/MacOS"
cp bloodquery "$root/MacOS/BloodQuery"
cat > "$root/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>org.bloodquery.desktop</string>
<key>CFBundleName</key><string>BloodQuery</string>
<key>CFBundleIconFile</key><string>BloodQuery.icns</string>
<key>NSRequiresAquaSystemAppearance</key><false/>
<key>CFBundleExecutable</key><string>BloodQuery</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>$build</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
mkdir -p "$root/Resources/notices"
cp notices/* "$root/Resources/notices/"
cp assets/BloodQuery.icns "$root/Resources/"
cp LICENSE "$root/Resources/"
codesign --force --sign - "$app"
