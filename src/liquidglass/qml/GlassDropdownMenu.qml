// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-dropdown-menu.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: dropdown

    property string triggerText: "Options"
    property var items: [] // [{ label: "...", destructive: false, separator: false, disabled: false, id: "..." }]
    property string over: "" // "" (stretch) | "center" | "edge" (morph)
    property string from: "top" // "top" | "bottom"
    property string side: "bottom"
    property int tempo: -1
    property Item overlayParent: null
    property Item backdrop: null
    property Item backdropItem: null

    signal itemSelected(var item, int index)

    property bool _open: false
    readonly property string _shownText: triggerText

    implicitWidth: triggerBtn.implicitWidth
    implicitHeight: triggerBtn.implicitHeight

    Item {
        id: triggerBtn
        implicitWidth: Math.max(88, trigRow.implicitWidth + 40)
        implicitHeight: 40
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: dropdown.triggerText
        Accessible.onPressAction: if (enabled) dropdown._open = true
        Keys.onPressed: function(event) {
            if ([Qt.Key_Space, Qt.Key_Down, Qt.Key_Up, Qt.Key_Return, Qt.Key_Enter].indexOf(event.key) < 0) return
            if (!event.isAutoRepeat) {
                dropdown._open = true
                popup.moveHighlight(event.key === Qt.Key_Up ? -1 : 1, true)
            }
            event.accepted = true
        }

        GlassLayer {
            id: trigGlass
            anchors.fill: parent
            hostItem: triggerBtn
            material: "clear"
            tint: 0.6
            button: true
            swell: !dropdown._open
            pull: !dropdown._open
            backdrop: dropdown.backdrop
            backdropItem: dropdown.backdropItem
            hovered: trigMouse.containsMouse
            pressed: trigMouse.pressed
        }

        Row {
            id: trigRow
            anchors.centerIn: parent
            spacing: 8
            opacity: (dropdown.over !== "" && dropdown._open) ? 0.0 : 1.0
            Behavior on opacity { NumberAnimation { duration: 100 } }

            GlassSwap {
                id: trigLabel
                text: dropdown._shownText
                color: trigGlass.tone === "dark" ? "#ffffff" : "#18181b"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                tempo: dropdown.tempo
            }
            Text {
                text: "\u2304"
                color: trigGlass.tone === "dark" ? "#ffffff" : "#18181b"
                opacity: 0.7
                font.pixelSize: 13
            }
        }

        MouseArea {
            id: trigMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: function(mouse) {
                triggerBtn.forceActiveFocus()
                trigGlass.pointerPressed(mouse.x, mouse.y)
            }
            onPositionChanged: function(mouse) {
                if (pressed) trigGlass.pointerMoved(mouse.x, mouse.y)
            }
            onReleased: function(mouse) {
                var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
                trigGlass.pointerReleased(mouse.x, mouse.y)
                if (inside) dropdown._open = !dropdown._open
            }
            onCanceled: trigGlass.pointerCanceled()
        }
    }

    GlassPopup {
        id: popup
        parent: dropdown.overlayParent ? dropdown.overlayParent : (dropdown.Window.contentItem ? dropdown.Window.contentItem : dropdown)
        anchorItem: triggerBtn
        open: dropdown._open
        choices: choiceRows
        opening: dropdown.over !== "" ? "morph" : "stretch"
        over: dropdown.over !== "" ? dropdown.over : "center"
        from: dropdown.from
        side: dropdown.side
        panelWidth: 196
        tempo: dropdown.tempo
        backdrop: dropdown.backdrop ? dropdown.backdrop : dropdown.Glass.effectiveBackdrop
        backdropItem: dropdown.backdropItem ? dropdown.backdropItem : (dropdown.backdrop ? null : dropdown.Glass.effectiveBackdropItem)
        onDismissed: dropdown._open = false


        Column {
            id: menuCol
            width: parent.width
            spacing: 2

            Repeater {
                id: choiceRows
                model: dropdown.items
                delegate: Item {
                    id: rowWrap
                    required property var modelData
                    required property int index
                    readonly property bool isSep: !!modelData.separator
                    readonly property bool isDisabled: !!modelData.disabled
                    readonly property bool isDestructive: !!modelData.destructive
                    readonly property bool selectable: !isSep && !isDisabled
                    function activate() {
                        if (!selectable) return
                        dropdown._open = false
                        dropdown.itemSelected(modelData, index)
                    }
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: modelData.label || ""
                    Accessible.onPressAction: activate()

                    width: menuCol.width
                    height: isSep ? 9 : 36
                    opacity: isDisabled ? 0.4 : 1.0

                    Rectangle {
                        visible: rowWrap.isSep
                        anchors.centerIn: parent
                        width: parent.width - 16
                        height: 1
                        color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
                    }

                    Rectangle {
                        visible: !rowWrap.isSep
                        anchors.fill: parent
                        radius: 12
                        color: popup.highlightedIndex === rowWrap.index && rowWrap.selectable
                            ? (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08))
                            : "transparent"
                    }

                    Text {
                        visible: !rowWrap.isSep
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        text: rowWrap.modelData.label !== undefined ? String(rowWrap.modelData.label) : ""
                        color: rowWrap.isDestructive ? "#ff3b30" : GlassTheme.textColor
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        enabled: !rowWrap.isSep && !rowWrap.isDisabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onPressed: function(mouse) {
                            var pt = mapToItem(popup, mouse.x, mouse.y)
                            popup.pickFlash(pt.x, pt.y)
                        }
                        onEntered: popup.hoverChoice(rowWrap.index)
                        onPositionChanged: if (containsMouse) popup.hoverChoice(rowWrap.index)
                        onClicked: rowWrap.activate()
                    }
                }
            }
        }
    }
}
