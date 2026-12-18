// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass
import LiquidGlassDemo

Item {
    id: widgets
    property bool tinted: false
    readonly property real side: Math.min(196, height - 24, width < 410 ? width - 50 : (width - 65) / 2)
    readonly property bool pair: width >= 410

    component Widget: Item {
        id: widget
        required property real offset
        required property Item bounds
        width: widgets.side
        height: width
        property real dx: 0
        property real dy: 0
        x: Math.max(4, Math.min(bounds.width - width - 4, (bounds.width - width) / 2 + offset + dx))
        y: Math.max(4, Math.min(bounds.height - height - 4, (bounds.height - height) / 2 + dy))
        z: drag.active ? 2 : 0
        DragHandler {
            id: drag
            target: null
            cursorShape: Qt.ClosedHandCursor
            onTranslationChanged: function(delta) { widget.dx += delta.x; widget.dy += delta.y }
            onActiveChanged: if (!active) {
                widget.dx = widget.x - (widget.bounds.width - widget.width) / 2 - widget.offset
                widget.dy = widget.y - (widget.bounds.height - widget.height) / 2
            }
        }
        HoverHandler { cursorShape: Qt.OpenHandCursor }
    }
    component Pane: GlassCard {
        anchors.fill: parent
        padding: Math.round(widgets.side * 0.11)
        tint: widgets.tinted ? 0.74 : (Showcase.dark ? 0.53 : 0.60)
        material: widgets.tinted ? "tinted" : "clear"
        tintColor: widgets.tinted ? "#26315b" : "transparent"
        live: true
        readonly property color ink: widgets.tinted ? "#ffffff" : contentTextColor
    }

    Widget {
        bounds: widgets
        offset: widgets.pair ? -(width + 20) / 2 : 0
        Pane {
            id: weather
            Type {
                color: weather.ink
                font.pixelSize: 16
                font.weight: Font.DemiBold
                text: Showcase.tr("Istanbul", "伊斯坦布尔")
            }
            Type {
                y: 20
                text: "16°"
                font.pixelSize: widgets.side * 0.27
                font.letterSpacing: -2
                color: weather.ink
            }
            Column {
                anchors.bottom: parent.bottom
                spacing: 2
                Glyph { name: "cloud"; color: weather.ink; width: 21 }
                Type { text: Showcase.tr("Cloudy", "多云"); color: weather.ink; font.weight: Font.DemiBold }
                Type { text: Showcase.tr("H 19°   L 12°", "最高 19°  最低 12°"); color: weather.ink; font.pixelSize: 12 }
            }
        }
    }
    Widget {
        visible: widgets.pair
        bounds: widgets
        offset: (width + 20) / 2
        Pane {
            id: calendar
            readonly property date today: new Date()
            Type {
                text: Qt.formatDate(calendar.today, Showcase.zh ? "M 月 d 日" : "MMMM d")
                font.pixelSize: 16
                font.weight: Font.DemiBold
                color: calendar.ink
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Type {
                    font.pixelSize: 13
                    color: calendar.ink
                    opacity: 0.75
                    text: "10:00 – 10:30"
                }
                Type {
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    color: calendar.ink
                    text: Showcase.tr("Design review", "设计评审")
                }
            }
            Type {
                anchors.bottom: parent.bottom
                text: Showcase.tr("Studio 02", "工作室 02")
                font.pixelSize: 13
                color: calendar.ink
            }
        }
    }
}
