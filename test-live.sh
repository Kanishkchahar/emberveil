#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"
shell=plasma/shells/org.kde.plasma.desktop
target="$XDG_DATA_HOME/$shell"
mkdir -p "$target" "$XDG_CONFIG_HOME"
echo "unmanaged" > "$target/metadata.json"
if ./install.sh live; then exit 1; fi
grep -qx unmanaged "$target/metadata.json"
mv "$target" "$tmp/unmanaged"
./install.sh live
./install.sh status
diff -qr -x .emberveil-layout -x lockscreen "/usr/share/$shell" "$target"
cmp "/usr/share/$shell/contents/lockscreen/LockScreen.qml" "$target/contents/lockscreen/LockScreen.qml"
cmp "/usr/share/$shell/contents/lockscreen/PasswordSync.qml" "$target/contents/lockscreen/PasswordSync.qml"
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software python3 -B live/check_power.py "$target/contents/lockscreen"
./install.sh update
./install.sh restore
test ! -e "$target"
test ! -e "$XDG_CONFIG_HOME/kscreenlockerrc"
echo "Live layout installation, refresh, and recovery passed in a temporary home."
