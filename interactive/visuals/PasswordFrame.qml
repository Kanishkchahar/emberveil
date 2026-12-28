pragma ComponentBehavior: Bound
import QtQuick
import "shapes"
import "shapes/material-shapes.js" as MaterialShapes

Rectangle {
    id: frame
    required property Item field
    required property bool busy
    readonly property bool filled: field.length > 0
    objectName: "passwordFrame"
    width: 320; height: 48
    radius: 24
    antialiasing: true
    color: field.activeFocus ? "#df201b17" : "#cd201b17"
    border.width: 1
    border.color: filled ? "#e6d99a5e" : field.activeFocus ? "#a6d99a5e" : "#5acfb9a0"
    Behavior on color { ColorAnimation { duration: 220 } }
    Behavior on border.color { ColorAnimation { duration: 220 } }
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: frame.radius + 3
        color: "transparent"
        border.width: 2
        border.color: "#d99a5e"
        opacity: frame.field.activeFocus ? 0.16 : 0
        Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        x: 24; y: 1; width: 272; height: 1.2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#00ffffff" }
            GradientStop { position: 0.5; color: frame.filled ? "#45ffead2" : "#25ffead2" }
            GradientStop { position: 1; color: "#00ffffff" }
        }
    }
    TapHandler { onTapped: frame.field.forceActiveFocus() }
    MaterialIcon {
        visible: !frame.busy
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "\ue897"
        pointSize: 14
        color: "#b2a596"
        opacity: frame.filled ? 1 : 0.7
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
    ShapeCanvas {
        id: indicator
        readonly property var shapes: [MaterialShapes.getGem, MaterialShapes.getSunny,
            MaterialShapes.getCookie4Sided, MaterialShapes.getCookie6Sided, MaterialShapes.getVerySunny]
        property int index: 0
        roundedPolygon: shapes[index]()
        x: 17
        width: 22; height: 22
        anchors.verticalCenter: parent.verticalCenter
        color: "#b2a596"
        visible: frame.busy
        Timer {
            interval: 400
            repeat: true
            running: frame.busy
            onTriggered: indicator.index = (indicator.index + 1) % indicator.shapes.length
        }
    }
    Item {
        x: 45; y: 4; width: 162; height: 40
        clip: true
        Text {
            objectName: "placeholder"
            anchors.centerIn: parent
            text: frame.busy ? "Checking sample…" : "Password"
            color: "#b2a596"
            font.family: "Rubik"
            font.pointSize: 11
            opacity: frame.filled ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Mask { anchors.fill: parent; field: frame.field }
    }

    component Tool: Rectangle {
        id: tool
        required property string symbol
        required property string label
        signal triggered()
        width: 28; height: 28; radius: 14
        color: hit.containsMouse ? "#1fffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
        Accessible.name: label
        Accessible.role: Accessible.Button
        Accessible.onPressAction: triggered()
        MaterialIcon {
            anchors.centerIn: parent
            pointSize: 15
            text: tool.symbol
            color: tool.symbol === "\ue8f5" ? "#d99a5e" : "#b2a596"
            opacity: hit.containsMouse ? 1 : 0.75
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tool.triggered()
        }
    }
    Row {
        x: 215; y: 10; spacing: 2
        visible: frame.filled
        Tool {
            objectName: "reveal"
            symbol: frame.field.showPassword ? "\ue8f5" : "\ue8f4"
            label: frame.field.showPassword ? "Hide sample" : "Show sample"
            visible: frame.field.rightActions[0]?.enabled ?? false
            onTriggered: {
                frame.field.rightActions[0].trigger()
                frame.field.forceActiveFocus()
            }
        }
        Tool {
            objectName: "clear"
            symbol: "\ue5cd"
            label: "Clear sample"
            onTriggered: {
                frame.field.clear()
                frame.field.forceActiveFocus()
            }
        }
    }
}
