// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass
import LiquidGlassDemo

Item {
    id: bands
    property bool playing: true
    property real phase: 0.18
    readonly property var colors: ["#0a84ff", "#ff6b3d", "#30d158", "#ff375f", "#ffd60a", "#bf5af2"]
    readonly property real diameter: height < 300 ? 36 : 48
    readonly property real step: diameter * 2 + 12
    readonly property real period: step * colors.length
    clip: true

    FrameAnimation {
        running: bands.visible && bands.playing && !GlassTheme.reducedMotion
        onTriggered: bands.phase = (bands.phase + frameTime / 26) % 1
    }
    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Repeater {
            model: Math.max(1, Math.floor((bands.height + 12) / (bands.diameter + 12)))
            delegate: Row {
                id: stripe
                required property int index
                x: (index % 2 === 0 ? -bands.phase : bands.phase - 1) * bands.period - index % 3 * bands.step / 3
                spacing: 12
                Repeater {
                    model: Math.ceil(bands.width / bands.step) + bands.colors.length + 1
                    delegate: Rectangle {
                        required property int index
                        height: bands.diameter
                        width: height * 2
                        radius: height / 2
                        color: bands.colors[(index + stripe.index * 2) % bands.colors.length]
                    }
                }
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Showcase.stage }
            GradientStop { position: 0.135; color: Qt.alpha(Showcase.stage, 0) }
            GradientStop { position: 0.865; color: Qt.alpha(Showcase.stage, 0) }
            GradientStop { position: 1; color: Showcase.stage }
        }
    }
}
