// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-button-group.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: group

    default property alias items: layoutContainer.data

    property string orientation: "horizontal" // "horizontal" | "vertical"
    property string size: "md"                // "sm" | "md" | "lg"
    property string material: "tinted"        // "tinted" | "clear"
    property real tint: 0.6
    property color tintColor: material === "tinted"
        ? (GlassTheme.darkMode ? "#27272a" : "#ffffff")
        : "transparent"
    property bool disabled: false
    property bool pull: true
    property int tempo: -1
    property Item backdrop: null
    property Item backdropItem: null

    readonly property int barSizePx: size === "sm" ? 32 : (size === "lg" ? 48 : 40)
    readonly property int fontPx: size === "sm" ? 13 : (size === "lg" ? 15 : 14)
    readonly property bool isVertical: orientation === "vertical"
    readonly property color contentColor: {
        if (material === "tinted") {
            return GlassTheme.luminance(tintColor) > 0.5 ? "#18181b" : "#ffffff"
        }
        return glassLayer.tone === "dark" ? "#ffffff" : "#18181b"
    }

    implicitWidth: layoutContainer.implicitWidth + 8
    implicitHeight: isVertical ? (layoutContainer.implicitHeight + 8) : barSizePx
    opacity: enabled && !disabled ? 1.0 : 0.42

    property int _hoverCount: 0
    property int _pressCount: 0

    function itemPressed(itemX, itemY) {
        glassLayer.pointerPressed(itemX, itemY)
        _pressCount += 1
    }
    function itemMoved(itemX, itemY) {
        glassLayer.pointerMoved(itemX, itemY)
    }
    function itemReleased(itemX, itemY) {
        _pressCount = Math.max(0, _pressCount - 1)
        glassLayer.pointerReleased(itemX, itemY)
    }
    function itemHoverChanged(entered) {
        _hoverCount = Math.max(0, _hoverCount + (entered ? 1 : -1))
    }

    GlassLayer {
        id: glassLayer
        anchors.fill: parent
        hostItem: group
        material: group.material
        tint: group.tint
        tintColor: group.tintColor
        pull: group.pull
        swell: !group.disabled
        button: true
        cornerRadius: group.isVertical ? 22 : (group.height * 0.5)
        backdrop: group.backdrop
        backdropItem: group.backdropItem
        hovered: group._hoverCount > 0 && !group.disabled
        pressed: group._pressCount > 0 && !group.disabled
    }

    Grid {
        id: layoutContainer
        anchors.centerIn: parent
        columns: group.isVertical ? 1 : Math.max(1, children.length)
        spacing: 2
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter
    }
}
