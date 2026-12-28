import QtQuick
import org.kde.plasma.private.sessions
import "visuals"

SystemButtons {
    id: dock
    required property QtObject session
    signal unlockRequested()
    canSwitchUser: session.canSwitchUser
    canSleep: session.canSuspend
    canReboot: session.canReboot
    canPowerOff: session.canShutdown

    property string pendingAction: ""
    property bool submitted: false

    function cancel() {
        cancelConfirm()
        pendingAction = ""
        submitted = false
        expiry.stop()
    }

    onRequested: action => {
        cancel()
        if (action === "Switch User") {
            if (canSwitchUser) session.switchUser()
            return
        }
        if (action === "Sleep") {
            if (canSleep) session.suspend()
            return
        }
        pendingAction = action
        expiry.restart()
        unlockRequested()
    }

    // Only a new submission followed by KDE's success signal can open a
    // confirmation dialog. Never run a power action directly from the locker.
    function afterUnlock() {
        const action = submitted ? pendingAction : ""
        cancel()
        if (action === "Reboot" && canReboot)
            session.requestReboot(SessionManagement.ConfirmationMode.ForcePrompt)
        else if (action === "Power off" && canPowerOff)
            session.requestShutdown(SessionManagement.ConfirmationMode.ForcePrompt)
    }

    onActiveConfirmIndexChanged: if (hasActiveConfirm) {
        pendingAction = ""
        submitted = false
        expiry.stop()
    }
    onVisibleChanged: if (!visible) cancel()
    Timer {
        id: expiry
        interval: 20000
        onTriggered: dock.cancel()
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 10
        width: notice.implicitWidth + 24
        height: 32
        radius: 8
        color: dock.themeColors.subComponents
        border.color: dock.themeColors.primary
        visible: dock.pendingAction !== ""
        Text {
            id: notice
            anchors.centerIn: parent
            text: "Unlock to confirm " + dock.pendingAction.toLowerCase() + "  ·  Esc cancels"
            color: dock.themeColors.text
            font.pixelSize: 13
        }
    }
}
