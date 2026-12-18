// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-input.tsx GlassInputError (MIT)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import LiquidGlass

Item {
    id: errRoot

    property string message: ""
    property int hideAfter: 2000
    property Item backdrop: null
    property Item backdropItem: null

    property bool _shown: false
    property real _yOffset: 20
    property real _scaleVal: 0.9
    property real _opacityVal: 0.0
    property real _blurVal: 0.4

    visible: _shown || _opacityVal > 0.01
    implicitWidth: Math.max(80, msgText.implicitWidth + 24)
    implicitHeight: 28

    function show(msg) {
        if (msg !== undefined) message = msg
        hideTimer.stop()
        leaveAnim.stop()
        _shown = true
        if (GlassTheme.reducedMotion) {
            _yOffset = 0
            _scaleVal = 1.0
            _opacityVal = 1.0
            _blurVal = 0.0
        } else {
            enterAnim.restart()
        }
        if (hideAfter > 0) {
            hideTimer.interval = hideAfter
            hideTimer.restart()
        }
    }

    function dismiss() {
        hideTimer.stop()
        if (!_shown) return
        enterAnim.stop()
        if (GlassTheme.reducedMotion) {
            _shown = false
            _opacityVal = 0.0
        } else {
            leaveAnim.restart()
        }
    }

    Timer {
        id: hideTimer
        repeat: false
        onTriggered: errRoot.dismiss()
    }

    ParallelAnimation {
        id: enterAnim
        NumberAnimation { target: errRoot; property: "_yOffset"; from: 20; to: 0; duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
        NumberAnimation { target: errRoot; property: "_scaleVal"; from: 0.9; to: 1.0; duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
        NumberAnimation { target: errRoot; property: "_opacityVal"; from: 0.0; to: 1.0; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: errRoot; property: "_blurVal"; from: 0.4; to: 0.0; duration: 200; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: leaveAnim
        onFinished: errRoot._shown = false
        NumberAnimation { target: errRoot; property: "_yOffset"; to: -20; duration: 300; easing.type: Easing.OutCubic }
        NumberAnimation { target: errRoot; property: "_scaleVal"; to: 1.4; duration: 300; easing.type: Easing.OutCubic }
        NumberAnimation { target: errRoot; property: "_opacityVal"; to: 0.0; duration: 300; easing.type: Easing.OutCubic }
        NumberAnimation { target: errRoot; property: "_blurVal"; to: 0.8; duration: 300; easing.type: Easing.OutCubic }
    }

    Item {
        width: parent.width
        height: parent.height
        y: errRoot._yOffset
        scale: errRoot._scaleVal
        opacity: errRoot._opacityVal
        layer.enabled: errRoot._blurVal > 0.01
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: errRoot._blurVal
            blurMax: 16
        }

        GlassLayer {
            anchors.fill: parent
            hostItem: parent
            material: "tinted"
            tintColor: "#ff3b30"
            swell: false
            pull: false
            button: false
            backdrop: errRoot.backdrop
            backdropItem: errRoot.backdropItem
        }

        Text {
            id: msgText
            anchors.centerIn: parent
            width: Math.max(0, parent.width - 24)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: errRoot.message
            color: "#ffffff"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }
}
