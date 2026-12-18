// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass
import LiquidGlassDemo

// One loaded scene per tile. The catalogue and the detail view exercise the same controls.
GlassBackdropScope {
    id: demo
    required property var entry
    property bool expanded: false
    property bool alternate: false
    surfaceColor: Showcase.stage
    readonly property string kind: entry ? entry.type : ""
    function reset() { scene.active = false; scene.active = true }

    backgroundData: [
        Rectangle {
            anchors.fill: parent
            color: Showcase.stage
            radius: 28
        },
        Loader {
            anchors.fill: parent
            anchors.topMargin: demo.kind === "Card" ? 20 : 0
            anchors.bottomMargin: anchors.topMargin
            sourceComponent: demo.kind === "Card" ? bands
                : ["Button", "ActionButton", "ButtonGroup", "Input"].includes(demo.kind) ? grid : null
            Component { id: bands; ColorBands {} }
            Component { id: grid; PressGrid {} }
        }
    ]

    Loader {
        id: scene
        objectName: "exampleLoader"
        anchors.centerIn: parent
        sourceComponent: {
            switch (demo.kind) {
            case "Button": return previewButton
            case "ActionButton": return previewActionButton
            case "Tabs": return previewTabs
            case "Badge": return previewBadge
            case "SlideToConfirm": return previewSlideToConfirm
            case "Card": return previewCard
            case "ButtonGroup": return previewButtonGroup
            case "RangeSlider": return previewRangeSlider
            case "Switch": return previewSwitch
            case "Checkbox": return previewCheckbox
            case "Select": return previewSelect
            case "DropdownMenu": return previewDropdownMenu
            case "Popover": return previewPopover
            case "Menu": return previewMenu
            case "Dialog": return previewDialog
            case "Toaster": return previewToaster
            case "Search": return previewSearch
            case "Input": return previewInput
            case "Accordion": return previewAccordion
            case "DateReel": return previewDateReel
            case "Carousel": return previewCarousel
            case "Sweep": return previewSweep
            default: return null
            }
        }
    }

    Repeater {
        model: demo.kind === "Button" && demo.width >= 900 ? 4 : 0
        delegate: Item {
            id: note
            required property int index
            readonly property bool isLeft: index < 2
            readonly property real offset: Math.min(312, demo.width / 2 - 184)
            x: demo.width / 2 + (isLeft ? -offset : offset)
            y: demo.height / 2 + (index % 2 ? 20 : -20)
            Rectangle {
                anchors.centerIn: parent
                width: 5; height: 5; radius: 3
                color: Showcase.ink
                opacity: 0.35
            }
            Repeater {
                model: 10
                delegate: Rectangle {
                    required property int index
                    x: (12 + 4 * index) * (note.isLeft ? -1 : 1) - 1
                    width: 2; height: 1
                    color: Showcase.rivet
                }
            }
            Type {
                x: note.isLeft ? -width - 60 : 60
                anchors.verticalCenter: parent.verticalCenter
                text: [demo.alternate ? Showcase.tr("Tinted glass", "着色玻璃") : Showcase.tr("Clear glass", "透明玻璃"),
                       "64 px", Showcase.tr("Spring return", "弹簧回弹"), Showcase.tr("Refraction", "边缘折射")][note.index]
                font.family: "Consolas"
                font.pixelSize: 12
                color: Showcase.muted
            }
        }
    }

    Component {
        id: previewButton
        GlassButton {
            id: playButton
            property bool playing: false
            text: playing ? Showcase.tr("Pause", "暂停") : Showcase.tr("Play", "播放")
            icon: Glyph {
                name: playButton.playing ? "pause" : "play"
                color: playButton.textColor
                width: 21
                stroke: 2
            }
            iconPosition: "start"
            tint: demo.alternate ? 0.9 : 0
            material: demo.alternate ? "tinted" : "clear"
            size: "xl"
            onClicked: playing = !playing
        }
    }

    Component {
        id: previewActionButton
        GlassActionButton {
            id: deploy
            text: Showcase.tr("Deploy", "部署")
            pendingLabel: Showcase.tr("Deploying", "正在部署")
            successLabel: Showcase.tr("Deployed", "已部署")
            errorLabel: Showcase.tr("Retry", "重试")
            size: "lg"
            autoResolveMs: demo.alternate ? 0 : 1400
            resetAfter: 2400
            onTriggered: if (demo.alternate) failure.restart()
            Timer { id: failure; interval: 1100; onTriggered: deploy.fail() }
        }
    }

    Component {
        id: previewTabs
        Column {
            spacing: 19
            GlassCounter {
                anchors.horizontalCenter: parent.horizontalCenter
                value: [4.2, 26.8, 112.5, 946.7][Math.max(0, range.selectedIndex)]
                decimals: 1
                suffix: " km"
                font.family: Showcase.display
                font.weight: Font.Bold
                font.pixelSize: demo.alternate ? 28 : 48
                color: Showcase.ink
            }
            GlassTabs {
                id: range
                anchors.horizontalCenter: parent.horizontalCenter
                size: demo.width < 430 || demo.alternate ? "md" : "lg"
                orientation: demo.alternate ? "vertical" : "horizontal"
                currentValue: "day"
                options: [
                    { value: "day", label: Showcase.tr("Day", "日") },
                    { value: "week", label: Showcase.tr("Week", "周") },
                    { value: "month", label: Showcase.tr("Month", "月") },
                    { value: "year", label: Showcase.tr("Year", "年") }
                ]
            }
        }
    }

    Component {
        id: previewBadge
        Row {
            spacing: 10
            GlassBadge {
                text: Showcase.tr("New", "上新")
                height: 32
                fontPx: 14
                speed: demo.alternate ? 0.65 : 0.23
                backgroundColor: "#087aff"
            }
            GlassBadge {
                text: Showcase.tr("Limited", "限时")
                height: 32
                fontPx: 14
                speed: demo.alternate ? 0.65 : 0.23
                backgroundColor: "#fc355b"
            }
            GlassBadge {
                text: Showcase.tr("Live", "直播")
                height: 32
                fontPx: 14
                speed: demo.alternate ? 0.65 : 0.23
                backgroundColor: "#16161a"
            }
        }
    }

    Component {
        id: previewSlideToConfirm
        GlassSlideToConfirm {
            id: send
            size: "xl"
            width: Math.min(290, demo.width - 36)
            text: Showcase.tr("Send", "发送")
            pendingLabel: Showcase.tr("Sending", "正在发送")
            successLabel: Showcase.tr("Sent", "已发送")
            errorLabel: Showcase.tr("Try again", "请重试")
            autoResolveMs: demo.alternate ? 0 : 1400
            resetAfter: 2600
            onConfirmed: if (demo.alternate) reject.restart()
            Timer { id: reject; interval: 900; onTriggered: send.fail() }
        }
    }

    Component {
        id: previewCard
        Widgets {
            width: demo.width - 12
            height: demo.height
            tinted: demo.alternate
        }
    }

    Component {
        id: previewButtonGroup
        GlassButtonGroup {
            orientation: demo.alternate ? "vertical" : "horizontal"
            material: "clear"
            size: "lg"
            GlassButtonGroupItem {
                text: Showcase.tr("Left", "居左")
                onClicked: Showcase.notify(Showcase.tr("Aligned left", "已左对齐"))
            }
            GlassButtonGroupItem {
                text: Showcase.tr("Center", "居中")
                onClicked: Showcase.notify(Showcase.tr("Centred", "已居中"))
            }
            GlassButtonGroupItem {
                text: Showcase.tr("Right", "居右")
                onClicked: Showcase.notify(Showcase.tr("Aligned right", "已右对齐"))
            }
        }
    }

    Component {
        id: previewRangeSlider
        GlassRangeSlider {
            width: Math.min(demo.expanded ? 480 : 300, demo.width - 80)
            size: "xl"
            label: Showcase.tr("Volume", "音量")
            step: demo.alternate ? 0.1 : 1
            value: 64
        }
    }

    Component {
        id: previewSwitch
        GlassSwitch {
            size: "lg"
            label: Showcase.tr("Airplane mode", "飞行模式")
            labelSide: "left"
            checked: true
            enabled: !demo.alternate
        }
    }

    Component {
        id: previewCheckbox
        Column {
            spacing: 14
            GlassCheckbox { label: Showcase.tr("Mentions", "提到我"); shape: demo.alternate ? "circle" : "rounded" }
            GlassCheckbox { label: Showcase.tr("Replies", "回复我"); shape: demo.alternate ? "circle" : "rounded" }
            GlassCheckbox { label: Showcase.tr("Updates", "产品更新"); checked: false; shape: demo.alternate ? "circle" : "rounded" }
        }
    }

    Component {
        id: previewSelect
        GlassSelect {
            label: Showcase.tr("Access", "访问权限")
            placeholder: Showcase.tr("Choose a role", "请选择角色")
            disabled: demo.alternate
            currentValue: "editor"
            options: [
                { value: "owner", label: Showcase.tr("Owner", "所有者"), disabled: true },
                { value: "admin", label: Showcase.tr("Administrator", "管理员") },
                { value: "editor", label: Showcase.tr("Editor", "编辑者") },
                { value: "viewer", label: Showcase.tr("Viewer", "查看者") }
            ]
        }
    }

    Component {
        id: previewDropdownMenu
        GlassDropdownMenu {
            triggerText: Showcase.tr("Options", "更多操作")
            side: demo.alternate ? "top" : "bottom"
            items: [
                { label: Showcase.tr("Rename", "重命名") },
                { label: Showcase.tr("Duplicate", "创建副本") },
                { label: Showcase.tr("Export", "导出") },
                { separator: true },
                { label: Showcase.tr("Delete", "删除"), destructive: true }
            ]
            onItemSelected: function(item) {
                if (item.destructive) Showcase.confirmRequested()
                else Showcase.notify(item.label)
            }
        }
    }

    Component {
        id: previewPopover
        GlassPopover {
            triggerText: Showcase.tr("Share", "共享")
            title: Showcase.tr("Link access", "链接权限")
            description: Showcase.tr("Anyone with the link can view this file.", "获得链接的人都能查看文件。")
            side: demo.alternate ? "top" : "bottom"
            over: demo.alternate ? "edge" : "center"
            from: side
            GlassSwitch { label: Showcase.tr("Allow edits", "允许编辑"); size: "sm"; checked: false }
        }
    }

    Component {
        id: previewMenu
        GlassMenu {
            id: fileMenu
            property bool pinned: true
            triggerText: Showcase.tr("File", "文件")
            side: demo.alternate ? "top" : "bottom"
            items: [
                { type: "item", label: Showcase.tr("Duplicate", "创建副本") },
                { type: "checkbox", label: Showcase.tr("Pin", "置顶"), checked: pinned },
                { type: "submenu", label: Showcase.tr("Move to", "移动到"), children: [
                    { label: Showcase.tr("Work", "工作") }, { label: Showcase.tr("Personal", "个人") },
                    { label: Showcase.tr("Archive", "归档") }
                ] },
                { type: "separator" },
                { type: "item", label: Showcase.tr("Delete", "删除"), destructive: true }
            ]
            onItemTriggered: function(item) {
                if (item.destructive) Showcase.confirmRequested()
                else Showcase.notify(item.label)
            }
            onCheckboxToggled: function(item, checked) { fileMenu.pinned = checked }
        }
    }

    Component {
        id: previewDialog
        GlassButton {
            size: "lg"
            text: Showcase.tr("Delete draft", "删除草稿")
            onClicked: Showcase.confirmRequested()
        }
    }

    Component {
        id: previewToaster
        GlassButton {
            property int sequence: 0
            size: "lg"
            text: Showcase.tr("Send notification", "发送通知")
            onClicked: Showcase.notify(Showcase.tr("Saved version ", "已保存版本 ") + (++sequence))
        }
    }

    Component {
        id: previewSearch
        GlassSearch {
            width: Math.min(demo.expanded ? 440 : 344, demo.width - 48)
            layersAfter: demo.alternate ? 0 : 900
            placeholder: Showcase.tr("Search for Alex or Glass", "搜索小林或玻璃")
            emptyText: Showcase.tr("No results", "未找到结果")
            layers: [
                { value: "people", label: Showcase.tr("People", "联系人"), icon: "@", items: [
                    { label: Showcase.tr("Alex Lin", "小林"), description: Showcase.tr("Designer", "设计师"), keywords: ["alex", "lin", "小林"] },
                    { label: Showcase.tr("Maya Chen", "小陈"), description: Showcase.tr("Engineer", "工程师"), keywords: ["maya", "chen", "小陈"] }
                ] },
                { value: "files", label: Showcase.tr("Files", "文件"), icon: "≡", items: [
                    { label: Showcase.tr("Glass notes", "玻璃笔记"), description: "PDF", keywords: ["glass", "玻璃"] },
                    { label: Showcase.tr("Glass prototype", "玻璃原型"), description: "QML", keywords: ["glass", "玻璃"] }
                ] }
            ]
            onActionTriggered: function(item) { Showcase.notify(item.label) }
        }
    }

    Component {
        id: previewInput
        GlassInput {
            width: Math.min(344, demo.width - 48)
            placeholder: Showcase.tr("Email address", "邮箱地址")
            startText: "@"
            size: "lg"
            material: demo.alternate ? "tinted" : "clear"
            onEdited: if (invalid) invalid = false
            onAccepted: {
                if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(text))
                    showError(Showcase.tr("Enter a valid email address", "请输入有效的邮箱地址"))
                else
                    Showcase.notify(Showcase.tr("Email looks good", "邮箱格式正确"))
            }
        }
    }

    Component {
        id: previewAccordion
        GlassAccordion {
            width: Math.min(430, demo.width - 36)
            variant: demo.alternate ? "tiles" : "pills"
            showControls: demo.width > 415
            items: [
                { value: "what", title: Showcase.tr("What bends the light?", "光线是如何弯曲的？"),
                  content: Showcase.tr("A fragment shader shifts the background sample near the glass edge.", "片元着色器在玻璃边缘偏移背景的采样位置。") },
                { value: "motion", title: Showcase.tr("Can I reduce the motion?", "如何减弱动效？"),
                  content: Showcase.tr("Open Motion in the top bar and choose Reduce motion.", "点击顶栏的速度表图标，选择减弱动态效果。") },
                { value: "tune", title: Showcase.tr("Where do I adjust it?", "在哪里调整折射？"),
                  content: Showcase.tr("Choose Tune to try different optical settings.", "进入调校页，拖动折射滑块。") }
            ]
        }
    }

    Component {
        id: previewDateReel
        GlassDateReel {
            readonly property date today: new Date()
            mode: demo.alternate ? "time" : "date"
            hourCycle: 24
            minuteStep: 5
            year: today.getFullYear()
            month: today.getMonth() + 1
            day: today.getDate()
            hour: today.getHours()
            minute: Math.floor(today.getMinutes() / 5) * 5
            monthNames: Showcase.zh ? ["1月","2月","3月","4月","5月","6月","7月","8月","9月","10月","11月","12月"]
                                    : ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
        }
    }

    Component {
        id: previewCarousel
        GlassCarousel {
            width: Math.min(920, demo.width - 20)
            height: Math.min(demo.height - 12, demo.expanded ? 375 : 264)
            orientation: demo.alternate ? "vertical" : "horizontal"
            slideExtent: demo.alternate ? Math.min(height * 0.78, 220) : Math.min(width * 0.74, 292)
            slides: [
                { title: Showcase.tr("Ultramarine", "群青"), subtitle: "01   /   04", color: "#1458ed" },
                { title: Showcase.tr("Tangerine", "橘红"), subtitle: "02   /   04", color: "#f76331" },
                { title: Showcase.tr("Jade", "翡翠"), subtitle: "03   /   04", color: "#008a73" },
                { title: Showcase.tr("Violet", "紫罗兰"), subtitle: "04   /   04", color: "#764ce2" }
            ]
        }
    }

    Component {
        id: previewSweep
        Row {
            spacing: 10
            Repeater {
                model: ["left", "top", "bottom", "right"]
                delegate: GlassButton {
                    required property int index
                    required property string modelData
                    size: "lg"
                    width: height
                    text: ["→", "↓", "↑", "←"][index]
                    onClicked: Showcase.sweepRequested(modelData, this, false)
                }
            }
        }
    }
}
