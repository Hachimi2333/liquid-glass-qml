// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-card.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: card

    default property alias contentData: inner.data

    property string material: "clear" // "clear" | "tinted"
    property real tint: GlassTheme.darkMode ? 0.62 : 0.85
    property color tintColor: material === "tinted"
        ? (GlassTheme.darkMode ? "#27272a" : "#ffffff")
        : "transparent"
    property real blur: 3.0
    property bool live: false
    property real cornerRadius: 28
    property real padding: 20
    property var optics: ({})
    property Item backdrop: null
    property Item backdropItem: null

    readonly property string tone: glassLayer.tone
    readonly property color contentTextColor: tone === "dark" ? "#ffffff" : "#18181b"

    implicitWidth: inner.implicitWidth + padding * 2
    implicitHeight: inner.implicitHeight + padding * 2

    readonly property var cardOptics: {
        var base = {
            bendMode: "radial",
            borderColor: "#000000",
            borderAlpha: 0.0,
            borderWidth: 0.95,
            outlineColor: "#000000",
            outlineAlpha: 0.0,
            outlineWidth: 0.1,
            frostMix: 1.0,
            frostEdge: 1.0,
            saturation: 1.5,
            refraction: 1.0,
            bendDepth: 0.7,
            bendCurve: 12.0,
            dispersion: 0.0,
            magnify: 0.0,
            light: 0.0,
            cursorLight: false,
            // Let the lens shader cast a continuous shadow using the same corner profile.
            shadow: GlassTheme.darkMode ? 1.5 : 0.78,
            shadowSoftness: Math.min(1.9, 100 / Math.max(1, height)),
            shadowOffset: Math.min(1.3, 78 / Math.max(1, height)),
            shadowFlush: true,
            dark: {
                tintColor: "#282828",
                borderColor: "#ffffff",
                borderAlpha: 0.45,
                outlineColor: "#000000",
                outlineAlpha: 0.17
            }
        }
        if (card.optics) {
            return Object.assign({}, base, card.optics)
        }
        return base
    }

    GlassLayer {
        id: glassLayer
        anchors.fill: parent
        hostItem: card
        material: card.material
        tint: card.tint
        tintColor: card.tintColor
        blur: card.blur
        live: card.live
        swell: false
        pull: false
        button: false
        cornerRadius: card.cornerRadius
        optics: card.cardOptics
        backdrop: card.backdrop
        backdropItem: card.backdropItem
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: card.padding
        // Anchored children move when the card grows. Measuring their positions
        // creates a size feedback loop, so use their natural dimensions instead.
        implicitWidth: contentExtent(true)
        implicitHeight: contentExtent(false)
        function contentExtent(horizontal) {
            var extent = 0
            for (let i = 0; i < children.length; ++i) {
                const child = children[i]
                let natural = horizontal ? child.implicitWidth : child.implicitHeight
                if (!natural && child.anchors.fill !== inner)
                    natural = horizontal ? child.width : child.height
                extent = Math.max(extent, natural)
            }
            return extent
        }
    }
}
