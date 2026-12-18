// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-button-group.tsx GlassButtonGroupItem (MIT)

import QtQuick
import LiquidGlass

Item {
    id: itemRoot

    property string text: ""
    property string iconText: ""
    property string revealWord: ""
    property bool keepRevealed: false
    property var groupParent: findGroup()

    signal clicked()

    function findGroup() {
        var p = parent
        while (p) {
            if (p instanceof GlassButtonGroup) return p
            p = p.parent
        }
        return null
    }

    readonly property int sizePx: groupParent ? groupParent.barSizePx : 40
    readonly property int fontPx: groupParent ? groupParent.fontPx : 14
    readonly property color fgColor: groupParent ? groupParent.contentColor : GlassTheme.textColor
    readonly property bool groupDisabled: groupParent ? groupParent.disabled : false
    readonly property bool isVertical: groupParent ? groupParent.isVertical : false

    implicitWidth: isVertical && groupParent ? Math.max(sizePx, rowWrap.implicitWidth + 24) : (revealWord !== "" ? revealItem.implicitWidth + 22 : (rowWrap.implicitWidth + (text === "" ? 18 : 26)))
    implicitHeight: isVertical ? 36 : Math.max(24, sizePx - 6)
    opacity: enabled || (groupParent && !groupParent.enabled) ? 1.0 : 0.42
    activeFocusOnTab: enabled && !groupDisabled
    Accessible.role: Accessible.Button
    Accessible.name: text || revealWord || iconText
    Accessible.onPressAction: if (enabled && !groupDisabled) clicked()

    Keys.onPressed: function(event) {
        if (groupDisabled || event.isAutoRepeat) return
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (groupParent) {
                const p = mapToItem(groupParent, width / 2, height / 2)
                groupParent.itemPressed(p.x, p.y)
                groupParent.itemReleased(p.x, p.y)
            }
            clicked()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: itemRoot.isVertical ? 14 : height * 0.5
        color: {
            if (mouseArea.pressed) return GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
            if (mouseArea.containsMouse) return GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)
            return "transparent"
        }
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    Row {
        id: rowWrap
        anchors.centerIn: parent
        spacing: 6

        GlassReveal {
            id: revealItem
            visible: itemRoot.revealWord !== ""
            word: itemRoot.revealWord
            keep: true
            shown: itemRoot.keepRevealed || mouseArea.containsMouse || itemRoot.activeFocus
            color: itemRoot.fgColor
            font.pixelSize: itemRoot.fontPx
            font.weight: Font.DemiBold

            Text {
                text: itemRoot.iconText
                color: itemRoot.fgColor
                font.pixelSize: itemRoot.fontPx
                font.weight: Font.DemiBold
            }
        }

        Text {
            visible: itemRoot.revealWord === "" && itemRoot.iconText !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: itemRoot.iconText
            color: itemRoot.fgColor
            font.pixelSize: itemRoot.fontPx
            font.weight: Font.DemiBold
        }

        GlassSwap {
            visible: itemRoot.revealWord === "" && itemRoot.text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: itemRoot.text
            color: itemRoot.fgColor
            font.pixelSize: itemRoot.fontPx
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: itemRoot.enabled && !itemRoot.groupDisabled
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onEntered: if (itemRoot.groupParent) itemRoot.groupParent.itemHoverChanged(true)
        onExited: if (itemRoot.groupParent) itemRoot.groupParent.itemHoverChanged(false)
        onPressed: function(mouse) {
            itemRoot.forceActiveFocus()
            if (itemRoot.groupParent) {
                const pt = mapToItem(itemRoot.groupParent, mouse.x, mouse.y)
                itemRoot.groupParent.itemPressed(pt.x, pt.y)
            }
        }
        onPositionChanged: function(mouse) {
            if (pressed && itemRoot.groupParent) {
                const pt = mapToItem(itemRoot.groupParent, mouse.x, mouse.y)
                itemRoot.groupParent.itemMoved(pt.x, pt.y)
            }
        }
        onReleased: function(mouse) {
            var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
            if (itemRoot.groupParent) {
                const pt = mapToItem(itemRoot.groupParent, mouse.x, mouse.y)
                itemRoot.groupParent.itemReleased(pt.x, pt.y)
            }
            if (inside) itemRoot.clicked()
        }
        onCanceled: {
            if (itemRoot.groupParent) itemRoot.groupParent.itemReleased(0, 0)
        }
    }
}
