"""Per-user Emberveil lock screen for Plasma. The preview never handles a real unlock."""
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent
SHELL = "org.kde.plasma.desktop"
REL = Path("plasma/shells") / SHELL
SYSTEM = Path("/usr/share") / REL
LOCK = Path("contents/lockscreen")
MARK = ".emberveil-layout"
# The adapter is intentionally limited to the reviewed KDE QML revisions.
SUPPORTED = {
    "LockScreen.qml": "12d4cff5ae2b439597240dbee684ae862b49a51c9d1eb1747bdb5b5b775125bd",
    "LockScreenUi.qml": "fa777ee2b5a581cab864e73855cf5bc0f08f0e02c58ec712b5eca70294ca5b50",
    "MainBlock.qml": "60f19799ac9c8a198219011fac3de07ede934e61c285e7b3cb11518270d10445",
}


def digest(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()


def manifest(folder):
    return {str(f.relative_to(folder)): digest(f) for f in folder.rglob("*")
            if f.is_file() and f.name != MARK}


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise RuntimeError("KDE layout has changed near " + old[:40])
    return source.replace(old, new)


def build(shell):
    original = manifest(SYSTEM)
    for name, expected in SUPPORTED.items():
        if original.get(str(LOCK / name)) != expected:
            raise RuntimeError(f"Unrecognized KDE {name}. Use the stock layout until reviewed.")
    shutil.copytree(SYSTEM, shell)
    folder = shell / LOCK
    ui = PROJECT / "package/contents/ui"
    parts = PROJECT / "interactive"
    shutil.copytree(ui / "assets", folder / "assets")
    for name in ["Quotes.js", "MainClock.qml"]:
        shutil.copy2(ui / name, folder / name)
    shutil.copytree(parts / "visuals", folder / "visuals",
                    ignore=shutil.ignore_patterns("SystemButtons.qml"))
    frame = folder / "visuals/PasswordFrame.qml"
    frame.write_text(frame.read_text().replace("Checking sample…", "Unlocking…")
                     .replace("sample", "password"))
    shutil.copy2(HERE / "Art.qml", folder / "Art.qml")

    # Style the original KDE controls in place. Keep input, selection of
    # authenticators, suspend, error handling and submission in KDE's code.
    field = (parts / "field.qmlpart").read_text()
    field = replace_once(field, "Preview only. Type sample text.", "Password")
    field = replace_once(field, "readOnly: sessionManager.previewBusy", "")
    field = replace_once(field, 'sequence: "Ctrl+Backspace"', 'sequence: "Ctrl+Backspace"\n                enabled: passwordBox.activeFocus')
    block = folder / "MainBlock.qml"
    text = block.read_text()
    for old, new in [
        ("import QtQuick.Layouts", '''import QtQuick.Layouts
import "visuals"
import "visuals/shapes"
import "visuals/shapes/material-shapes.js" as MaterialShapes'''),
        ("RowLayout {\n        id: passwordLayout", '''Item {
        id: passwordLayout
        Layout.preferredHeight: 48
        PasswordFrame { anchors.centerIn: parent; field: passwordBox; busy: false }'''),
        ("id: passwordBox", "id: passwordBox\n" + field),
        ("id: loginButton", "id: loginButton\n" + (parts / "button.qmlpart").read_text()),
        ("cursorVisible: visible", "cursorVisible: showPassword && activeFocus"),
    ]:
        text = replace_once(text, old, new)
    block.write_text(text)

    screen = folder / "LockScreenUi.qml"
    text = screen.read_text()
    # Leave KDE's uiVisible state machine and timeouts intact. They govern
    # authentication activity independently of the persistent visual layout.
    # Remove KDE's full-screen launch fade together with the stock wallpaper.
    # Emberveil keeps the backdrop opaque and animates only the foreground.
    start = text.index("        PropertyAnimation {\n            id: launchAnimation")
    stop = text.index("        ListModel {", start)
    text = text[:start] + '''        Art {
            id: art
            anchors.fill: parent
            account: kscreenlocker_userName
            formVisible: mainStack.currentItem === mainBlock
            onFocusRequested: mainBlock.mainPasswordBox.forceActiveFocus()
        }

''' + text[stop:]
    text = replace_once(text, '''            anchors {
                left: parent.left
                right: parent.right
            }
            height: lockScreenRoot.height + Kirigami.Units.gridUnit * 3''', '''            width: 460
            height: 660
            scale: art.formScale
            x: art.centerX - width / 2
            y: art.fieldY - height / 2 - 59 * scale
            opacity: art.formOpacity''')
    # Hide a revealed password when KDE deactivates this monitor or goes idle.
    text = replace_once(text, "authenticator.stopAuthenticating();", """mainBlock.mainPasswordBox.showPassword = false;
                authenticator.stopAuthenticating();""")
    text = replace_once(text, 'showUserList: userList.y + mainStack.y > 0', 'showUserList: false')
    text = replace_once(text, 'cursorShape: uiVisible ? Qt.ArrowCursor : Qt.BlankCursor', 'cursorShape: Qt.ArrowCursor')
    screen.write_text(text)
    current = manifest(shell)
    for name, value in original.items():
        if name not in (str(LOCK / screen.name), str(LOCK / block.name)) and current.get(name) != value:
            raise RuntimeError("Unexpected file difference in " + name)
    if manifest(SYSTEM) != original:
        raise RuntimeError("Plasma changed during staging. Retry after the update.")
    (shell / MARK).write_text(json.dumps({"original": original, "files": current}, indent=2))


def managed(shell):
    if shell.is_symlink() or (shell.exists() and not (shell / MARK).is_file()):
        raise RuntimeError(f"Unmanaged Plasma shell at {shell}. No changes made.")
    return shell.is_dir()


def remove(data):
    shell = data / REL
    if managed(shell):
        # Rename first so the system package is immediately visible, and
        # retain any edits in the previous layout outside Plasma's search path.
        archive = Path(tempfile.mkdtemp(prefix="layout-", dir=archive_root(data)))
        shell.rename(archive / "shell")
        print(f"Restored the system shell. Previous layout saved in {archive}")


def archive_root(data):
    path = data / "emberveil/previous"
    path.mkdir(mode=0o700, parents=True, exist_ok=True)
    return path


def status(data):
    shell = data / REL
    if not managed(shell):
        print("Interactive layout: off")
        return
    meta = json.loads((shell / MARK).read_text())
    if meta["original"] != manifest(SYSTEM):
        print("KDE changed. Run ./install.sh live or ./install.sh restore.")
    elif meta["files"] != manifest(shell):
        print("Local shell files changed. Check the layout or run ./install.sh restore.")
    else:
        print("Interactive layout: installed and matches the current system package")


def install(data):
    if not data.is_absolute() or data.resolve() == Path("/usr/share"):
        raise RuntimeError("Expected an absolute per-user XDG data directory.")
    shell = data / REL
    exists = managed(shell)
    default = os.getenv("PLASMA_DEFAULT_SHELL") or SHELL
    selected = subprocess.check_output(["kreadconfig6", "--file", "plasmashellrc", "--group", "Shell",
                                        "--key", "ShellPackage", "--default", default], text=True).strip()
    if selected and selected != SHELL:
        raise RuntimeError("A different Plasma shell is selected. No changes made.")
    shell.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".emberveil-", dir=shell.parent) as staging:
        stage = Path(staging)
        candidate = stage / "data" / REL
        build(candidate)
        from .smoke import test
        test(stage)
        if json.loads((candidate / MARK).read_text())["original"] != manifest(SYSTEM):
            raise RuntimeError("KDE changed during verification. Retry after the update.")
        if managed(shell) != exists:
            raise RuntimeError("Local shell changed during staging.")
        if exists:
            old = Path(tempfile.mkdtemp(prefix="layout-", dir=archive_root(data))) / "shell"
            shell.rename(old)
        try:
            candidate.rename(shell)
        except BaseException:
            if exists:
                old.rename(shell)
            raise
    print("Interactive Emberveil installed for the next lock. Restore with ./install.sh restore.")
