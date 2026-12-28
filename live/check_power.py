"""Click the installed controls against a fake session in the temporary test home."""
from pathlib import Path
import shutil
import sys
import tempfile

from PySide6.QtCore import QPointF, Qt, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickItem, QQuickView
from PySide6.QtTest import QTest

app = QGuiApplication([])
view = QQuickView()
source = Path(sys.argv[1])
temporary = tempfile.TemporaryDirectory()
probe = Path(temporary.name) / "PowerTest.qml"
shutil.copy2(source / "PowerButtons.qml", probe.parent)
shutil.copytree(source / "visuals", probe.parent / "visuals")
probe.write_text('''import QtQuick
Item {
    width: 600; height: 180
    property string result: ""
    PowerButtons {
        objectName: "dock"
        anchors.centerIn: parent
        themeColors: ({text:"white", primary:"orange", error:"red", subComponents:"black", outline:"gray"})
        session: QtObject {
            property bool canSwitchUser: true
            property bool canSuspend: true
            property bool canReboot: true
            property bool canShutdown: true
            function switchUser() { result += "switch" }
            function suspend() { result += "sleep" }
            function requestReboot(mode) { result += "reboot" + mode }
            function requestShutdown(mode) { result += "power" + mode }
        }
    }
}''')
view.setSource(QUrl.fromLocalFile(str(probe)))
view.show()
QTest.qWait(100)
root = view.rootObject()
dock = root.findChild(QQuickItem, "dock")


def click(index):
    button = dock.findChild(QQuickItem, "power" + str(index))
    assert button.isVisible() and button.width() > 0
    pos = button.mapToScene(QPointF(button.width() / 2, button.height() / 2))
    QTest.mouseClick(view, Qt.LeftButton, Qt.NoModifier, pos.toPoint())


click(1)
click(1)
assert dock.property("pendingAction") == "Reboot"
click(3)
assert root.property("result") == "switch" and not dock.property("pendingAction")
dock.setProperty("canSwitchUser", False)
click(3)
assert root.property("result") == "switch"
root.setProperty("result", "")
click(0)
assert root.property("result") == "sleep"
dock.setProperty("canSleep", False)
click(0)
assert root.property("result") == "sleep"
for index, expected in [(1, "reboot1"), (2, "power1")]:
    root.setProperty("result", "")
    click(index)
    assert dock.property("hasActiveConfirm") and not dock.property("pendingAction")
    click(index)
    assert dock.property("pendingAction") and not root.property("result")
    dock.afterUnlock()  # No new password submission
    assert not root.property("result")
    click(index)
    click(index)
    dock.setProperty("submitted", True)
    dock.cancel()
    dock.afterUnlock()
    assert not root.property("result")
    click(index)
    click(index)
    dock.setProperty("submitted", True)
    assert not root.property("result")
    dock.afterUnlock()
    dock.afterUnlock()
    assert root.property("result") == expected  # KDE ForcePrompt is 1
view.close()
print("All four buttons passed mock session and confirmation checks.")
