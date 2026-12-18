// Copyright (c) 2026 Hachimi2333 — MIT License
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlassDemo

Item {
    id: catalog
    readonly property int rowCount: tiles.count
    readonly property bool narrow: width < 790
    readonly property bool stacked: width < 540
    readonly property real pad: width < 600 ? 12 : 26
    readonly property int tileHeight: Math.max(342, Math.min(400, height * 0.52))

    function makeRows(query, singleColumn) {
        const term = query.trim().toLowerCase().replace(/\s/g, "")
        const groups = []
        let half = -1
        for (let i = 0; i < Showcase.entries.length; ++i) {
            const item = Showcase.entries[i]
            const tags = ["Glass" + item.type, item.name, item.cn].join(" ").toLowerCase().replace(/\s/g, "")
            if (!tags.includes(term)) continue
            if (singleColumn || ["Button", "Card", "Carousel"].includes(item.type)) {
                if (half >= 0) groups.push([half])
                half = -1
                groups.push([i])
            } else if (half < 0) {
                half = i
            } else {
                groups.push([half, i])
                half = -1
            }
        }
        if (half >= 0) groups.push([half])
        return groups
    }

    Item {
        id: heading
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: catalog.pad
        height: catalog.stacked ? 118 : 102
        Type {
            heading: true
            font.pixelSize: catalog.stacked ? 29 : 39
            font.letterSpacing: -0.9
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: catalog.stacked ? -23 : 0
            text: Showcase.tr("Components", "组件")
        }

        TextField {
            id: search
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: catalog.stacked ? 24 : 0
            width: catalog.stacked ? parent.width : Math.min(parent.width * 0.5, 288)
            height: 40
            leftPadding: 40
            rightPadding: 42
            padding: 0
            placeholderText: Showcase.tr("Find a component", "搜索组件")
            placeholderTextColor: Showcase.muted
            color: Showcase.ink
            font.pixelSize: 14
            selectByMouse: true
            text: Showcase.query
            onTextEdited: {
                Showcase.query = text
                tiles.positionViewAtBeginning()
            }
            onAccepted: if (tiles.count > 0) catalog.visit(tiles.model[0][0])
            Keys.onEscapePressed: {
                Showcase.query = ""
                tiles.forceActiveFocus()
            }
            background: Rectangle {
                radius: height / 2
                color: Showcase.panel
                border.color: search.activeFocus ? Showcase.muted : Showcase.line
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    name: "search"
                    color: Showcase.muted
                }
                Type {
                    visible: search.text.length === 0 && !search.activeFocus
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Ctrl K"
                    font.pixelSize: 12
                    color: Showcase.muted
                }
                ChromeButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    height: 32
                    width: 32
                    visible: search.text.length > 0
                    glyph: "close"
                    iconSize: 16
                    hint: Showcase.tr("Clear search", "清空搜索")
                    onClicked: {
                        Showcase.query = ""
                        tiles.positionViewAtBeginning()
                        search.forceActiveFocus()
                    }
                }
            }
        }
    }
    function visit(index) {
        Showcase.scrollPosition = Math.max(0, tiles.contentY - tiles.originY)
        Showcase.openExample(index)
    }
    Connections {
        target: Showcase
        function onFocusSearch() { search.forceActiveFocus(); search.selectAll() }
    }
    ListView {
        id: tiles
        objectName: "catalogRows"
        anchors.top: heading.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: catalog.pad
        anchors.rightMargin: catalog.pad
        clip: true
        spacing: 12
        bottomMargin: catalog.pad
        cacheBuffer: 70
        boundsBehavior: Flickable.StopAtBounds
        focus: true
        model: catalog.makeRows(Showcase.query, catalog.narrow)
        ScrollBar.vertical: ScrollBar { width: 8 }
        Component.onCompleted: {
            forceLayout()
            contentY = originY + Math.min(Showcase.scrollPosition, Math.max(0, contentHeight - height + bottomMargin))
        }

        delegate: Row {
            id: pair
            required property var modelData
            width: tiles.width
            height: catalog.tileHeight
            spacing: 12

            Repeater {
                model: pair.modelData
                delegate: Rectangle {
                    id: tile
                    required property int modelData
                    readonly property var entry: Showcase.entries[modelData]
                    width: (pair.width + pair.spacing) / pair.modelData.length - pair.spacing
                    height: pair.height
                    radius: 28
                    color: Showcase.stage
                    Example {
                        anchors.top: parent.top
                        anchors.bottom: more.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.topMargin: 12
                        entry: tile.entry
                    }
                    AbstractButton {
                        id: more
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 88
                        hoverEnabled: true
                        text: Showcase.title(tile.entry)
                        Accessible.name: text
                        onClicked: catalog.visit(tile.modelData)
                        background: Rectangle {
                            radius: 25
                            border.color: more.visualFocus ? Showcase.ink : "transparent"
                            color: "transparent"
                        }
                        contentItem: Item {
                            Column {
                                anchors.left: parent.left
                                anchors.right: arrow.left
                                anchors.leftMargin: 24
                                anchors.rightMargin: 15
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: -5
                                spacing: 3
                                Type {
                                    text: more.text
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 19
                                }
                                Type {
                                    width: parent.width
                                    text: Showcase.hint(tile.entry)
                                    font.pixelSize: 14
                                    color: Showcase.muted
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }
                            }
                            Rectangle {
                                id: arrow
                                anchors.right: parent.right
                                anchors.rightMargin: 22
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: -5
                                width: 36
                                height: 36
                                radius: 18
                                color: more.hovered ? Showcase.line : Showcase.hover
                                Glyph {
                                    anchors.centerIn: parent
                                    anchors.horizontalCenterOffset: more.hovered ? 2 : 0
                                    width: 16
                                    name: "right"
                                }
                            }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }
                }
            }
        }
    }
    Type {
        visible: !tiles.count
        anchors.centerIn: parent
        color: Showcase.muted
        font.pixelSize: 16
        text: Showcase.tr("No matching components", "没有匹配的组件")
    }
}
