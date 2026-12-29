pragma ComponentBehavior: Bound
import Qt5Compat.GraphicalEffects
import QtQuick

Item {
    id: root
    objectName: "portraitRing"
    signal activated()
    TapHandler { onTapped: root.activated() }

    required property var themeColors
    property bool reducedMotion: false
    property color backdropColor: "#713522"

    property real loadingPulse: 1
    scale: loadingPulse * (hovered && !reducedMotion ? 1.012 : 1)
    Behavior on scale { NumberAnimation { duration: 120 } }
    SequentialAnimation on loadingPulse {
        running: root.isLoading && !root.reducedMotion
        loops: Animation.Infinite
        NumberAnimation { to: 1.025; duration: 800; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 800; easing.type: Easing.InOutSine }
    }
    onIsLoadingChanged: if (!isLoading) loadingPulse = 1
    z: 2

    readonly property bool effectsSupported: GraphicsInfo.api !== GraphicsInfo.Software
    property real popoutHeight: 36
    property bool hovered: false
    property bool isLoading: false
    property real pointerTiltX: 0
    property real pointerTiltY: 0
    readonly property real targetRadius: Math.min(width, height) / 2

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        onEntered: root.hovered = true
        onExited: {
            root.hovered = false;
            root.pointerTiltX = 0;
            root.pointerTiltY = 0;
        }
        onPositionChanged: function (mouse) {
            root.pointerTiltX = ((mouse.x / width) - 0.5) * 6;
            root.pointerTiltY = ((mouse.y / height) - 0.5) * 4;
        }
    }

    Item {
        id: card3d
        anchors.fill: parent
        z: 2

        SoftShade {
            anchors.centerIn: parent
            width: parent.width + 52
            height: width
            tint: root.themeColors.primary
            core: 0.73
            opacity: root.hovered ? 0.36 : 0
            Behavior on opacity { enabled: !root.reducedMotion; NumberAnimation { duration: 220 } }
        }

        Rectangle {
            id: shapeMask
            anchors.fill: parent
            radius: root.targetRadius
            antialiasing: true
            color: root.backdropColor
            border.width: 1.5
            border.color: root.hovered || root.isLoading ? root.themeColors.primary
                : Qt.darker(root.themeColors.primary, 1.2)

            Behavior on border.color { enabled: !root.reducedMotion;
                ColorAnimation { duration: 220 }
            }
        }

        // The portrait breaks out of the circle above, while its lower edge stays round.
        Item {
            id: popOutMask
            x: 0
            y: portraitLayer.y
            width: card3d.width
            height: portraitLayer.height
            visible: false

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: parent.height - card3d.height / 2
                color: "#000000"
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: card3d.height
                radius: shapeMask.radius
                antialiasing: true
                color: "#000000"
            }
        }

        Canvas {
            id: cutout
            antialiasing: true
            smooth: true
            visible: !root.effectsSupported
            z: 5
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -22
            width: 600
            height: 624
            scale: 1/3
            readonly property url portraitUrl: Qt.resolvedUrl("../assets/avatar-cutout.png")
            // GraphicsInfo can switch to software after component creation.
            function ensurePortrait() {
                if (available && visible && !isImageLoaded(portraitUrl) && !isImageLoading(portraitUrl))
                    loadImage(portraitUrl)
            }
            onAvailableChanged: ensurePortrait()
            onVisibleChanged: ensurePortrait()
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

        // The foreground portrait lifts and tilts over the steady backdrop.
        // A transparent cutout makes the pop-out edge read clearly; ordinary images
        // still get the same motion while remaining clipped by the avatar frame.
        Item {
            id: portraitLayer
            visible: root.effectsSupported
            x: 0
            y: -root.popoutHeight - ((root.hovered && !root.reducedMotion) ? 5 : 0)
            width: card3d.width
            height: card3d.height + root.popoutHeight
            z: 4
            layer.enabled: root.effectsSupported
            layer.smooth: true
            layer.textureSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
            layer.effect: OpacityMask {
                maskSource: popOutMask
            }

            Behavior on y { enabled: !root.reducedMotion;
                NumberAnimation {
                    duration: (root.hovered && !root.reducedMotion) ? 260 : 420
                    easing.type: Easing.OutCubic
                }
            }

            Image {
                id: cutoutImage
                property var avatarCandidates: ["../assets/avatar-cutout.png", "../assets/avatar.jpg", "../assets/avatar.png", "../assets/avatar.face.icon", "../assets/avatar.face"]
                property int candidateIndex: 0

                function loadNext() {
                    if (candidateIndex < avatarCandidates.length) {
                        source = avatarCandidates[candidateIndex];
                        candidateIndex++;
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: card3d.width * 1.22
                height: card3d.height + root.popoutHeight
                sourceSize.width: 640
                fillMode: Image.PreserveAspectFit
                verticalAlignment: Image.AlignBottom
                mipmap: true
                smooth: true
                antialiasing: true
                asynchronous: true
                scale: (root.hovered && !root.reducedMotion) ? 1.035 : 1.0
                transformOrigin: Item.Bottom
                transform: [
                    Rotation {
                        origin.x: cutoutImage.width / 2
                        origin.y: cutoutImage.height
                        axis.x: 1
                        axis.y: 0
                        axis.z: 0
                        angle: (root.hovered && !root.reducedMotion) ? -2 + root.pointerTiltY : 0

                        Behavior on angle { enabled: !root.reducedMotion;
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }
                    },
                    Rotation {
                        origin.x: cutoutImage.width / 2
                        origin.y: cutoutImage.height
                        axis.x: 0
                        axis.y: 1
                        axis.z: 0
                        angle: (root.hovered && !root.reducedMotion) ? root.pointerTiltX : 0

                        Behavior on angle { enabled: !root.reducedMotion;
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                ]
                layer.enabled: root.effectsSupported
                layer.smooth: true
                layer.textureSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
                layer.effect: DropShadow {
                    radius: 20
                    samples: 25
                    color: "#b5000000"
                    horizontalOffset: 0
                    verticalOffset: 10
                    transparentBorder: true
                }
                onStatusChanged: {
                    if (status === Image.Error)
                        retryTimer.start();
                }
                // Software rendering already draws the cutout with the Canvas.
                onVisibleChanged: if (visible && candidateIndex === 0) loadNext()
                Component.onCompleted: if (visible && candidateIndex === 0) loadNext()

                Timer {
                    id: retryTimer
                    interval: 0
                    onTriggered: cutoutImage.loadNext()
                }

                Behavior on scale { enabled: !root.reducedMotion;
                    SpringAnimation {
                        spring: 7.5
                        damping: 0.65
                    }
                }
            }
        }
    }
}
