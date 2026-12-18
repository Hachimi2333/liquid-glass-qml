// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-button.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: buttonRoot

    property string text: ""
    property string material: "clear" // "clear" | "tinted"
    property string size: "md"        // "sm" | "md" | "lg" | "xl"
    property real tint: 0.6
    property color tintColor: material === "tinted"
        ? (GlassTheme.darkMode ? "#27272a" : "#ffffff")
        : "transparent"
    property color textColor: {
        if (material === "tinted") {
            return GlassTheme.luminance(tintColor) > 0.5 ? "#18181b" : "#ffffff"
        }
        return glassLayer.tone === "dark" ? "#ffffff" : "#18181b"
    }
    property string iconText: ""
    property Component icon: null
    property string iconPosition: "end" // "start" | "end"
    property bool pull: true
    property bool pending: false
    property real cornerRadius: -1
    property var corners: null
    property int tempo: -1
    property var optics: ({})
    property Item backdrop: null
    property Item backdropItem: null

    signal clicked()

    readonly property int heightPx: size === "sm" ? 32 : (size === "lg" ? 48 : (size === "xl" ? 64 : 40))
    readonly property int padPx: size === "sm" ? 16 : (size === "lg" ? 24 : (size === "xl" ? 32 : 20))
    readonly property int fontPx: size === "sm" ? 13 : (size === "lg" ? 15 : (size === "xl" ? 18 : 14))
    readonly property int gapPx: size === "sm" ? 6 : (size === "xl" ? 10 : 8)

    implicitWidth: Math.max(heightPx, contentRow.implicitWidth + padPx * 2)
    implicitHeight: heightPx
    opacity: enabled ? 1.0 : 0.42
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: text || iconText
    Accessible.onPressAction: if (enabled && !pending) clicked()

    function pulse(holdSeconds) {
        glassLayer.pulse(holdSeconds)
    }

    GlassLayer {
        id: glassLayer
        anchors.fill: parent
        hostItem: buttonRoot
        material: buttonRoot.material
        tint: buttonRoot.tint
        tintColor: buttonRoot.tintColor
        pull: buttonRoot.pull
        swell: buttonRoot.enabled
        button: true
        cornerRadius: buttonRoot.cornerRadius
        corners: buttonRoot.corners
        optics: buttonRoot.optics
        backdrop: buttonRoot.backdrop
        backdropItem: buttonRoot.backdropItem
        hovered: mouseArea.containsMouse && buttonRoot.enabled
        pressed: mouseArea.pressed && buttonRoot.enabled
    }

    // Accessible keyboard focus ring
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: buttonRoot.cornerRadius >= 0 ? buttonRoot.cornerRadius + 3 : (height * 0.5)
        color: "transparent"
        border.width: 2
        border.color: GlassTheme.accentColor
        visible: buttonRoot.activeFocus && !buttonRoot._mouseFocus && !mouseArea.pressed
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: buttonRoot.gapPx
        layoutDirection: buttonRoot.iconPosition === "start" ? Qt.LeftToRight : Qt.RightToLeft
        transform: Scale {
            origin.x: contentRow.width * 0.5
            origin.y: contentRow.height * 0.5
            xScale: glassLayer.bendScaleX
            yScale: glassLayer.bendScaleY
        }

        Loader {
            active: !!buttonRoot.icon || buttonRoot.iconText !== ""
            visible: active
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: buttonRoot.icon || textIcon
            Component {
                id: textIcon
                Text {
                    text: buttonRoot.iconText
                    color: buttonRoot.textColor
                    font.pixelSize: buttonRoot.fontPx
                    font.weight: Font.DemiBold
                }
            }
        }

        GlassSwap {
            visible: buttonRoot.text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: buttonRoot.text
            color: buttonRoot.textColor
            tempo: buttonRoot.tempo
            font.pixelSize: buttonRoot.fontPx
            font.weight: Font.DemiBold
        }

    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: buttonRoot.enabled && !buttonRoot.pending
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onPressed: function(mouse) {
            buttonRoot._mouseFocus = true
            buttonRoot.forceActiveFocus(Qt.MouseFocusReason)
            glassLayer.pointerPressed(mouse.x, mouse.y)
        }
        onPositionChanged: function(mouse) {
            if (pressed) glassLayer.pointerMoved(mouse.x, mouse.y)
        }
        onReleased: function(mouse) {
            var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
            glassLayer.pointerReleased(mouse.x, mouse.y)
            if (inside) buttonRoot.clicked()
        }
        onCanceled: {
            glassLayer.pointerCanceled()
        }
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
    onPendingChanged: if (pending) releaseKey()

    Keys.onPressed: function(event) {
        if (![Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return
        event.accepted = true
        if (!enabled || pending || event.isAutoRepeat || _heldKey) return
        _mouseFocus = false
        _heldKey = event.key
        glassLayer.keyPressed()
    }
    Keys.onReleased: function(event) {
        if (event.isAutoRepeat || event.key !== _heldKey) return
        event.accepted = true
        releaseKey()
        if (enabled && !pending) buttonRoot.clicked()
    }
}
