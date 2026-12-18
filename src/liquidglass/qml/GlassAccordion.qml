// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-accordion.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import LiquidGlass

Item {
    id: acc

    // items: [{ value: "id", title: "...", content: "..." }]
    property var items: []
    property var openValues: []
    property string variant: "pills" // "pills" | "tiles"
    property bool multiple: false
    property bool collapsible: true
    property bool bounce: true
    property bool showControls: true // Up, Down, Close pills when variant === "pills"
    property int tempo: -1
    property real tint: 0.6
    property real blur: 10.25
    property Item backdrop: null
    property Item backdropItem: null

    signal openValuesChangedByUser(var values)

    readonly property bool isQuick: (tempo >= 0 ? tempo : acc.Glass.effectiveTempo) === GlassTheme.Quick
    readonly property int openIndex: {
        if (openValues.length === 0) return -1
        for (let i = 0; i < items.length; ++i) {
            if (items[i].value === openValues[0]) return i
        }
        return -1
    }

    function isItemOpen(val) {
        for (let i = 0; i < openValues.length; ++i) {
            if (openValues[i] === val) return true
        }
        return false
    }

    function toggleItem(val) {
        var openNow = isItemOpen(val)
        var next = []
        if (openNow) {
            if (!collapsible && openValues.length <= 1) return
            for (let i = 0; i < openValues.length; ++i) {
                if (openValues[i] !== val) next.push(openValues[i])
            }
        } else {
            if (multiple) {
                next = openValues.slice()
                next.push(val)
            } else {
                next = [val]
            }
        }
        openValues = next
        openValuesChangedByUser(next)
    }

    function stepOpen(delta) {
        if (items.length === 0) return
        var idx = openIndex < 0 ? 0 : (openIndex + delta + items.length) % items.length
        openValues = [items[idx].value]
        openValuesChangedByUser(openValues)
    }

    implicitWidth: variant === "pills" ? 360 : 340
    implicitHeight: mainRow.implicitHeight

    Row {
        id: mainRow
        width: acc.width
        spacing: 12

        // Optional Up / Down / Close control stack in pills mode
        Column {
            id: controlStack
            visible: acc.variant === "pills" && acc.showControls && acc.openIndex >= 0
            spacing: 8
            anchors.verticalCenter: parent.verticalCenter

            GlassButton {
                size: "sm"
                text: "\u2191"
                backdrop: acc.backdrop
                backdropItem: acc.backdropItem
                onClicked: acc.stepOpen(-1)
            }
            GlassButton {
                size: "sm"
                text: "\u2193"
                backdrop: acc.backdrop
                backdropItem: acc.backdropItem
                onClicked: acc.stepOpen(1)
            }
            GlassButton {
                size: "sm"
                text: "\u2715"
                visible: acc.collapsible
                backdrop: acc.backdrop
                backdropItem: acc.backdropItem
                onClicked: {
                    acc.openValues = []
                    acc.openValuesChangedByUser([])
                }
            }
        }

        Column {
            id: listCol
            width: Math.max(0, acc.width - (controlStack.visible ? controlStack.width + mainRow.spacing : 0))
            spacing: acc.variant === "pills" ? 8 : 0

            Repeater {
                model: acc.items
                delegate: Item {
                    id: tileItem
                    required property var modelData
                    required property int index
                    readonly property bool isOpen: acc.isItemOpen(modelData.value)
                    readonly property real openGap: (acc.variant === "tiles" && isOpen) ? 10 : 0
                    readonly property bool isFirst: index === 0
                    readonly property bool isLast: index === acc.items.length - 1
                    readonly property bool prevOpen: index > 0 && acc.isItemOpen(acc.items[index - 1].value)
                    readonly property bool nextOpen: index < acc.items.length - 1 && acc.isItemOpen(acc.items[index + 1].value)

                    readonly property real targetW: acc.variant === "pills"
                        ? (isOpen ? listCol.width : Math.min(listCol.width, headerText.implicitWidth + 44))
                        : listCol.width
                    readonly property real targetH: (acc.variant === "pills" ? 42 : 48) + (isOpen ? contentText.implicitHeight + 24 : 0)

                    width: targetW
                    height: targetH + openGap * (isFirst || isLast ? 1 : 2)

                    Behavior on width {
                        enabled: !GlassTheme.reducedMotion
                        NumberAnimation {
                            duration: acc.isQuick ? (tileItem.isOpen ? 300 : 250) : 450
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: [0.645, 0.045, 0.355, 1.0, 1.0, 1.0]
                        }
                    }

                    Behavior on height {
                        enabled: !GlassTheme.reducedMotion
                        SpringAnimation {
                            spring: acc.isQuick ? 5.5 : 3.2
                            damping: acc.bounce ? (acc.isQuick ? 0.38 : 0.28) : 0.95
                        }
                    }

                    Item {
                        id: cardBox
                        y: (acc.variant === "tiles" && tileItem.isOpen && !tileItem.isFirst) ? 10 : 0
                        width: tileItem.width
                        height: tileItem.height - (acc.variant === "tiles" && tileItem.isOpen ? (tileItem.isFirst || tileItem.isLast ? 10 : 20) : 0)

                        readonly property real topR: acc.variant === "pills"
                            ? (tileItem.isOpen ? 24 : 21)
                            : ((tileItem.isFirst || tileItem.isOpen || tileItem.prevOpen) ? 18 : 2)
                        readonly property real botR: acc.variant === "pills"
                            ? (tileItem.isOpen ? 24 : 21)
                            : ((tileItem.isLast || tileItem.isOpen || tileItem.nextOpen) ? 18 : 2)

                        GlassLayer {
                            id: tileGlass
                            anchors.fill: parent
                            hostItem: cardBox
                            material: "clear"
                            tint: acc.tint
                            blur: acc.blur
                            swell: false
                            pull: false
                            button: false
                            corners: [cardBox.topR, cardBox.topR, cardBox.botR, cardBox.botR]
                            cornerRadius: 21
                            backdrop: acc.backdrop
                            backdropItem: acc.backdropItem
                            optics: ({
                                bendMode: "radial",
                                borderColor: GlassTheme.darkMode ? "#ffffff" : "#000000",
                                borderAlpha: GlassTheme.darkMode ? 0.79 : 0.08,
                                borderWidth: 0.3,
                                frostMix: 0.89,
                                frostEdge: 1.15,
                                saturation: 1.5,
                                bendDepth: 0.7,
                                bendCurve: 12.0,
                                shadow: 0.0,
                                dark: { tintColor: "#000000", borderColor: "#ffffff", borderAlpha: 0.79 }
                            })
                        }

                        // Subtle divider in tiles mode between closed adjacent tiles
                        Rectangle {
                            visible: acc.variant === "tiles" && !tileItem.isLast && !tileItem.isOpen && !tileItem.nextOpen
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            height: 1
                            color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.07)
                        }

                        Item {
                            id: triggerArea
                            width: parent.width
                            height: acc.variant === "pills" ? 42 : 48
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: headerText.text
                            Accessible.checkable: true
                            Accessible.checked: tileItem.isOpen
                            Accessible.onPressAction: activate()
                            function activate() {
                                if (!enabled) return
                                acc.toggleItem(tileItem.modelData.value)
                                tileGlass.choiceLight(width * 0.5, height * 0.5, false, false)
                            }
                            Keys.onSpacePressed: activate()
                            Keys.onReturnPressed: activate()
                            Keys.onEnterPressed: activate()

                            Text {
                                id: headerText
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                anchors.right: chevronTxt.visible ? chevronTxt.left : parent.right
                                anchors.rightMargin: chevronTxt.visible ? 8 : 18
                                text: tileItem.modelData.title || ""
                                color: GlassTheme.textColor
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            Text {
                                id: chevronTxt
                                visible: acc.variant === "tiles"
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                anchors.rightMargin: 18
                                text: "+"
                                color: GlassTheme.textMutedColor
                                font.pixelSize: 18
                                rotation: tileItem.isOpen ? 45 : 0
                                Behavior on rotation {
                                    enabled: !GlassTheme.reducedMotion
                                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    triggerArea.forceActiveFocus(Qt.MouseFocusReason)
                                    triggerArea.activate()
                                }
                            }
                        }

                        Item {
                            anchors.top: triggerArea.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            clip: true

                            Text {
                                id: contentText
                                x: 18
                                width: Math.max(1, listCol.width - 36)
                                y: tileItem.isOpen ? 2 : 14
                                text: tileItem.modelData.content || ""
                                color: GlassTheme.textMutedColor
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                                opacity: tileItem.isOpen ? 1.0 : 0.0

                                property real blurAmt: tileItem.isOpen ? 0.0 : 0.45
                                layer.enabled: opacity > 0.01 && blurAmt > 0.01
                                layer.effect: MultiEffect {
                                    blurEnabled: true
                                    blur: contentText.blurAmt
                                    blurMax: 12
                                }

                                Behavior on opacity {
                                    enabled: !GlassTheme.reducedMotion
                                    NumberAnimation { duration: acc.isQuick ? 200 : 320; easing.type: Easing.OutCubic }
                                }
                                Behavior on y {
                                    enabled: !GlassTheme.reducedMotion
                                    NumberAnimation { duration: acc.isQuick ? 200 : 320; easing.type: Easing.OutCubic }
                                }
                                Behavior on blurAmt {
                                    enabled: !GlassTheme.reducedMotion
                                    NumberAnimation { duration: acc.isQuick ? 200 : 320; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
