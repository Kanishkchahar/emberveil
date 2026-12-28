import QtQuick
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import "visuals"

Rectangle {
    id: artRoot
    required property string account
    required property bool formVisible
    signal focusRequested()
    readonly property real formScale: stage.scale * form.scale
    readonly property real centerX: width / 2 + (form.x + 160 - stage.width / 2) * stage.scale
    readonly property real fieldY: height / 2 + (form.y + 150 - stage.height / 2 + 16 * (1 - backdrop.progress)) * stage.scale + 114 * formScale
    readonly property real formOpacity: backdrop.progress
    color: "#12100e"
    clip: true
    property bool twelveHour: false
    property date now: new Date()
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
    Timer { interval: 1000; running: true; repeat: true; onTriggered: artRoot.now = new Date() }
    FontLoader { id: sans; source: "assets/google-sans-flex/GoogleSansFlex.ttf" }

    Backdrop {
        id: backdrop
        anchors.fill: parent
    }
    Item {
        id: stage
        width: artRoot.stacked ? 820 : 1920
        height: artRoot.stacked ? 1440 : 1080
        anchors.centerIn: parent
        scale: Math.min(parent.width / width, parent.height / height)
        opacity: backdrop.progress
        Item {
            x: artRoot.stacked ? 65 : 104
            y: artRoot.stacked ? 130 : 276
            width: 690; height: 524
            transform: Translate { x: -18 * (1 - backdrop.progress) }
            Text {
                width: parent.width
                horizontalAlignment: artRoot.stacked ? Text.AlignHCenter : Text.AlignLeft
                text: Qt.formatDateTime(artRoot.now, "dddd  •  d MMMM").toUpperCase()
                font.family: sans.name
                font.pixelSize: 13
                font.letterSpacing: 4
                color: artRoot.light.secondary
                opacity: 0.85
            }
            MainClock {
                objectName: "clock"
                x: artRoot.stacked ? (parent.width - width) / 2 : 0
                y: 62
                centerScale: 1.48
                currentTime: artRoot.now
                themeColors: artRoot.light
                ap: artRoot.twelveHour
                reducedMotion: false
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: artRoot.twelveHour = !artRoot.twelveHour
                }
            }
            Item {
                objectName: "quote"
                y: 358; width: 690; height: 166
                RandomQuote {
                    id: quote
                    themeColors: artRoot.light
                    centered: artRoot.stacked
                    maxWidth: parent.width
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { quote.nextQuote() }
                }
            }
        }
        Item {
            id: form
            visible: artRoot.formVisible
            x: artRoot.stacked ? 250 : 1325
            y: artRoot.stacked ? 810 : 302
            width: 320; height: 300
            scale: artRoot.stacked ? 1.3 : 1
            transform: Translate { y: 16 * (1 - backdrop.progress) }
            SoftShade {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 124
                width: 444; height: 184
                tint: "#870f0b09"
                core: 0.2
            }
            Avatar {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 164; height: 164
                themeColors: artRoot.ink
                popoutHeight: 44
                onActivated: artRoot.focusRequested()
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 202
                text: artRoot.account
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.family: sans.name
                font.pixelSize: 20
                font.weight: Font.Medium
                font.letterSpacing: 0.5
                color: artRoot.ink.text
            }
            Keyboards.KeyboardLayout { id: layouts }
            Text {
                anchors.right: parent.right
                y: 219
                text: (layouts.layoutsList[layouts.layout]?.shortName || "").toUpperCase()
                font.family: sans.name
                font.pixelSize: 11
                color: artRoot.ink.secondary
            }
        }
    }
}
