// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import LiquidGlass

Item {
    id: sep
    property var groupParent: {
        var p = parent
        while (p) {
            if (p instanceof GlassButtonGroup) return p
            p = p.parent
        }
        return null
    }
    readonly property bool isVertical: groupParent ? groupParent.isVertical : false
    implicitWidth: isVertical ? 32 : 7
    implicitHeight: isVertical ? 7 : 20

    Rectangle {
        anchors.centerIn: parent
        width: sep.isVertical ? 24 : 1
        height: sep.isVertical ? 1 : 18
        radius: 0.5
        color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12)
    }
}
