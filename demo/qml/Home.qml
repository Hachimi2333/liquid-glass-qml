// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import LiquidGlass
import LiquidGlassDemo

Item {
    id: home
    readonly property bool small: width < 585
    readonly property real space: Math.min(height * 0.082, 60)
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -Math.min(42, home.height * 0.052)
        width: parent.width - 28
        spacing: home.space
        Column {
            width: parent.width
            spacing: Math.min(18, home.height * 0.026)
            Type {
                width: parent.width
                heading: true
                horizontalAlignment: Text.AlignHCenter
                readonly property int titleSize: Math.floor(Math.min(100, home.height * 0.155,
                    home.width * (Showcase.zh ? 0.079 : home.small ? 0.11 : 0.069)))
                font.pixelSize: titleSize
                font.letterSpacing: Showcase.zh ? -1 : -titleSize * 0.037
                text: Showcase.tr(home.small ? "Glass that bends\nthe page." : "Glass that bends the page.",
                                  "让界面在玻璃下流动。")
            }
            Type {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: Math.round(Math.max(14, Math.min(20, home.width * 0.018)))
                color: Showcase.muted
                text: Showcase.tr("Liquid Glass components for Qt Quick.", "为 Qt Quick 构建的液态玻璃交互组件。")
            }
        }
        GlassSlideToConfirm {
            id: slide
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(384, parent.width - 18)
            size: "xl"
            fill: false
            text: Showcase.tr("Slide to explore", "滑动探索")
            pendingLabel: Showcase.tr("Opening", "正在打开")
            successLabel: Showcase.tr("Explore", "进入")
            onProgressChanged: Showcase.lean(slide, progress * 0.82)
            Component.onDestruction: Showcase.lean(slide, 0)
            onConfirmed: enter.restart()
            Timer {
                id: enter
                interval: GlassTheme.reducedMotion ? 1 : 360
                onTriggered: {
                    if (Showcase.busy) { slide.reset(); return }
                    slide.succeed()
                    Showcase.explore(slide)
                }
            }
        }
    }
}
