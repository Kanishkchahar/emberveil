import QtQuick

Item {
    id: backdrop
    // Only the foreground fades. Keep the gradient and photo at their
    // final brightness even while Qt prepares the first frame.
    property real progress: 0
    NumberAnimation on progress {
        from: 0
        to: 1
        duration: 480
        easing.type: Easing.InOutSine
    }

    HoverHandler {
        id: pointer
    }
    Image {
        anchors.fill: parent
        source: "../assets/background.jpg"
        fillMode: Image.PreserveAspectCrop
        scale: 1.045
        transform: Translate {
            x: pointer.hovered ? (pointer.point.position.x / Math.max(1, backdrop.width) - 0.5) * 12 : 0
            y: pointer.hovered ? (pointer.point.position.y / Math.max(1, backdrop.height) - 0.5) * 8 : 0
            Behavior on x { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        }
        SequentialAnimation on scale {
            running: backdrop.progress === 1
            loops: Animation.Infinite
            NumberAnimation { from: 1.045; to: 1.085; duration: 20000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.085; to: 1.045; duration: 20000; easing.type: Easing.InOutSine }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#880d0b0a" }
            GradientStop { position: 0.42; color: "#380d0b0a" }
            GradientStop { position: 1; color: "#cc0d0b0a" }
        }
    }
}
