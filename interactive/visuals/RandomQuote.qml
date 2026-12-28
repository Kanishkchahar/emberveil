import "../Quotes.js" as Quotes
import QtQuick

Item {
    id: root

    required property var themeColors
    property bool reducedMotion: false

    property alias color: quote.color
    property alias maxWidth: quote.width
    property bool centered: false
    property var quotesList: []
    property int currentIndex: -1
    property string pendingQuote: ""
    property string pendingAuthor: ""
    readonly property int maxQuoteLines: 2

    function quotePixelSize(length) {
        return centered ? (length > 100 ? 22 : 26) : (length > 120 ? 28 : 32);
    }

    function fittingQuotes(entries) {
        return entries.filter(function (entry) {
            if (!entry || typeof entry.text !== "string" || !entry.text.trim())
                return false;
            quoteMeasure.text = entry.text;
            return quoteMeasure.lineCount <= maxQuoteLines && quoteMeasure.contentWidth <= quoteMeasure.width;
        });
    }

    function nextQuote() {
        if (!quotesList || quotesList.length === 0)
            return;
        let idx = Math.floor(Math.random() * quotesList.length);
        if (quotesList.length > 1 && idx === currentIndex)
            idx = (idx + 1) % quotesList.length;
        currentIndex = idx;
        if (quote.text === "" || reducedMotion) {
            quote.text = quotesList[idx].text;
            author.text = "" + quotesList[idx].author;
        } else {
            pendingQuote = quotesList[idx].text;
            pendingAuthor = "" + quotesList[idx].author;
            quoteFadeAnim.restart();
        }
    }

    SequentialAnimation {
        id: quoteFadeAnim
        ParallelAnimation {
            NumberAnimation { target: quoteColumn; property: "opacity"; to: 0; duration: 160; easing.type: Easing.InCubic }
            NumberAnimation { target: quoteMotion; property: "y"; to: -12; duration: 160; easing.type: Easing.InCubic }
        }
        ScriptAction {
            script: {
                quote.text = root.pendingQuote;
                author.text = root.pendingAuthor;
            }
        }
        PropertyAction { target: quoteMotion; property: "y"; value: 16 }
        ParallelAnimation {
            NumberAnimation { target: quoteColumn; property: "opacity"; to: 1; duration: 360; easing.type: Easing.OutCubic }
            NumberAnimation { target: quoteMotion; property: "y"; to: 0; duration: 480; easing.type: Easing.OutExpo }
        }
    }

    anchors.fill: parent

    Component.onCompleted: {
        quotesList = fittingQuotes(Quotes.entries)
        nextQuote()
    }

    Text {
        id: quoteMeasure
        visible: false
        width: quote.width
        renderType: quote.renderType
        font.family: quote.font.family
        font.italic: quote.font.italic
        font.pixelSize: root.quotePixelSize(text.length)
        wrapMode: quote.wrapMode
    }

    Column {
        id: quoteColumn
        transform: Translate { id: quoteMotion }
        anchors.left: root.centered ? undefined : parent.left
        anchors.horizontalCenter: root.centered ? parent.horizontalCenter : undefined
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Text {
            visible: !root.centered
            text: "A LITTLE PERSPECTIVE"
            color: root.themeColors.secondary
            opacity: 0.78
            font.family: "Rubik"
            font.pixelSize: 11
            font.letterSpacing: 3
        }
        Text {
            id: quote
            renderType: Text.QtRendering
            width: 770
            horizontalAlignment: root.centered ? Text.AlignHCenter : Text.AlignLeft
            color: root.themeColors.text
            font.pixelSize: root.quotePixelSize(text.length)
            font.family: "serif"
            font.italic: true
            lineHeight: 1.2
            wrapMode: Text.WordWrap
            maximumLineCount: root.maxQuoteLines
            elide: Text.ElideRight
        }
        Row {
            anchors.horizontalCenter: root.centered ? parent.horizontalCenter : undefined
            spacing: 12
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 22; height: 1
                color: root.themeColors.secondary
                opacity: 0.8
            }
            Text {
                id: author
                width: root.centered ? undefined : quote.width - 100
                color: root.themeColors.text
                opacity: 0.93
                font.pixelSize: 16
                font.weight: Font.Medium
                style: Text.Raised
                styleColor: "#b315100c"
                font.family: "Rubik"
                elide: Text.ElideRight
            }
        }
    }
}
