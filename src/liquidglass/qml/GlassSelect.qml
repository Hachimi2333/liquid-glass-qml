// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-select.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: sel

    property string label: "Role"
    property var options: [] // [{ value: "...", label: "...", disabled: false }]
    property var currentValue: null
    property string placeholder: "Pick an option"
    property bool disabled: false
    property int tempo: -1
    property Item overlayParent: null
    property Item backdrop: null
    property Item backdropItem: null

    signal selected(var value)

    property bool _open: false

    readonly property string selectedLabel: {
        for (let i = 0; i < options.length; ++i) {
            if (options[i].value === currentValue) return String(options[i].label)
        }
        return placeholder
    }
    readonly property bool hasSelection: {
        for (let i = 0; i < options.length; ++i) {
            if (options[i].value === currentValue) return true
        }
        return false
    }

    implicitWidth: 256
    implicitHeight: col.implicitHeight
    opacity: disabled ? 0.42 : 1.0

    Column {
        id: col
        width: sel.width
        spacing: 8

        Text {
            visible: sel.label !== ""
            text: sel.label
            color: GlassTheme.textColor
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        Item {
            id: trigger
            width: col.width
            height: 48
            activeFocusOnTab: true
            enabled: !sel.disabled
            Accessible.role: Accessible.ComboBox
            Accessible.name: sel.selectedLabel
            Accessible.onPressAction: if (enabled) sel._open = true
            Keys.onPressed: function(event) {
                if ([Qt.Key_Space, Qt.Key_Down, Qt.Key_Up, Qt.Key_Return, Qt.Key_Enter].indexOf(event.key) < 0) return
                if (!event.isAutoRepeat) {
                    sel._open = true
                    popup.moveHighlight(event.key === Qt.Key_Up ? -1 : 1, true)
                }
                event.accepted = true
            }

            GlassLayer {
                id: triggerGlass
                anchors.fill: parent
                hostItem: trigger
                material: "clear"
                tint: 0.6
                button: true
                swell: !sel.disabled && !sel._open
                pull: !sel.disabled && !sel._open
                backdrop: sel.backdrop
                backdropItem: sel.backdropItem
                hovered: triggerMouse.containsMouse && !sel.disabled
                pressed: triggerMouse.pressed && !sel.disabled
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 16

                Text {
                    width: parent.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: sel.selectedLabel
                    color: triggerGlass.tone === "dark" ? "#ffffff" : "#18181b"
                    opacity: sel.hasSelection ? 1.0 : 0.65
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\u2304"
                    color: triggerGlass.tone === "dark" ? "#ffffff" : "#18181b"
                    opacity: 0.65
                    font.pixelSize: 15
                    rotation: sel._open ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: 180 } }
                }
            }

            MouseArea {
                id: triggerMouse
                anchors.fill: parent
                enabled: !sel.disabled
                hoverEnabled: true
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPressed: function(mouse) {
                    trigger.forceActiveFocus()
                    triggerGlass.pointerPressed(mouse.x, mouse.y)
                }
                onPositionChanged: function(mouse) {
                    if (pressed) triggerGlass.pointerMoved(mouse.x, mouse.y)
                }
                onReleased: function(mouse) {
                    var inside = mouse.x >= 0 && mouse.y >= 0 && mouse.x <= width && mouse.y <= height
                    triggerGlass.pointerReleased(mouse.x, mouse.y)
                    if (inside) sel._open = !sel._open
                }
                onCanceled: triggerGlass.pointerCanceled()
            }
        }
    }

    GlassPopup {
        id: popup
        parent: sel.overlayParent ? sel.overlayParent : (sel.Window.contentItem ? sel.Window.contentItem : sel)
        anchorItem: trigger
        open: sel._open
        choices: choiceRows
        opening: "stretch"
        side: "bottom"
        matchWidth: true
        tempo: sel.tempo
        backdrop: sel.backdrop ? sel.backdrop : sel.Glass.effectiveBackdrop
        backdropItem: sel.backdropItem ? sel.backdropItem : (sel.backdrop ? null : sel.Glass.effectiveBackdropItem)
        panelMaxHeight: 288
        onDismissed: sel._open = false

        Column {
            id: listCol
            width: parent.width
            spacing: 2

            Repeater {
                id: choiceRows
                model: sel.options
                delegate: Item {
                    id: optRow
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: modelData.value === sel.currentValue
                    readonly property bool isDisabled: !!modelData.disabled
                    readonly property bool selectable: !isDisabled
                    function activate() {
                        if (!selectable) return
                        sel.currentValue = modelData.value
                        sel._open = false
                        sel.selected(modelData.value)
                    }
                    Accessible.role: Accessible.ListItem
                    Accessible.name: String(modelData.label)
                    Accessible.selected: isSelected
                    Accessible.onPressAction: activate()

                    width: listCol.width
                    height: 40
                    opacity: isDisabled ? 0.4 : 1.0

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: popup.highlightedIndex === optRow.index && !optRow.isDisabled
                            ? (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08))
                            : "transparent"
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14

                        Text {
                            width: parent.width - 18
                            anchors.verticalCenter: parent.verticalCenter
                            text: String(optRow.modelData.label)
                            color: GlassTheme.textColor
                            font.pixelSize: 15
                            font.weight: optRow.isSelected ? Font.DemiBold : Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: optRow.isSelected
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\u2713"
                            color: GlassTheme.accentColor
                            font.pixelSize: 14
                            font.weight: Font.Bold
                        }
                    }

                    MouseArea {
                        id: optMouse
                        anchors.fill: parent
                        enabled: !optRow.isDisabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onPressed: function(mouse) {
                            var pt = mapToItem(popup, mouse.x, mouse.y)
                            popup.pickFlash(pt.x, pt.y)
                        }
                        onEntered: popup.hoverChoice(optRow.index)
                        onPositionChanged: if (containsMouse) popup.hoverChoice(optRow.index)
                        onClicked: optRow.activate()
                    }
                }
            }
        }
    }
}
