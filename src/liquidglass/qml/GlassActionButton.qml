// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-action-button.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import QtQuick.Shapes
import LiquidGlass

Item {
    id: actionBtn

    property string text: "Deploy"
    property string pendingLabel: "Deploying"
    property string successLabel: "Deployed"
    property string errorLabel: "Retry"
    property string material: "clear" // "clear" | "tinted"
    property string size: "md"        // "sm" | "md" | "lg"
    property real tint: 0.6
    property color tintColor: material === "tinted"
        ? (GlassTheme.darkMode ? "#27272a" : "#18181b")
        : "transparent"
    property color textColor: {
        if (material === "tinted") {
            return GlassTheme.luminance(tintColor) > 0.5 ? "#18181b" : "#ffffff"
        }
        return glassLayer.tone === "dark" ? "#ffffff" : "#18181b"
    }
    property string idleIcon: "\u2192" // →
    property string actionState: "idle" // "idle" | "pending" | "success" | "error"
    property int resetAfter: 0 // ms; 0 stays merged
    property bool pull: true
    property int tempo: -1
    property var optics: ({})
    property Item backdrop: null
    property Item backdropItem: null

    // Optional automatic simulation duration if user doesn't manually call succeed()/fail()
    property int autoResolveMs: 0

    signal triggered()
    signal succeeded()
    signal failed()

    readonly property int heightPx: size === "sm" ? 32 : (size === "lg" ? 48 : 40)
    readonly property int padPx: size === "sm" ? 14 : (size === "lg" ? 22 : 18)
    readonly property int fontPx: size === "sm" ? 13 : (size === "lg" ? 15 : 14)
    readonly property bool isMerged: actionState === "pending" || actionState === "success"
    readonly property real dropletGap: heightPx * 0.25

    readonly property string displayedLabel: {
        if (actionState === "pending") return pendingLabel !== "" ? pendingLabel : text
        if (actionState === "success") return successLabel !== "" ? successLabel : text
        if (actionState === "error") return errorLabel !== "" ? errorLabel : text
        return text
    }

    implicitWidth: labelSwap.implicitWidth + padPx * 2 + heightPx + dropletGap
    implicitHeight: heightPx
    opacity: enabled ? 1.0 : 0.42
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: displayedLabel
    Accessible.onPressAction: trigger()

    function trigger() {
        if (!enabled || actionState === "pending" || actionState === "success") return
        resetTimer.stop()
        actionState = "pending"
        triggered()
        if (actionState === "pending" && autoResolveMs > 0) {
            autoTimer.interval = autoResolveMs
            autoTimer.restart()
        }
    }

    function succeed() {
        if (actionState !== "pending") return
        autoTimer.stop()
        actionState = "success"
        glassLayer.pulse(0.28)
        succeeded()
        if (actionState === "success" && resetAfter > 0) {
            resetTimer.interval = resetAfter
            resetTimer.restart()
        }
    }

    function fail() {
        if (actionState !== "pending") return
        autoTimer.stop()
        actionState = "error"
        failed()
    }

    function reset() {
        autoTimer.stop()
        resetTimer.stop()
        actionState = "idle"
    }

    Timer {
        id: autoTimer
        repeat: false
        onTriggered: actionBtn.succeed()
    }

    Timer {
        id: resetTimer
        repeat: false
        onTriggered: actionBtn.reset()
    }

    GlassLayer {
        id: glassLayer
        anchors.fill: parent
        hostItem: actionBtn
        material: actionBtn.material
        tint: actionBtn.tint
        tintColor: actionBtn.tintColor
        pull: actionBtn.pull
        swell: actionBtn.enabled
        button: true
        droplet: actionBtn.isMerged ? "merged" : "apart"
        optics: actionBtn.optics
        backdrop: actionBtn.backdrop
        backdropItem: actionBtn.backdropItem
        hovered: mouseArea.containsMouse && actionBtn.enabled
        pressed: mouseArea.pressed && actionBtn.enabled
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: height * 0.5
        color: "transparent"
        border.width: 2
        border.color: GlassTheme.accentColor
        visible: actionBtn.activeFocus && !actionBtn._mouseFocus && !mouseArea.pressed
    }

    // Label sits inside the main body (slides right slightly when merged)
    Item {
        id: labelWrap
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: actionBtn.width - actionBtn.heightPx - (actionBtn.isMerged ? 0 : actionBtn.dropletGap)
        Behavior on width {
            enabled: !GlassTheme.reducedMotion
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }

        GlassSwap {
            id: labelSwap
            anchors.centerIn: parent
            text: actionBtn.displayedLabel
            color: actionBtn.textColor
            tempo: actionBtn.tempo
            font.pixelSize: actionBtn.fontPx
            font.weight: Font.DemiBold
            transform: Scale {
                origin.x: labelSwap.width * 0.5
                origin.y: labelSwap.height * 0.5
                xScale: glassLayer.bendScaleX
                yScale: glassLayer.bendScaleY
            }
        }
    }

    // Droplet icon area on the trailing end
    Item {
        id: dropletSlot
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: actionBtn.heightPx
        height: actionBtn.heightPx

        // Idle / Error arrow
        Text {
            anchors.centerIn: parent
            text: actionBtn.idleIcon
            color: actionBtn.textColor
            font.pixelSize: actionBtn.fontPx + 1
            font.weight: Font.Bold
            visible: actionBtn.actionState === "idle" || actionBtn.actionState === "error"
            opacity: visible ? 1.0 : 0.0
        }

        // Pending spinner
        Item {
            id: pendingSpinner
            anchors.centerIn: parent
            width: 16
            height: 16
            visible: actionBtn.actionState === "pending"
            RotationAnimator on rotation {
                running: pendingSpinner.visible && !GlassTheme.reducedMotion
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 800
            }
            Shape {
                anchors.fill: parent
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: actionBtn.textColor
                    strokeWidth: 2
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 8; centerY: 8
                        radiusX: 6; radiusY: 6
                        startAngle: -90
                        sweepAngle: 260
                    }
                }
            }
        }

        // Success checkmark with animated stroke reveal
        Item {
            id: successMark
            anchors.centerIn: parent
            width: 18
            height: 18
            visible: actionBtn.actionState === "success"
            property real drawProgress: 0.0
            onVisibleChanged: {
                if (visible) {
                    checkAnim.restart()
                } else {
                    checkAnim.stop()
                    drawProgress = 0.0
                }
            }
            NumberAnimation {
                id: checkAnim
                target: successMark
                property: "drawProgress"
                from: 0.0
                to: 1.0
                duration: GlassTheme.reducedMotion ? 0 : 380
                easing.type: Easing.InOutCubic
            }
            Canvas {
                anchors.fill: parent
                property real p: parent.drawProgress
                property color stroke: actionBtn.textColor
                onStrokeChanged: requestPaint()
                onPChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (p <= 0.01) return
                    ctx.strokeStyle = stroke
                    ctx.lineWidth = 2.2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    var x0 = 3.5, y0 = 9.5
                    var x1 = 7.5, y1 = 13.5
                    var x2 = 14.5, y2 = 5.0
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
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: actionBtn.enabled && !actionBtn.isMerged
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onPressed: function(mouse) {
            actionBtn._mouseFocus = true
            actionBtn.forceActiveFocus(Qt.MouseFocusReason)
            glassLayer.pointerPressed(mouse.x, mouse.y)
        }
        onPositionChanged: function(mouse) {
            if (pressed) glassLayer.pointerMoved(mouse.x, mouse.y)
        }
        onReleased: function(mouse) {
            var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
            glassLayer.pointerReleased(mouse.x, mouse.y)
            if (inside) actionBtn.trigger()
        }
        onCanceled: glassLayer.pointerCanceled()
    }

    // Focus can return from a dialog on key-down. A release on its own
    // must never activate the opener a second time.
    property int _heldKey: 0
    property bool _mouseFocus: false
    function releaseKey() {
        if (!_heldKey) return
        _heldKey = 0
        glassLayer.keyReleased()
    }
    onActiveFocusChanged: if (!activeFocus) { _mouseFocus = false; releaseKey() }
    onEnabledChanged: if (!enabled) releaseKey()
    onIsMergedChanged: if (isMerged) releaseKey()

    Keys.onPressed: function(event) {
        if (![Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return
        event.accepted = true
        if (!enabled || isMerged || event.isAutoRepeat || _heldKey) return
        _mouseFocus = false
        _heldKey = event.key
        glassLayer.keyPressed()
    }
    Keys.onReleased: function(event) {
        if (event.isAutoRepeat || event.key !== _heldKey) return
        event.accepted = true
        releaseKey()
        if (enabled && !isMerged) actionBtn.trigger()
    }
}
