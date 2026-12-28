#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"
mkdir -p "$XDG_CONFIG_HOME"
config="$XDG_CONFIG_HOME/kscreenlockerrc"
cat > "$config" <<'CFG'
[Daemon]
LockOnResume=true
Timeout=20

[Greeter][LnF][General]
showMediaControls=false

[Greeter][Wallpaper][org.kde.image][General]
Image=/home/example/image.png
CFG
cp "$config" "$tmp/initial"
./install.sh install
cmp "$tmp/initial" "$XDG_STATE_HOME/caelestia-lockscreen/kscreenlockerrc.before"
grep -qx 'alwaysShowClock=false' "$config"
grep -qx 'WallpaperPlugin=io.github.kanishkchahar.caelestia.lock' "$config"
./install.sh update
cmp "$tmp/initial" "$XDG_STATE_HOME/caelestia-lockscreen/kscreenlockerrc.before"
./install.sh uninstall
cmp "$config" "$tmp/initial"
./install.sh uninstall
kwriteconfig6 --file "$config" --group Greeter --key WallpaperPlugin org.kde.color
kwriteconfig6 --file "$config" --group Greeter --group LnF --group General --key alwaysShowClock true
./install.sh install
kwriteconfig6 --file "$config" --group Daemon --key Timeout 35
./install.sh uninstall
grep -qx 'Timeout=35' "$config"
grep -qx 'alwaysShowClock=true' "$config"
grep -qx 'WallpaperPlugin=org.kde.color' "$config"
python3 render.py 450x800
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software python3 -B interactive/preview.py --check
echo "All tests passed."
