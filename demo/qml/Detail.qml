// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import LiquidGlassDemo

Item {
    id: detail
    readonly property var entry: Showcase.entries[Showcase.selected]
    readonly property bool small: width < 620
    readonly property int pad: small ? 14 : 32
    readonly property string variant: {
        switch (entry.type) {
        case "Tabs":
        case "ButtonGroup":
        case "Carousel": return Showcase.tr("Vertical", "纵向")
        case "ActionButton":
        case "SlideToConfirm": return Showcase.tr("Simulate failure", "模拟失败")
        case "Card":
        case "Button":
        case "Input": return Showcase.tr("Tinted", "着色玻璃")
        case "Badge": return Showcase.tr("Faster", "加速")
        case "RangeSlider": return Showcase.tr("Fine steps", "精细步长")
        case "Switch":
        case "Select": return Showcase.tr("Disabled", "禁用")
        case "Checkbox": return Showcase.tr("Circular", "圆形")
        case "DropdownMenu":
        case "Popover":
        case "Menu": return Showcase.tr("Open above", "向上展开")
        case "Accordion": return Showcase.tr("Tiles", "方块")
        case "DateReel": return Showcase.tr("Time", "时间")
        case "Search": return Showcase.tr("Instant filters", "即时筛选")
        default: return ""
        }
    }
    property bool alternate: false
    onEntryChanged: alternate = false

    Row {
        id: tools
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: detail.small ? 10 : 18
        anchors.leftMargin: detail.pad - 10
        ChromeButton {
            glyph: "back"
            text: Showcase.tr("Components", "全部组件")
            subtle: true
            onClicked: Showcase.navigate("catalog")
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: detail.pad - 5
        anchors.verticalCenter: tools.verticalCenter
        spacing: 6
        Type {
            anchors.verticalCenter: parent.verticalCenter
            text: (Showcase.selected + 1) + " / " + Showcase.entries.length
            color: Showcase.muted
            font.pixelSize: 13
        }
        ChromeButton { glyph: "left"; hint: Showcase.tr("Previous", "上一个"); onClicked: Showcase.openExample(Showcase.selected - 1) }
        ChromeButton { glyph: "right"; hint: Showcase.tr("Next", "下一个"); onClicked: Showcase.openExample(Showcase.selected + 1) }
    }
    Column {
        id: title
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: detail.pad
        anchors.rightMargin: detail.pad
        anchors.top: tools.bottom
        anchors.topMargin: detail.height > 550 ? 21 : 5
        spacing: 6
        Type {
            heading: true
            width: parent.width
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 21
            font.pixelSize: detail.small || detail.height < 540 ? 29 : 46
            font.letterSpacing: -0.9
            text: Showcase.title(detail.entry)
        }
        Type {
            width: parent.width
            color: Showcase.muted
            text: Showcase.hint(detail.entry)
            font.pixelSize: detail.small ? 14 : 16
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        id: stage
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: title.bottom
        anchors.bottom: toolbar.top
        anchors.topMargin: detail.height < 540 ? 12 : 25
        anchors.leftMargin: detail.pad
        anchors.rightMargin: detail.pad
        color: Showcase.stage
        radius: 28
        Example {
            id: preview
            anchors.fill: parent
            entry: detail.entry
            expanded: true
            alternate: detail.alternate
        }
    }
    Item {
        id: toolbar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: detail.pad
        anchors.rightMargin: detail.pad
        height: detail.height > 540 ? 86 : 54
        Type {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: variants.left
            anchors.rightMargin: 12
            text: "Glass" + detail.entry.type
            font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
            color: Showcase.muted
            font.pixelSize: detail.small ? 12 : 14
            elide: Text.ElideRight
        }
        Row {
            id: variants
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            ChromeButton {
                text: detail.variant
                glyph: detail.alternate ? "check" : ""
                selected: detail.alternate
                visible: text.length > 0
                onClicked: detail.alternate = !detail.alternate
            }
            ChromeButton {
                glyph: "reset"
                hint: Showcase.tr("Reset preview", "重置示例")
                onClicked: {
                    detail.alternate = false
                    preview.reset()
                }
            }
        }
    }
}
