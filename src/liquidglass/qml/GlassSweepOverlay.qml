// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-sweep.ts & glass-wave-renderer.ts (MIT)

import QtQuick
import LiquidGlass

Item {
    id: sweep

    property Item targetItem: null
    property bool lightSurface: !GlassTheme.darkMode
    property bool active: false
    property real speedScale: 1.3 // SWEEP speed multiplier

    signal sweepCompleted()

    anchors.fill: parent
    visible: active
    z: 950

    property var _pendingChange: null
    property var _queue: []
    property string _phase: "idle"
    property real _blurNearFactor: 0.42
    property real _blurFarFactor: 0.24

    function trigger(fromSide, paletteName, customColors, sourceRect, onSwap) {
        if (active) {
            _queue.push([fromSide, paletteName, customColors, sourceRect, onSwap])
            return
        }
        if (GlassTheme.reducedMotion || !targetItem || !targetItem.Window.window
                || !targetItem.visible || !targetItem.Window.window.visible || width <= 0 || height <= 0) {
            if (typeof onSwap === "function") onSwap()
            sweepCompleted()
            return
        }
        waveModel.from = fromSide || "top"
        waveModel.paletteName = paletteName || "colorful"
        waveModel.customColors = customColors || []
        waveModel.lightSurface = sweep.lightSurface
        waveModel.sourceRect = sourceRect !== undefined ? sourceRect : Qt.rect(0, 0, 0, 0)
        waveModel.progress = 0.0

        // The render thread may take more than one frame to deliver a snapshot.
        // Never change the page until the old texture has actually been frozen.
        _pendingChange = onSwap
        _phase = "capturing"
        active = true
        fallback.restart()
        oldCapture.scheduleUpdate()
    }

    function applyChange() {
        const change = _pendingChange
        _pendingChange = null
        if (typeof change === "function") change()
    }

    function finish() {
        if (!active) return
        fallback.stop()
        waveAnim.stop()
        applyChange()
        _phase = "idle"
        active = false
        sweepCompleted()
        while (!active && _queue.length > 0) {
            const next = _queue.shift()
            trigger(next[0], next[1], next[2], next[3], next[4])
        }
    }

    // A minimized or detached window may stop rendering while a capture is in flight.
    Timer { id: fallback; interval: 1500; onTriggered: sweep.finish() }
    Connections {
        target: GlassTheme
        function onReducedMotionChanged() { if (GlassTheme.reducedMotion) sweep.finish() }
    }
    onTargetItemChanged: if (active) finish()

    GlassWaveModel {
        id: waveModel
        width: Math.max(1, sweep.width)
        height: Math.max(1, sweep.height)
    }

    NumberAnimation {
        id: waveAnim
        target: waveModel
        property: "progress"
        from: 0.0
        to: 1.0
        duration: Math.round((waveModel.durationSeconds * 1000.0) / Math.max(0.5, sweep.speedScale))
        easing.type: Easing.Linear
        onFinished: sweep.finish()
    }

    // Old screen sharp + two separable blur tiers
    ShaderEffectSource {
        id: oldCapture
        anchors.fill: parent
        z: 1
        sourceItem: sweep.active ? sweep.targetItem : null
        live: false
        visible: sweep.active && sweep._phase !== "running"
        onScheduledUpdateCompleted: {
            if (sweep._phase !== "capturing") return
            sweep._phase = "swapping"
            sweep.applyChange()
            if (!sweep.active) return
            waveModel.lightSurface = sweep.lightSurface
            sweep._phase = "revealing"
            fallback.restart()
            newCapture.scheduleUpdate()
        }
    }
    ShaderEffectSource {
        id: oldNearH
        visible: false
        textureSize: Qt.size(Math.max(2, sweep.width * sweep._blurNearFactor), Math.max(2, sweep.height * sweep._blurNearFactor))
        sourceItem: ShaderEffect {
            width: Math.max(2, sweep.width * sweep._blurNearFactor)
            height: Math.max(2, sweep.height * sweep._blurNearFactor)
            property variant uTex: oldCapture
            property vector2d uStep: Qt.vector2d(1.0 / width, 0.0)
            property real uSigma: 4.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: oldNear
        visible: false
        textureSize: oldNearH.textureSize
        sourceItem: ShaderEffect {
            width: oldNearH.textureSize.width
            height: oldNearH.textureSize.height
            property variant uTex: oldNearH
            property vector2d uStep: Qt.vector2d(0.0, 1.0 / height)
            property real uSigma: 4.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: oldFarH
        visible: false
        textureSize: Qt.size(Math.max(2, sweep.width * sweep._blurFarFactor), Math.max(2, sweep.height * sweep._blurFarFactor))
        sourceItem: ShaderEffect {
            width: Math.max(2, sweep.width * sweep._blurFarFactor)
            height: Math.max(2, sweep.height * sweep._blurFarFactor)
            property variant uTex: oldNear
            property vector2d uStep: Qt.vector2d(1.0 / width, 0.0)
            property real uSigma: 6.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: oldFar
        visible: false
        textureSize: oldFarH.textureSize
        sourceItem: ShaderEffect {
            width: oldFarH.textureSize.width
            height: oldFarH.textureSize.height
            property variant uTex: oldFarH
            property vector2d uStep: Qt.vector2d(0.0, 1.0 / height)
            property real uSigma: 6.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }

    // Revealed screen sharp + two separable blur tiers
    ShaderEffectSource {
        id: newCapture
        anchors.fill: parent
        sourceItem: sweep._phase === "revealing" || sweep._phase === "running" ? sweep.targetItem : null
        live: sweep._phase === "running"
        visible: sweep._phase === "revealing"
        onScheduledUpdateCompleted: {
            if (sweep._phase !== "revealing") return
            fallback.stop()
            sweep._phase = "running"
            waveAnim.restart()
        }
    }
    ShaderEffectSource {
        id: newNearH
        visible: false
        textureSize: oldNearH.textureSize
        sourceItem: ShaderEffect {
            width: oldNearH.textureSize.width
            height: oldNearH.textureSize.height
            property variant uTex: newCapture
            property vector2d uStep: Qt.vector2d(1.0 / width, 0.0)
            property real uSigma: 4.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: newNear
        visible: false
        textureSize: oldNearH.textureSize
        sourceItem: ShaderEffect {
            width: oldNearH.textureSize.width
            height: oldNearH.textureSize.height
            property variant uTex: newNearH
            property vector2d uStep: Qt.vector2d(0.0, 1.0 / height)
            property real uSigma: 4.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: newFarH
        visible: false
        textureSize: oldFarH.textureSize
        sourceItem: ShaderEffect {
            width: oldFarH.textureSize.width
            height: oldFarH.textureSize.height
            property variant uTex: newNear
            property vector2d uStep: Qt.vector2d(1.0 / width, 0.0)
            property real uSigma: 6.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }
    ShaderEffectSource {
        id: newFar
        visible: false
        textureSize: oldFarH.textureSize
        sourceItem: ShaderEffect {
            width: oldFarH.textureSize.width
            height: oldFarH.textureSize.height
            property variant uTex: newFarH
            property vector2d uStep: Qt.vector2d(0.0, 1.0 / height)
            property real uSigma: 6.5
            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_blur.frag.qsb"
        }
    }

    ShaderEffect {
        anchors.fill: parent
        visible: sweep._phase === "running" && sweep.targetItem !== null

        property variant uC0: oldCapture
        property variant uC1: oldNear
        property variant uC2: oldFar
        property variant uR0: newCapture
        property variant uR1: newNear
        property variant uR2: newFar

        property vector2d uSize: Qt.vector2d(Math.max(1, sweep.width), Math.max(1, sweep.height))
        property vector4d uF0: waveModel.uF0
        property vector4d uF1: waveModel.uF1
        property vector4d uF2: waveModel.uF2
        property vector4d uF3: waveModel.uF3
        property vector4d uF4: waveModel.uF4

        property real uContent: 1.0
        property real uRevealed: 1.0
        property real uLens: 1.0
        property real uLive: 1.0
        property real uSame: 0.0
        property real uRound: 0.0
        property real uFloor: 0.0
        property real uRelease: 160.0
        property real uAmplitude: waveModel.uAmplitude
        property real uLensWidth: waveModel.uLensWidth
        property real uAberration: waveModel.uAberration
        property real uBlur: waveModel.uBlur
        property real uBlurAhead: waveModel.uBlurAhead
        property real uBlurBehind: waveModel.uBlurBehind
        property real uNear: 10.0

        property vector3d uPal0: waveModel.uPal0
        property vector3d uPal1: waveModel.uPal1
        property vector3d uPal2: waveModel.uPal2
        property vector3d uPal3: waveModel.uPal3
        property vector3d uPal4: waveModel.uPal4
        property vector3d uPal5: waveModel.uPal5
        property vector3d uPal6: waveModel.uPal6
        property vector3d uPal7: waveModel.uPal7
        property vector3d uPal8: waveModel.uPal8
        property real uPalCount: waveModel.uPalCount
        property vector3d uAhead: waveModel.uAhead
        property vector3d uBehind: waveModel.uBehind

        property real uLead: waveModel.uLead
        property real uTail: waveModel.uTail
        property real uStrength: waveModel.uStrength
        property real uRimWidth: waveModel.uRimWidth
        property real uRimSoftness: waveModel.uRimSoftness
        property real uCorner: waveModel.uCorner
        property real uUneven: waveModel.uUneven
        property real uPulse: waveModel.uPulse
        property real uHairW: waveModel.uHairW
        property real uHairO: waveModel.uHairO
        property real uHairWhite: waveModel.uHairWhite
        property real uLight: sweep.lightSurface ? 1.0 : 0.0

        property vector3d uLump0: waveModel.uLump0
        property vector3d uLump1: waveModel.uLump1
        property vector3d uLump2: waveModel.uLump2
        property vector3d uLump3: waveModel.uLump3
        property vector3d uLump4: waveModel.uLump4
        property vector3d uLump5: waveModel.uLump5
        property vector3d uLump6: waveModel.uLump6

        fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_wave_main.frag.qsb"
    }

    GlassDotParticlesItem {
        anchors.fill: parent
        model: waveModel
        lightSurface: sweep.lightSurface
        visible: sweep._phase === "running"
    }
}
