// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/Switch.tsx (MIT)

import QtQuick
import LiquidGlass

Item {
    id: sw

    property bool checked: false
    property string label: "Notifications"
    property string description: ""
    property color accentColor: GlassTheme.accentColor
    property string size: "md"      // "sm" | "md" | "lg"
    property string labelSide: "right" // "left" | "right"
    property real lensScale: 1.55
    property real refraction: 26.0
    property real knobBounce: 0.3

    signal toggled(bool isChecked)

    readonly property real trackW: 137.0
    readonly property real trackH: 60.0
    readonly property real knobW: 81.0
    readonly property real padUnits: (60.0 - 51.0) * 0.5
    readonly property real travelUnits: trackW - knobW - padUnits * 2.0
    readonly property real marginX: 60.0
    readonly property real marginTop: 50.0
    readonly property real marginBottom: 130.0
    readonly property int heightPx: size === "sm" ? 22 : (size === "lg" ? 36 : 28)
    readonly property real unitPx: heightPx / trackH
    readonly property real widthPx: trackW * unitPx

    property bool _dragging: false
    property real _dragStartX: 0
    property real _dragStartPos: 0
    property bool _dragMoved: false
    property var _trail: []

    implicitWidth: rowWrap.implicitWidth
    implicitHeight: Math.max(heightPx, labelCol.implicitHeight)
    opacity: enabled ? 1.0 : 0.42
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.description: description
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onPressAction: if (enabled) setCheckedState(!checked)

    function setCheckedState(next) {
        if (checked !== next) {
            checked = next
            toggled(next)
        }
    }

    Row {
        id: rowWrap
        spacing: 12
        layoutDirection: sw.labelSide === "left" ? Qt.RightToLeft : Qt.LeftToRight

        Item {
            id: trackItem
            width: sw.widthPx
            height: sw.heightPx
            anchors.verticalCenter: parent.verticalCenter

            readonly property real canvasW: (sw.trackW + sw.marginX * 2) * sw.unitPx
            readonly property real canvasH: (sw.trackH + sw.marginTop + sw.marginBottom) * sw.unitPx

            GlassControlController {
                id: ctrl
                kind: GlassControlController.SwitchKind
                hostItem: trackItem
                unit: sw.unitPx
                canvasWidth: trackItem.canvasW
                canvasHeight: trackItem.canvasH
                checked: sw.checked
                dragging: sw._dragging
                surfaceColor: sw.Glass.effectiveSurfaceColor
                frostCenterColor: "#ffffff"
                frostEdgeColor: "#e9ebef"
                lensScale: sw.lensScale
                refraction: sw.refraction
                knobBounce: sw.knobBounce
            }

            Component.onCompleted: ctrl.snapToTarget()

            Item {
                id: bgScene
                width: trackItem.canvasW
                height: trackItem.canvasH
                visible: false

                Rectangle {
                    id: trackBg
                    x: sw.marginX * sw.unitPx
                    y: sw.marginTop * sw.unitPx
                    width: sw.widthPx
                    height: sw.heightPx
                    radius: height * 0.5
                    color: GlassTheme.trackColor
                }

                Rectangle {
                    anchors.fill: trackBg
                    radius: trackBg.radius
                    color: sw.accentColor
                    opacity: ctrl.fillOpacity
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
                x: -sw.marginX * sw.unitPx
                y: -sw.marginTop * sw.unitPx
                width: trackItem.canvasW
                height: trackItem.canvasH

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
                anchors.margins: -4
                preventStealing: true
                enabled: sw.enabled
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPressed: function(mouse) {
                    sw.forceActiveFocus()
                    var lx = mouse.x - 4
                    var ly = mouse.y - 4
                    ctrl.pointerPressed(sw.marginX * sw.unitPx + lx, sw.marginTop * sw.unitPx + ly)
                    sw._dragging = false
                    sw._dragStartX = lx
                    sw._dragStartPos = sw.checked ? 1.0 : 0.0
                    sw._dragMoved = false
                    sw._trail = [{ x: lx, t: Date.now() }]
                }
                onPositionChanged: function(mouse) {
                    if (!pressed) return
                    var lx = mouse.x - 4
                    var now = Date.now()
                    sw._trail.push({ x: lx, t: now })
                    while (sw._trail.length > 2 && now - sw._trail[0].t > 80) {
                        sw._trail.shift()
                    }
                    var dx = lx - sw._dragStartX
                    if (!sw._dragMoved && Math.abs(dx) < 3) return
                    sw._dragMoved = true
                    sw._dragging = true
                    ctrl.dragPosition = Math.max(0, Math.min(1, sw._dragStartPos + dx / (sw.travelUnits * sw.unitPx)))
                }
                onReleased: function(mouse) {
                    var lx = mouse.x - 4
                    var now = Date.now()
                    var first = sw._trail.length > 0 ? sw._trail[0] : { x: lx, t: now }
                    var span = now - first.t
                    var speed = (span > 0 && span <= 160) ? ((lx - first.x) / span) : 0.0
                    var next = !sw._dragMoved ? (contains(Qt.point(mouse.x, mouse.y)) ? !sw.checked : sw.checked)
                        : (Math.abs(speed) >= 0.11 ? (speed > 0) : (ctrl.dragPosition > 0.5))
                    sw._dragging = false
                    ctrl.pointerReleased()
                    sw.setCheckedState(next)
                }
                onCanceled: {
                    sw._dragging = false
                    ctrl.pointerReleased()
                }
            }
        }

        Column {
            id: labelCol
            TapHandler {
                cursorShape: Qt.PointingHandCursor
                onTapped: sw.setCheckedState(!sw.checked)
            }
            visible: sw.label !== "" || sw.description !== ""
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                visible: sw.label !== ""
                text: sw.label
                color: GlassTheme.textColor
                font.pixelSize: 14
                font.weight: Font.Medium
            }
            Text {
                visible: sw.description !== ""
                text: sw.description
                color: GlassTheme.textMutedColor
                font.pixelSize: 12
            }
        }
    }

    Keys.onSpacePressed: function(event) {
        if (!enabled || event.isAutoRepeat) return
        setCheckedState(!checked)
        event.accepted = true
    }
}
