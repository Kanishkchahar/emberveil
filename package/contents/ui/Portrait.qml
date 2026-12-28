import QtQuick

Item {
    id: portrait
    property bool interactive: false
    signal activated()
    required property string account
    required property string family

    SoftShade {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 124
        width: 444; height: 184
        tint: "#870f0b09"
        core: 0.2
    }
    Rectangle {
        id: ring
        antialiasing: true
        objectName: "portraitRing"
        scale: motion.containsMouse ? 1.055 : 1
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        MouseArea {
            id: motion
            anchors.fill: parent
            enabled: portrait.interactive
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: portrait.activated()
        }
        width: 164
        height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#713522"
        border.width: 2
        border.color: "#d99a5e"

        // Clip the bottom of the cutout and leave the top open. Render once at
        // high resolution so the same silhouette works with software rendering.
        Canvas {
            id: cutout
            antialiasing: true
            smooth: true
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -22
            width: 600
            height: 624
            scale: 1/3
            readonly property url portraitUrl: Qt.resolvedUrl("assets/avatar-cutout.png")
            Component.onCompleted: loadImage(portraitUrl)
            onImageLoaded: requestPaint()
            onPaint: {
                if (!isImageLoaded(portraitUrl)) return
                const ctx = getContext("2d")
                ctx.reset()
                ctx.imageSmoothingEnabled = true
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(54, 0)
                ctx.lineTo(546, 0)
                ctx.arc(300, 378, 246, 0, Math.PI)
                ctx.closePath()
                ctx.clip()
                ctx.drawImage(portraitUrl, 0, 24, 600, 600)
                ctx.restore()
            }
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        y: 202
        color: "#f2ebe1"
        horizontalAlignment: Text.AlignHCenter
        font.family: portrait.family
        font.pixelSize: 20
        font.weight: Font.Medium
        font.letterSpacing: 0.5
        textFormat: Text.PlainText
        text: portrait.account
        elide: Text.ElideRight
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !portrait.interactive
        y: 246
        width: 204
        height: 46
        radius: 23
        color: "#dc211b16"
        border.color: "#60d99a5e"

        Row {
            anchors.centerIn: parent
            spacing: 12
            Item {
                width: 15
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 11
                    height: 13
                    radius: 5.5
                    color: "transparent"
                    border.width: 2
                    border.color: "#edaf73"
                }
                Rectangle {
                    y: 7
                    width: 15
                    height: 11
                    radius: 3
                    color: "#edaf73"
                    Rectangle {
                        anchors.centerIn: parent
                        width: 3
                        height: 5
                        radius: 1.5
                        color: "#40291a"
                    }
                }
            }
            Text {
                text: qsTr("Type to unlock")
                color: "#f7efe4"
                font.family: portrait.family
                font.pixelSize: 16
                font.letterSpacing: 0.4
            }
        }
    }
}
