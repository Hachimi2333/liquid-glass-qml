// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlass
import LiquidGlassDemo

Item {
    id: lab
    readonly property bool narrow: width < 825
    readonly property int pad: width < 530 ? 14 : 28
    property bool moving: true

    function reset() {
        mode.currentValue = "radial"
        bend.value = 1
        frost.value = 3
        split.value = 0.22
        wash.value = 0.44
        radius.value = 42
        moving = true
        pane.dx = pane.dy = 0
    }

    function cardCode() {
        const settings = Object.keys(sample.optics).map(key =>
            "        " + key + ": " + JSON.stringify(sample.optics[key]))
        return [
            "GlassCard {",
            "    width: " + Math.round(pane.width),
            "    height: " + Math.round(pane.height),
            "    live: true",
            "    cornerRadius: " + sample.cornerRadius,
            "    blur: " + sample.blur,
            "    tint: " + sample.tint,
            "    optics: ({",
            settings.join(",\n"),
            "    })",
            "}"
        ].join("\n")
    }

    function copyCode() {
        clipboard.text = cardCode()
        clipboard.selectAll()
        clipboard.copy()
        Showcase.notify(Showcase.tr("GlassCard copied as QML", "已复制 GlassCard 的 QML 代码"))
    }

    TextEdit { id: clipboard; visible: false; textFormat: TextEdit.PlainText }
    Item {
        id: toolbar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: lab.pad
        height: lab.narrow ? 78 : 102
        Type {
            anchors.verticalCenter: parent.verticalCenter
            heading: true
            font.pixelSize: lab.narrow ? 29 : 39
            font.letterSpacing: -0.9
            text: Showcase.tr("Tune", "调校")
        }
        Row {
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            ChromeButton {
                glyph: "reset"
                text: lab.width < 560 ? "" : Showcase.tr("Reset", "重置")
                hint: lab.width < 560 ? Showcase.tr("Reset", "重置") : ""
                onClicked: lab.reset()
            }
            ChromeButton {
                glyph: "copy"
                text: Showcase.tr("Copy QML", "复制 QML")
                selected: true
                onClicked: lab.copyCode()
            }
        }
    }

    Flickable {
        id: scroll
        anchors.top: toolbar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        contentWidth: width
        contentHeight: Math.max(stage.height, knobs.y + knobs.height) + lab.pad
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { width: 8 }

        Rectangle {
            id: stage
            x: lab.pad
            width: lab.narrow ? scroll.width - 2 * x : scroll.width - 2 * x - knobs.width - 48
            height: lab.narrow ? Math.max(280, Math.min(380, scroll.height * 0.72))
                               : Math.max(knobs.height, scroll.height - lab.pad)
            radius: 28
            color: Showcase.stage
            GlassBackdropScope {
                id: scope
                anchors.fill: parent
                surfaceColor: Showcase.stage
                backgroundData: [
                    Rectangle { anchors.fill: parent; color: Showcase.stage; radius: 28 },
                    ColorBands {
                        width: scope.width
                        height: Math.max(100, scope.height - (lab.narrow ? 86 : 148))
                        anchors.verticalCenter: parent.verticalCenter
                        playing: lab.moving
                    }
                ]
                Item {
                    id: pane
                    property real dx: 0
                    property real dy: 0
                    width: Math.min(268, scope.width - 56)
                    height: Math.min(190, scope.height - 120)
                    x: Math.max(12, Math.min(scope.width - width - 12, (scope.width - width) / 2 + dx))
                    y: Math.max(12, Math.min(scope.height - height - 45, (scope.height - height) / 2 + dy))
                    GlassCard {
                        id: sample
                        objectName: "sampleCard"
                        anchors.fill: parent
                        live: true
                        cornerRadius: radius.value
                        blur: frost.value
                        tint: wash.value
                        optics: ({
                            bendMode: mode.currentValue,
                            refraction: bend.value,
                            dispersion: split.value,
                            bendCurve: 6,
                            saturation: 1.15,
                            light: 0.82,
                            cursorLight: true,
                            rim: 1.15,
                            borderColor: "#ffffff",
                            borderAlpha: 0.38,
                            shadow: 1.5,
                            shadowSoftness: 0.75,
                            shadowOffset: 0.6
                        })
                        Type {
                            anchors.centerIn: parent
                            text: "Glass"
                            heading: true
                            font.pixelSize: 54
                            font.letterSpacing: -1.4
                            color: Showcase.ink
                        }
                    }
                    HoverHandler { cursorShape: Qt.OpenHandCursor }
                    DragHandler {
                        target: null
                        cursorShape: Qt.ClosedHandCursor
                        onTranslationChanged: function(delta) {
                            pane.dx = Math.min((scope.width - pane.width) / 2, Math.max((pane.width - scope.width) / 2, pane.dx + delta.x))
                            pane.dy = Math.min((scope.height - pane.height) / 2, Math.max((pane.height - scope.height) / 2, pane.dy + delta.y))
                        }
                    }
                }
            }
            ChromeButton {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: 10
                glyph: lab.moving ? "pause" : "play"
                hint: lab.moving ? Showcase.tr("Pause background", "暂停背景") : Showcase.tr("Play background", "播放背景")
                iconSize: 16
                visible: !GlassTheme.reducedMotion
                onClicked: lab.moving = !lab.moving
            }
            Type {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18
                color: Showcase.muted
                font.pixelSize: 13
                text: Showcase.tr("Drag the glass", "拖动玻璃")
            }
        }
        Column {
            id: knobs
            width: lab.narrow ? Math.min(480, scroll.width - lab.pad * 2 - 30) : Math.min(320, scroll.width * 0.32)
            x: lab.narrow ? (scroll.width - width) / 2 : scroll.width - width - lab.pad - 14
            y: lab.narrow ? stage.height + 26 : Math.max(0, (stage.height - height) / 2)
            spacing: Math.min(26, Math.max(14, scroll.height * 0.035))
            Column {
                spacing: 12
                Type {
                    font.weight: Font.Medium
                    text: Showcase.tr("Lens profile", "折射模式")
                }
                GlassTabs {
                    id: mode
                    size: knobs.width < 260 ? "sm" : "md"
                    currentValue: "radial"
                    options: [
                        { value: "edge", label: Showcase.tr("Edge", "边缘") },
                        { value: "radial", label: Showcase.tr("Radial", "径向") },
                        { value: "bezel", label: Showcase.tr("Bezel", "倒角") }
                    ]
                }
            }
            GlassRangeSlider {
                id: bend
                objectName: "bendSlider"
                width: knobs.width
                label: Showcase.tr("Refraction", "折射")
                min: 0; max: 2; step: 0.05; value: 1
            }
            GlassRangeSlider {
                id: frost
                width: knobs.width
                label: Showcase.tr("Blur", "模糊")
                min: 0; max: 16; step: 0.5; value: 3
            }
            GlassRangeSlider {
                id: split
                width: knobs.width
                label: Showcase.tr("Dispersion", "色散")
                min: 0; max: 1; step: 0.01; value: 0.22
            }
            GlassRangeSlider {
                id: wash
                width: knobs.width
                label: Showcase.tr("Tint", "染色强度")
                min: 0; max: 1; step: 0.01; value: 0.44
            }
            GlassRangeSlider {
                id: radius
                width: knobs.width
                label: Showcase.tr("Corner radius", "圆角半径")
                min: 0; max: 95; step: 1; value: 42
            }
        }
    }
}
