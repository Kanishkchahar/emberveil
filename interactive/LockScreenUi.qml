// Sample-only window. No authentication or system power actions.
import QtQuick
import QtCore
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import "visuals"

Rectangle {
    id: preview
    objectName: "previewHost"
    color: "#12100e"
    clip: true
    property int submissions: 0
    property int simulations: 0
    property string feedback: ""
    property bool twelveHour: false
    property int offset: 0
    property date now: new Date()
    property real reveal: 0
    property real formReveal: 0
    property real artReveal: 0
    property real pointerX: 0
    property real pointerY: 0
    readonly property bool stacked: width < height * 1.1
    readonly property var ink: ({
        text: "#f2ebe1", secondary: "#b2a596", primary: "#d99a5e",
        onPrimary: "#241812", subComponents: "#241f1b", outline: "#3d342c",
        inverseOnSurface: "#d99a5e", error: "#f28b82"
    })
    readonly property var light: ({
        text: "#f7efe4", secondary: "#dfd0bc", primary: "#b7804f",
        onPrimary: "#241812", subComponents: "#2a211b", outline: "#40ffffff",
        inverseOnSurface: "#685348", error: "#ffb4a0"
    })
    function notify(message) {
        feedback = message
        dismiss.restart()
    }
    Timer { id: dismiss; interval: 2000; onTriggered: preview.feedback = "" }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: preview.now = new Date() }
    FontLoader { id: sans; source: "assets/google-sans-flex/GoogleSansFlex.ttf" }

    ParallelAnimation {
        running: true
        NumberAnimation { target: preview; property: "reveal"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 120 }
            NumberAnimation { target: preview; property: "artReveal"; to: 1; duration: 1200; easing.type: Easing.OutExpo }
        }
        SequentialAnimation {
            PauseAnimation { duration: 250 }
            NumberAnimation { target: preview; property: "formReveal"; to: 1; duration: 1000; easing.type: Easing.OutExpo }
        }
    }
    HoverHandler {
        onPointChanged: {
            preview.pointerX = (point.position.x / Math.max(1, preview.width) - 0.5) * 12
            preview.pointerY = (point.position.y / Math.max(1, preview.height) - 0.5) * 8
        }
    }
    Image {
        anchors.fill: parent
        source: "assets/background.jpg"
        fillMode: Image.PreserveAspectCrop
        opacity: preview.artReveal
        transform: Translate {
            x: preview.pointerX
            y: preview.pointerY
            Behavior on x { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        }
        SequentialAnimation on scale {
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
    Item {
        id: stage
        width: preview.stacked ? 820 : 1920
        height: preview.stacked ? 1440 : 1080
        anchors.centerIn: parent
        scale: Math.min(parent.width / width, parent.height / height)
        opacity: preview.reveal
        Item {
            x: preview.stacked ? 65 : 104
            y: preview.stacked ? 130 : 276
            width: 690; height: 524
            opacity: preview.artReveal
            transform: Translate { x: -28 * (1 - preview.artReveal) }
            Text {
                width: parent.width
                horizontalAlignment: preview.stacked ? Text.AlignHCenter : Text.AlignLeft
                text: Qt.formatDateTime(preview.now, "dddd  •  d MMMM").toUpperCase()
                font.family: sans.name
                font.pixelSize: 13
                font.letterSpacing: 4
                color: preview.light.secondary
                opacity: 0.85
            }
            MainClock {
                objectName: "clock"
                x: preview.stacked ? (parent.width - width) / 2 : 0
                y: 62
                centerScale: 1.48
                currentTime: preview.now
                themeColors: preview.light
                ap: preview.twelveHour
                reducedMotion: false
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: preview.twelveHour = !preview.twelveHour
                }
            }
            Item {
                objectName: "quote"
                y: 358; width: 690; height: 166
                RandomQuote {
                    id: quote
                    themeColors: preview.light
                    centered: preview.stacked
                    maxWidth: parent.width
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { preview.offset++; quote.nextQuote() }
                }
            }
        }
        Item {
            id: form
            x: preview.stacked ? 250 : 1325
            y: preview.stacked ? 810 : 302
            width: 320; height: 300
            scale: preview.stacked ? 1.3 : 1
            opacity: preview.formReveal
            transform: Translate { y: 24 * (1 - preview.formReveal) }
            Avatar {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 164; height: 164
                themeColors: preview.ink
                popoutHeight: 44
                isLoading: samplePulse.running
                onActivated: block.mainPasswordBox.forceActiveFocus()
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 202
                text: decodeURIComponent(StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().split("/").pop())
                textFormat: Text.PlainText
                font.family: sans.name
                font.pixelSize: 20
                font.weight: Font.Medium
                font.letterSpacing: 0.5
                color: preview.ink.text
            }
            Keyboards.KeyboardLayout { id: layouts }
            Text {
                anchors.right: parent.right
                y: 219
                text: (layouts.layoutsList[layouts.layout]?.shortName || "").toUpperCase()
                font.family: sans.name
                font.pixelSize: 11
                color: preview.ink.secondary
            }
            Timer {
                id: samplePulse
                interval: 850
                onTriggered: preview.notify("Sample submitted  ·  Input cleared")
            }
            MainBlock {
                id: block
                width: 430; height: 410
                anchors.horizontalCenter: parent.horizontalCenter
                y: 1
                previewBusy: samplePulse.running
                lockScreenUiVisible: true
                showUserList: false
                actionItemsVisible: false
                actionItems: [Item { visible: false }]
                focus: true
                onPasswordResult: {
                    mainPasswordBox.clear()
                    mainPasswordBox.forceActiveFocus()
                    preview.submissions++
                    samplePulse.restart()
                }
                Component.onCompleted: mainPasswordBox.forceActiveFocus()
            }
        }
        SystemButtons {
            id: dock
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 54
            themeColors: preview.ink
            opacity: preview.formReveal
            onSimulated: action => {
                preview.simulations++
                preview.notify(action + "  ·  Preview only")
            }
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(10, parent.height * 0.035)
        width: parent.width - 24
        horizontalAlignment: Text.AlignHCenter
        color: "#dfd0bc"
        font.family: sans.name
        font.pixelSize: 14
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 9
        text: preview.feedback || "Preview only  ·  Use sample text  ·  Esc to close"
    }
    Shortcut {
        sequence: "Esc"
        onActivated: {
            if (dock.hasActiveConfirm) dock.cancelConfirm()
            else if (block.mainPasswordBox.length) block.mainPasswordBox.clear()
            else Qt.quit()
        }
    }
}
