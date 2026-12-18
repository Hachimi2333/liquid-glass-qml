// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-badge.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: badge

    property string text: "New"
    property color backgroundColor: "#3291FF"
    property color textColor: "#ffffff"
    property color dotColor: textColor
    property real speed: 0.4      // loops per second
    property real tint: 0.82
    property int fontPx: 12

    implicitWidth: Math.max(58, wordMeasure.implicitWidth + 28)
    implicitHeight: 26

    property real _offset: 0.0
    property real _rate: 1.0
    readonly property real loopSpan: Math.max(1, wordMeasure.implicitWidth + 20)
    Accessible.role: Accessible.StaticText
    Accessible.name: text

    FrameAnimation {
        running: badge.visible && badge.speed !== 0 && !GlassTheme.reducedMotion
        onTriggered: {
            var target = hoverArea.containsMouse ? 3.5 : 1.0
            badge._rate += (target - badge._rate) * Math.min(1.0, frameTime * 1.6)
            badge._offset = ((badge._offset + frameTime * badge.speed * badge._rate) % 1.0 + 1) % 1
        }
    }

    Text {
        id: wordMeasure
        text: badge.text
        font.pixelSize: badge.fontPx
        font.weight: Font.DemiBold
        visible: false
    }

    // Sub-layer drawn beneath the curved glass lens so the rim bends the scrolling letters
    Item {
        id: marqueeCanvas
        anchors.fill: parent
        visible: false

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(badge.backgroundColor, Math.min(1, Math.max(0, badge.tint)))
        }

        Item {
            id: staticText
            anchors.fill: parent
            visible: GlassTheme.reducedMotion || badge.speed === 0
            Text {
                anchors.centerIn: parent
                text: badge.text
                color: badge.textColor
                font.pixelSize: badge.fontPx
                font.weight: Font.DemiBold
            }
        }

        Item {
            id: marqueeStrip
            anchors.fill: parent
            clip: true
            visible: !staticText.visible

            Row {
                id: doubleRow
                anchors.verticalCenter: parent.verticalCenter
                x: -badge._offset * badge.loopSpan

                Repeater {
                    model: Math.ceil(badge.width / badge.loopSpan) + 2
                    delegate: Item {
                        width: badge.loopSpan
                        height: badge.height
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: badge.text
                            color: badge.textColor
                            font.pixelSize: badge.fontPx
                            font.weight: Font.DemiBold
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: parent.width - 12
                            width: 4; height: 4; radius: 2
                            color: badge.dotColor
                        }
                    }
                }
            }
        }
    }

    ShaderEffectSource {
        id: badgeTex
        sourceItem: marqueeCanvas
        live: true
        mipmap: true
        visible: false
    }

    GlassLayer {
        anchors.fill: parent
        hostItem: badge
        material: "clear"
        button: false
        swell: false
        pull: false
        live: true
        backdrop: badgeTex
        backdropItem: marqueeCanvas
        tintColor: badge.backgroundColor
        tint: 0
        blur: 0
        optics: ({
            refraction: 0.675,
            dispersion: 0.12,
            magnify: 0.1,
            clearBlur: 0,
            bevel: 1,
            mirror: badge.tint > 0.6 ? 0 : 1,
            rim: 1.15,
            shadow: 0.85,
            borderColor: "#ffffff",
            borderAlpha: 0.25,
            borderWidth: 0.6
        })
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }
}
