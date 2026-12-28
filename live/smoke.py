"""Run the packaged KDE greeter in testing mode on a private bus, without input."""
from pathlib import Path
import shutil
import subprocess
import tempfile
from . import REL, LOCK


def test(stage):
    # Instrument a disposable copy, never the active greeter or its files.
    with tempfile.TemporaryDirectory(dir=stage) as directory:
        root = Path(directory)
        dest = root / "data" / REL
        shutil.copytree(stage / "data" / REL, dest)
        screen = dest / LOCK / "LockScreenUi.qml"
        sample = '''
        Timer {
            interval: 1900
            running: true
            onTriggered: {
                const row = powerDock.mapToItem(lockScreenRoot, 0, 0, powerDock.width, powerDock.height)
                const inBounds = row.x >= 0 && row.y >= 0 && row.x + row.width <= lockScreenRoot.width
                    && row.y + row.height <= lockScreenRoot.height
                const leftControl = keyboardButton.visible ? keyboardButton : virtualKeyboardButton
                const clearOfControls = row.y + row.height <= footer.y
                    || (row.x >= footer.x + leftControl.x + leftControl.width
                        && (!batteryStatus.visible || row.x + row.width <= footer.x + batteryStatus.x))
                const keyboardReady = virtualKeyboardButton.visible && virtualKeyboardButton.width > 0
                    && Math.abs(virtualKeyboardButton.width - virtualKeyboardButton.height) <= 1
                if (powerDock.visible && powerDock.opacity > 0.95 && inBounds && row.width > 0 && row.height > 0
                        && keyboardReady && clearOfControls
                        && mainBlock.mainPasswordBox.visible && art.formVisible && mainStack.opacity > 0.95) {
                    console.log("EMBER_SCREEN_READY", mainBlock.mainPasswordBox.activeFocus)
                }
            }
        }
'''
        screen.write_text(screen.read_text().replace('        id: lockScreenRoot', '        id: lockScreenRoot\n' + sample))
        (root / "config").mkdir()
        (root / "config/kscreenlockerrc").write_text("[Greeter]\nWallpaperPlugin=org.kde.color\n[Greeter][LnF][General]\nshowMediaControls=false\n")
        (root / "runtime").mkdir(mode=0o700)
        bus = root / "bus.conf"
        bus.write_text('<busconfig><type>session</type><listen>unix:tmpdir=/tmp</listen>'
                       '<policy context="default"><allow send_destination="*"/><allow receive_sender="*"/>'
                       '<allow own="*"/></policy></busconfig>')
        env = dict(LANG="C.UTF-8", PATH="/usr/bin:/bin", HOME=str(root), XDG_DATA_HOME=str(root / "data"),
                   XDG_CONFIG_HOME=str(root / "config"), XDG_CACHE_HOME=str(root / "cache"),
                   XDG_RUNTIME_DIR=str(root / "runtime"), QT_QPA_PLATFORM="offscreen",
                   QT_QUICK_BACKEND="software", QT_FORCE_STDERR_LOGGING="1", QT_QPA_PLATFORMTHEME="generic")
        proc = subprocess.run(["dbus-run-session", "--config-file", str(bus), "--", "timeout", "-k", "1", "4",
                               "/usr/lib/kscreenlocker_greet", "--testing"], cwd=root, env=env,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=12)
        if proc.returncode != 124 or "EMBER_SCREEN_READY true" not in proc.stdout or any(
                tag in proc.stdout for tag in ("falling back", "ReferenceError:", "TypeError:", "Binding loop")):
            raise RuntimeError("Isolated KDE greeter check failed.\n" + proc.stdout[-2400:])
        print("Offscreen KDE greeter showed the power row and focused the password field.")
