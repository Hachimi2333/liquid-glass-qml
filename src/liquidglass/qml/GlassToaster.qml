// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-toast.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: toaster

    property string side: "top"      // "top" | "bottom"
    property string align: "end"     // "start" | "center" | "end"
    property int maxVisible: 3
    property bool expanded: false
    property bool gather: true
    property real offset: 16
    property string title: "Notifications"
    property string lessLabel: "Show less"
    property string clearLabel: "Clear"
    property real tint: 0.6
    property real blur: 10.25
    property Item backdrop: null
    property Item backdropItem: null
    property var gatherOverlay: null

    anchors.fill: parent
    z: 910

    property int _nextId: 1
    property var _toasts: [] // [{ id, title, description, kind, actionLabel, durationMs }]

    function show(toastTitle, opts) {
        var o = opts || ({})
        var tid = _nextId++
        var entry = {
            id: tid,
            title: String(toastTitle || ""),
            description: o.description ? String(o.description) : "",
            kind: o.kind || "default", // "default" | "success" | "error" | "loading"
            actionLabel: o.actionLabel || "",
            onAction: o.onAction || null,
            durationMs: o.durationMs !== undefined ? o.durationMs : (o.kind === "loading" ? 0 : 4200)
        }
        entry.expiresAt = deadline(entry.durationMs)
        _toasts = [entry].concat(_toasts)

        if (gather && gatherOverlay) {
            const gx = align === "start" ? offset + 170 : (align === "center" ? width * 0.5 : width - offset - 170)
            const gy = side === "bottom" ? height - offset - 36 : offset + 36
            gatherOverlay.trigger(gx, gy, Qt.rect(gx - 170, gy - 32, 340, 64), 22)
        }

        return tid
    }

    function success(toastTitle, opts) {
        var o = Object.assign({}, opts || ({}), { kind: "success" })
        return show(toastTitle, o)
    }

    function error(toastTitle, opts) {
        var o = Object.assign({}, opts || ({}), { kind: "error" })
        return show(toastTitle, o)
    }

    function loading(toastTitle, opts) {
        var o = Object.assign({}, opts || ({}), { kind: "loading", durationMs: 0 })
        return show(toastTitle, o)
    }

    function update(tid, toastTitle, opts) {
        var o = opts || ({})
        var next = []
        for (let i = 0; i < _toasts.length; ++i) {
            if (_toasts[i].id === tid) {
                const updated = Object.assign({}, _toasts[i], o, {
                    id: tid,
                    title: toastTitle !== undefined ? String(toastTitle) : _toasts[i].title
                })
                if (o.durationMs === undefined && o.kind !== undefined && o.kind !== _toasts[i].kind)
                    updated.durationMs = o.kind === "loading" ? 0 : 4200
                updated.expiresAt = deadline(updated.durationMs)
                next.push(updated)
            } else {
                next.push(_toasts[i])
            }
        }
        _toasts = next
    }

    // One timer tracks the earliest absolute deadline. Updating an entry
    // replaces its previous deadline, including when it becomes persistent.
    function deadline(duration) {
        return duration > 0 && isFinite(duration) ? Date.now() + Number(duration) : 0
    }

    function scheduleExpiry() {
        expiry.stop()
        var next = Infinity
        for (let i = 0; i < _toasts.length; ++i) {
            const due = _toasts[i].expiresAt
            if (due > 0) next = Math.min(next, due)
        }
        if (isFinite(next)) {
            expiry.interval = Math.max(1, Math.min(2147483647, Math.ceil(next - Date.now())))
            expiry.start()
        }
    }

    on_ToastsChanged: {
        if (_toasts.length <= 1) expanded = false
        scheduleExpiry()
    }

    Timer {
        id: expiry
        onTriggered: {
            var now = Date.now()
            var remaining = toaster._toasts.filter(entry => !entry.expiresAt || entry.expiresAt > now)
            if (remaining.length === toaster._toasts.length) toaster.scheduleExpiry()
            else toaster._toasts = remaining
        }
    }

    function dismiss(tid) {
        var next = []
        for (let i = 0; i < _toasts.length; ++i) {
            if (_toasts[i].id !== tid) next.push(_toasts[i])
        }
        _toasts = next
    }

    function clear() {
        _toasts = []
        expanded = false
    }

    readonly property bool fromBottom: side === "bottom"
    readonly property int visibleCount: expanded ? _toasts.length : Math.min(maxVisible, _toasts.length)

    Flickable {
        id: deckContainer
        width: Math.max(0, Math.min(360, toaster.width - toaster.offset * 2))
        contentWidth: width
        contentHeight: headerRow.height + (toaster.expanded ? expandedListHeight : collapsedStackHeight)
        height: Math.max(0, Math.min(contentHeight, toaster.height - toaster.offset * 2))
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive
        onContentHeightChanged: contentY = toaster.fromBottom ? Math.max(0, contentHeight - height) : 0
        x: toaster.align === "start" ? toaster.offset
            : (toaster.align === "center" ? (toaster.width - width) * 0.5 : toaster.width - width - toaster.offset)
        y: toaster.fromBottom ? (toaster.height - height - toaster.offset) : toaster.offset
        visible: toaster._toasts.length > 0

        readonly property real collapsedStackHeight: toaster._toasts.length > 0 ? 74 + Math.max(0, toaster.visibleCount - 1) * 10 : 0
        readonly property real expandedListHeight: {
            var h = 0
            for (let i = 0; i < toaster._toasts.length; ++i) {
                h += (toaster._toasts[i].description !== "" ? 74 : 58) + 8
            }
            return h
        }

        // Expanded list header with GlassButtons
        Item {
            id: headerRow
            width: parent.width
            height: (toaster.expanded && toaster._toasts.length > 1) ? 40 : 0
            visible: height > 0
            anchors.top: toaster.fromBottom ? undefined : parent.top
            anchors.bottom: toaster.fromBottom ? parent.bottom : undefined

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: deckActions.left
                anchors.rightMargin: 8
                elide: Text.ElideRight
                text: toaster.title
                color: GlassTheme.textColor
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Row {
                id: deckActions
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                GlassButton {
                    size: "sm"
                    text: toaster.lessLabel
                    backdrop: toaster.backdrop
                    backdropItem: toaster.backdropItem
                    onClicked: toaster.expanded = false
                }
                GlassButton {
                    size: "sm"
                    text: toaster.clearLabel
                    backdrop: toaster.backdrop
                    backdropItem: toaster.backdropItem
                    onClicked: toaster.clear()
                }
            }
        }

        Repeater {
            model: toaster._toasts
            delegate: Item {
                id: toastItem
                required property var modelData
                required property int index

                readonly property bool isVisibleInDeck: toaster.expanded || index < toaster.maxVisible
                readonly property real cardH: modelData.description !== "" ? 74 : 58
                readonly property real stackScale: toaster.expanded ? 1.0 : (1.0 - index * 0.05)
                readonly property real targetY: {
                    if (toaster.expanded) {
                        let sum = toaster.fromBottom ? 0 : (headerRow.height + 6)
                        for (let i = 0; i < index; ++i) {
                            sum += (toaster._toasts[i].description !== "" ? 74 : 58) + 8
                        }
                        return toaster.fromBottom ? (deckContainer.contentHeight - headerRow.height - 6 - sum - cardH) : sum
                    } else {
                        return toaster.fromBottom
                            ? (deckContainer.contentHeight - cardH - index * 10)
                            : (index * 10)
                    }
                }

                property real swipeX: 0.0
                property real enterProgress: 0.0

                Component.onCompleted: enterAnim.start()

                NumberAnimation {
                    id: enterAnim
                    target: toastItem
                    property: "enterProgress"
                    from: 0.0; to: 1.0
                    duration: GlassTheme.reducedMotion ? 0 : 280
                    easing.type: Easing.OutBack
                }

                x: swipeX
                y: targetY + (1.0 - enterProgress) * (toaster.fromBottom ? 18 : -18)
                width: deckContainer.width
                height: cardH
                z: 100 - index
                scale: stackScale * (0.94 + 0.06 * enterProgress)
                opacity: isVisibleInDeck ? Math.max(0, (1.0 - Math.abs(swipeX) / 180.0) * enterProgress) : 0.0
                visible: isVisibleInDeck && (opacity > 0.01 || toastMouse.pressed)

                Behavior on y {
                    enabled: !GlassTheme.reducedMotion
                    NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
                }
                Behavior on scale {
                    enabled: !GlassTheme.reducedMotion
                    NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
                }
                Behavior on swipeX {
                    enabled: !toastMouse.pressed && !GlassTheme.reducedMotion
                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                }

                GlassCard {
                    anchors.fill: parent
                    padding: 14
                    cornerRadius: 22
                    tint: toaster.tint
                    blur: toaster.blur
                    backdrop: toaster.backdrop ? toaster.backdrop : toaster.Glass.effectiveBackdrop
                    backdropItem: toaster.backdropItem ? toaster.backdropItem : toaster.Glass.effectiveBackdropItem
                    optics: ({
                        borderColor: GlassTheme.darkMode ? "#ffffff" : "#000000",
                        borderAlpha: GlassTheme.darkMode ? 0.79 : 0.08,
                        borderWidth: 0.3,
                        frostMix: 0.89,
                        frostEdge: 1.15,
                        saturation: 1.5,
                        dark: { tintColor: "#000000", tint: 0.6, borderColor: "#ffffff", borderAlpha: 0.79 }
                    })
                }

                Row {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    // Status icon
                    Item {
                        width: 22; height: 22
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.centerIn: parent
                            text: {
                                if (toastItem.modelData.kind === "success") return "\u2713"
                                if (toastItem.modelData.kind === "error") return "!"
                                if (toastItem.modelData.kind === "loading") return "\u25CC"
                                return "\u2022"
                            }
                            color: {
                                if (toastItem.modelData.kind === "success") return "#34c759"
                                if (toastItem.modelData.kind === "error") return "#ff3b30"
                                if (toastItem.modelData.kind === "loading") return GlassTheme.accentColor
                                return GlassTheme.textColor
                            }
                            font.pixelSize: 15
                            font.weight: Font.Bold
                            RotationAnimator on rotation {
                                running: toastItem.modelData.kind === "loading" && toastItem.visible && !GlassTheme.reducedMotion
                                loops: Animation.Infinite
                                from: 0; to: 360; duration: 900
                            }
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - 62 - (actionChip.visible ? actionChip.width + 10 : 0))
                        spacing: 2

                        Text {
                            width: parent.width
                            text: toastItem.modelData.title
                            color: GlassTheme.textColor
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: toastItem.modelData.description !== ""
                            width: parent.width
                            text: toastItem.modelData.description
                            color: GlassTheme.textMutedColor
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        id: actionChip
                        visible: toastItem.modelData.actionLabel !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, Math.min(parent.width * 0.4, actTxt.implicitWidth + 16))
                        height: 26
                        radius: 13
                        color: GlassTheme.accentColor
                        Text {
                            id: actTxt
                            anchors.centerIn: parent
                            width: parent.width - 12
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: toastItem.modelData.actionLabel
                            color: "#ffffff"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var action = toastItem.modelData.onAction
                                var tid = toastItem.modelData.id
                                toaster.dismiss(tid)
                                if (typeof action === "function") action()
                            }
                        }
                    }

                    Item {
                        width: 20; height: 20
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            anchors.centerIn: parent
                            text: "\u2715"
                            color: GlassTheme.textMutedColor
                            font.pixelSize: 12
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: toaster.dismiss(toastItem.modelData.id)
                        }
                    }
                }

                MouseArea {
                    id: toastMouse
                    anchors.fill: parent
                    anchors.rightMargin: 44 + (actionChip.visible ? actionChip.width + 10 : 0)
                    property real startX: 0
                    property bool dragged: false

                    onPressed: function(mouse) {
                        startX = mapToItem(toaster, mouse.x, mouse.y).x
                        dragged = false
                    }
                    onPositionChanged: function(mouse) {
                        if (!pressed) return
                        var dx = mapToItem(toaster, mouse.x, mouse.y).x - startX
                        if (!dragged && Math.abs(dx) < 5) return
                        dragged = true
                        toastItem.swipeX = dx
                    }
                    onReleased: {
                        if (dragged) {
                            if (Math.abs(toastItem.swipeX) > 90) {
                                toaster.dismiss(toastItem.modelData.id)
                            } else {
                                toastItem.swipeX = 0
                            }
                        } else if (toaster._toasts.length > 1) {
                            toaster.expanded = !toaster.expanded
                        }
                    }
                    onCanceled: toastItem.swipeX = 0
                }
            }
        }
    }
}
