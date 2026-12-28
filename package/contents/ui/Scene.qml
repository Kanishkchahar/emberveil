import QtQuick
import QtCore
import "Quotes.js" as Quotes

Rectangle {
    id: scene
    objectName: "design"
    color: "#12100e"
    clip: true

    property Component panel: null
    readonly property alias form: panelLoader.item
    readonly property bool interactive: panel !== null
    property int offset: 0
    property bool reducedMotion: false
    property bool twelveHour: false
    property bool showQuote: true
    property string account: decodeURIComponent(StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().split("/").pop())

    property date now: new Date()
    readonly property int day: Math.floor(Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()) / 86400000)
    readonly property var quote: Quotes.entries[(day + offset) % Quotes.entries.length]
    readonly property bool stacked: width < 1.1 * height
    readonly property real fit: stacked ? Math.min(width / 820, height / 1380)
                                       : Math.min(width / 1720, height / 1080)
    readonly property var paletteColors: ({
        text: "#f7efe4", primary: "#b7804f", secondary: "#dfd0bc", subComponents: "#2a211b"
    })
    Timer {
        interval: 1000
        running: scene.visible
        repeat: true
        onTriggered: scene.now = new Date()
    }
    FontLoader { id: sans; source: "assets/google-sans-flex/GoogleSansFlex.ttf" }
    Image {
        anchors.fill: parent
        source: "assets/background.jpg"
        fillMode: Image.PreserveAspectCrop
        scale: 1.045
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
        anchors.centerIn: parent
        width: scene.stacked ? 820 : Math.min(2220, scene.width / Math.max(scene.fit, 0.01))
        height: scene.stacked ? 1380 : 1080
        scale: scene.fit
        property real progress: 1
        NumberAnimation {
            target: stage
            property: "progress"
            running: !scene.reducedMotion
            from: 0
            to: 1
            duration: 720
            easing.type: Easing.OutCubic
        }
        Item {
            id: timePanel
            x: scene.stacked ? (parent.width - width) / 2 : parent.width * 0.054
            y: scene.stacked ? 120 : 276
            width: 690
            height: 524
            opacity: stage.progress
            transform: Translate { x: -28 * (1 - stage.progress) }

            Text {
                width: parent.width
                horizontalAlignment: scene.stacked ? Text.AlignHCenter : Text.AlignLeft
                text: Qt.formatDateTime(scene.now, "dddd  •  d MMMM").toUpperCase()
                color: scene.paletteColors.secondary
                font.family: sans.name
                font.pixelSize: scene.stacked ? 18 : 15
                font.letterSpacing: 4
            }
            MainClock {
                objectName: "clock"
                reducedMotion: scene.reducedMotion
                MouseArea {
                    anchors.fill: parent
                    enabled: scene.interactive
                    cursorShape: Qt.PointingHandCursor
                    onClicked: scene.twelveHour = !scene.twelveHour
                }
                y: 62
                x: scene.stacked ? (parent.width - width) / 2 : 0
                currentTime: scene.now
                centerScale: 1.48
                ap: scene.twelveHour
                themeColors: scene.paletteColors
            }
            Column {
                id: quoteBlock
                objectName: "quote"
                width: parent.width
                y: 440 - height / 2
                visible: scene.showQuote
                spacing: 14
                Text {
                    width: parent.width
                    horizontalAlignment: scene.stacked ? Text.AlignHCenter : Text.AlignLeft
                    text: "A LITTLE PERSPECTIVE"
                    color: "#c7b49e"
                    font.family: sans.name
                    font.pixelSize: 12
                    font.letterSpacing: 3
                }
                Text {
                    width: parent.width
                    horizontalAlignment: scene.stacked ? Text.AlignHCenter : Text.AlignLeft
                    text: scene.quote.text
                    textFormat: Text.PlainText
                    color: scene.paletteColors.text
                    font.family: "serif"
                    font.italic: true
                    font.pixelSize: text.length > 100 ? 27 : 32
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    lineHeight: 1.2
                }
                Row {
                    x: scene.stacked ? (parent.width - width) / 2 : 0
                    spacing: 12
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 22
                        height: 1
                        color: "#bbdfd0bc"
                    }
                    Text {
                        text: scene.quote.author
                        textFormat: Text.PlainText
                        color: scene.paletteColors.text
                        opacity: 0.93
                        font.family: sans.name
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        style: Text.Raised
                        styleColor: "#b315100c"
                    }
                }
            }
            MouseArea {
                anchors.fill: quoteBlock
                enabled: scene.interactive && quoteBlock.visible
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    scene.offset++
                    if (!scene.reducedMotion) quoteFade.restart()
                }
            }
            NumberAnimation {
                id: quoteFade
                target: quoteBlock
                property: "opacity"
                from: 0.3; to: 1; duration: 300
            }
        }
        Portrait {
            id: portrait
            interactive: scene.interactive
            onActivated: if (panelLoader.item) panelLoader.item.mainPasswordBox.forceActiveFocus()
            x: (scene.stacked ? 0.5 : 0.7734) * parent.width - width / 2
            y: (scene.stacked ? 840 : 302) + 28 * (1 - stage.progress)
            width: 380
            height: 300
            scale: scene.stacked ? 1.3 : 1
            opacity: stage.progress
            account: scene.account
            family: sans.name
        }
        Loader {
            id: panelLoader
            focus: true
            sourceComponent: scene.panel
            width: 430
            height: 410
            x: portrait.x + portrait.width / 2 - width / 2
            y: portrait.y + portrait.height / 2 + 55 * portrait.scale - height / 2
            scale: portrait.scale
            opacity: stage.progress
        }
    }
}
