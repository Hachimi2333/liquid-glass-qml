// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/RangeSlider.tsx (MIT)

import QtQuick
import LiquidGlass

Item {
    id: slider

    property real value: 50
    property real min: 0
    property real max: 100
    property real step: 1
    property string label: "Volume"
    property string size: "md" // "sm" | "md" | "lg" | "xl"
    property color accentColor: GlassTheme.accentColor
    property bool showValue: true
    property real restFrost: 1.0
    property real lensScale: 1.0
    property real refraction: 37.0
    property real dispersion: 0.12
    property real rimIntensity: 0.55
    property real magnification: 0.0
    property real motionStretch: 3.0
    property real motionSmoothing: 30.0
    property real pressSpeed: 16.0
    property real pressBounce: 0.4

    signal valueChangedByUser(real newValue)

    readonly property int trackPx: size === "sm" ? 8 : (size === "lg" ? 18 : (size === "xl" ? 26 : 12))
    readonly property real unitPx: trackPx / 32.0
    readonly property real areaH: 68.0 * unitPx + 8.0
    readonly property real marginX: 80.0
    readonly property real marginTop: 80.0
    readonly property real marginBottom: 220.0
    readonly property real trackAreaW: Math.max(1, width)
    readonly property real frac: max > min ? Math.max(0, Math.min(1, (value - min) / (max - min))) : 0

    implicitWidth: 280
    implicitHeight: (labelRow.visible ? labelRow.implicitHeight + 10 : 0) + areaH
    opacity: enabled ? 1.0 : 0.42
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Accessible.description: String(value)
    Accessible.onIncreaseAction: adjust(1)
    Accessible.onDecreaseAction: adjust(-1)

    function adjust(direction) {
        if (max <= min) return
        if (step <= 0) {
            setFraction(frac + direction * 0.05)
            return
        }
        // The last interval can be shorter than step. Move to the adjacent
        // tick instead of skipping the last full tick when leaving max.
        const ticks = Number(((value - min) / step).toPrecision(13))
        const next = direction > 0 ? Math.floor(ticks) + 1 : Math.ceil(ticks) - 1
        setFraction(next * step / (max - min))
    }

    function setFraction(f) {
        if (!enabled || max <= min || !isFinite(f)) return
        var clamped = Math.max(0, Math.min(1, f))
        var raw = min + clamped * (max - min)
        if (step > 0) {
            raw = clamped === 1 ? max : Number((Math.round((raw - min) / step) * step + min).toPrecision(13))
        }
        var next = Math.max(min, Math.min(max, raw))
        if (next !== value) {
            value = next
            valueChangedByUser(next)
        }
    }

    Row {
        id: labelRow
        visible: slider.label !== "" || slider.showValue
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: Math.max(lblText.implicitHeight, valCounter.implicitHeight)

        Text {
            id: lblText
            text: slider.label
            color: GlassTheme.textColor
            font.pixelSize: 14
            font.weight: Font.Medium
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - (slider.showValue ? valCounter.width + 8 : 0))
            elide: Text.ElideRight
        }

        GlassCounter {
            id: valCounter
            visible: slider.showValue
            value: slider.value
            decimals: {
                if (slider.step <= 0) return 2
                for (let i = 0; i < 8; ++i) {
                    if (Number(slider.step.toFixed(i)) === slider.step && Number(slider.min.toFixed(i)) === slider.min
                            && Number(slider.max.toFixed(i)) === slider.max) return i
                }
                return 8
            }
            color: GlassTheme.textMutedColor
            font.pixelSize: 14
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Item {
        id: trackHost
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: slider.areaH

        readonly property real canvasW: width + slider.marginX * 2 * slider.unitPx
        readonly property real canvasH: (slider.marginTop + slider.marginBottom) * slider.unitPx

        GlassControlController {
            id: ctrl
            Component.onCompleted: snapToTarget()
            kind: GlassControlController.SliderKind
            hostItem: trackHost
            unit: slider.unitPx
            canvasWidth: trackHost.canvasW
            canvasHeight: trackHost.canvasH
            trackLength: trackHost.width
            targetFraction: slider.frac
            surfaceColor: slider.Glass.effectiveSurfaceColor
            frostCenterColor: GlassTheme.frostCenterColor
            frostEdgeColor: GlassTheme.frostEdgeColor
            restFrost: slider.restFrost
            lensScale: slider.lensScale
            refraction: slider.refraction
            dispersion: slider.dispersion
            rimIntensity: slider.rimIntensity
            magnification: slider.magnification
            motionStretch: slider.motionStretch
            motionSmoothing: slider.motionSmoothing
            pressSpeed: slider.pressSpeed
            pressBounce: slider.pressBounce
        }

        // Hidden track canvas rendered into ShaderEffectSource
        Item {
            id: bgScene
            width: trackHost.canvasW
            height: trackHost.canvasH
            visible: false

            Rectangle {
                id: trackBg
                x: slider.marginX * slider.unitPx
                y: slider.marginTop * slider.unitPx - height * 0.5
                width: trackHost.width
                height: slider.trackPx
                radius: height * 0.5
                color: GlassTheme.trackColor
            }

            Rectangle {
                id: trackFill
                x: trackBg.x
                y: trackBg.y
                height: trackBg.height
                radius: height * 0.5
                color: slider.accentColor
                width: ctrl.currentValue > 0.002
                    ? Math.max(height, ctrl.currentValue * trackBg.width)
                    : 0
            }
        }

        Rectangle { id: dummyFg; width: 1; height: 1; color: "transparent"; visible: false }
        ShaderEffectSource { id: dummyFgTex; sourceItem: dummyFg; live: false; visible: false }

        ShaderEffectSource {
            id: bgTex
            sourceItem: bgScene
            live: true
            mipmap: true
            visible: false
        }

        ShaderEffect {
            x: -slider.marginX * slider.unitPx
            y: -(slider.marginTop * slider.unitPx - slider.areaH * 0.5)
            width: trackHost.canvasW
            height: trackHost.canvasH

            property variant uBack: bgTex
            property variant uFront: dummyFgTex
            property real uHasFront: 0.0

            property vector2d uSize: ctrl.uSize
            property real uUnit: ctrl.uUnit
            property vector2d uCenter: ctrl.uCenter
            property vector2d uStretch: ctrl.uStretch
            property vector2d uHalf: ctrl.uHalf
            property real uRadius: ctrl.uRadius
            property real uBevel: ctrl.uBevel
            property real uRefract: ctrl.uRefract
            property vector2d uShift: ctrl.uShift
            property real uMag: ctrl.uMag
            property real uDisp: ctrl.uDisp
            property real uBlurC: ctrl.uBlurC
            property real uBlurE: ctrl.uBlurE
            property real uBlurShift: ctrl.uBlurShift
            property vector3d uSurface: ctrl.uSurface
            property real uTopRefl: ctrl.uTopRefl
            property vector3d uFrostCenter: ctrl.uFrostCenter
            property vector3d uFrostEdge: ctrl.uFrostEdge
            property real uFrost: ctrl.uFrost
            property real uInner: ctrl.uInner
            property vector2d uLightDir: ctrl.uLightDir
            property real uLightMix: ctrl.uLightMix
            property real uDevicePx: ctrl.uDevicePx
            property real uRim: ctrl.uRim
            property real uCaustic: ctrl.uCaustic
            property vector4d uLight: ctrl.uLight
            property real uLensOn: ctrl.uLensOn
            property real uFgHide: ctrl.uFgHide
            property real uShSoft: ctrl.uShSoft
            property real uShOff: ctrl.uShOff
            property real uShOp: ctrl.uShOp

            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_control.frag.qsb"
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            enabled: slider.enabled
            preventStealing: true
            hoverEnabled: true
            cursorShape: enabled ? (pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor) : Qt.ArrowCursor

            onPressed: function(mouse) {
                slider.forceActiveFocus()
                var mx = mouse.x - 6
                ctrl.pointerPressed((slider.marginX * slider.unitPx) + mx, slider.marginTop * slider.unitPx)
                slider.setFraction(mx / Math.max(1, trackHost.width))
            }
            onPositionChanged: function(mouse) {
                if (!pressed) return
                var mx = mouse.x - 6
                slider.setFraction(mx / Math.max(1, trackHost.width))
            }
            onReleased: ctrl.pointerReleased()
            onCanceled: ctrl.pointerReleased()
        }
    }

    Keys.onLeftPressed: adjust(-1)
    Keys.onDownPressed: adjust(-1)
    Keys.onRightPressed: adjust(1)
    Keys.onUpPressed: adjust(1)
    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
            setFraction(event.key === Qt.Key_Home ? 0 : 1)
            event.accepted = true
        }
    }
}
