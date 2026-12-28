import QtQuick

Item {
    id: root

    required property var themeColors
    property bool reducedMotion: false

    property int activeConfirmIndex: -1
    property bool canSwitchUser: true
    property bool canSleep: true
    property bool canReboot: true
    property bool canPowerOff: true
    signal requested(string action)
    readonly property bool hasActiveConfirm: activeConfirmIndex >= 0
    readonly property bool pointerOverAction: switchBtn.hovered || sleepBtn.hovered || rebootBtn.hovered || powerBtn.hovered

    implicitWidth: actions.implicitWidth
    implicitHeight: actions.implicitHeight

    function cancelConfirm() {
        confirmTimer.stop();
        activeConfirmIndex = -1;
    }

    Timer {
        id: confirmTimer
        interval: 3000
        onTriggered: root.activeConfirmIndex = -1
    }

    component ActionButton: Item {
        id: button

        required property int index
        objectName: "power" + index
        required property string iconText
        required property string labelText
        property string confirmText
        property string statusText
        property bool actionAvailable: true
        signal triggered

        readonly property bool focused: activeFocus
        readonly property bool confirming: root.activeConfirmIndex === index
        readonly property string hint: confirming ? confirmText : (statusText || labelText)
        readonly property alias hovered: hitArea.containsMouse
        readonly property bool showHint: confirming || (!root.hasActiveConfirm
            && (hovered || (!root.pointerOverAction && (statusText.length > 0 || (focused)))))

        function triggerAction() {
            if (!enabled || !actionAvailable)
                return;
            if (confirmText.length === 0 || confirming) {
                root.cancelConfirm();
                triggered();
            } else {
                root.activeConfirmIndex = index;
                confirmTimer.restart();
            }
        }

        activeFocusOnTab: actionAvailable
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) triggerAction() }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) triggerAction() }
        Keys.onSpacePressed: event => { if (!event.isAutoRepeat) triggerAction() }
        Accessible.role: Accessible.Button
        Accessible.name: hint
        Accessible.focusable: actionAvailable
        Accessible.focused: focused
        Accessible.onPressAction: triggerAction()

        width: 48
        height: width
        ActionFace {
            anchors.fill: parent
            themeColors: root.themeColors
            symbol: button.iconText
            highlighted: button.hovered || button.focused
            pressed: hitArea.pressed
            confirming: button.confirming
            available: button.actionAvailable
            reducedMotion: root.reducedMotion
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: 10
            width: hintLabel.implicitWidth + 20
            height: 28
            radius: 8
            color: root.themeColors.subComponents
            border.width: 1
            border.color: button.confirming ? root.themeColors.error : root.themeColors.outline
            visible: button.showHint

            Text {
                id: hintLabel
                anchors.centerIn: parent
                text: button.hint
                color: button.confirming ? root.themeColors.error : root.themeColors.text
                font.family: "Rubik"
                font.pixelSize: 13
            }
        }

        MouseArea {
            id: hitArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: button.actionAvailable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: button.triggerAction()
        }
    }

    Row {
        id: actions
        spacing: 12

        ActionButton {
            id: switchBtn
            index: 3
            actionAvailable: root.canSwitchUser
            iconText: "\ue9ed"
            labelText: actionAvailable ? "Switch User" : "Switch User unavailable"
            onTriggered: root.requested("Switch User")
        }

        ActionButton {
            id: sleepBtn
            index: 0
            actionAvailable: root.canSleep
            iconText: "\uef44"
            labelText: actionAvailable ? "Sleep" : "Sleep unavailable"
            onTriggered: root.requested("Sleep")
        }

        ActionButton {
            id: rebootBtn
            index: 1
            iconText: "\ue863"
            actionAvailable: root.canReboot
            labelText: actionAvailable ? "Reboot" : "Reboot unavailable"
            confirmText: "Confirm reboot"
            onTriggered: root.requested("Reboot")
        }

        ActionButton {
            id: powerBtn
            index: 2
            iconText: "\ue8ac"
            actionAvailable: root.canPowerOff
            labelText: actionAvailable ? "Power off" : "Power off unavailable"
            confirmText: "Confirm power off"
            onTriggered: root.requested("Power off")
        }
    }
}
