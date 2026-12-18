// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-slide-to-confirm.tsx (MIT)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import LiquidGlass

Item {
    id: slide

    property string text: "Slide to confirm"
    property string pendingLabel: "Sending"
    property string successLabel: "Sent"
    property string errorLabel: "Try again"
    property string size: "md"
    property real threshold: 0.85
    property int resetAfter: 0
    property int autoResolveMs: 0
    property bool fill: true
    property color fillColor: GlassTheme.accentColor
    property color fillTextColor: "#ffffff"
    property bool shimmer: true
    property bool mirror: true
    property string slideState: "idle"
    property Item backdrop: null
    property Item backdropItem: null

    signal confirmed()
    signal failed()

    readonly property int trackHeight: size === "sm" ? 40 : size === "lg" ? 56 : size === "xl" ? 96 : 48
    readonly property int pad: 4
    readonly property int thumbRestSize: trackHeight - 2 * pad
    readonly property int fontPx: size === "sm" ? 13 : size === "lg" ? 15 : size === "xl" ? 20 : 14
    readonly property real maxTravel: Math.max(1, width - trackHeight)
    readonly property real progress: Math.min(1, Math.max(0, _pos))
    readonly property bool locked: slideState === "pending" || slideState === "success"
    readonly property bool held: _dragging || _holding || _nudged

    property real _pos: 0
    property real _tailPos: progress
    property bool _dragging: false
    property bool _holding: false
    property bool _nudged: false
    property real _checkDraw: 0
    property real _collapse: locked ? 1 : 0
    property real _clear: held ? 1 : 0
    property real _shimmerPhase: 0

    implicitWidth: size === "xl" ? 384 : 300
    implicitHeight: trackHeight
    opacity: enabled ? 1 : 0.42
    activeFocusOnTab: true

    Accessible.role: Accessible.Slider
    Accessible.name: locked ? status.text : label.text
    Accessible.description: Math.round(progress * 100) + "%"
    Accessible.onIncreaseAction: nudge(0.1)
    Accessible.onDecreaseAction: nudge(-0.1)
    Accessible.onPressAction: confirm()

    function stopInput() {
        holdAnim.stop()
        _holding = false
        _nudged = false
        _dragging = false
    }

    function returnHome() {
        stopInput()
        if (locked) return
        if (GlassTheme.reducedMotion) _pos = 0
        else homeAnim.restart()
    }

    function confirm() {
        if (!enabled || locked) return
        stopInput()
        homeAnim.stop()
        _pos = 1
        slideState = "pending"
        confirmed()
        // A synchronous handler may already have resolved or rejected the action.
        if (slideState === "pending" && autoResolveMs > 0) autoTimer.restart()
    }

    function succeed() {
        if (slideState !== "pending") return
        autoTimer.stop()
        slideState = "success"
        thumbLayer.choiceLight(thumb.width / 2, thumb.height / 2, true, true)
        if (GlassTheme.reducedMotion) _checkDraw = 1
        else checkAnim.restart()
        if (resetAfter > 0) resetTimer.restart()
    }

    function fail() {
        if (slideState !== "pending") return
        autoTimer.stop()
        slideState = "error"
        returnHome()
        failed()
    }

    function reset() {
        stopInput()
        autoTimer.stop()
        resetTimer.stop()
        checkAnim.stop()
        _checkDraw = 0
        slideState = "idle"
        returnHome()
    }

    function nudge(delta) {
        if (!enabled || locked || _dragging || _holding) return
        homeAnim.stop()
        slideState = "idle"
        _pos = Math.max(0, Math.min(1, progress + delta))
        _nudged = progress > 0
        if (progress >= 0.999) confirm()
    }

    onActiveFocusChanged: if (!activeFocus && (_holding || _nudged)) returnHome()
    onEnabledChanged: if (!enabled && held) returnHome()
    onVisibleChanged: if (!visible && held) returnHome()

    Timer { id: autoTimer; interval: Math.max(1, slide.autoResolveMs); onTriggered: slide.succeed() }
    Timer { id: resetTimer; interval: Math.max(1, slide.resetAfter); onTriggered: slide.reset() }
    NumberAnimation { id: checkAnim; target: slide; property: "_checkDraw"; from: 0; to: 1; duration: 350; easing.type: Easing.OutCubic }
    NumberAnimation { id: homeAnim; target: slide; property: "_pos"; to: 0; duration: 360; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
    NumberAnimation {
        id: holdAnim
        target: slide
        property: "_pos"
        to: 1
        easing.type: Easing.Linear
        onFinished: if (slide._holding) slide.confirm()
    }
    Behavior on _collapse {
        enabled: !GlassTheme.reducedMotion
        NumberAnimation { duration: 340; easing.type: Easing.InOutCubic }
    }
    Behavior on _tailPos {
        enabled: !GlassTheme.reducedMotion
        SpringAnimation { spring: 5; damping: 0.42; epsilon: 0.001 }
    }
    Behavior on _clear {
        enabled: !GlassTheme.reducedMotion
        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
    }
    NumberAnimation on _shimmerPhase {
        running: slide.visible && slide.enabled && slide.shimmer && !slide.held
                 && slide.slideState === "idle" && !GlassTheme.reducedMotion
        from: 0
        to: 1
        duration: 2000
        loops: Animation.Infinite
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -4
        color: "transparent"
        radius: height / 2
        border.width: 2
        border.color: GlassTheme.accentColor
        visible: slide.activeFocus && !slide._dragging && !slide.locked
    }

    // Capture the bed, both label colours and the fill together. The status
    // and the thumb live outside that texture, avoiding recursive sampling.
    Item {
        id: track
        anchors.fill: parent
        readonly property real bulge: GlassTheme.reducedMotion ? 0 : slide.trackHeight * 0.043 * slide._clear

        Rectangle {
            id: well
            anchors.centerIn: parent
            width: slide.width - slide.maxTravel * slide._collapse
            height: slide.trackHeight + track.bulge
            radius: height / 2
            color: GlassTheme.darkMode ? "#1affffff" : "#10000000"
        }

        Item {
            id: copy
            readonly property real collapsePhase: Math.min(1, slide._collapse * 3)
            x: slide.trackHeight - 8 + 12 * slide.progress
            width: Math.max(0, slide.width - slide.trackHeight - 8)
            height: parent.height
            opacity: (1 - 0.7 * slide.progress) * (1 - collapsePhase * collapsePhase * (3 - 2 * collapsePhase))
            visible: opacity > 0

            Text {
                id: label
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width)
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: slide.slideState === "error" ? slide.errorLabel : slide.text
                color: slide.slideState === "error" ? "#d73838" : (GlassTheme.darkMode ? "#b5b5bd" : "#73737b")
                font.pixelSize: slide.fontPx
                font.weight: Font.Medium
                layer.enabled: sheen.visible
            }
            Rectangle {
                id: sheen
                anchors.fill: label
                visible: slide.shimmer && slide.enabled && !slide.held && slide.slideState === "idle"
                         && !GlassTheme.reducedMotion && width > 0
                readonly property real mid: slide._shimmerPhase * 1.6 - 0.3
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: sheen.mid - 0.3; color: "transparent" }
                    GradientStop { position: sheen.mid; color: GlassTheme.textColor }
                    GradientStop { position: sheen.mid + 0.3; color: "transparent" }
                }
                layer.enabled: true
                layer.effect: MultiEffect { maskEnabled: true; maskSource: label }
            }
        }

        Rectangle {
            id: fillBar
            visible: slide.fill && opacity > 0
            opacity: Math.min(1, slide.progress * 12) * Math.max(0, 1 - slide._collapse * 4)
            x: slide.pad
            anchors.verticalCenter: parent.verticalCenter
            height: slide.thumbRestSize + track.bulge
            width: Math.min(slide.width - 2 * x, slide.thumbRestSize
                            + Math.max(0, slide._tailPos) * slide.maxTravel)
            radius: height / 2
            color: slide.fillColor
            Item {
                anchors.fill: parent
                anchors.rightMargin: parent.radius
                clip: true
                Text {
                    x: copy.x + label.x - fillBar.x
                    anchors.verticalCenter: parent.verticalCenter
                    width: label.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: label.text
                    font: label.font
                    color: slide.fillTextColor
                    opacity: copy.opacity
                }
            }
        }
    }

    ShaderEffectSource {
        id: trackTexture
        sourceItem: track
        live: true
        mipmap: true
        visible: false
    }

    Text {
        id: status
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, well.x - 12)
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: slide.slideState === "pending" ? slide.pendingLabel : slide.successLabel
        color: GlassTheme.textColor
        font.pixelSize: slide.fontPx
        font.weight: Font.Medium
        opacity: slide.locked ? Math.max(0, slide._collapse * 3 - 2) : 0
    }

    Item {
        id: thumb
        x: well.x + slide.pad + slide._pos * (well.width - slide.trackHeight) - (width - slide.thumbRestSize) / 2
        y: (slide.height - height) / 2
        width: slide.thumbRestSize * (GlassTheme.reducedMotion ? 1 : 1 + 0.12 * slide._clear)
        height: width

        GlassLayer {
            id: thumbLayer
            anchors.fill: parent
            hostItem: thumb
            button: false
            swell: false
            pull: false
            backdrop: trackTexture
            backdropItem: track
            tintColor: slide.slideState === "success" ? slide.fillColor : "#ffffff"
            tint: 1 - slide._clear
            optics: ({
                refraction: 0.7,
                dispersion: 0.12,
                magnify: slide._clear * 0.12,
                light: slide._clear,
                mirror: slide.mirror ? slide._clear : 0,
                shadow: 2.2,
                shadowSoftness: 0.9,
                shadowOffset: 0.65
            })
        }

        Shape {
            id: mark
            preferredRendererType: Shape.CurveRenderer
            anchors.centerIn: parent
            width: slide.size === "xl" ? 32 : slide.fontPx + 4
            height: width
            visible: slide.slideState !== "pending"
            readonly property real k: width / 24
            readonly property real draw: slide.slideState === "success" ? slide._checkDraw : 0
            ShapePath {
                strokeColor: slide.slideState === "success" || (slide.held && slide.fill && slide.progress > 0.15)
                             ? slide.fillTextColor : slide.held && GlassTheme.darkMode ? "#ffffff" : "#171719"
                strokeWidth: 2.5 * mark.k
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                fillColor: "transparent"
                startX: (9.5 - 5 * mark.draw) * mark.k
                startY: (5.5 + 7.25 * mark.draw) * mark.k
                PathLine { x: (16 - 5.5 * mark.draw) * mark.k; y: (12 + 6.75 * mark.draw) * mark.k }
                PathLine { x: (9.5 + 10 * mark.draw) * mark.k; y: (18.5 - 13.25 * mark.draw) * mark.k }
            }
        }
        Shape {
            id: spinner
            preferredRendererType: Shape.CurveRenderer
            anchors.centerIn: parent
            width: mark.width
            height: width
            visible: slide.slideState === "pending"
            RotationAnimator on rotation {
                running: spinner.visible && !GlassTheme.reducedMotion
                from: 0; to: 360; duration: 800; loops: Animation.Infinite
            }
            ShapePath {
                strokeColor: "#18181b"
                strokeWidth: Math.max(2, spinner.width / 10)
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: spinner.width / 2; centerY: centerX
                    radiusX: spinner.width * 0.36; radiusY: radiusX
                    startAngle: -90; sweepAngle: 265
                }
            }
        }
    }

    // A stationary grab area avoids discontinuities when the thumb swells.
    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: slide.enabled && !slide.locked
        preventStealing: true
        hoverEnabled: true
        cursorShape: pressed ? Qt.ClosedHandCursor
                     : Math.abs(mouseX - thumb.x - thumb.width / 2) <= thumb.width / 2 + 8
                       ? Qt.OpenHandCursor : Qt.ArrowCursor
        property real startX
        property real lastX
        property double lastTime
        property real velocity

        onPressed: function(mouse) {
            if (Math.abs(mouse.x - thumb.x - thumb.width / 2) > thumb.width / 2 + 8) {
                mouse.accepted = false
                return
            }
            slide.forceActiveFocus(Qt.MouseFocusReason)
            homeAnim.stop()
            slide.stopInput()
            slide.slideState = "idle"
            slide._dragging = true
            startX = mouse.x - slide._pos * slide.maxTravel
            lastX = mouse.x
            lastTime = Date.now()
            velocity = 0
        }
        onPositionChanged: function(mouse) {
            if (!slide._dragging) return
            var now = Date.now()
            if (mouse.x !== lastX) {
                velocity = (mouse.x - lastX) / Math.max(1, now - lastTime)
                lastX = mouse.x
                lastTime = now
            }
            var dx = mouse.x - startX
            if (dx < 0) dx = -14 * (1 - 1 / (1 - dx * 0.55 / 14))
            slide._pos = Math.min(1, dx / slide.maxTravel)
            if (slide.progress >= 0.999) slide.confirm()
        }
        onReleased: function(mouse) {
            if (!slide._dragging) return
            var flick = Date.now() - lastTime <= 80 && velocity >= 0.6 && slide.progress >= 0.5
            if (slide.progress >= Math.min(1, Math.max(0, slide.threshold)) || flick) slide.confirm()
            else slide.returnHome()
        }
        onCanceled: if (slide._dragging) slide.returnHome()
    }

    Keys.onPressed: function(event) {
        if (locked || _dragging) return
        switch (event.key) {
        case Qt.Key_Right: case Qt.Key_Up: nudge(0.1); break
        case Qt.Key_Left: case Qt.Key_Down: nudge(-0.1); break
        case Qt.Key_PageUp: nudge(0.25); break
        case Qt.Key_PageDown: nudge(-0.25); break
        case Qt.Key_Home: nudge(-1); break
        case Qt.Key_End: nudge(1); break
        case Qt.Key_Space: case Qt.Key_Enter: case Qt.Key_Return:
            if (!event.isAutoRepeat && !_holding) {
                homeAnim.stop()
                slideState = "idle"
                _holding = true
                holdAnim.duration = Math.max(1, Math.round(900 * (1 - progress)))
                holdAnim.start()
            }
            break
        default: return
        }
        event.accepted = true
    }
    Keys.onReleased: function(event) {
        if (_holding && !event.isAutoRepeat
            && [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].indexOf(event.key) !== -1) {
            returnHome()
            event.accepted = true
        }
    }
}
