// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-carousel.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: carousel

    // slides: [{ title: "...", subtitle: "...", color: "#3291FF", badge: "..." }]
    property var slides: []
    property int currentIndex: 0
    property string orientation: "horizontal" // "horizontal" | "vertical"
    property bool fade: true
    property bool bend: true
    property bool autoPlay: false
    property int autoPlayIntervalMs: 3600
    property real slideExtent: isVertical ? 220 : 280
    property real slideGap: 16
    property Item backdrop: null
    property Item backdropItem: null

    signal slideChanged(int index)

    readonly property bool isVertical: orientation === "vertical"
    readonly property int count: slides.length
    property bool playing: autoPlay
    property real _playProgress: 0.0
    property real _scrollPos: 0.0 // continuous slide index

    implicitWidth: isVertical ? 360 : 560
    implicitHeight: isVertical ? 400 : 270
    activeFocusOnTab: true
    Keys.onLeftPressed: if (!isVertical) previous()
    Keys.onRightPressed: if (!isVertical) next()
    Keys.onUpPressed: if (isVertical) previous()
    Keys.onDownPressed: if (isVertical) next()
    Keys.onSpacePressed: playing = !playing

    function goTo(idx) {
        if (count === 0) return
        var clamped = ((idx % count) + count) % count
        var changed = clamped !== currentIndex
        currentIndex = clamped
        // A short drag may return to the same index, so no change signal fires.
        _scrollPos = clamped
        _playProgress = 0.0
        if (changed) slideChanged(clamped)
    }

    function next() { goTo(currentIndex + 1) }
    function previous() { goTo(currentIndex - 1) }

    Behavior on _scrollPos {
        enabled: !dragArea.pressed && !GlassTheme.reducedMotion
        NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
    }

    onCurrentIndexChanged: _scrollPos = currentIndex
    onCountChanged: {
        if (currentIndex >= count || currentIndex < 0) currentIndex = Math.max(0, count - 1)
        _scrollPos = currentIndex
        _playProgress = 0
    }

    FrameAnimation {
        running: carousel.playing && carousel.count > 1 && carousel.visible && carousel.enabled && !dragArea.pressed
        onTriggered: {
            carousel._playProgress += (frameTime * 1000.0) / Math.max(800, carousel.autoPlayIntervalMs)
            if (carousel._playProgress >= 1.0) {
                carousel._playProgress = 0.0
                carousel.next()
            }
        }
    }

    // Viewport with slide strip
    Item {
        id: viewport
        anchors.left: parent.left
        anchors.right: carousel.isVertical ? navCol.left : parent.right
        anchors.top: parent.top
        anchors.bottom: carousel.isVertical ? parent.bottom : controlsBar.top
        anchors.bottomMargin: carousel.isVertical ? 0 : 14
        anchors.rightMargin: carousel.isVertical ? 14 : 0
        clip: true

        Item {
            id: slideStrip
            anchors.fill: parent

            Repeater {
                model: carousel.slides
                delegate: Item {
                    id: slideDelegate
                    required property var modelData
                    required property int index

                    readonly property real stepSpan: carousel.slideExtent + carousel.slideGap
                    readonly property real rel: index - carousel._scrollPos
                    readonly property real absRel: Math.abs(rel)
                    readonly property real slideScale: 1.0 - Math.min(1.0, absRel) * 0.10 // CAROUSEL.scale = 0.9
                    readonly property real slideDim: 1.0 - Math.min(1.0, absRel) * 0.50   // CAROUSEL.dim = 0.5

                    width: carousel.isVertical ? (viewport.width - 16) : carousel.slideExtent
                    height: carousel.isVertical ? carousel.slideExtent : (viewport.height - 12)
                    x: carousel.isVertical
                        ? (viewport.width - width) * 0.5
                        : (viewport.width - width) * 0.5 + rel * stepSpan
                    y: carousel.isVertical
                        ? (viewport.height - height) * 0.5 + rel * stepSpan
                        : (viewport.height - height) * 0.5
                    scale: slideScale
                    opacity: slideDim
                    z: Math.round(100 - absRel * 10)

                    Rectangle {
                        anchors.fill: parent
                        radius: 24
                        color: slideDelegate.modelData.color || "#3291FF"

                        Column {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 20
                            spacing: 4

                            Text {
                                visible: !!slideDelegate.modelData.badge
                                text: slideDelegate.modelData.badge || ""
                                color: Qt.rgba(1, 1, 1, 0.8)
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }
                            Text {
                                width: parent.width
                                text: slideDelegate.modelData.title || ("Slide " + (slideDelegate.index + 1))
                                color: "#ffffff"
                                font.pixelSize: 20
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                            }
                            Text {
                                visible: !!slideDelegate.modelData.subtitle
                                width: parent.width
                                text: slideDelegate.modelData.subtitle || ""
                                color: Qt.rgba(1, 1, 1, 0.82)
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        ShaderEffectSource {
            id: stripTex
            sourceItem: slideStrip
            live: true
            mipmap: true
            hideSource: (carousel.bend || carousel.fade) && carousel.visible
            visible: false
        }

        // HorizonX thick glass edge bend + progressive fade shader
        ShaderEffect {
            anchors.fill: parent
            visible: (carousel.bend || carousel.fade) && carousel.visible

            property variant uSource: stripTex
            property vector2d uWindow: carousel.isVertical
                ? Qt.vector2d(Math.max(1, viewport.height), Math.max(1, viewport.width))
                : Qt.vector2d(Math.max(1, viewport.width), Math.max(1, viewport.height))
            // Only the neighbouring slides pass behind the lens. On a narrow
            // viewport keep the whole active slide, including its caption, sharp.
            readonly property real margin: Math.max(0, (uWindow.x - carousel.slideExtent) * 0.5)
            property real uDepth: Math.min(carousel.slideExtent * 0.42, margin)
            property real uMeet: Math.min(carousel.slideExtent * 0.50, margin)
            property real uPush: Math.min(26, uDepth * 0.28)
            property real uReach: Math.min(34, uDepth * 0.5)
            property real uSwell: 0.095
            property real uSwellReach: Math.min(44, uDepth * 0.72)
            property real uBow: 0.31
            property real uSplit: 1.255
            property real uTurn: carousel.isVertical ? 1.0 : 0.0
            property real uBlur: carousel.fade ? 12.0 : 0.0
            property real uFadeOnly: carousel.bend ? 0.0 : 1.0

            fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_carousel_bend.frag.qsb"
        }

        MouseArea {
            id: dragArea
            anchors.fill: parent
            enabled: carousel.count > 1
            preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real startCoord: 0
            property real startPos: 0
            property bool moved: false

            onPressed: function(mouse) {
                carousel.forceActiveFocus()
                startCoord = carousel.isVertical ? mouse.y : mouse.x
                startPos = carousel._scrollPos
                moved = false
            }
            onPositionChanged: function(mouse) {
                if (!pressed) return
                var c = carousel.isVertical ? mouse.y : mouse.x
                var delta = startCoord - c
                if (!moved && Math.abs(delta) < 6) return
                moved = true
                var step = carousel.slideExtent + carousel.slideGap
                carousel._scrollPos = Math.max(-0.35, Math.min(carousel.count - 0.65, startPos + delta / step))
            }
            onReleased: function(mouse) {
                if (!moved) {
                    const c = carousel.isVertical ? mouse.y : mouse.x
                    const mid = (carousel.isVertical ? viewport.height : viewport.width) * 0.5
                    if (Math.abs(c - mid) > carousel.slideExtent * 0.45) {
                        if (c < mid) carousel.previous()
                        else carousel.next()
                    }
                } else {
                    const nearest = Math.max(0, Math.min(carousel.count - 1, Math.round(carousel._scrollPos)))
                    carousel.goTo(nearest)
                }
            }
            onCanceled: carousel._scrollPos = carousel.currentIndex
        }
    }

    // Horizontal bottom controls bar
    Row {
        id: controlsBar
        visible: !carousel.isVertical
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        GlassButton {
            size: "md"
            width: height
            text: carousel.playing ? "Ⅱ" : "▶"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.playing = !carousel.playing
        }

        // Indicator dots pill (active dot becomes a filling progress bar)
        Item {
            id: dotsPill
            width: dotsRow.implicitWidth + 24
            height: 40
            anchors.verticalCenter: parent.verticalCenter

            GlassLayer {
                anchors.fill: parent
                hostItem: dotsPill
                material: "clear"
                tint: 0.6
                swell: false
                pull: false
                button: false
                backdrop: carousel.backdrop
                backdropItem: carousel.backdropItem
            }

            Row {
                id: dotsRow
                anchors.centerIn: parent
                spacing: 6
                Repeater {
                    model: carousel.count
                    delegate: Rectangle {
                        id: dot
                        required property int index
                        readonly property bool isCur: index === carousel.currentIndex
                        width: isCur ? 24 : 8
                        height: 8
                        radius: 4
                        color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16)
                        Behavior on width {
                            enabled: !GlassTheme.reducedMotion
                            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                        }

                        Rectangle {
                            visible: parent.isCur
                            height: parent.height
                            radius: 4
                            width: carousel.playing ? Math.max(8, parent.width * carousel._playProgress) : parent.width
                            color: GlassTheme.textColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: carousel.goTo(dot.index)
                        }
                    }
                }
            }
        }

        GlassButton {
            size: "md"
            width: height
            text: "\u2039"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.previous()
        }
        GlassButton {
            size: "md"
            width: height
            text: "\u203A"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.next()
        }
    }

    // Vertical side controls column
    Column {
        id: navCol
        visible: carousel.isVertical
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        GlassButton {
            size: "sm"
            text: "\u2191"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.previous()
        }
        GlassButton {
            size: "sm"
            text: carousel.playing ? "\u275A\u275A" : "\u25B6"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.playing = !carousel.playing
        }
        GlassButton {
            size: "sm"
            text: "\u2193"
            backdrop: carousel.backdrop
            backdropItem: carousel.backdropItem
            onClicked: carousel.next()
        }
    }
}
