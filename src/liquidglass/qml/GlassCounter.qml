// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-counter.tsx (MIT)
// Original "Spinning counter" by Jakub Antalik (Transitions.dev)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: counter

    property real value: 0
    property int decimals: 0
    property string prefix: ""
    property string suffix: ""
    property bool follow: true
    property color color: GlassTheme.textColor
    property font font
    property real cellHeight: Math.round((font.pixelSize > 0 ? font.pixelSize : 15) * 1.2)

    readonly property string formatted: {
        var fixed = Number(value).toFixed(Math.max(0, Math.min(decimals, 20)))
        return prefix + fixed + suffix
    }

    property real _prevValue: 0
    property int _direction: 1

    onValueChanged: {
        if (follow) {
            _direction = value >= _prevValue ? 1 : -1
        }
        _prevValue = value
    }

    implicitWidth: row.implicitWidth
    implicitHeight: cellHeight

    Row {
        id: row
        spacing: 0
        Repeater {
            model: counter.formatted.length
            delegate: Item {
                id: colItem
                required property int index
                readonly property string ch: counter.formatted.charAt(index)
                readonly property bool isDigit: ch >= "0" && ch <= "9"
                readonly property int targetDigit: isDigit ? parseInt(ch, 10) : 0
                readonly property int colOrder: Math.max(0, counter.formatted.length - 1 - index)

                implicitWidth: sizer.implicitWidth
                implicitHeight: counter.cellHeight
                clip: true

                Text {
                    id: sizer
                    text: colItem.isDigit ? "8" : colItem.ch
                    font: counter.font
                    color: counter.color
                    visible: !colItem.isDigit
                    anchors.centerIn: parent
                }

                Item {
                    id: drum
                    visible: colItem.isDigit
                    anchors.fill: parent

                    property real drumPos: 0
                    property real landScale: 1.0
                    property bool ready: false

                    Component.onCompleted: {
                        drumPos = colItem.targetDigit
                        ready = true
                    }

                    function settle() {
                        rollAnim.stop()
                        drumPos = colItem.targetDigit
                        landScale = 1
                    }

                    Connections {
                        target: GlassTheme
                        function onReducedMotionChanged() {
                            if (GlassTheme.reducedMotion) drum.settle()
                        }
                    }

                    Connections {
                        target: colItem
                        function onTargetDigitChanged() {
                            if (!drum.ready) return
                            if (GlassTheme.reducedMotion || !colItem.isDigit) {
                                drum.settle()
                                return
                            }
                            // A slider can change the target mid-turn. Land on an
                            // integer in the current revolution, even after a reversal.
                            rollAnim.stop()
                            var diff = ((colItem.targetDigit - drum.drumPos) % 10 + 10) % 10
                            if (counter.follow && counter._direction < 0 && diff > 0) diff -= 10
                            drum.landScale = 1
                            staggerPause.duration = Math.min(colItem.colOrder * 45, 180)
                            rollNumberAnim.to = Math.round(drum.drumPos + diff)
                            rollNumberAnim.duration = Math.min(620, 130 + Math.abs(diff) * 65)
                            rollAnim.start()
                        }
                    }

                    SequentialAnimation {
                        id: rollAnim
                        PauseAnimation { id: staggerPause; duration: 0 }
                        NumberAnimation {
                            id: rollNumberAnim
                            target: drum
                            property: "drumPos"
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: [0.35, -0.02, 0.43, 1.0, 1.0, 1.0]
                        }
                        SequentialAnimation {
                            NumberAnimation { target: drum; property: "landScale"; to: 0.94; duration: 80; easing.type: Easing.OutQuad }
                            NumberAnimation { target: drum; property: "landScale"; to: 1.03; duration: 180; easing.type: Easing.OutQuad }
                            NumberAnimation { target: drum; property: "landScale"; to: 1.0; duration: 480; easing.type: Easing.OutCubic }
                        }
                    }

                    Repeater {
                        model: 5 // [-2, -1, 0, +1, +2] around current drumPos
                        delegate: Text {
                            required property int index
                            readonly property int relIndex: index - 2
                            readonly property real baseStep: Math.floor(drum.drumPos) + relIndex
                            readonly property real frac: drum.drumPos - Math.floor(drum.drumPos)
                            readonly property real offsetSteps: relIndex - frac
                            readonly property int digitValue: ((Math.round(baseStep) % 10) + 10) % 10
                            readonly property real angleRad: offsetSteps * (50.0 * Math.PI / 180.0)
                            readonly property real absSteps: Math.abs(offsetSteps)

                            width: drum.width
                            height: drum.height
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font: counter.font
                            color: counter.color
                            text: String(digitValue)
                            visible: absSteps < 1
                            y: Math.sin(angleRad) * counter.cellHeight * 1.15
                            scale: drum.landScale * Math.cos(angleRad)
                            opacity: Math.max(0, 1 - absSteps * absSteps)
                        }
                    }
                }
            }
        }
    }
}
