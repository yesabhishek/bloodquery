#!/usr/bin/env bash
# Build a Debian package from the staged directory.
# Usage: scripts/package-linux.sh STAGED_DIR VERSION OUTPUT.deb
set -euo pipefail
src=$(realpath "$1")
version=$2
out=$(realpath -m "$3")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
root="$work/root"
lib="$root/usr/lib/bloodquery"
doc="$root/usr/share/doc/bloodquery"
mkdir -p "$root/DEBIAN" "$root/usr/bin" "$lib" "$doc" \
    "$root/usr/share/applications" "$root/usr/share/icons/hicolor/scalable/apps"
# The renderer stays beside the executable, which finds it through $ORIGIN.
install -m 755 "$src/bloodquery" "$lib/"
install -m 644 "$src/libwgpu_native.so" "$lib/"
ln -s ../lib/bloodquery/bloodquery "$root/usr/bin/bloodquery"
install -m 644 "$src/bloodquery.svg" "$root/usr/share/icons/hicolor/scalable/apps/"
install -m 644 "$src/LICENSE" "$doc/copyright"
install -m 644 "$src"/notices/* "$doc/"
cat > "$root/usr/share/applications/bloodquery.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=BloodQuery
Comment=Browse databases and run SQL
Exec=bloodquery
Icon=bloodquery
Terminal=false
Categories=Development;Database;
StartupWMClass=Bloodquery
DESKTOP

# Derive library dependencies from the binaries. Vulkan is loaded at run time.
mkdir "$work/debian"
printf 'Source: bloodquery\n\nPackage: bloodquery\nArchitecture: amd64\n' > "$work/debian/control"
depends=$(cd "$work" && dpkg-shlibdeps -O -l"$lib" "$lib/bloodquery" "$lib/libwgpu_native.so" | sed -n 's/^shlibs:Depends=//p')
test -n "$depends"
cat > "$root/DEBIAN/control" <<CONTROL
Package: bloodquery
Version: $version
Section: database
Priority: optional
Architecture: amd64
Maintainer: Blue Hex Software Private Limited
Installed-Size: $(du -sk "$root/usr" | cut -f1)
Depends: $depends, libvulkan1
Recommends: mesa-vulkan-drivers, curl
Homepage: https://github.com/blue-hex/bloodquery
Description: Native database client for browsing tables and running SQL
 Browse tables, edit cells and run SQL in a native desktop window.
 SQLite works immediately. Other supported clients download on first use.
CONTROL
dpkg-deb --root-owner-group --build "$root" "$out"
