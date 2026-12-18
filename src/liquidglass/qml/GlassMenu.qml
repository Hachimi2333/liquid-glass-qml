// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-menu.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: menu

    property string triggerText: "Menu"
    property string triggerIcon: ""
    // Items: [{ type: "item"|"checkbox"|"radio"|"group"|"separator"|"submenu", label, shortcut, checked, value, destructive, disabled, children: [...] }]
    property var items: []
    property string side: "bottom"
    property string align: "end"
    property int tempo: -1
    property Item overlayParent: null
    property Item backdrop: null
    property Item backdropItem: null

    signal itemTriggered(var item)
    signal checkboxToggled(var item, bool checked)
    signal radioSelected(var item, var value)

    property bool _open: false
    property int _activeSubmenuIndex: -1
    // Local toggles must not overwrite a caller's binding to items. A new
    // model (including a controlled checkbox change) supplies the next state.
    property var _checks: ({})
    onItemsChanged: {
        _checks = ({})
        _activeSubmenuIndex = -1
    }
    on_OpenChanged: if (!_open) _activeSubmenuIndex = -1

    function trigger(entry) {
        // Closing destroys the submenu delegates before the action is emitted.
        _open = false
        itemTriggered(entry)
    }

    function toggle(index) {
        var data = items[index]
        var radio = data.type === "radio"
        var next = Object.assign({}, _checks)
        if (radio) {
            for (let j = 0; j < items.length; ++j) {
                if (items[j].type === "radio" && items[j].group === data.group)
                    next[j] = index === j
            }
        } else {
            next[index] = !(next[index] ?? data.checked)
        }
        _checks = next
        var item = Object.assign({}, data, {checked: next[index]})
        if (radio) radioSelected(item, data.value)
        else checkboxToggled(item, item.checked)
    }

    implicitWidth: trigBtn.implicitWidth
    implicitHeight: trigBtn.implicitHeight

    Item {
        id: trigBtn
        implicitWidth: menu.triggerText === "" ? 44 : Math.max(88, trigRow.implicitWidth + 36)
        implicitHeight: 40
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: menu.triggerText
        Accessible.onPressAction: if (enabled) menu._open = true
        Keys.onPressed: function(event) {
            if ([Qt.Key_Space, Qt.Key_Down, Qt.Key_Up, Qt.Key_Return, Qt.Key_Enter].indexOf(event.key) < 0) return
            if (!event.isAutoRepeat) {
                menu._open = true
                popup.moveHighlight(event.key === Qt.Key_Up ? -1 : 1, true)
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
            swell: !menu._open
            pull: !menu._open
            backdrop: menu.backdrop
            backdropItem: menu.backdropItem
            hovered: trigMouse.containsMouse
            pressed: trigMouse.pressed
        }

        Row {
            id: trigRow
            anchors.centerIn: parent
            spacing: 6
            opacity: 1.0
            Behavior on opacity { NumberAnimation { duration: 100 } }

            Text {
                visible: menu.triggerIcon !== ""
                text: menu.triggerIcon
                color: trigGlass.tone === "dark" ? "#ffffff" : "#18181b"
                font.pixelSize: 16
                font.weight: Font.Bold
            }
            Text {
                visible: menu.triggerText !== ""
                text: menu.triggerText
                color: trigGlass.tone === "dark" ? "#ffffff" : "#18181b"
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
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
                if (inside) {
                    menu._activeSubmenuIndex = -1
                    menu._open = !menu._open
                }
            }
            onCanceled: trigGlass.pointerCanceled()
        }
    }

    GlassPopup {
        id: popup
        parent: menu.overlayParent ? menu.overlayParent : (menu.Window.contentItem ? menu.Window.contentItem : menu)
        anchorItem: trigBtn
        open: menu._open
        choices: choiceRows
        onHighlightedIndexChanged: {
            if (menu._activeSubmenuIndex !== highlightedIndex) menu._activeSubmenuIndex = -1
        }
        Keys.onRightPressed: {
            var item = popup.choiceAt(highlightedIndex)
            if (item && item.itemType === "submenu") item.activate()
        }
        opening: "grow"
        side: menu.side
        align: menu.align
        panelWidth: 228
        panelMaxHeight: 380
        tempo: menu.tempo
        backdrop: menu.backdrop ? menu.backdrop : menu.Glass.effectiveBackdrop
        backdropItem: menu.backdropItem ? menu.backdropItem : (menu.backdrop ? null : menu.Glass.effectiveBackdropItem)
        onDismissed: {
            menu._activeSubmenuIndex = -1
            menu._open = false
        }

        Column {
            id: menuCol
            width: parent.width
            spacing: 2

            Repeater {
                id: choiceRows
                model: menu.items
                delegate: Item {
                    id: rowItem
                    required property var modelData
                    required property int index
                    readonly property string itemType: modelData.type || "item"
                    readonly property bool isDisabled: !!modelData.disabled
                    readonly property bool checked: !!(menu._checks[index] ?? modelData.checked)
                    readonly property bool selectable: itemType !== "separator" && itemType !== "group" && !isDisabled
                    function activate() {
                        if (!selectable) return
                        var i = index
                        var data = modelData
                        if (itemType === "submenu") {
                            menu._activeSubmenuIndex = i
                            childPopup.takeFocus = true
                            childPopup.forceActiveFocus(Qt.PopupFocusReason)
                            childPopup.moveHighlight(1)
                        } else if (itemType === "checkbox" || itemType === "radio") {
                            menu.toggle(i)
                        } else {
                            menu.trigger(data)
                        }
                    }
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: modelData.label || ""
                    Accessible.checkable: itemType === "radio" || itemType === "checkbox"
                    Accessible.checked: checked
                    Accessible.onPressAction: activate()

                    width: menuCol.width
                    height: itemType === "separator" ? 9 : (itemType === "group" ? 26 : 36)
                    opacity: isDisabled ? 0.4 : 1.0

                    Rectangle {
                        visible: rowItem.itemType === "separator"
                        anchors.centerIn: parent
                        width: parent.width - 14
                        height: 1
                        color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
                    }

                    Text {
                        visible: rowItem.itemType === "group"
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        text: rowItem.modelData.label || ""
                        color: GlassTheme.textMutedColor
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        visible: rowItem.itemType !== "separator" && rowItem.itemType !== "group"
                        anchors.fill: parent
                        radius: 12
                        color: popup.highlightedIndex === rowItem.index && rowItem.selectable
                            ? (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08))
                            : "transparent"
                    }

                    Row {
                        visible: rowItem.itemType !== "separator" && rowItem.itemType !== "group"
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        // Check / Radio indicator column
                        Text {
                            width: 16
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: {
                                if (rowItem.itemType === "checkbox" && rowItem.checked) return "\u2713"
                                if (rowItem.itemType === "radio" && rowItem.checked) return "\u25CF"
                                return ""
                            }
                            color: GlassTheme.accentColor
                            font.pixelSize: rowItem.itemType === "radio" ? 10 : 13
                            font.weight: Font.Bold
                        }

                        Text {
                            width: parent.width - 16 - (rightBadge.visible ? rightBadge.width + 16 : 8)
                            anchors.verticalCenter: parent.verticalCenter
                            text: rowItem.modelData.label || ""
                            color: rowItem.modelData.destructive ? "#ff3b30" : GlassTheme.textColor
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            id: rightBadge
                            visible: rowItem.itemType === "submenu" || !!rowItem.modelData.shortcut
                            anchors.verticalCenter: parent.verticalCenter
                            text: rowItem.itemType === "submenu" ? "\u203A" : (rowItem.modelData.shortcut || "")
                            color: GlassTheme.textMutedColor
                            font.pixelSize: rowItem.itemType === "submenu" ? 16 : 12
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        enabled: rowItem.itemType !== "separator" && rowItem.itemType !== "group" && !rowItem.isDisabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        function highlight() {
                            if (!popup.hoverChoice(rowItem.index)) return
                            childPopup.takeFocus = false
                            menu._activeSubmenuIndex = rowItem.itemType === "submenu" ? rowItem.index : -1
                        }
                        onEntered: highlight()
                        onPositionChanged: if (containsMouse) highlight()
                        onPressed: function(mouse) {
                            var pt = mapToItem(popup, mouse.x, mouse.y)
                            popup.pickFlash(pt.x, pt.y)
                        }
                        onClicked: rowItem.activate()
                    }
                }
            }
        }
    }

    // The submenu is a sibling of the scrolling viewport. It can flip to the
    // other side of its anchor without being cut off by the main panel.
    GlassPopup {
        id: childPopup
        parent: popup
        anchorItem: menu._activeSubmenuIndex < 0 ? null : choiceRows.itemAt(menu._activeSubmenuIndex)
        open: menu._open && anchorItem !== null
        panelWidth: 186
        side: "right"
        sideOffset: 12
        opening: "grow"
        closeOnOutsidePress: false
        takeFocus: false
        choices: subRows
        backdrop: popup.backdrop
        backdropItem: popup.backdropItem
        onDismissed: {
            menu._activeSubmenuIndex = -1
            popup.forceActiveFocus(Qt.PopupFocusReason)
        }
        Keys.onLeftPressed: dismissed()

        Column {
            width: parent.width
            spacing: 2
            Repeater {
                id: subRows
                model: childPopup.anchorItem ? menu.items[menu._activeSubmenuIndex]?.children || [] : []
                delegate: Item {
                    id: subRow
                    required property var modelData
                    required property int index
                    readonly property bool selectable: !modelData.disabled
                    width: parent.width
                    height: 34
                    opacity: selectable ? 1 : 0.42
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: modelData.label || ""
                    Accessible.onPressAction: activate()
                    function activate() {
                        if (!selectable) return
                        menu.trigger(modelData)
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: childPopup.highlightedIndex === subRow.index
                               ? GlassTheme.wellColor : "transparent"
                    }
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        verticalAlignment: Text.AlignVCenter
                        text: subRow.modelData.label || ""
                        color: GlassTheme.textColor
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        id: subMouse
                        anchors.fill: parent
                        enabled: subRow.selectable
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: childPopup.hoverChoice(subRow.index)
                        onPositionChanged: if (containsMouse) childPopup.hoverChoice(subRow.index)
                        onClicked: subRow.activate()
                    }
                }
            }
        }
    }
}
