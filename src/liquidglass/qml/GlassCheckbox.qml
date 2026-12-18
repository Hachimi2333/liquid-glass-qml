// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/Checkbox.tsx (MIT)

import QtQuick
import LiquidGlass

Item {
    id: cb

    property bool checked: true
    property string label: "Remember this device"
    property string description: ""
    property color accentColor: GlassTheme.accentColor
    property string shape: "rounded" // "rounded" | "circle"
    property string size: "md"       // "sm" | "md" | "lg"
    property real swell: 1.18

    signal toggled(bool isChecked)

    readonly property int boxPx: size === "sm" ? 18 : (size === "lg" ? 28 : 22)
    readonly property real boxUnits: 100.0
    readonly property real unitPx: boxPx / boxUnits
    readonly property real marginX: 40.0
    readonly property real marginTop: 40.0
    readonly property real marginBottom: 120.0
    readonly property real radiusUnits: shape === "circle" ? 50.0 : 30.0

    implicitWidth: rowWrap.implicitWidth
    implicitHeight: Math.max(boxPx, labelCol.implicitHeight)
    opacity: enabled ? 1.0 : 0.42
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.description: description
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onPressAction: toggle()

    function toggle() {
        if (!enabled) return
        checked = !checked
        toggled(checked)
    }

    Row {
        id: rowWrap
        spacing: 10

        Item {
            id: boxHost
            width: cb.boxPx
            height: cb.boxPx
            anchors.verticalCenter: parent.verticalCenter

            readonly property real canvasW: (cb.boxUnits + cb.marginX * 2) * cb.unitPx
            readonly property real canvasH: (cb.boxUnits + cb.marginTop + cb.marginBottom) * cb.unitPx

            GlassControlController {
                id: ctrl
                kind: GlassControlController.CheckboxKind
                hostItem: boxHost
                unit: cb.unitPx
                canvasWidth: boxHost.canvasW
                canvasHeight: boxHost.canvasH
                checked: cb.checked
                surfaceColor: cb.Glass.effectiveSurfaceColor
                checkboxSwell: cb.swell
                checkboxRadius: cb.radiusUnits
            }

            Component.onCompleted: ctrl.snapToTarget()

            Item {
                id: bgScene
                width: boxHost.canvasW
                height: boxHost.canvasH
                visible: false

                Rectangle {
                    id: wellBox
                    x: cb.marginX * cb.unitPx
                    y: cb.marginTop * cb.unitPx
                    width: cb.boxPx
                    height: cb.boxPx
                    radius: (cb.radiusUnits / cb.boxUnits) * cb.boxPx
                    color: GlassTheme.wellColor
                }

                Rectangle {
                    id: fillBox
                    anchors.fill: wellBox
                    radius: wellBox.radius
                    color: cb.accentColor
                    opacity: Math.max(0, Math.min(1, ctrl.fillProgress))
                }

                Canvas {
                    anchors.fill: fillBox
                    property real p: Math.max(0, Math.min(1, ctrl.fillProgress))
                    onPChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        if (p <= 0.02) return
                        ctx.strokeStyle = "#ffffff"
                        ctx.lineWidth = Math.max(1.8, width * 0.12)
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.globalAlpha = p
                        ctx.beginPath()
                        var x0 = width * 0.25, y0 = height * 0.52
                        var x1 = width * 0.44, y1 = height * 0.70
                        var x2 = width * 0.76, y2 = height * 0.30
                        ctx.moveTo(x0, y0)
                        if (p < 0.4) {
                            const t1 = p / 0.4
                            ctx.lineTo(x0 + (x1 - x0) * t1, y0 + (y1 - y0) * t1)
                        } else {
                            ctx.lineTo(x1, y1)
                            const t2 = (p - 0.4) / 0.6
                            ctx.lineTo(x1 + (x2 - x1) * t2, y1 + (y2 - y1) * t2)
                        }
                        ctx.stroke()
                    }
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
                x: -cb.marginX * cb.unitPx
                y: -cb.marginTop * cb.unitPx
                width: boxHost.canvasW
                height: boxHost.canvasH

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
                enabled: cb.enabled
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPressed: function(mouse) {
                    cb.forceActiveFocus()
                    ctrl.pointerPressed(cb.marginX * cb.unitPx + mouse.x - 6, cb.marginTop * cb.unitPx + mouse.y - 6)
                }
                onReleased: function(mouse) {
                    var inside = contains(Qt.point(mouse.x, mouse.y))
                    ctrl.pointerReleased()
                    if (inside) cb.toggle()
                }
                onCanceled: ctrl.pointerReleased()
            }
        }

        Column {
            id: labelCol
            TapHandler {
                cursorShape: Qt.PointingHandCursor
                onTapped: cb.toggle()
            }
            visible: cb.label !== "" || cb.description !== ""
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                visible: cb.label !== ""
                text: cb.label
                color: GlassTheme.textColor
                font.pixelSize: 14
                font.weight: Font.Medium
            }
            Text {
                visible: cb.description !== ""
                text: cb.description
                color: GlassTheme.textMutedColor
                font.pixelSize: 12
            }
        }
    }

    Keys.onSpacePressed: function(event) {
        if (!enabled || event.isAutoRepeat) return
        toggle()
        event.accepted = true
    }
}
