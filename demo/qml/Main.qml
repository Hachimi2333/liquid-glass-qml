// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlass
import LiquidGlassDemo

ApplicationWindow {
    id: win
    minimumWidth: 360
    minimumHeight: 490
    // Leave space for the frame and taskbar on scaled displays. Size once so
    // moving to a different monitor later doesn't undo a user's resize.
    Component.onCompleted: {
        width = Math.max(minimumWidth, Math.min(1180, screen.width - 48, screen.desktopAvailableWidth - 32))
        height = Math.max(minimumHeight, Math.min(780, screen.height - 80, screen.desktopAvailableHeight - 56))
        show()
    }
    title: "Liquid Glass · QML"
    color: Showcase.paper
    font.family: Showcase.body
    font.pixelSize: 14
    readonly property real frameWidth: Math.round(Math.min(1320, width - (width < 680 ? 0 : width * 0.07)))
    readonly property real edge: Math.round((width - frameWidth) / 2)

    Rectangle {
        id: page
        anchors.fill: parent
        color: Showcase.paper

        Header {
            id: bar
            anchors.horizontalCenter: parent.horizontalCenter
            width: win.frameWidth
            height: implicitHeight
        }
        Loader {
            id: body
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: bar.bottom
            anchors.bottom: parent.bottom
            width: win.frameWidth
            clip: true
            focus: true
            sourceComponent: {
                switch (Showcase.page) {
                case "catalog": return catalog
                case "detail": return detail
                case "lab": return playground
                default: return home
                }
            }
            Component { id: home; Home {} }
            Component { id: catalog; Catalog {} }
            Component { id: detail; Detail {} }
            Component { id: playground; OpticsPlayground {} }
        }

        Rectangle {
            width: parent.width
            height: 1
            y: bar.height
            color: Showcase.line
        }
        Repeater {
            model: win.edge > 0 ? 2 : 0
            delegate: Rectangle {
                required property int index
                x: index === 0 ? win.edge : win.width - win.edge - 1
                color: Showcase.line
                width: 1
                height: page.height
                Rectangle {
                    color: Showcase.rivet
                    width: 5
                    height: 5
                    radius: 3
                    x: -2
                    y: bar.height - 2
                }
            }
        }
    }

    // Capture the page alone. Overlays must never sample themselves.
    ShaderEffectSource {
        id: overlayTexture
        visible: false
        live: dialog.activeVisible || toaster.visibleCount > 0
        sourceItem: live ? page : null
        mipmap: true
    }
    GlassDialog {
        id: dialog
        backdrop: overlayTexture
        backdropItem: page
        destructive: true
        title: Showcase.tr("Delete this draft?", "删除这份草稿？")
        description: Showcase.tr("This is a preview. Your files will stay where they are.", "此操作仅用于演示，不会改动你的文件。")
        confirmText: Showcase.tr("Delete", "删除")
        cancelText: Showcase.tr("Cancel", "取消")
        onAccepted: Showcase.notify(Showcase.tr("Draft deleted", "已删除草稿"))
    }
    GlassToaster {
        id: toaster
        backdrop: overlayTexture
        backdropItem: page
        side: "bottom"
        align: "center"
        gather: false
        title: Showcase.tr("Notifications", "通知")
        lessLabel: Showcase.tr("Show less", "收起")
        clearLabel: Showcase.tr("Clear", "清空")
    }
    GlassGatherOverlay { id: gather; targetItem: page }
    GlassSweepOverlay {
        id: wave
        targetItem: page
        speedScale: GlassTheme.quickTempo ? 4.7 : 3.1
        onActiveChanged: Showcase.busy = active
    }
    GlassSweep { id: sweep; sweepOverlay: wave; gatherOverlay: gather; targetItem: page }
    MouseArea {
        anchors.fill: parent
        z: 999
        visible: wave.active
        onWheel: function(event) { event.accepted = true }
    }
    Connections {
        target: Showcase
        function onConfirmRequested() { dialog.open = true }
        function onNotify(message) { toaster.success(message, { durationMs: 3400 }) }
        function onLean(origin, amount) {
            if (amount <= 0 || GlassTheme.reducedMotion) {
                gather.releaseLean()
                return
            }
            const pt = origin.mapToItem(gather, 0, 0)
            gather.lean(pt.x + origin.width / 2, pt.y + origin.height / 2, amount,
                        Qt.rect(pt.x, pt.y, origin.width, origin.height), origin.height / 2)
        }
        function onExplore(origin) {
            gather.releaseLean()
            sweep.sweepPage({ from: "right", palette: "colorful", sourceItem: origin, gather: false,
                change: function() {
                    Showcase.query = ""
                    Showcase.scrollPosition = 0
                    Showcase.page = "catalog"
                } })
        }
        function onSweepRequested(edge, origin, changeTheme) {
            if (wave.active) return
            sweep.sweepPage({ from: edge, sourceItem: origin, gather: false,
                palette: changeTheme ? "mono" : "colorful",
                change: function() {
                    if (changeTheme) GlassTheme.darkMode = !GlassTheme.darkMode
                } })
        }
    }
    Shortcut {
        sequence: "Ctrl+K"
        enabled: !dialog.activeVisible && !wave.active
        onActivated: {
            Showcase.navigate("catalog")
            Qt.callLater(function() { Showcase.focusSearch() })
        }
    }
    Shortcut {
        sequences: ["Alt+Left", "Back"]
        enabled: !dialog.activeVisible && !wave.active && Showcase.page !== "home"
        onActivated: Showcase.navigate(Showcase.page === "detail" ? "catalog" : "home")
    }
}
