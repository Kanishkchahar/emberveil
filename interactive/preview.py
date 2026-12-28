"""Windowed interactive preview. Never lock the desktop or authenticate."""
from pathlib import Path
import sys
import tempfile
from build import build
from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView

app = QGuiApplication([])
with tempfile.TemporaryDirectory(prefix="emberveil-preview-") as folder:
    qml = build(Path(folder))
    view = QQuickView()
    warnings = []
    view.engine().warnings.connect(lambda errors: warnings.extend(e.toString() for e in errors))
    view.engine().quit.connect(app.quit)
    view.setResizeMode(QQuickView.SizeRootObjectToView)
    view.setSource(QUrl.fromLocalFile(str(qml / "LockScreen.qml")))
    if not view.rootObject():
        for error in view.errors(): print(error.toString())
        sys.exit("Cannot load the preview. Your lock screen was not changed.")
    view.setTitle("Emberveil  ·  Interactive preview  ·  Sample input only")
    view.resize(app.primaryScreen().availableSize() * 0.8)
    view.show()
    if sys.argv[1:2] == ["--check"]:
        from check import verify
        verify(view)
        if warnings: sys.exit("\n".join(warnings))
    else:
        app.exec()
    view.close()
