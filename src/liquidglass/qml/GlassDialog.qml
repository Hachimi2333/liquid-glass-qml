// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-dialog.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlass

FocusScope {
    id: dialog

    default property alias bodyData: bodySlot.data

    property bool open: false
    property bool alert: false // alert dialog: outside click does not dismiss, narrower HIG layout
    property bool modal: true
    property real dim: 0.3
    property string title: ""
    property string description: ""
    property string cancelText: "Cancel"
    property string confirmText: "Save"
    property bool destructive: false
    property bool showCancel: true
    property real tint: 0.6
    property real blur: 10.25
    property Item backdrop: null
    property Item backdropItem: null

    signal accepted()
    signal rejected()

    property real _progress: 0.0
    readonly property bool activeVisible: open || _progress > 0.005

    anchors.fill: parent
    visible: activeVisible
    z: 920

    property Item _previousFocus: null
    property bool _ready: false
    Accessible.role: Accessible.Dialog
    Accessible.name: title
    Accessible.description: description

    function finish(confirmed) {
        if (!open) return
        open = false
        if (confirmed) accepted()
        else rejected()
    }

    function syncOpen() {
        openAnim.stop()
        closeAnim.stop()
        if (open) {
            const window = dialog.Window.window
            if (window && !dialog.activeFocus) _previousFocus = window.activeFocusItem
            if (GlassTheme.reducedMotion) _progress = 1
            else openAnim.start()
            const first = destructive && showCancel ? cancelButton : confirmButton
            first.forceActiveFocus(Qt.PopupFocusReason)
        } else {
            if (GlassTheme.reducedMotion) _progress = 0
            else closeAnim.start()
            if (_previousFocus && _previousFocus.visible && _previousFocus.enabled)
                _previousFocus.forceActiveFocus(Qt.PopupFocusReason)
            _previousFocus = null
        }
    }

    Component.onCompleted: {
        _ready = true
        if (open) syncOpen()
    }
    onOpenChanged: if (_ready) syncOpen()

    Keys.onEscapePressed: {
        if (open && (!alert || showCancel)) finish(false)
    }

    // Qt may consume Tab on the focused control before it bubbles to the
    // dialog. These two stops also wrap custom fields in the normal tab order.
    Item {
        id: beforeBody
        activeFocusOnTab: dialog.open && dialog.modal
        onActiveFocusChanged: if (activeFocus && dialog.open)
            confirmButton.forceActiveFocus(Qt.BacktabFocusReason)
    }

    NumberAnimation {
        id: openAnim
        target: dialog
        property: "_progress"
        to: 1.0
        duration: GlassTheme.reducedMotion ? 0 : 280
        easing.type: Easing.OutBack
        easing.overshoot: 1.15
    }

    NumberAnimation {
        id: closeAnim
        target: dialog
        property: "_progress"
        to: 0.0
        duration: GlassTheme.reducedMotion ? 0 : 200
        easing.type: Easing.InCubic
    }

    // Dimmed backdrop scrim
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, dialog.modal ? dialog.dim * dialog._progress : 0.0)

        MouseArea {
            anchors.fill: parent
            enabled: dialog.activeVisible && dialog.modal
            onWheel: function(event) { event.accepted = true }
            onClicked: if (!dialog.alert) dialog.finish(false)
        }
    }

    Item {
        id: paneBox
        anchors.centerIn: parent
        width: Math.max(0, Math.min(dialog.alert ? 286 : 360, parent.width - 32))
        height: Math.max(0, Math.min(parent.height - 32, paneCol.implicitHeight + 28))
        enabled: dialog.open
        opacity: Math.min(1.0, dialog._progress * 1.4)
        scale: 0.90 + 0.10 * dialog._progress
        // Prevent clicks inside pane from dismissing backdrop
        MouseArea { anchors.fill: parent }

        GlassCard {
            anchors.fill: parent
            padding: 14
            cornerRadius: 34 // concentric with 20px capsule buttons + 14px margin
            tint: dialog.tint
            blur: dialog.blur
            backdrop: dialog.backdrop ? dialog.backdrop : dialog.Glass.effectiveBackdrop
            backdropItem: dialog.backdropItem ? dialog.backdropItem : dialog.Glass.effectiveBackdropItem
            optics: ({
                borderColor: GlassTheme.darkMode ? "#ffffff" : "#000000",
                borderAlpha: GlassTheme.darkMode ? 0.79 : 0.08,
                borderWidth: 0.3,
                frostMix: 0.89,
                frostEdge: 1.15,
                saturation: 1.5,
                dark: { tintColor: "#000000", borderColor: "#ffffff", borderAlpha: 0.79 }
            })
        }

        Flickable {
            anchors.fill: parent
            anchors.margins: 14
            contentWidth: width
            contentHeight: paneCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height

            Column {
                id: paneCol
                width: parent.width
                spacing: 14

                Column {
                    width: parent.width - 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 6
                    visible: dialog.title !== "" || dialog.description !== ""
                    Text {
                        visible: dialog.title !== ""
                        width: parent.width
                        text: dialog.title
                        color: GlassTheme.textColor
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        visible: dialog.description !== ""
                        width: parent.width
                        text: dialog.description
                        color: GlassTheme.textMutedColor
                        font.pixelSize: 14
                        wrapMode: Text.WordWrap
                    }
                }
                Column {
                    id: bodySlot
                    width: parent.width
                    spacing: 8
                }
                Row {
                    width: parent.width
                    spacing: 8
                    DialogButton {
                        id: cancelButton
                        visible: dialog.showCancel
                        text: dialog.cancelText
                        onClicked: dialog.finish(false)
                    }
                    DialogButton {
                        id: confirmButton
                        primary: true
                        text: dialog.confirmText
                        onClicked: dialog.finish(true)
                    }
                }
            }
        }
    }

    Item {
        activeFocusOnTab: dialog.open && dialog.modal
        onActiveFocusChanged: if (activeFocus && dialog.open)
            beforeBody.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    }

    component DialogButton: AbstractButton {
        id: action
        property bool primary: false
        width: dialog.showCancel ? (parent.width - 8) * 0.5 : parent.width
        height: 40
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        opacity: down ? 0.78 : hovered ? 0.9 : 1
        Keys.onReturnPressed: if (enabled) click()
        Keys.onEnterPressed: if (enabled) click()
        background: Rectangle {
            radius: 20
            border.width: action.visualFocus ? 2 : 0
            border.color: GlassTheme.textColor
            color: action.primary
                ? (dialog.destructive ? "#e4352b" : GlassTheme.accentColor)
                : (GlassTheme.darkMode ? "#20ffffff" : "#14000000")
        }
        contentItem: Text {
            text: action.text
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: action.primary ? "#ffffff" : GlassTheme.textColor
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
}
