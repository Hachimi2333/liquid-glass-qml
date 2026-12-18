// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-layer.tsx GlassSwap (MIT)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import LiquidGlass

Item {
    id: root

    property string text: ""
    property color color: "#1d1d1f"
    property font font
    property int tempo: -1 // -1 inherit, 0 default, 1 quick
    property bool animate: false
    property int generation: 0

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    property string _displayed: text
    property bool _hasMounted: false

    Component.onCompleted: {
        _displayed = text
        _hasMounted = true
    }

    onTextChanged: {
        if (!_hasMounted) {
            _displayed = text
            return
        }
        _displayed = text
        animate = !GlassTheme.reducedMotion
        generation += 1
    }

    readonly property int durationMs: GlassTheme.effectiveSwapDurationMs(tempo >= 0 ? tempo : root.Glass.effectiveTempo)

    Row {
        id: row
        Repeater {
            model: root._displayed.length
            delegate: Item {
                id: charWrap
                required property int index
                readonly property string ch: root._displayed.charAt(index)
                implicitWidth: glyph.implicitWidth
                implicitHeight: glyph.implicitHeight

                Text {
                    id: glyph
                    text: charWrap.ch
                    color: root.color
                    font: root.font
                    opacity: 1.0
                    property real blurAmount: 0.0
                    layer.enabled: blurAmount > 0.01
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: glyph.blurAmount
                        blurMax: 16
                    }

                    function playIn() {
                        if (!root.animate || GlassTheme.reducedMotion) {
                            opacity = 1.0
                            blurAmount = 0.0
                            return
                        }
                        enterAnim.stop()
                        opacity = 0.0
                        blurAmount = 0.65
                        enterAnim.start()
                    }

                    Connections {
                        target: root
                        function onGenerationChanged() { glyph.playIn() }
                    }

                    SequentialAnimation {
                        id: enterAnim
                        PauseAnimation { duration: Math.min(charWrap.index * 10, 220) }
                        ParallelAnimation {
                            NumberAnimation {
                                target: glyph
                                property: "opacity"
                                from: 0.0
                                to: 1.0
                                duration: root.durationMs
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation {
                                target: glyph
                                property: "blurAmount"
                                from: 0.65
                                to: 0.0
                                duration: root.durationMs
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }
    }
}
