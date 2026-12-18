// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-popover.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: popover

    default property alias popoverContent: contentSlot.data

    property string triggerText: "Remind me"
    property string title: ""
    property string description: ""
    property string over: "center"   // "center" | "edge"
    property string from: "bottom"   // "top" | "bottom"
    property string side: "bottom"   // "top" | "bottom"
    property real panelWidth: 260
    property int tempo: -1
    property Item overlayParent: null
    property Item backdrop: null
    property Item backdropItem: null

    property bool open: false
    readonly property string _shownText: triggerText

    function close() { open = false }

    implicitWidth: trigBtn.implicitWidth
    implicitHeight: trigBtn.implicitHeight

    Item {
        id: trigBtn
        implicitWidth: Math.max(96, trigLabel.implicitWidth + 40)
        implicitHeight: 48
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: popover.triggerText
        Accessible.onPressAction: if (enabled) popover.open = true
        Keys.onPressed: function(event) {
            if ([Qt.Key_Space, Qt.Key_Down, Qt.Key_Return, Qt.Key_Enter].indexOf(event.key) < 0) return
            if (!event.isAutoRepeat) {
                popover.open = true
            }
            event.accepted = true
        }

        GlassLayer {
            id: trigGlass
            anchors.fill: parent
            hostItem: trigBtn
            material: "clear"
            tint: 0.6
            button: true
            swell: !popover.open
            pull: !popover.open
            backdrop: popover.backdrop
            backdropItem: popover.backdropItem
            hovered: trigMouse.containsMouse
            pressed: trigMouse.pressed
        }

        GlassSwap {
            id: trigLabel
            anchors.centerIn: parent
            text: popover._shownText
            color: trigGlass.tone === "dark" ? "#ffffff" : "#18181b"
            font.pixelSize: 15
            font.weight: Font.Medium
            tempo: popover.tempo
            opacity: popover.open ? 0.0 : 1.0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }

        MouseArea {
            id: trigMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: function(mouse) {
                trigBtn.forceActiveFocus()
                trigGlass.pointerPressed(mouse.x, mouse.y)
            }
            onPositionChanged: function(mouse) {
                if (pressed) trigGlass.pointerMoved(mouse.x, mouse.y)
            }
            onReleased: function(mouse) {
                var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
                trigGlass.pointerReleased(mouse.x, mouse.y)
                if (inside) popover.open = !popover.open
            }
            onCanceled: trigGlass.pointerCanceled()
        }
    }

    GlassPopup {
        id: popup
        parent: popover.overlayParent ? popover.overlayParent : (popover.Window.contentItem ? popover.Window.contentItem : popover)
        anchorItem: trigBtn
        open: popover.open
        opening: "morph"
        over: popover.over
        from: popover.from
        side: popover.side
        panelWidth: popover.panelWidth
        tempo: popover.tempo
        backdrop: popover.backdrop ? popover.backdrop : popover.Glass.effectiveBackdrop
        backdropItem: popover.backdropItem ? popover.backdropItem : (popover.backdrop ? null : popover.Glass.effectiveBackdropItem)
        onDismissed: popover.open = false


        Column {
            id: popCol
            width: parent.width
            spacing: 8
            padding: 8

            Text {
                visible: popover.title !== ""
                width: popCol.width - 16
                text: popover.title
                color: GlassTheme.textColor
                font.pixelSize: 15
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }

            Text {
                visible: popover.description !== ""
                width: popCol.width - 16
                text: popover.description
                color: GlassTheme.textMutedColor
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            Column {
                id: contentSlot
                width: popCol.width - 16
                spacing: 6
            }
        }
    }
}
