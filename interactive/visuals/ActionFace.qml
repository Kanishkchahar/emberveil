import QtQuick

// Only the face animates. The hit area and tooltip stay fixed.
Rectangle {
    id: face
    objectName: "actionFace"
    required property var themeColors
    required property string symbol
    required property bool highlighted
    property bool available: true
    property bool confirming: false
    property bool pressed: false
    property bool reducedMotion: false
    readonly property bool active: available && highlighted

    radius: width / 2
    antialiasing: true
    scale: reducedMotion || !active ? 1 : pressed ? 0.96 : 1.07
    color: confirming ? Qt.tint(themeColors.subComponents, "#44d6505b")
        : active ? Qt.tint(themeColors.subComponents, "#32d99a5e") : themeColors.subComponents
    border.width: 1
    border.color: confirming ? themeColors.error : active ? themeColors.primary : themeColors.outline
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on color { enabled: !face.reducedMotion; ColorAnimation { duration: 150 } }
    Behavior on border.color { enabled: !face.reducedMotion; ColorAnimation { duration: 150 } }

    MaterialIcon {
        anchors.centerIn: parent
        text: face.symbol
        color: face.confirming ? face.themeColors.error
            : face.active ? face.themeColors.primary : face.themeColors.text
        opacity: face.available ? 1 : 0.45
        pointSize: 16 * (face.width || 48) / 48
        Behavior on color { enabled: !face.reducedMotion; ColorAnimation { duration: 150 } }
    }
}
