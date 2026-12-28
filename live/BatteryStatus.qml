import QtQuick
import org.kde.plasma.private.battery
import org.kde.ki18n
import "visuals"

Row {
    id: status
    required property var themeColors
    required property real uiScale
    readonly property color accent: !battery.pluggedIn && battery.percent <= 15
        ? themeColors.error : themeColors.primary

    BatteryControlModel { id: battery }
    FontLoader { id: sans; source: "assets/google-sans-flex/GoogleSansFlex.ttf" }
    visible: battery.hasInternalBatteries && battery.hasCumulative
    spacing: 7 * uiScale
    Accessible.role: Accessible.StaticText
    Accessible.name: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Battery at %1%", battery.percent)

    MaterialIcon {
        visible: battery.pluggedIn
        anchors.verticalCenter: parent.verticalCenter
        text: "\uea0b"
        pointSize: 13 * status.uiScale
        color: status.accent
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 25 * status.uiScale
        height: 14 * status.uiScale
        radius: 4 * status.uiScale
        color: "transparent"
        border.color: status.accent
        border.width: Math.max(1, Math.round(1.35 * status.uiScale))
        Rectangle {
            anchors.left: parent.right
            anchors.leftMargin: status.uiScale
            anchors.verticalCenter: parent.verticalCenter
            width: 2 * status.uiScale
            height: 6 * status.uiScale
            radius: width / 2
            color: status.accent
        }
        Rectangle {
            x: 3 * status.uiScale
            anchors.verticalCenter: parent.verticalCenter
            width: (parent.width - 2 * x) * battery.percent / 100
            height: parent.height - 2 * x
            radius: 1.5 * status.uiScale
            color: status.accent
        }
    }
    Text {
        leftPadding: 3 * status.uiScale
        text: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "%1%", battery.percent)
        font.family: sans.name
        font.pixelSize: Math.round(16 * status.uiScale)
        font.weight: Font.Medium
        color: status.themeColors.text
    }
}
