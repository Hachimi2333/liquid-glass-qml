// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-gather.ts (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: gather

    property Item targetItem: null
    property real originX: width * 0.5
    property real originY: 60
    property rect keepRect: Qt.rect(0, 0, 0, 0)
    property real keepRadius: 20
    property real keepSoft: 12
    property real span: 420
    property real reachScale: 1.15

    property real _gatherVal: 0.0
    property real _hazeVal: 0.0
    property real _frontVal: 0.0
    property real _ringVal: 0.0
    property bool _active: false

    anchors.fill: parent
    visible: _active || _gatherVal > 0.002 || _ringVal > 0.002
    z: 850

    readonly property real minSpan: Math.min(width, height)
    readonly property real scaleFactor: Math.min(1.0, minSpan / 600.0)
    readonly property real reachPx: Math.max(width, height) * reachScale

    function lean(x, y, amount, keepR, keepRad) {
        originX = x
        originY = y
        if (keepR !== undefined) keepRect = keepR
        if (keepRad !== undefined) keepRadius = keepRad
        _gatherVal = Math.max(0, Math.min(2.0, amount))
        _hazeVal = Math.min(1.0, amount)
        _active = amount > 0.002
        if (_active) {
            pageCapture.scheduleUpdate()
        }
    }

    function releaseLean() {
        _gatherVal = 0.0
        _hazeVal = 0.0
        _active = false
    }

    function trigger(x, y, keepR, keepRad) {
        if (GlassTheme.reducedMotion) return
        originX = x
        originY = y
        if (keepR !== undefined) keepRect = keepR
        else keepRect = Qt.rect(0, 0, 0, 0)
        if (keepRad !== undefined) keepRadius = keepRad
        pageCapture.scheduleUpdate()
        gatherAnim.restart()
    }

    SequentialAnimation {
        id: gatherAnim
        onStarted: gather._active = true
        onFinished: {
            gather._active = false
            gather._gatherVal = 0.0
            gather._hazeVal = 0.0
            gather._ringVal = 0.0
        }
        // Phase 1: Lean in (360ms)
        ParallelAnimation {
            NumberAnimation { target: gather; property: "_gatherVal"; from: 0.0; to: 1.0; duration: 360; easing.type: Easing.InOutQuad }
            NumberAnimation { target: gather; property: "_hazeVal"; from: 0.0; to: 1.0; duration: 360; easing.type: Easing.InOutQuad }
        }
        // Phase 2: Release & Ripple Run (1100ms)
        ParallelAnimation {
            NumberAnimation { target: gather; property: "_gatherVal"; to: 0.0; duration: 220; easing.type: Easing.OutCubic }
            NumberAnimation { target: gather; property: "_hazeVal"; to: 0.0; duration: 220; easing.type: Easing.OutCubic }
            SequentialAnimation {
                NumberAnimation { target: gather; property: "_ringVal"; from: 0.0; to: 1.0; duration: 120; easing.type: Easing.OutQuad }
                NumberAnimation { target: gather; property: "_ringVal"; to: 0.0; duration: 980; easing.type: Easing.OutCubic }
            }
            NumberAnimation {
                target: gather
                property: "_frontVal"
                from: 0.0
                to: gather.reachPx
                duration: 1100
                easing.type: Easing.OutCubic
            }
        }
    }

    ShaderEffectSource {
        id: pageCapture
        sourceItem: gather.targetItem
        mipmap: true
        live: gather._active
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        visible: gather.visible && gather.targetItem !== null

        property variant uPage: pageCapture
        property vector2d uRes: Qt.vector2d(Math.max(1, gather.width), Math.max(1, gather.height))
        property real uDpr: 1.0
        property vector2d uO: Qt.vector2d(gather.originX, gather.originY)
        property real uSpan: gather.span
        property real uReach: gather.reachPx
        property real uScale: gather.scaleFactor
        property real uGather: gather._gatherVal
        property real uHaze: gather._hazeVal
        property real uFront: gather._frontVal
        property real uWidth: 140.0
        property real uRing: gather._ringVal
        property vector2d uLean: Qt.vector2d(0.16, 0.45)
        property vector4d uWave: Qt.vector4d(16.0, 22.0, 8.0, 14.0)
        property real uSplit: 2.0
        property vector4d uKeep: Qt.vector4d(
            gather.keepRect.x + gather.keepRect.width * 0.5,
            gather.keepRect.y + gather.keepRect.height * 0.5,
            gather.keepRect.width * 0.5,
            gather.keepRect.height * 0.5
        )
        property real uKeepR: gather.keepRadius
        property real uKeepSoft: gather.keepSoft

        fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_gather.frag.qsb"
    }
}
