// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlassDemo

Item {
    id: grid
    readonly property real pitch: Math.min(40, width / 12, height / 6)
    Repeater {
        model: 13 * 7
        delegate: Item {
            required property int index
            readonly property int col: index % 13 - 6
            readonly property int row: Math.floor(index / 13) - 3
            width: Math.max(1, grid.pitch)
            height: width
            x: grid.width / 2 + (col - 0.5) * grid.pitch
            y: grid.height / 2 + (row - 0.5) * grid.pitch
            readonly property color rule: Showcase.dark ? "#1affffff" : "#1a000000"
            opacity: Math.max(0, Math.min(1, (1 - Math.hypot(col / 6.5, row / 3.5)) / 0.45))
            Rectangle { width: parent.width; height: 1; color: parent.rule }
            Rectangle { width: 1; height: parent.height; color: parent.rule }
        }
    }
}
