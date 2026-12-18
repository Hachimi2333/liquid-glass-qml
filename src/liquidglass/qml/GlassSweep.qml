// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-sweep.ts (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick

Item {
    id: sweepHelper

    property var sweepOverlay: null
    property var gatherOverlay: null
    property Item targetItem: null

    function sweepPage(options) {
        var opts = options || ({})
        var from = opts.from || "top"
        var palette = opts.palette || "colorful"
        var colors = opts.colors || []
        var onChange = opts.change || null
        var srcRect = opts.sourceRect || Qt.rect(0, 0, 0, 0)

        if (opts.sourceItem && sweepOverlay) {
            const pt = opts.sourceItem.mapToItem(sweepOverlay, 0, 0)
            srcRect = Qt.rect(pt.x, pt.y, opts.sourceItem.width, opts.sourceItem.height)
        }

        if (gatherOverlay && opts.gather !== false && srcRect.width > 0) {
            gatherOverlay.trigger(srcRect.x + srcRect.width * 0.5, srcRect.y + srcRect.height * 0.5, srcRect, 20)
        }

        if (sweepOverlay) {
            sweepOverlay.trigger(from, palette, colors, srcRect, onChange)
        } else if (typeof onChange === "function") {
            onChange()
        }
    }
}
