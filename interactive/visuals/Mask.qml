pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "shapes/material-shapes.js" as MaterialShapes
import "shapes/shapes/morph.js" as Morph

Item {
    id: passwordRoot
    objectName: "sampleMask"
    required property Item field
    property bool reducedMotion: false
    readonly property int count: field.length
    onCountChanged: {
        while (dotModel.count < count)
            dotModel.append({shapeIdx: Math.floor(Math.random() * 5)})
        while (dotModel.count > count) dotModel.remove(dotModel.count - 1)
    }

    ListModel {
        id: dotModel
    }

    function dotPath(morph, progress, size) {
        const cubics = morph.asCubics(progress);
        if (!cubics || cubics.length === 0)
            return "";
        let d = "M " + (cubics[0].anchor0X * size) + " " + (cubics[0].anchor0Y * size);
        for (const c of cubics)
            d += " C " + (c.control0X * size) + " " + (c.control0Y * size) + " " + (c.control1X * size) + " " + (c.control1Y * size) + " " + (c.anchor1X * size) + " " + (c.anchor1Y * size);
        return d + " Z";
    }

    ListView {
        id: dots

        visible: !passwordRoot.field.showPassword
        orientation: ListView.Horizontal
        spacing: 3
        interactive: false

        readonly property real contentW: Math.max(0, dotModel.count * 15 + Math.max(0, dotModel.count - 1) * 3)
        width: Math.min(parent.width, contentW)
        height: 15
        anchors.centerIn: parent

        model: dotModel
        onCountChanged: dots.positionViewAtEnd()

        Behavior on width { enabled: !passwordRoot.reducedMotion;
            NumberAnimation {
                duration: passwordRoot.reducedMotion ? 0 : 150
                easing.type: Easing.OutCubic
            }
        }

        delegate: Item {
            id: dot

            required property int shapeIdx

            width: 15
            height: 15
            scale: 0
            opacity: 0

            property var shapeGetters: [MaterialShapes.getGem, MaterialShapes.getSunny, MaterialShapes.getCookie4Sided, MaterialShapes.getVerySunny, MaterialShapes.getCookie6Sided]
            property var morph: new Morph.Morph(shapeGetters[shapeIdx](), MaterialShapes.getCircle())
            property real morphProgress: 0

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "#b2a596"
                    strokeColor: "transparent"
                    strokeWidth: 0

                    PathSvg {
                        path: passwordRoot.dotPath(dot.morph, dot.morphProgress, Math.min(dot.width, dot.height))
                    }
                }
            }

            SequentialAnimation {
                id: initAnim
                running: true

                ParallelAnimation {
                    NumberAnimation {
                        target: dot
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: passwordRoot.reducedMotion ? 0 : 150
                    }
                    SequentialAnimation {
                        NumberAnimation {
                            target: dot
                            property: "scale"
                            from: 0
                            to: 1.4
                            duration: passwordRoot.reducedMotion ? 0 : 180
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: dot
                            property: "scale"
                            to: 1
                            duration: passwordRoot.reducedMotion ? 0 : 150
                        }
                    }
                }
                PauseAnimation {
                    duration: passwordRoot.reducedMotion ? 0 : 180
                }
                NumberAnimation {
                    target: dot
                    property: "morphProgress"
                    from: 0
                    to: 1
                    duration: passwordRoot.reducedMotion ? 0 : 350
                    easing.type: Easing.OutCubic
                }
            }

            ListView.onRemove: {
                initAnim.stop();
                removeAnim.start();
            }

            SequentialAnimation {
                id: removeAnim

                PropertyAction {
                    target: dot
                    property: "ListView.delayRemove"
                    value: true
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: dot
                        property: "opacity"
                        to: 0
                        duration: passwordRoot.reducedMotion ? 0 : 150
                    }
                    NumberAnimation {
                        target: dot
                        property: "scale"
                        to: 0
                        duration: passwordRoot.reducedMotion ? 0 : 150
                        easing.type: Easing.InCubic
                    }
                }
                PropertyAction {
                    target: dot
                    property: "ListView.delayRemove"
                    value: false
                }
            }
        }
    }

}
