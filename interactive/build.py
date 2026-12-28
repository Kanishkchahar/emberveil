"""Create a private preview shell using the installed Plasma lock-screen controls."""
import json
from pathlib import Path
import shutil

HERE = Path(__file__).resolve().parent
KDE = Path("/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen")
ID = "io.github.kanishkchahar.emberveil.preview"


def build(data):
    shell = data / "plasma/shells" / ID
    target = shell / "contents/lockscreen"
    ui = HERE.parent / "package/contents/ui"
    shutil.copytree(ui / "assets", target / "assets")
    for name in ("MainClock.qml", "Quotes.js"):
        shutil.copy2(ui / name, target / name)
    (shell / "metadata.json").write_text(json.dumps({
        "KPackageStructure": "Plasma/Shell",
        "KPlugin": {"Id": ID, "Name": "Emberveil Preview", "Version": "1.0"},
        "X-Plasma-APIVersion": "2"
    }))
    for name in ("LockScreen.qml", "PasswordSync.qml", "qmldir", "config.xml"):
        shutil.copy2(KDE / name, target / name)
    shutil.copytree(HERE / "visuals", target / "visuals")
    shutil.copy2(ui / "SoftShade.qml", target / "visuals" / "SoftShade.qml")
    shutil.copy2(HERE / "LockScreenUi.qml", target / "LockScreenUi.qml")

    # Keep Plasma's native field, reveal action, button, keyboard and submit path.
    # The ordinary preview window has no authenticator or biometric providers.
    source = (KDE / "MainBlock.qml").read_text()
    if '    component FailableLabel :' not in source:
        raise RuntimeError("KDE MainBlock layout changed. Check the preview adapter.")
    source = source.split('    component FailableLabel :')[0] + '}\n'
    changes = {
        'import org.kde.kscreenlocker as ScreenLocker': 'import "visuals"\nimport "visuals/shapes"\nimport "visuals/shapes/material-shapes.js" as MaterialShapes',
        'id: sessionManager': 'id: sessionManager\n    property bool previewBusy: false',
        'RowLayout {\n        id: passwordLayout': 'Item {\n        id: passwordLayout\n        Layout.preferredHeight: 48\n        PasswordFrame { anchors.centerIn: parent; field: passwordBox; busy: sessionManager.previewBusy }',
        'cursorVisible: visible': 'cursorVisible: showPassword && activeFocus',
        'const password = passwordBox.text': 'if (!passwordBox.length || sessionManager.previewBusy) return\n        const password = passwordBox.text',
        'id: passwordBox': 'id: passwordBox\n' + (HERE / 'field.qmlpart').read_text(),
        'id: loginButton': 'id: loginButton\n' + (HERE / 'button.qmlpart').read_text(),
        'placeholderText: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:placeholder in text field", "Password")': 'placeholderText: ""',
        'Accessible.name: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button accessible only", "Unlock")': 'Accessible.name: qsTr("Submit preview")',
    }
    for key, value in changes.items():
        if source.count(key) != 1:
            raise RuntimeError("Incompatible Plasma MainBlock.qml at " + key)
        source = source.replace(key, value)
    (target / "MainBlock.qml").write_text(source)
    return target
