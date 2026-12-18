// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-input.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: inputRoot

    property alias text: textEdit.text
    property string placeholder: "Type here..."
    property string size: "md" // "sm" | "md" | "lg"
    property string startText: ""
    property string endText: ""
    property bool clearable: true
    property bool invalid: false
    property bool shakeOnInvalid: true
    property string errorMessage: ""
    property int echoMode: TextInput.Normal
    property string material: "clear" // "clear" | "tinted"
    property real tint: 0.74
    property real blur: 3.5
    property color tintColor: material === "tinted"
        ? (GlassTheme.darkMode ? "#27272a" : "#ffffff")
        : "transparent"
    property Item backdrop: null
    property Item backdropItem: null

    signal accepted()
    signal cleared()
    signal edited(string newText)

    readonly property int heightPx: size === "sm" ? 32 : (size === "lg" ? 48 : 40)
    readonly property int padPx: size === "sm" ? 12 : (size === "lg" ? 18 : 16)
    readonly property int fontPx: size === "sm" ? 13 : (size === "lg" ? 16 : 14)
    readonly property bool hasText: text.length > 0
    readonly property bool dropletApart: clearable && hasText
    readonly property real apartOffset: dropletApart ? heightPx * 1.25 : 0.0

    readonly property color fgColor: material === "tinted"
        ? (GlassTheme.luminance(tintColor) > 0.5 ? "#18181b" : "#ffffff")
        : (glassLayer.tone === "dark" ? "#ffffff" : "#18181b")
    readonly property color mutedFg: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.55)

    property real _shakeX: 0.0

    function triggerShake() {
        if (!shakeOnInvalid || GlassTheme.reducedMotion) return
        shakeAnim.restart()
    }

    function showError(msg) {
        errorMessage = msg
        if (!invalid) invalid = true
        else {
            triggerShake()
            errorPill.show(msg)
        }
    }

    onInvalidChanged: {
        if (invalid) {
            triggerShake()
            if (errorMessage !== "") {
                errorPill.show(errorMessage)
            }
        } else errorPill.dismiss()
    }

    implicitWidth: 288
    implicitHeight: heightPx + (errorPill.visible ? errorPill.height + 8 : 0)
    opacity: enabled ? 1.0 : 0.42

    // Lué Studio INPUT_SHAKE: [0, -2, 2, -2, 2, 0] in 200ms
    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: inputRoot; property: "_shakeX"; to: -2; duration: 40; easing.type: Easing.InQuad }
        NumberAnimation { target: inputRoot; property: "_shakeX"; to: 2; duration: 40; easing.type: Easing.InQuad }
        NumberAnimation { target: inputRoot; property: "_shakeX"; to: -2; duration: 40; easing.type: Easing.InQuad }
        NumberAnimation { target: inputRoot; property: "_shakeX"; to: 2; duration: 40; easing.type: Easing.InQuad }
        NumberAnimation { target: inputRoot; property: "_shakeX"; to: 0; duration: 40; easing.type: Easing.InQuad }
    }

    Item {
        id: fieldBox
        x: inputRoot._shakeX
        width: inputRoot.width
        height: inputRoot.heightPx

        GlassLayer {
            id: glassLayer
            anchors.fill: parent
            hostItem: fieldBox
            material: inputRoot.material
            tint: inputRoot.tint
            tintColor: inputRoot.tintColor
            blur: inputRoot.blur
            swell: false
            pull: false
            button: false
            droplet: inputRoot.dropletApart ? "apart" : "merged"
            backdrop: inputRoot.backdrop
            backdropItem: inputRoot.backdropItem
            optics: ({
                outlineColor: inputRoot.invalid ? "#ff3b30" : "#000000",
                outlineAlpha: inputRoot.invalid ? 0.55 : 0.13,
                outlineWidth: inputRoot.invalid ? 1.2 : 0.85,
                inner: 0.25,
                reflection: 0.25,
                caustic: 0.25,
                rim: 0.75,
                mirror: 0.25,
                saturation: 2.0,
                shadow: 1.74,
                shadowSoftness: 4.17,
                shadowOffset: 1.82,
                shadowFlush: true
            })
        }

        MouseArea {
            id: fieldMouse
            anchors.fill: parent
            enabled: inputRoot.enabled
            onPressed: function(mouse) {
                textEdit.forceActiveFocus()
                glassLayer.pointerPressed(mouse.x, mouse.y)
            }
            onReleased: function(mouse) {
                glassLayer.pointerReleased(mouse.x, mouse.y)
            }
            onCanceled: glassLayer.pointerCanceled()
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.rightMargin: inputRoot.apartOffset + inputRoot.padPx
            anchors.leftMargin: inputRoot.padPx
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Behavior on anchors.rightMargin {
                enabled: !GlassTheme.reducedMotion
                NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
            }

            Text {
                id: startLbl
                visible: inputRoot.startText !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: inputRoot.startText
                color: inputRoot.mutedFg
                font.pixelSize: inputRoot.fontPx
                font.weight: Font.Medium
            }

            Item {
                width: Math.max(20, parent.width - (startLbl.visible ? startLbl.width + 8 : 0) - (endLbl.visible ? endLbl.width + 8 : 0))
                height: inputRoot.heightPx
                clip: true

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    text: inputRoot.placeholder
                    color: inputRoot.mutedFg
                    font.pixelSize: inputRoot.fontPx
                    elide: Text.ElideRight
                    visible: inputRoot.text.length === 0 && !textEdit.inputMethodComposing
                }

                TextInput {
                    id: textEdit
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    activeFocusOnTab: true
                    selectByMouse: true
                    Accessible.name: inputRoot.placeholder
                    enabled: inputRoot.enabled
                    color: inputRoot.fgColor
                    selectionColor: GlassTheme.accentColor
                    selectedTextColor: "#ffffff"
                    echoMode: inputRoot.echoMode
                    font.pixelSize: inputRoot.fontPx
                    onTextEdited: inputRoot.edited(text)
                    onAccepted: inputRoot.accepted()
                }
            }

            Text {
                id: endLbl
                visible: inputRoot.endText !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: inputRoot.endText
                color: inputRoot.mutedFg
                font.pixelSize: inputRoot.fontPx
                font.weight: Font.Medium
            }
        }

        // Droplet clear button at trailing edge
        Item {
            id: clearBtn
            width: inputRoot.heightPx
            height: inputRoot.heightPx
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            opacity: inputRoot.dropletApart ? 1.0 : 0.0
            scale: inputRoot.dropletApart ? 1.0 : 0.4
            visible: opacity > 0.01

            Behavior on opacity {
                enabled: !GlassTheme.reducedMotion
                NumberAnimation { duration: 180 }
            }
            Behavior on scale {
                enabled: !GlassTheme.reducedMotion
                NumberAnimation { duration: 220; easing.type: Easing.OutBack }
            }

            Text {
                anchors.centerIn: parent
                text: "\u2715"
                color: inputRoot.fgColor
                opacity: clearMouse.containsMouse ? 1.0 : 0.72
                font.pixelSize: inputRoot.fontPx
                font.weight: Font.Bold
            }

            MouseArea {
                id: clearMouse
                anchors.fill: parent
                enabled: inputRoot.dropletApart && inputRoot.enabled
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    textEdit.clear()
                    inputRoot.edited("")
                    inputRoot.invalid = false
                    inputRoot.cleared()
                    textEdit.forceActiveFocus()
                }
            }
        }
    }

    GlassInputError {
        id: errorPill
        anchors.top: fieldBox.bottom
        anchors.topMargin: 8
        width: Math.min(implicitWidth, parent.width)
        x: inputRoot._shakeX
        backdrop: inputRoot.backdrop
        backdropItem: inputRoot.backdropItem
    }
}
