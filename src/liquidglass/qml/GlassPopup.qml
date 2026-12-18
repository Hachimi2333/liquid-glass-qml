// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-popup.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import LiquidGlass

Item {
    id: popup

    default property alias contentData: bodyContainer.data

    property Item anchorItem: null
    property Item backdrop: null
    property Item backdropItem: null
    property bool open: false
    property string opening: "stretch" // "stretch" | "morph" | "grow"
    property string over: "center"     // "center" | "edge" (morph)
    property string from: "bottom"     // "top" | "bottom"
    property string side: "bottom"     // "bottom" | "top" | "left" | "right"
    property string align: "start"     // "start" | "center" | "end"
    property real sideOffset: 12
    property bool matchWidth: false
    property real panelWidth: 240
    property real panelMaxHeight: 340
    property real cornerRadius: 24
    property int tempo: -1
    property bool closeOnOutsidePress: true
    property bool modal: false
    // Repeated choices opt into shared keyboard navigation. Each delegate
    // provides a selectable flag and an activate() method.
    property Repeater choices: null
    property int highlightedIndex: -1
    property bool keyboardHighlight: false
    property bool takeFocus: true
    readonly property real contentHeight: bodyContainer.implicitHeight

    // Surface glass values matching GlassPopup CARD optics
    property real tint: 0.6
    property real blur: 10.25

    signal opened()
    signal closed()
    signal dismissed()
    signal labelShouldReturn()

    readonly property bool isQuick: (tempo >= 0 ? tempo : anchorItem
                                      ? anchorItem.Glass.effectiveTempo : popup.Glass.effectiveTempo) === GlassTheme.Quick
    readonly property bool activeVisible: open || _animProgress > 0.002

    property real _animProgress: 0.0
    property real _neckStrength: 0.0
    property real _contentAlpha: 0.0
    property real _contentBlur: 0.0
    property real _contentScale: 1.0
    property rect _anchorRect: Qt.rect(0, 0, 120, 44)
    property rect _targetRect: Qt.rect(0, 0, 240, 200)

    anchors.fill: parent
    visible: activeVisible
    z: 900
    Glass.surfaceColor: anchorItem ? anchorItem.Glass.effectiveSurfaceColor : GlassTheme.surfaceColor

    // Scrolling an option under a stationary cursor also sends an enter
    // event. Only real pointer movement should take over from the keyboard.
    HoverHandler {
        enabled: popup.open && !!popup.choices
        onPointChanged: popup.keyboardHighlight = false
    }

    function hoverChoice(index) {
        if (keyboardHighlight) return false
        highlightedIndex = index
        return true
    }

    // Repeater.itemAt() returns an Item. The selectable/activate interface
    // belongs to each component's delegate, not to the base Item type.
    function choiceAt(index: int): var {
        return choices && index >= 0 && index < choices.count ? choices.itemAt(index) : null
    }

    function revealHighlight() {
        if (!choices || highlightedIndex < 0) return
        var row = choiceAt(highlightedIndex)
        if (!row) return
        // Use the final viewport, even if the first key arrives during opening.
        var viewport = Math.max(1, _targetRect.height - 16)
        var y = row.mapToItem(bodyContainer, 0, 0).y
        var end = Math.max(0, contentHeight - viewport)
        if (y < clipWrap.contentY) clipWrap.contentY = Math.max(0, y)
        else if (y + row.height > clipWrap.contentY + viewport)
            clipWrap.contentY = Math.min(end, y + row.height - viewport)
    }

    function moveHighlight(step, startAtEdge = false) {
        if (!choices) return
        keyboardHighlight = true
        var fromIndex = startAtEdge || highlightedIndex < 0 ? (step < 0 ? 0 : -1) : highlightedIndex
        for (let i = 1; i <= choices.count; ++i) {
            const idx = (fromIndex + choices.count + step * i) % choices.count
            const choice = choiceAt(idx)
            if (!choice || !choice.selectable) continue
            highlightedIndex = idx
            revealHighlight()
            return
        }
        highlightedIndex = -1
    }

    Keys.onPressed: function(event) {
        if (!open) return
        if (event.key === Qt.Key_Escape) {
            dismissed()
        } else if (choices && (event.key === Qt.Key_Down || event.key === Qt.Key_Up)) {
            moveHighlight(event.key === Qt.Key_Down ? 1 : -1)
        } else if (choices && (event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
            moveHighlight(event.key === Qt.Key_Home ? 1 : -1, true)
        } else if (choices && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) {
            dismissed()
        } else if (choices && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)) {
            const choice = choiceAt(highlightedIndex)
            if (!event.isAutoRepeat && choice && choice.selectable) choice.activate()
        } else {
            return
        }
        event.accepted = true
    }

    Connections {
        target: popup.Window.window
        enabled: popup.open
        function onAfterAnimating() { popup.measureGeometry() }
    }
    Connections {
        target: popup.anchorItem
        function onVisibleChanged() {
            if (popup.open && !popup.anchorItem.visible) popup.dismissed()
        }
        function onEnabledChanged() {
            if (popup.open && !popup.anchorItem.enabled) popup.dismissed()
        }
    }

    function measureGeometry() {
        if (!anchorItem || !parent) return
        var pt = anchorItem.mapToItem(popup, 0, 0, anchorItem.width, anchorItem.height)
        if (width > 0 && height > 0 && (pt.x + pt.width <= 0 || pt.y + pt.height <= 0
                || pt.x >= width || pt.y >= height)) {
            dismissed()
            return
        }
        var aw = Math.max(24, pt.width)
        var ah = Math.max(24, pt.height)
        _anchorRect = Qt.rect(pt.x, pt.y, aw, ah)

        var pad = 12
        var tw = Math.max(24, Math.min(matchWidth ? aw : panelWidth, width - 2 * pad))
        var th = Math.max(24, Math.min(panelMaxHeight, height - 2 * pad, Math.max(48, contentHeight + 16)))
        var tx = pt.x
        var ty = pt.y

        if (opening === "morph") {
            if (over === "edge") {
                tx = align === "end" ? (pt.x + aw - tw) : (align === "center" ? pt.x + (aw - tw) * 0.5 : pt.x)
                ty = side === "top" ? (pt.y + ah - th) : pt.y
            } else {
                tx = pt.x + (aw - tw) * 0.5
                ty = pt.y + (ah - th) * 0.5
            }
        } else {
            let placement = side
            if (side === "bottom" && pt.y + ah + sideOffset + th > height - pad && pt.y > height - pt.y - ah)
                placement = "top"
            else if (side === "top" && pt.y - th - sideOffset < pad && pt.y < height - pt.y - ah)
                placement = "bottom"
            else if (side === "right" && pt.x + aw + sideOffset + tw > width - pad && pt.x > width - pt.x - aw)
                placement = "left"
            else if (side === "left" && pt.x - tw - sideOffset < pad && pt.x < width - pt.x - aw)
                placement = "right"
            if (placement === "top") {
                tx = align === "end" ? (pt.x + aw - tw) : (align === "center" ? pt.x + (aw - tw) * 0.5 : pt.x)
                ty = pt.y - th - sideOffset
            } else if (placement === "left") {
                tx = pt.x - tw - sideOffset
                ty = align === "end" ? pt.y + ah - th : align === "center" ? pt.y + (ah - th) / 2 : pt.y
            } else if (placement === "right") {
                tx = pt.x + aw + sideOffset
                ty = align === "end" ? pt.y + ah - th : align === "center" ? pt.y + (ah - th) / 2 : pt.y
            } else {
                tx = align === "end" ? (pt.x + aw - tw) : (align === "center" ? pt.x + (aw - tw) * 0.5 : pt.x)
                ty = pt.y + ah + sideOffset
            }
        }

        // Clamp inside viewport margins
        tx = Math.max(pad, Math.min(tx, Math.max(pad, width - tw - pad)))
        ty = Math.max(pad, Math.min(ty, Math.max(pad, height - th - pad)))
        _targetRect = Qt.rect(tx, ty, tw, th)
    }

    onOpenChanged: {
        if (open) {
            measureGeometry()
            if (!open) return
            openSeq.stop()
            closeSeq.stop()
            if (GlassTheme.reducedMotion) {
                _animProgress = 1.0
                _neckStrength = 0.0
                _contentAlpha = 1.0
                _contentBlur = 0.0
                _contentScale = 1.0
                opened()
            } else {
                openSeq.start()
            }
            clipWrap.contentY = 0
            highlightedIndex = -1
            keyboardHighlight = false
            if (takeFocus) surfaceBox.forceActiveFocus(Qt.PopupFocusReason)
        } else {
            if (takeFocus && anchorItem && anchorItem.visible && anchorItem.enabled)
                anchorItem.forceActiveFocus(Qt.PopupFocusReason)
            openSeq.stop()
            if (GlassTheme.reducedMotion) {
                _animProgress = 0.0
                _neckStrength = 0.0
                _contentAlpha = 0.0
                _contentBlur = 0.0
                _contentScale = 1.0
                closed()
                labelShouldReturn()
            } else {
                closeSeq.start()
            }
        }
    }

    readonly property int openDurationMs: {
        if (opening === "grow") return isQuick ? 320 : 520
        if (opening === "morph") return isQuick ? 250 : 420
        return isQuick ? 250 : 440
    }
    readonly property int closeDurationMs: {
        if (opening === "grow") return isQuick ? 220 : 340
        if (opening === "morph") return isQuick ? 200 : 320
        return isQuick ? 200 : 300
    }

    ParallelAnimation {
        id: openSeq
        onFinished: popup.opened()
        NumberAnimation {
            target: popup
            property: "_animProgress"
            to: 1.0
            duration: popup.openDurationMs
            easing.type: popup.opening === "morph" ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: popup.opening === "grow" ? 1.35 : 0.9
        }
        SequentialAnimation {
            NumberAnimation {
                target: popup
                property: "_neckStrength"
                from: popup.opening === "stretch" ? 1.0 : 0.0
                to: popup.opening === "stretch" ? 0.85 : 0.0
                duration: Math.round(popup.openDurationMs * 0.35)
            }
            NumberAnimation {
                target: popup
                property: "_neckStrength"
                to: 0.0
                duration: Math.round(popup.openDurationMs * 0.45)
                easing.type: Easing.OutQuad
            }
        }
        SequentialAnimation {
            PauseAnimation { duration: Math.round(popup.openDurationMs * 0.25) }
            ParallelAnimation {
                NumberAnimation {
                    target: popup
                    property: "_contentAlpha"
                    to: 1.0
                    duration: Math.round(popup.openDurationMs * 0.65)
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: popup
                    property: "_contentBlur"
                    from: popup.opening === "grow" ? 0.55 : 0.4
                    to: 0.0
                    duration: Math.round(popup.openDurationMs * 0.65)
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: popup
                    property: "_contentScale"
                    from: popup.opening === "grow" ? 1.12 : (popup.opening === "morph" ? 0.92 : 0.96)
                    to: 1.0
                    duration: Math.round(popup.openDurationMs * 0.7)
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    ParallelAnimation {
        id: closeSeq
        onFinished: {
            popup.closed()
            popup.labelShouldReturn()
        }
        NumberAnimation {
            target: popup
            property: "_contentAlpha"
            to: 0.0
            duration: Math.round(popup.closeDurationMs * 0.55)
            easing.type: Easing.InCubic
        }
        NumberAnimation {
            target: popup
            property: "_neckStrength"
            to: 0.0
            duration: Math.round(popup.closeDurationMs * 0.5)
        }
        NumberAnimation {
            target: popup
            property: "_animProgress"
            to: 0.0
            duration: popup.closeDurationMs
            easing.type: Easing.InOutCubic
        }
    }

    // Outside click catcher
    MouseArea {
        anchors.fill: parent
        enabled: popup.open && (popup.closeOnOutsidePress || popup.modal)
        onPressed: function(mouse) {
            var p = mapToItem(surfaceBox, mouse.x, mouse.y)
            if (p.x < 0 || p.y < 0 || p.x > surfaceBox.width || p.y > surfaceBox.height) {
                if (popup.closeOnOutsidePress) popup.dismissed()
            }
        }
    }

    // Morph / Stretch / Grow geometric interpolation
    readonly property real curX: {
        var t = Math.max(0, Math.min(1.15, _animProgress))
        if (opening === "stretch") {
            const pullOffset = (1.0 - Math.min(1.0, t)) * 11.0 * (side === "left" ? 1 : (side === "right" ? -1 : 0))
            return _anchorRect.x + (_targetRect.x - _anchorRect.x) * t + pullOffset
        }
        return _anchorRect.x + (_targetRect.x - _anchorRect.x) * t
    }
    readonly property real curY: {
        var t = Math.max(0, Math.min(1.15, _animProgress))
        if (opening === "morph") {
            const dropShift = Math.sin(Math.min(1.0, t) * Math.PI) * (from === "top" ? -18 : 18) * (1.0 - t)
            return _anchorRect.y + (_targetRect.y - _anchorRect.y) * t + dropShift
        }
        return _anchorRect.y + (_targetRect.y - _anchorRect.y) * t
    }
    readonly property real curW: Math.max(24, _anchorRect.width + (_targetRect.width - _anchorRect.width) * Math.max(0, _animProgress))
    readonly property real curH: Math.max(24, _anchorRect.height + (_targetRect.height - _anchorRect.height) * Math.max(0, _animProgress))
    readonly property real curRadius: {
        var pill = Math.min(curW, curH) * 0.5
        var t = Math.max(0, Math.min(1, _animProgress))
        var cornerProgress = opening === "grow"
            ? Math.max(0, Math.min(1, (t - 0.55) / 0.30))
            : Math.max(0, Math.min(1, (t - 0.30) / 0.50))
        return pill + (cornerRadius - pill) * cornerProgress
    }

    Item {
        id: surfaceBox
        x: popup.curX
        y: popup.curY
        width: popup.curW
        height: popup.curH
        opacity: Math.min(1.0, popup._animProgress * 2.4)
        enabled: popup.open

        GlassLayer {
            id: surfaceGlass
            anchors.fill: parent
            hostItem: surfaceBox
            material: "clear"
            button: false
            swell: false
            pull: false
            backdrop: popup.backdrop
            backdropItem: popup.backdropItem
            cornerRadius: popup.curRadius
            tint: popup.tint
            blur: popup.blur
            tintColor: GlassTheme.darkMode ? "#000000" : "#ffffff"

            // Melted gooey neck back to anchor while opening/closing in "stretch" mode
            blobEnabled: popup.opening === "stretch" && popup._neckStrength > 0.01
            blobRect: Qt.vector4d(
                (popup._anchorRect.x + popup._anchorRect.width * 0.5) - (surfaceBox.x + surfaceBox.width * 0.5),
                (popup._anchorRect.y + popup._anchorRect.height * 0.5) - (surfaceBox.y + surfaceBox.height * 0.5),
                popup._anchorRect.width * 0.5,
                popup._anchorRect.height * 0.5
            )
            blobRadius: Math.min(popup._anchorRect.width, popup._anchorRect.height) * 0.5
            blobSoftness: 46.0 * popup._neckStrength
            blobNeck: Qt.vector2d(0, 34.0 * popup._neckStrength)

            optics: ({
                bendMode: "radial",
                borderColor: GlassTheme.darkMode ? "#ffffff" : "#000000",
                borderAlpha: GlassTheme.darkMode ? 0.79 : 0.08,
                borderWidth: 0.3,
                frostMix: 0.89,
                frostEdge: 1.15,
                saturation: 1.5,
                refraction: 1.0,
                bendDepth: 0.7,
                bendCurve: 12.0,
                dispersion: 0.0,
                light: 0.0,
                cursorLight: false,
                shadow: GlassTheme.darkMode ? 1.85 : 1.12,
                shadowSoftness: Math.min(2, 115 / Math.max(1, popup.curH)),
                shadowOffset: Math.min(1.5, 92 / Math.max(1, popup.curH)),
                shadowFlush: true
            })
        }

        Flickable {
            id: clipWrap
            anchors.fill: parent
            anchors.margins: 8
            contentWidth: width
            contentHeight: bodyContainer.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            interactive: contentHeight > height
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            clip: true

            Item {
                id: bodyContainer
                width: Math.max(1, popup._targetRect.width - 16)
                implicitHeight: Math.max(0, childrenRect.y + childrenRect.height)
                opacity: popup._contentAlpha
                scale: popup._contentScale
                layer.enabled: popup._contentBlur > 0.01
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: popup._contentBlur
                    blurMax: 16
                }
            }
        }
    }

    function pickFlash(globalX, globalY) {
        var pt = mapToItem(surfaceBox, globalX, globalY)
        surfaceGlass.choiceLight(pt.x, pt.y, false, false)
    }
}
