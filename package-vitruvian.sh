#!/bin/sh
# Builds konsole-tracker-addon_<version>_amd64.deb (run make -f Makefile.vitruvian first). The package installs only on the
# vos version it was built on.
set -e
umask 022   # (the folders in the package must not be group-writable)
cd "$(dirname "$0")"
ver=$(tr -d 'v \r\n' < VERSION)-4
vos=$(dpkg-query -W -f='${Version}' vos)
root=$(mktemp -d)
chmod 755 "$root"
mkdir -p "$root/DEBIAN" "$root/system/add-ons/Tracker" "$root/usr/share/doc/konsole-tracker-addon"
install -m 755 out-vitruvian/OpenKonsole "$root/system/add-ons/Tracker/Open konsole"
install -m 644 LICENSE "$root/usr/share/doc/konsole-tracker-addon/copyright"
cat > "$root/DEBIAN/postinst" <<'END'
#!/bin/sh
# a .deb carries no file attributes, and icons are looked up in them: copied from the resources
resattr -O -o "/system/add-ons/Tracker/Open konsole" "/system/add-ons/Tracker/Open konsole" || true
mimeset -f "/system/add-ons/Tracker/Open konsole" || true
END
chmod 755 "$root/DEBIAN/postinst"
cat > "$root/DEBIAN/control" <<EOC
Package: konsole-tracker-addon
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), libc6, libstdc++6, konsole
Section: utils
Priority: optional
Description: Tracker add-on that opens Konsole in a folder, for Vitruvian
 Adds "Open konsole" to the Add-ons menu of Tracker's folders and files: it opens Konsole (/bin/konsole) with the folder as
 its working directory. Needs the konsole package, which is installed with it.
EOC
dpkg-deb --root-owner-group --build "$root" "konsole-tracker-addon_${ver}_amd64.deb"
