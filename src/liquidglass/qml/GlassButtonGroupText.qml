// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import LiquidGlass

Item {
    id: txtRoot
    property string text: ""
    property var groupParent: {
        var p = parent
        while (p) {
            if (p instanceof GlassButtonGroup) return p
            p = p.parent
        }
        return null
    }
    implicitWidth: lbl.implicitWidth + 18
    implicitHeight: lbl.implicitHeight + 8

    Text {
        id: lbl
        anchors.centerIn: parent
        text: txtRoot.text
        font.pixelSize: txtRoot.groupParent ? txtRoot.groupParent.fontPx - 1 : 13
        font.weight: Font.Medium
        color: txtRoot.groupParent ? txtRoot.groupParent.contentColor : GlassTheme.textMutedColor
        opacity: 0.72
    }
}
