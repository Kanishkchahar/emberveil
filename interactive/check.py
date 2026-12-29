"""Exercise the preview with generated, non-secret input only."""
import sys
from PySide6.QtTest import QSignalSpy, QTest
from PySide6.QtCore import QDateTime, QPoint, QPointF, Qt

def verify(view):
    def walk(item):
        yield item
        for child in item.childItems():
            yield from walk(child)

    def item(name):
        return next(child for child in walk(view.rootObject()) if child.objectName() == name)

    def point(name, ratio=0.5):
        node = item(name)
        return node.mapToScene(QPointF(node.width()*ratio, node.height()/2)).toPoint()

    def click(name, ratio=0.5):
        QTest.mouseClick(view, Qt.LeftButton, Qt.NoModifier, point(name, ratio))
        QTest.qWait(70)

    view.resize(1440,810)
    QTest.qWait(1550)
    # Allow occasional clock, battery and caret updates, never continuous frames.
    frames = QSignalSpy(view.frameSwapped)
    QTest.qWait(650)
    assert frames.count() <= 5, f"Idle screen rendered {frames.count()} frames in 650 ms"
    # Simulate the end of a minute without depending on the wall clock.
    clock = item("clock")
    clock.setProperty("currentTime", QDateTime.fromMSecsSinceEpoch(59930))
    QTest.qWait(250)
    assert abs(clock.property("currentTime").msecsTo(QDateTime.currentDateTime())) < 1000
    host, field = item("previewHost"), item("emberveilInput")
    for size in [(1440,810), (800,600), (540,960)]:
        view.resize(*size)
        QTest.qWait(100)
        before = point("emberveilInput")
        for p in (QPoint(50,40), point("clock"), point("quote"), point("portraitRing")):
            QTest.mouseMove(view, p)
            QTest.qWait(160)
        assert field.isVisible() and before == point("emberveilInput")
        assert before.x() < size[0] and before.y() < size[1]
        assert item("portraitRing").scale() > 1
        if len(sys.argv) > 2 and size == (1440,810):
            QTest.mouseMove(view, QPoint(25,25))
            QTest.qWait(300)
            assert view.grabWindow().save(sys.argv[2])
        old = host.property("twelveHour")
        click("clock")
        assert old != host.property("twelveHour")
        old = host.property("offset")
        click("quote")
        assert old+1 == host.property("offset")
        click("portraitRing")
        assert field.hasActiveFocus()
        assert not item("clear").isVisible() and not item("reveal").isVisible()
        assert item("placeholder").property("text") == "Password"
        assert item("passwordFrame").width() == 320 and item("passwordFrame").height() == 48
        n = host.property("submissions")
        click("emberveilSubmit")
        assert host.property("submissions") == n
        click("emberveilInput")
        assert field.hasActiveFocus() and field.opacity() == 0
        for key in "abcdefghij":
            QTest.keyClick(view, key)
        assert field.property("length") == 10 and not field.property("showPassword")
        assert item("sampleMask").property("count") == 10
        # Clicking inside the mask can re-enable Qt's built-in caret.
        click("emberveilInput", 0.9)
        assert field.hasActiveFocus() and field.opacity() == 0
        assert item("clear").isVisible() and item("reveal").isVisible()
        click("reveal")
        assert field.property("showPassword") and field.opacity() == 1
        click("reveal")
        assert not field.property("showPassword") and field.opacity() == 0
        click("reveal")
        if size == (1440,810):
            QTest.qWait(5300)
            assert not field.property("showPassword") and field.opacity() == 0
        click("clear")
        assert not field.property("length") and not field.property("showPassword")
        QTest.keyClick(view, Qt.Key_A)
        QTest.keyClick(view, Qt.Key_Escape)
        assert not field.property("length") and view.isVisible()
        for key in 'a b':
            QTest.keyClick(view, key)
        QTest.keyClick(view, Qt.Key_Backspace, Qt.ControlModifier)
        assert not field.property("length")
        QTest.keyClick(view, Qt.Key_X)
        click("emberveilSubmit")
        assert host.property("submissions") == n+1
        assert not field.property("length") and not field.property("showPassword")
        assert item("passwordFrame").property("busy")
        QTest.keyClick(view, Qt.Key_X)
        assert not field.property("length")
        QTest.qWait(950)
        assert not item("passwordFrame").property("busy")
        click("emberveilInput")
        QTest.keyClick(view, Qt.Key_X)
        QTest.keyClick(view, Qt.Key_Return)
        QTest.qWait(100)
        assert host.property("submissions") == n+2 and not field.property("length")
        buttons = [point("power" + str(i)) for i in (3, 0, 1, 2)]
        assert all(a.x() < b.x() and a.y() == b.y() for a, b in zip(buttons, buttons[1:]))
        QTest.mouseMove(view, buttons[0])
        QTest.qWait(230)
        face = next(c for c in item("power3").childItems() if c.objectName() == "actionFace")
        assert face.scale() > 1 and point("power3") == buttons[0]
        simulations = host.property("simulations")
        click("power3")
        assert host.property("simulations") == simulations + 1
        assert "Switch User" in host.property("feedback")
        click("power1")
        assert host.property("simulations") == simulations + 1
        QTest.keyClick(view, Qt.Key_Escape)
        assert view.isVisible()
        print(f"{size} passed pointer, clock, quote, masking, reveal, clear, Esc, Ctrl+Backspace, submit and power cancellation checks")
