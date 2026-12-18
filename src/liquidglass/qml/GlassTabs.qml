// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-tabs.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: tabs

    // Array of { value: "...", label: "...", icon: "..." }
    property var options: []
    property var currentValue: null
    property string orientation: "horizontal" // "horizontal" | "vertical"
    property string size: "md"                // "sm" | "md" | "lg"
    property color highlightColor: GlassTheme.darkMode ? "#3f3f46" : "#ffffff"
    property color wellColor: GlassTheme.wellColor
    property Item backdrop: null
    property Item backdropItem: null

    signal valueChangedByUser(var newValue)

    readonly property bool isVertical: orientation === "vertical"
    readonly property int itemHeight: size === "sm" ? 28 : (size === "lg" ? 40 : 32)
    readonly property int itemPadX: size === "sm" ? 12 : (size === "lg" ? 16 : 14)
    readonly property int itemFontPx: size === "sm" ? 12 : (size === "lg" ? 14 : 13)
    readonly property real outerRadius: isVertical
        ? (size === "sm" ? 18 : (size === "lg" ? 24 : 20))
        : (height * 0.5)

    property int selectedIndex: {
        for (let i = 0; i < options.length; ++i) {
            if (options[i].value === currentValue) return i
        }
        return options.findIndex(option => !option.disabled)
    }

    implicitWidth: wellBg.implicitWidth
    implicitHeight: wellBg.implicitHeight
    activeFocusOnTab: enabled && options.some(option => !option.disabled)
    Accessible.role: Accessible.PageTabList

    function selectIndex(idx) {
        if (!enabled || idx < 0 || idx >= options.length || options[idx].disabled) return
        var v = options[idx].value
        if (v !== currentValue) {
            currentValue = v
            valueChangedByUser(v)
        }
    }

    function moveSelection(step, fromEdge = false) {
        const start = fromEdge || selectedIndex < 0 ? (step > 0 ? -1 : 0) : selectedIndex
        for (let i = 1; i <= options.length; ++i) {
            const next = (start + step * i + options.length) % options.length
            if (!options[next].disabled) {
                selectIndex(next)
                break
            }
        }
    }

    Rectangle {
        id: wellBg
        anchors.fill: parent
        implicitWidth: flowLayout.implicitWidth + 8
        implicitHeight: flowLayout.implicitHeight + 8
        radius: tabs.outerRadius
        color: tabs.wellColor

        // The lens samples the text at its bent coordinates while moving, and
        // exposes the crisp selected label through the solid pill at rest.
        ShaderEffectSource {
            id: tabLabels
            sourceItem: flowLayout
            visible: false
            live: true
        }

        GlassLens {
            id: lens
            z: 3
            labels: flowLayout
            labelTexture: tabLabels
            vertical: tabs.isVertical
            pillColor: tabs.highlightColor
            targetItem: {
                if (tabs.selectedIndex >= 0 && tabs.selectedIndex < itemRepeater.count) {
                    return itemRepeater.itemAt(tabs.selectedIndex)
                }
                return null
            }
            Glass.backdrop: tabs.backdrop ? tabs.backdrop : tabs.Glass.effectiveBackdrop
            Glass.backdropItem: tabs.backdropItem ? tabs.backdropItem
                : (tabs.backdrop ? null : tabs.Glass.effectiveBackdropItem)
        }

        Grid {
            id: flowLayout
            z: 2
            x: 4
            y: 4
            columns: tabs.isVertical ? 1 : Math.max(1, tabs.options.length)
            spacing: 4

            Repeater {
                id: itemRepeater
                model: tabs.options
                delegate: Item {
                    id: segItem
                    required property var modelData
                    required property int index
                    readonly property bool selected: index === tabs.selectedIndex
                    enabled: !modelData.disabled
                    opacity: enabled ? 1 : 0.42
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.label || ""
                    Accessible.selected: selected
                    Accessible.onPressAction: tabs.selectIndex(index)

                    implicitWidth: tabs.isVertical ? Math.max(120, segRow.implicitWidth + tabs.itemPadX * 2) : (segRow.implicitWidth + tabs.itemPadX * 2)
                    implicitHeight: tabs.itemHeight

                    Row {
                        id: segRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            visible: !!segItem.modelData.icon
                            anchors.verticalCenter: parent.verticalCenter
                            text: segItem.modelData.icon || ""
                            font.pixelSize: tabs.itemFontPx
                            color: segItem.selected && !lens.traveling
                                ? GlassTheme.textColor
                                : (segMouse.containsMouse ? GlassTheme.textColor : GlassTheme.textMutedColor)
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: segItem.modelData.label !== undefined ? String(segItem.modelData.label) : ""
                            font.pixelSize: tabs.itemFontPx
                            font.weight: Font.DemiBold
                            color: segItem.selected && !lens.traveling
                                ? GlassTheme.textColor
                                : (segMouse.containsMouse ? GlassTheme.textColor : GlassTheme.textMutedColor)
                        }
                    }

                    MouseArea {
                        id: segMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: Qt.PointingHandCursor
                        property real grabOffset: 0
                        onPressed: function(mouse) {
                            tabs.forceActiveFocus(Qt.MouseFocusReason)
                            if (segItem.selected) {
                                const pt = mapToItem(wellBg, mouse.x, mouse.y)
                                grabOffset = tabs.isVertical ? pt.y - lens.y : pt.x - lens.x
                                lens.dragX = lens.x
                                lens.dragY = lens.y
                                lens.dragging = true
                            }
                        }
                        onPositionChanged: function(mouse) {
                            if (!pressed || !lens.dragging) return
                            var pt = mapToItem(wellBg, mouse.x, mouse.y)
                            if (tabs.isVertical) {
                                lens.dragY = Math.max(4, Math.min(wellBg.height - lens.height - 4, pt.y - grabOffset))
                            } else {
                                lens.dragX = Math.max(4, Math.min(wellBg.width - lens.width - 4, pt.x - grabOffset))
                            }
                        }
                        onReleased: function(mouse) {
                            if (!lens.dragging) {
                                if (contains(Qt.point(mouse.x, mouse.y))) tabs.selectIndex(segItem.index)
                                return
                            }
                            var pt = mapToItem(flowLayout, mouse.x, mouse.y)
                            var nearest = tabs.selectedIndex
                            var distance = Infinity
                            for (let i = 0; i < itemRepeater.count; ++i) {
                                const it = itemRepeater.itemAt(i)
                                if (!it || !it.enabled) continue
                                const delta = Math.abs(tabs.isVertical ? pt.y - it.y - it.height / 2
                                                                    : pt.x - it.x - it.width / 2)
                                if (delta < distance) {
                                    distance = delta
                                    nearest = i
                                }
                            }
                            tabs.selectIndex(nearest)
                            lens.dragging = false
                        }
                        onCanceled: lens.dragging = false
                    }
                }
            }
        }
    }

    Keys.onPressed: function(event) {
        if (event.key !== Qt.Key_Home && event.key !== Qt.Key_End) return
        moveSelection(event.key === Qt.Key_Home ? 1 : -1, true)
        event.accepted = true
    }
    Keys.onLeftPressed: function(event) {
        if (!isVertical) {
            moveSelection(-1)
            event.accepted = true
        }
    }
    Keys.onRightPressed: function(event) {
        if (!isVertical) {
            moveSelection(1)
            event.accepted = true
        }
    }
    Keys.onUpPressed: function(event) {
        if (isVertical) {
            moveSelection(-1)
            event.accepted = true
        }
    }
    Keys.onDownPressed: function(event) {
        if (isVertical) {
            moveSelection(1)
            event.accepted = true
        }
    }
}
