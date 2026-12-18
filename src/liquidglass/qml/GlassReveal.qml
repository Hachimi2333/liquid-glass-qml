// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-layer.tsx GlassReveal (MIT)

import QtQuick
import LiquidGlass

Item {
    id: root

    default property alias iconContent: iconSlot.data
    property string word: ""
    property bool shown: false
    property bool keep: false
    property color color: "#1d1d1f"
    property font font
    property real gap: 6

    readonly property int revealDuration: GlassTheme.reducedMotion ? 0 : 320

    implicitWidth: keep
        ? (iconSlot.implicitWidth + (wordClip.width > 0 ? wordClip.width : 0))
        : (shown ? wordMeasure.implicitWidth : iconSlot.implicitWidth)
    implicitHeight: Math.max(iconSlot.implicitHeight, wordMeasure.implicitHeight)

    Behavior on implicitWidth {
        enabled: !root.keep && root.revealDuration > 0
        NumberAnimation {
            duration: root.revealDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.4, 0.0, 0.6, 1.0, 1.0, 1.0]
        }
    }

    Item {
        id: iconSlot
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        opacity: root.keep ? 1.0 : (root.shown ? 0.0 : 1.0)
        Behavior on opacity {
            enabled: !root.keep && root.revealDuration > 0
            NumberAnimation {
                duration: root.revealDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0.0, 0.6, 1.0, 1.0, 1.0]
            }
        }
    }

    Item {
        id: wordClip
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: root.keep ? iconSlot.right : parent.left
        clip: true
        width: root.keep ? (root.shown ? wordMeasure.implicitWidth + root.gap : 0) : parent.width
        height: wordMeasure.implicitHeight
        opacity: root.shown ? 1.0 : 0.0

        Behavior on width {
            enabled: root.keep && root.revealDuration > 0
            NumberAnimation {
                duration: root.revealDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0.0, 0.6, 1.0, 1.0, 1.0]
            }
        }
        Behavior on opacity {
            enabled: root.revealDuration > 0
            NumberAnimation {
                duration: root.revealDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0.0, 0.6, 1.0, 1.0, 1.0]
            }
        }

        Text {
            id: wordMeasure
            x: root.keep ? root.gap : 0
            text: root.word
            color: root.color
            font: root.font
        }
    }
}
