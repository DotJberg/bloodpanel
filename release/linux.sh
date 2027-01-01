#!/bin/bash
# Makes the Linux downloads in release/out:  release/linux.sh
# Needs what docs/releasing.md lists for Linux.
set -euo pipefail; umask 022
cd "$(dirname "$0")/.."
field() { sed -n "s/^ *$1: \"\(.*\)\"/\1/p" package.blood | head -1; }
version=$(field version)
out=$PWD/release/out; name=BloodPanel-linux-x86_64
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$out"; rm -f "$out/$name".*
# The same commit gives the same files.
export SOURCE_DATE_EPOCH; SOURCE_DATE_EPOCH=$(git log -1 --format=%ct)

# Downloads, each checked against the SHA-256 that GitHub shows for it.
get() { curl -fsSL -o "$work/$1" "$2"; echo "$3  $work/$1" | sha256sum --check --quiet; }
wgpu=https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
text=https://raw.githubusercontent.com/gfx-rs/wgpu-native/v29.0.1.1
get wgpu.zip $wgpu 95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
get wgpu-mit $text/LICENSE.MIT c7fea58d1cfe49634cd92e54fc10a9d871f4b275321a4cd8c09e449122caaeb4
get wgpu-apache $text/LICENSE.APACHE a6cba85bc92e0cff7a450b1d873c0eaa2e9fc96bf472df0247a26bec77bf3ff9
get appimagetool https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
get runtime https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64 2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
chmod +x "$work/appimagetool"

# Everything as it's installed by the .deb. Any 64-bit Intel or AMD processor can run it.
root=$work/root; lib=$root/usr/lib/bloodpanel; share=$root/usr/share
mkdir -p "$lib" "$root/usr/bin" "$share"/{applications,metainfo,mime/packages,doc/bloodpanel}
BLOOD_CPU=generic blood build -o "$lib/bloodpanel"
unzip -qj "$work/wgpu.zip" lib/libwgpu_native.so -d "$lib"
strip --strip-unneeded "$lib/libwgpu_native.so"
# Blood doesn't accept $ORIGIN itself. It means the folder that the program is in.
patchelf --set-rpath '$ORIGIN' "$lib/bloodpanel"
chmod 755 "$lib/bloodpanel"; chmod 644 "$lib/libwgpu_native.so"
# `bp` is the command. The other name is from 0.1.0, and what the menu starts.
for command in bp bloodpanel; do ln -s ../lib/bloodpanel/bloodpanel "$root/usr/bin/$command"; done
# Where a system has no list of defaults, the first name in the alphabet gets the file. So Open With has
# an entry of its own, which menus don't show and which comes after everyone else's.
open=$share/applications/zz-bloodpanel-open-with.desktop
sed '/^#/d; /^MimeType=/d' release/bloodpanel.desktop > "$share/applications/bloodpanel.desktop"
sed '/^#/d; /^StartupWMClass=/d; /^Categories=/d; /^Keywords=/d' release/bloodpanel.desktop > "$open"; echo NoDisplay=true >> "$open"
install -m644 release/bloodpanel.mime.xml "$share/mime/packages/bloodpanel.xml"
sed "s/VERSION/$version/; s/DATE/$(date -u -d "@$SOURCE_DATE_EPOCH" +%F)/" release/bloodpanel.metainfo.xml > "$share/metainfo/com.dotjberg.bloodpanel.metainfo.xml"
desktop-file-validate "$share"/applications/*.desktop
appstreamcli validate --no-net "$share/metainfo/com.dotjberg.bloodpanel.metainfo.xml"
for size in 16 24 32 48 64 128 256 512; do install -Dm644 assets/logo/icon-$size.png "$share/icons/hicolor/${size}x$size/apps/bloodpanel.png"; done
install -Dm644 assets/logo/icon.svg "$share/icons/hicolor/scalable/apps/bloodpanel.svg"

# The licences of everything in the program, which have to come with it.
blood=${BLOOD_HOME:-$HOME/.blood}/toolchains/v$(field toolchain)
licences() { for file in "$@"; do printf '\n\n======== %s\n\n' "${file%%=*}"; cat "${file#*=}"; done; }
{ cat LICENSE; licences "Blood=$blood/LICENSE" "Parts of Blood=$blood/THIRD-PARTY-NOTICES.md" "Unicode data in Blood=$blood/UNICODE-LICENSE.txt" \
    "wgpu-native (MIT or Apache 2.0)=$work/wgpu-mit" "wgpu-native (Apache 2.0)=$work/wgpu-apache"; } > "$share/doc/bloodpanel/copyright"

# The .deb. dpkg-shlibdeps works out which packages the libraries are in, and from which version.
# wgpu-native loads libvulkan by itself, so that's not in there.
mkdir "$work/debian" "$root/DEBIAN"; touch "$work/debian/control"
needs=$(cd "$work" && dpkg-shlibdeps -O --ignore-missing-info -l"$lib" "$lib/bloodpanel" "$lib/libwgpu_native.so" 2>"$work/shlibs" | sed 's/^shlibs:Depends=//') || { cat "$work/shlibs"; exit 1; }
cat > "$root/DEBIAN/control" <<CONTROL
Package: bloodpanel
Version: $version
Architecture: amd64
Maintainer: $(git config user.name)
Installed-Size: $(du -sk --exclude=DEBIAN "$root" | cut -f1)
Depends: $needs, libvulkan1, mesa-vulkan-drivers | vulkan-icd, fontconfig
Recommends: zenity | kdialog, xdg-utils, curl
Section: editors
Priority: optional
Homepage: https://dotjberg.com
Description: text editor for reading code and data
 BloodPanel shows what changed since the last Git commit, opens CSV, JSON and
 Parquet files as tables and records, shows Markdown as a page, and finds and
 replaces text in a whole folder.
CONTROL
dpkg-deb --root-owner-group -Zxz --build "$root" "$out/$name.deb"
rm -r "$root/DEBIAN"

# The other two bring the libraries that AppImage's excludelist doesn't count on.
for file in libxkbcommon.so.0 libxcb-randr.so.0; do
    path=$(ldconfig -p | awk -v name=$file '$1 == name && /x86-64/ { print $NF; exit }')
    install -m644 "$(readlink -f "$path")" "$lib/$file"
    licences "$file=/usr/share/doc/${file%.so.0}0/copyright" >> "$share/doc/bloodpanel/copyright"
done

mkdir "$work/bloodpanel"; cp "$lib"/* "$work/bloodpanel/"; ln -s bloodpanel "$work/bloodpanel/bp"
cp assets/logo/icon-256.png "$work/bloodpanel/bloodpanel.png"; cp "$share/doc/bloodpanel/copyright" "$work/bloodpanel/LICENSE"
tar -C "$work" --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$SOURCE_DATE_EPOCH" -c bloodpanel | gzip -9n > "$out/$name.tar.gz"

ln -s usr/lib/bloodpanel/bloodpanel "$root/AppRun"
cp "$share/applications/bloodpanel.desktop" "$root/"; cp assets/logo/icon-256.png "$root/bloodpanel.png"; ln -s bloodpanel.png "$root/.DirIcon"
# This runtime doesn't need FUSE 2.
TMPDIR=$work ARCH=x86_64 "$work/appimagetool" --appimage-extract-and-run --no-appstream --runtime-file "$work/runtime" "$root" "$out/$name.AppImage" > "$work/log" 2>&1 || { cat "$work/log"; exit 1; }

echo "BloodPanel $version"; cd "$out"; ls -l "$name".*; sha256sum "$name".*
