// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-lens.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: lensRoot

    property Item targetItem: null
    property bool dragging: false
    property real dragX: 0
    property real dragY: 0
    property real targetW: targetItem ? targetItem.width : 0
    property real targetH: targetItem ? targetItem.height : 0
    property bool vertical: false
    property color pillColor: GlassTheme.darkMode ? "#3f3f46" : "#ffffff"
    property bool active: true
    property Item labels: null
    property Item labelTexture: null
    visible: active && targetItem !== null

    readonly property bool traveling: Math.abs(xPos - destX) > 1.5 || Math.abs(yPos - destY) > 1.5 || dragging

    property real destX: targetItem ? targetItem.x + (labels ? labels.x : 0) : 0
    property real destY: targetItem ? targetItem.y + (labels ? labels.y : 0) : 0
    property real destW: targetW
    property real destH: targetH

    property real xPos: dragging ? dragX : destX
    property real yPos: dragging ? dragY : destY
    property real wSize: destW
    property real hSize: destH
    property real clearFactor: traveling ? 1.0 : 0.0

    x: xPos
    y: yPos
    width: Math.max(2, wSize)
    height: Math.max(2, hSize)

    Behavior on xPos {
        enabled: !lensRoot.dragging && !GlassTheme.reducedMotion
        SpringAnimation { spring: 3.6; damping: 0.34 }
    }
    Behavior on yPos {
        enabled: !lensRoot.dragging && !GlassTheme.reducedMotion
        SpringAnimation { spring: 3.6; damping: 0.34 }
    }
    Behavior on wSize {
        enabled: !GlassTheme.reducedMotion
        SpringAnimation { spring: 3.6; damping: 0.34 }
    }
    Behavior on hSize {
        enabled: !GlassTheme.reducedMotion
        SpringAnimation { spring: 3.6; damping: 0.34 }
    }
    Behavior on clearFactor {
        enabled: !GlassTheme.reducedMotion
        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
    }

    onTravelingChanged: {
        if (!traveling && targetItem && !GlassTheme.reducedMotion) {
            lensLayer.choiceLight(width * 0.5, height * 0.5, true, false)
        }
    }

    GlassLayer {
        id: lensLayer
        anchors.fill: parent
        hostItem: lensRoot
        frontItem: lensRoot.labelTexture
        refractFront: true
        frontRect: lensRoot.labels ? Qt.vector4d(
            (lensRoot.x - lensRoot.labels.x - controller.padLeft) / Math.max(1, lensRoot.labels.width),
            (lensRoot.y - lensRoot.labels.y - controller.padTop) / Math.max(1, lensRoot.labels.height),
            controller.canvasWidth / Math.max(1, lensRoot.labels.width),
            controller.canvasHeight / Math.max(1, lensRoot.labels.height)) : Qt.vector4d(0, 0, 1, 1)
        material: "clear"
        button: false
        swell: lensRoot.traveling
        pull: false
        pressed: lensRoot.dragging
        tintColor: lensRoot.pillColor
        tint: 1.0 - lensRoot.clearFactor
        blur: 0.0
        optics: ({
            refraction: 0.7 + lensRoot.clearFactor * 0.55,
            dispersion: 0.14 * lensRoot.clearFactor,
            magnify: 0.18 * lensRoot.clearFactor,
            shadow: 0.45 + 0.55 * lensRoot.clearFactor,
            borderColor: GlassTheme.darkMode ? "#ffffff" : "#000000",
            borderAlpha: GlassTheme.darkMode ? 0.16 : 0.08,
            borderWidth: 0.6
        })
    }
}
