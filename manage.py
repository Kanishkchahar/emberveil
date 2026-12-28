"""Manage the Emberveil wallpaper and optional per-user interactive layout."""
import argparse
import live
import fcntl
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent
PACKAGE = ROOT / "package"
PLUGIN = "io.github.kanishkchahar.caelestia.lock"
HOME = Path.home()
CONFIG = Path(os.getenv("XDG_CONFIG_HOME") or HOME / ".config") / "kscreenlockerrc"
DATA = Path(os.getenv("XDG_DATA_HOME") or HOME / ".local/share")
STATE = Path(os.getenv("XDG_STATE_HOME") or HOME / ".local/state") / "caelestia-lockscreen"
DEST = DATA / "plasma/wallpapers" / PLUGIN
BACKUP = STATE / "previous.json"
GROUPS = {"WallpaperPlugin": ["Greeter"], "alwaysShowClock": ["Greeter", "LnF", "General"]}
THEME = {"WallpaperPlugin": PLUGIN, "alwaysShowClock": "false"}


def run(*args):
    return subprocess.check_output(args, text=True).rstrip("\n")


def key_args(path, key):
    groups = [arg for group in GROUPS[key] for arg in ("--group", group)]
    return ["--file", str(path), *groups, "--key", key]


def read(path=CONFIG):
    values = {}
    for key in GROUPS:
        value = run("kreadconfig6", *key_args(path, key), "--default", "__unset__")
        values[key] = None if value == "__unset__" else value
    return values


def contents():
    return CONFIG.read_bytes() if CONFIG.exists() else b""


def apply(values, original):
    # Let KConfig handle nested groups and escaping, then commit both keys together.
    CONFIG.parent.mkdir(parents=True, exist_ok=True)
    if CONFIG.is_symlink():
        raise RuntimeError(f"Refusing to replace a symlink at {CONFIG}")
    with tempfile.TemporaryDirectory(dir=CONFIG.parent) as work:
        draft = Path(work) / CONFIG.name
        draft.write_bytes(original)
        for key, value in values.items():
            args = ["--delete"] if value is None else ["--", value]
            run("kwriteconfig6", *key_args(draft, key), *args)
        if read(draft) != values or contents() != original:
            raise RuntimeError("Settings changed or could not be verified. Close System Settings and retry.")
        os.replace(draft, CONFIG)


def check():
    if not Path("/usr/lib/kscreenlocker_greet").is_file():
        raise RuntimeError("Expected Arch KDE Plasma's /usr/lib/kscreenlocker_greet.")
    for name in ("kreadconfig6", "kwriteconfig6", "kpackagetool6"):
        if not shutil.which(name):
            raise RuntimeError(f"Missing {name}")
    version = run("env", "QT_QPA_PLATFORM=offscreen", "plasmashell", "--version")
    if not version.startswith("plasmashell 6."):
        raise RuntimeError(f"Expected Plasma 6, found {version}")
    if "alwaysShowClock" not in Path("/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/config.xml").read_text():
        raise RuntimeError("KDE's lock screen clock setting has changed. Review compatibility first.")
    if json.loads((PACKAGE / "metadata.json").read_text())["KPlugin"]["Id"] != PLUGIN:
        raise RuntimeError("Unexpected plugin ID")
    subprocess.run([sys.executable, ROOT / "render.py", "1280x720"], check=True)
    print(f"Wallpaper rendered successfully on {version}.")


def managed():
    if DEST.is_symlink() or (DEST.exists() and not (DEST / ".caelestia-managed").is_file()):
        raise RuntimeError(f"Refusing to replace an unmanaged package at {DEST}")
    return DEST.exists()


def install():
    check()
    original = contents()
    previous = read()
    exists = managed()
    if not BACKUP.exists():
        if previous["WallpaperPlugin"] == PLUGIN or exists:
            raise RuntimeError("Found an existing installation without its backup. Refusing to overwrite it.")
        (STATE / "kscreenlockerrc.before").write_bytes(original)
        temp = STATE / "previous.tmp"
        temp.write_text(json.dumps(previous, indent=2))
        temp.replace(BACKUP)
    elif previous["WallpaperPlugin"] not in (PLUGIN, None, "org.kde.image"):
        raise RuntimeError("Another wallpaper is now selected. Uninstall first to keep its settings.")
    DEST.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEST.parent) as work:
        staged, old = Path(work) / "package", Path(work) / "old"
        shutil.copytree(PACKAGE, staged)
        (staged / ".caelestia-managed").touch()
        if exists:
            DEST.rename(old)
        try:
            staged.rename(DEST)
            run("kpackagetool6", "-t", "Plasma/Wallpaper", "-s", PLUGIN)
            apply(THEME, original)
        except BaseException:
            if DEST.exists():
                DEST.rename(staged)
            if exists:
                old.rename(DEST)
            raise
    print(f"Idle wallpaper selected. Backup in {STATE}")


def uninstall():
    if not BACKUP.exists():
        if managed() or read()["WallpaperPlugin"] == PLUGIN:
            raise RuntimeError(f"Backup missing at {BACKUP}. No settings changed.")
        print("Already uninstalled.")
        return
    exists = managed()
    original = contents()
    current = read()
    previous = json.loads(BACKUP.read_text())
    # Keep user changes made in System Settings after installation.
    restored = {k: previous[k] if v == THEME[k] else v for k, v in current.items()}
    if restored != current:
        apply(restored, original)
    if exists:
        shutil.rmtree(DEST)
    BACKUP.unlink()
    print("Emberveil removed. Original settings restored where still managed.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["live", "restore", "preview", "check", "install", "update", "uninstall", "status"])
    action = parser.parse_args().action
    if action == "preview":
        os.execv(sys.executable, [sys.executable, "-B", str(ROOT / "interactive/preview.py")])
    if action == "check":
        return check()
    if action == "status":
        print("Package present:", DEST.is_dir(), "Backup present:", BACKUP.exists())
        print("Lock screen settings:", read())
        live.status(DATA)
        return
    if os.geteuid() == 0:
        raise RuntimeError("Run as your desktop user without sudo.")
    os.umask(0o077)
    STATE.mkdir(parents=True, exist_ok=True)
    with (STATE / "manage.lock").open("w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if action in ("uninstall", "restore"):
            live.remove(DATA)
            if action == "uninstall":
                uninstall()
        elif action == "live" or (action == "update" and (DATA / live.REL / live.MARK).is_file()):
            live.install(DATA)
        else:
            install()


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, subprocess.SubprocessError, ValueError, KeyError) as exc:
        sys.exit(f"Emberveil: {exc}")
