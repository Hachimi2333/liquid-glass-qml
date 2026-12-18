// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlass
import LiquidGlassDemo

AbstractButton {
    id: control
    property string glyph: ""
    property string hint: ""
    property bool selected: false
    property bool subtle: false
    property int iconSize: 18
    property color ink: selected || hovered || down || !subtle ? Showcase.ink : Showcase.muted
    implicitHeight: 36
    implicitWidth: text ? label.implicitWidth + 24 : implicitHeight
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text || hint
    opacity: enabled ? 1 : 0.38
    ToolTip.visible: !Showcase.busy && hovered && !down && hint.length > 0
    ToolTip.delay: 550
    ToolTip.text: hint
    scale: down && !GlassTheme.reducedMotion ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }
    background: Rectangle {
        color: control.down || control.selected || control.hovered ? Showcase.hover : "transparent"
        radius: height / 2
        border.color: control.visualFocus ? Showcase.ink : "transparent"
    }
    contentItem: Item {
        Row {
            id: label
            anchors.centerIn: parent
            spacing: 7
            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                visible: control.glyph.length > 0
                width: control.iconSize
                name: control.glyph
                color: control.ink
            }
            Type {
                anchors.verticalCenter: parent.verticalCenter
                text: control.text
                visible: text.length > 0
                font.pixelSize: 14
                font.weight: Font.Medium
                color: control.ink
            }
        }
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
