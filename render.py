"""Preview the wallpaper in an ordinary window or check it offscreen."""
import os
import sys
from pathlib import Path

preview = sys.argv[1:] == ["preview"]
if not preview:
    os.environ.update(QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software")

from PySide6.QtCore import QUrl, QTimer, Qt
from PySide6.QtQuick import QQuickView
from PySide6.QtGui import QGuiApplication, QShortcut, QKeySequence

app = QGuiApplication([])
view = QQuickView()
warnings = []
view.engine().warnings.connect(lambda errors: warnings.extend(errors))
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.setSource(QUrl.fromLocalFile(str(Path(__file__).resolve().parent / "package/contents/ui/Scene.qml")))
if not view.rootObject():
    sys.exit("Scene could not load")
if preview:
    view.setTitle("Emberveil preview — Esc to close · This window does not lock the screen")
    size = app.primaryScreen().availableSize() * 0.8
    view.resize(size)
    close = QShortcut(QKeySequence(Qt.Key_Escape), view)
    close.activated.connect(view.close)
else:
    width, height = map(int, sys.argv[1].split("x"))
    view.resize(width, height)
    QTimer.singleShot(1150, app.quit)
view.show()
app.exec()
if not preview:
    frame = view.grabWindow()
    if frame.isNull() or warnings or (len(sys.argv) > 2 and not frame.save(sys.argv[2])):
        sys.exit("Rendering failed or the scene raised QML warnings")
