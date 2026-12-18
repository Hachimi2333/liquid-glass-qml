// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import LiquidGlass
import LiquidGlassDemo

Item {
    id: header
    readonly property bool compact: width < 660
    readonly property real pad: width < 540 ? 6 : 22
    implicitHeight: compact ? 58 : 70

    AbstractButton {
        id: logo
        anchors.left: parent.left
        anchors.leftMargin: header.pad
        anchors.verticalCenter: parent.verticalCenter
        width: header.compact ? 49 : 65
        height: Math.round(width * 350 / 505)
        Accessible.name: Showcase.tr("Liquid Glass home", "液态玻璃首页")
        onClicked: Showcase.navigate("home")
        opacity: hovered ? 0.73 : 1
        background: Rectangle {
            color: "transparent"
            border.color: logo.visualFocus ? Showcase.ink : "transparent"
            radius: 5
        }
        contentItem: Item {
            Image {
                anchors.fill: parent
                source: "../assets/wordmark.svg"
                sourceSize.width: 200
                fillMode: Image.PreserveAspectFit
                layer.enabled: Showcase.dark
                layer.effect: MultiEffect { brightness: 1 }
            }
            Type {
                x: logo.width * 0.46
                y: logo.height * 0.61
                font.pixelSize: header.compact ? 9 : 11
                font.weight: Font.Medium
                color: Showcase.muted
                text: "QML"
            }
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }

    Rectangle {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: header.compact && header.width < 435 ? -20 : 0
        width: navigation.width + 8
        height: navigation.height + 8
        color: Showcase.panel
        border.color: Showcase.line
        radius: height / 2
        Row {
            id: navigation
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: ["home", "catalog", "lab"]
                delegate: ChromeButton {
                    required property int index
                    required property string modelData
                    readonly property string title: [Showcase.tr("Home", "首页"),
                        Showcase.tr("Components", "组件"), Showcase.tr("Tune", "调校")][index]
                    height: 32
                    width: header.compact ? 32 : Math.max(66, implicitWidth + 6)
                    glyph: header.compact ? modelData : ""
                    text: header.compact ? "" : title
                    hint: header.compact ? title : ""
                    selected: Showcase.page === modelData || (Showcase.page === "detail" && index === 1)
                    subtle: true
                    onClicked: Showcase.navigate(modelData)
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: header.pad
        anchors.verticalCenter: parent.verticalCenter
        spacing: header.compact ? 0 : 3
        ChromeButton {
            width: header.compact ? 31 : 36
            glyph: "language"
            hint: Showcase.tr("切换到中文", "Switch to English")
            onClicked: Showcase.zh = !Showcase.zh
        }
        ChromeButton {
            id: tempo
            width: header.compact ? 31 : 36
            glyph: "tempo"
            hint: Showcase.tr("Motion", "动效设置")
            selected: settings.opened
            onClicked: settings.open()
            Popup {
                id: settings
                x: parent.width + 30 - width
                y: parent.height + 6
                padding: 6
                focus: true
                background: Rectangle {
                    color: Showcase.panel
                    border.color: Showcase.line
                    radius: 19
                }
                contentItem: Column {
                    spacing: 2
                    Repeater {
                        model: [Showcase.tr("Default", "标准速度"), Showcase.tr("Quick", "快速"),
                                Showcase.tr("Reduce motion", "减弱动态效果")]
                        delegate: ChromeButton {
                            required property int index
                            required property string modelData
                            width: 168
                            text: modelData
                            selected: index === (GlassTheme.reducedMotion ? 2 : GlassTheme.quickTempo ? 1 : 0)
                            glyph: selected ? "check" : ""
                            onClicked: {
                                GlassTheme.reducedMotion = index === 2
                                if (index !== 2)
                                    GlassTheme.tempo = index === 1 ? GlassTheme.Quick : GlassTheme.Default
                                settings.close()
                            }
                        }
                    }
                }
            }
        }
        ChromeButton {
            id: theme
            width: header.compact ? 31 : 36
            glyph: Showcase.dark ? "sun" : "moon"
            hint: Showcase.dark ? Showcase.tr("Light mode", "浅色模式") : Showcase.tr("Dark mode", "深色模式")
            onClicked: Showcase.sweepRequested("right", theme, true)
        }
    }
}
