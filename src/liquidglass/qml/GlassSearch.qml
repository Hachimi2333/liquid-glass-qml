// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-search.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: search

    // layers: [{ value: "apps", label: "Apps", icon: "◈", items: [{ value, label, description, keywords }] }]
    property var layers: []
    property string placeholder: "Search apps, files, people..."
    property int layersAfter: 2000 // ms idle under focus/hover before layers bud off
    property string activeLayer: ""
    property int limit: 50
    property alias query: searchInput.text
    property string emptyText: "No results found"
    property bool arrive: false
    property Item backdrop: null
    property Item backdropItem: null

    signal actionTriggered(var item, var layer)

    property bool _budded: false
    property bool _hovered: false
    property int _highlightedIndex: 0
    property bool _keyboardHighlight: false
    property real _marqueeOffset: 0.0

    readonly property int fieldHeight: 44
    readonly property int maxDroplets: {
        var count = Math.min(4, layers.length, Math.floor((width - 110) / 40))
        return count > 1 ? count : 0
    }
    readonly property var chosen: layers.find(layer => layer.value === activeLayer) || null
    readonly property bool hasResults: query.trim().length > 0 || chosen !== null
    readonly property bool showingDroplets: _budded && !hasResults && maxDroplets > 0

    // Keep the order of equal matches, even when only the first page is shown.
    function fold(text) {
        return String(text || "").normalize("NFKD").replace(/[\u0300-\u036f]/g, "").replace(/ı/g, "i").toLowerCase()
    }

    function rank(item, typed) {
        if (!typed) return 1
        var label = fold(item.label)
        if (label.startsWith(typed)) return 5
        if (label.split(/[\s\-_./]+/).some(word => word.startsWith(typed))) return 4
        if (label.includes(typed)) return 3
        var keywords = Array.isArray(item.keywords) ? item.keywords : [item.keywords]
        if (keywords.some(word => fold(word).includes(typed))) return 2
        return fold(item.description).includes(typed) ? 1 : 0
    }

    readonly property var matches: {
        var list = [], chips = []
        if (hasResults) {
            const typed = fold(query.trim())
            for (let li = 0; li < layers.length; ++li) {
                const lay = layers[li]
                if (chosen && lay.value !== chosen.value) continue
                const items = lay.items || []
                const before = list.length
                for (let ii = 0; ii < items.length; ++ii) {
                    const score = rank(items[ii], typed)
                    if (score > 0) list.push({ item: items[ii], layer: lay, score: score, order: list.length })
                }
                if (!chosen && list.length > before) chips.push(lay)
            }
            list.sort((a, b) => b.score - a.score || a.order - b.order)
        }
        return { rows: list.slice(0, Math.max(1, limit)), chips: chips }
    }
    readonly property var filteredResults: matches.rows
    readonly property string completion: {
        if (!query || query.length >= 32 || !filteredResults.length) return ""
        var label = filteredResults[0].item.label || ""
        return fold(label.slice(0, query.length)) === fold(query) ? label.slice(query.length) : ""
    }
    readonly property int chipHeight: matches.chips.length ? 30 : 0
    readonly property real expandedHeight: hasResults
        ? fieldHeight + 16 + Math.min(240, chipHeight + Math.max(44, filteredResults.length * 46 - 2))
        : fieldHeight

    function selectResult(entry) {
        var original = query
        actionTriggered(entry.item, entry.layer)
        if (query === original) query = ""
    }

    implicitWidth: 340
    implicitHeight: expandedHeight

    Behavior on implicitHeight {
        enabled: !GlassTheme.reducedMotion
        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
    }

    function computeBudSpecs() {
        var specs = []
        var count = maxDroplets
        var r = 17
        var gap = 6
        var step = r * 2 + gap
        for (let i = 0; i < count; ++i) {
            const cx = (search.width * 0.5) - (count - 1 - i) * step - r - 4
            specs.push({ x: cx, y: -(search.height - search.fieldHeight) * 0.5, r: r })
        }
        return specs
    }

    Timer {
        id: budTimer
        interval: Math.max(0, search.layersAfter)
        repeat: false
        onTriggered: {
            if ((searchInput.activeFocus || search._hovered) && !searchInput.inputMethodComposing
                    && !search.hasResults && search.maxDroplets > 0) {
                search._budded = true
            }
        }
    }

    function resetBudTimer() {
        budTimer.stop()
        if (!hasResults && maxDroplets > 0 && !searchInput.inputMethodComposing && (searchInput.activeFocus || _hovered)) {
            budTimer.restart()
        } else {
            _budded = false
        }
    }

    onFilteredResultsChanged: {
        _keyboardHighlight = true
        _highlightedIndex = 0
    }
    onChosenChanged: resetBudTimer()
    onMaxDropletsChanged: resetBudTimer()

    Component.onCompleted: {
        if (arrive && !GlassTheme.reducedMotion) {
            arriveAnim.restart()
        }
    }

    ParallelAnimation {
        id: arriveAnim
        NumberAnimation { target: search; property: "scale"; from: 1.08; to: 1.0; duration: 320; easing.type: Easing.OutCubic }
        NumberAnimation { target: search; property: "opacity"; from: 0.0; to: 1.0; duration: 260; easing.type: Easing.OutCubic }
    }

    // Marquee placeholder when field is narrowed by budding droplets
    FrameAnimation {
        id: marquee
        onRunningChanged: if (!running) search._marqueeOffset = 0
        running: search.visible && search.showingDroplets && phText.implicitWidth > phText.parent.width && !GlassTheme.reducedMotion
        onTriggered: {
            search._marqueeOffset = (search._marqueeOffset + frameTime * 28.0) % (phText.implicitWidth + 32)
        }
    }

    GlassLayer {
        id: glassLayer
        anchors.fill: parent
        hostItem: search
        material: "clear"
        tint: 0.74
        blur: 3.5
        restHeight: search.fieldHeight
        swell: false
        pull: false
        button: false
        cornerRadius: 22
        droplet: search.showingDroplets ? "apart" : "merged"
        budSpecs: search.computeBudSpecs()
        backdrop: search.backdrop
        backdropItem: search.backdropItem
        hovered: search._hovered
        optics: ({
            outlineColor: "#000000",
            outlineAlpha: 0.13,
            outlineWidth: 0.85,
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

    readonly property color fgColor: glassLayer.tone === "dark" ? "#ffffff" : "#18181b"
    readonly property color mutedFg: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.52)

    HoverHandler {
        onPointChanged: search._keyboardHighlight = false
        onHoveredChanged: {
            search._hovered = hovered
            search.resetBudTimer()
        }
    }

    // Search header bar
    Item {
        id: barRow
        width: search.width
        height: search.fieldHeight
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onPressed: searchInput.forceActiveFocus(Qt.MouseFocusReason)
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: search.showingDroplets ? (search.maxDroplets * 40 + 18) : 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Behavior on anchors.rightMargin {
                enabled: !GlassTheme.reducedMotion
                NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\u2315" // ⌕
                color: search.mutedFg
                font.pixelSize: 16
            }

            // Active layer chip inside input
            Rectangle {
                id: layerTag
                visible: !!search.chosen
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(parent.width * 0.52, tagText.implicitWidth + 31))
                height: 24
                radius: 12
                color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)

                Text {
                    id: tagText
                    anchors.verticalCenter: parent.verticalCenter
                    x: 7
                    width: Math.max(0, parent.width - 31)
                    elide: Text.ElideRight
                    text: search.chosen ? search.chosen.label : ""
                    color: search.fgColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    anchors.verticalCenter: parent.verticalCenter
                    text: "×"
                    color: search.fgColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        search.activeLayer = ""
                        searchInput.forceActiveFocus(Qt.MouseFocusReason)
                    }
                }
            }

            Item {
                width: Math.max(40, parent.width - 28 - (layerTag.visible ? layerTag.width + 8 : 0))
                height: search.fieldHeight
                clip: true

                Text {
                    id: phText
                    visible: search.query.length === 0 && !searchInput.inputMethodComposing
                    anchors.verticalCenter: parent.verticalCenter
                    x: search.showingDroplets && implicitWidth > parent.width ? -search._marqueeOffset : 0
                    text: search.placeholder
                    color: search.mutedFg
                    font.pixelSize: 14
                }

                Text {
                    visible: marquee.running && phText.visible
                    x: phText.x + phText.implicitWidth + 32
                    anchors.verticalCenter: parent.verticalCenter
                    text: phText.text
                    font: phText.font
                    color: phText.color
                }

                Text {
                    visible: searchInput.activeFocus && !searchInput.inputMethodComposing
                             && !searchInput.selectedText && searchInput.cursorPosition === search.query.length
                    x: searchInput.cursorRectangle.x
                    anchors.verticalCenter: parent.verticalCenter
                    text: search.completion
                    font: searchInput.font
                    color: search.mutedFg
                }

                TextInput {
                    id: searchInput
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    activeFocusOnTab: true
                    selectByMouse: true
                    Accessible.name: search.placeholder
                    color: search.fgColor
                    font.pixelSize: 14
                    selectionColor: GlassTheme.accentColor
                    selectedTextColor: "#ffffff"
                    onActiveFocusChanged: search.resetBudTimer()
                    onTextChanged: search.resetBudTimer()
                    onInputMethodComposingChanged: search.resetBudTimer()
                    Keys.onPressed: function(event) {
                        if (inputMethodComposing) return
                        if (search.completion && ((event.key === Qt.Key_Tab && !event.modifiers)
                                || (event.key === Qt.Key_Right && cursorPosition === text.length && !selectedText))) {
                            search.query = search.filteredResults[0].item.label
                            cursorPosition = text.length
                            event.accepted = true
                        } else if (event.key === Qt.Key_Backspace && !search.query && search.chosen) {
                            search.activeLayer = ""
                            event.accepted = true
                        } else if (event.key === Qt.Key_Escape && (search.query || search.chosen)) {
                            if (search.query) search.query = ""
                            else search.activeLayer = ""
                            event.accepted = true
                        } else if (event.key === Qt.Key_Down && search.filteredResults.length > 0) {
                            search._keyboardHighlight = true
                            search._highlightedIndex = Math.min(search.filteredResults.length - 1, search._highlightedIndex + 1)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Up && search.filteredResults.length > 0) {
                            search._keyboardHighlight = true
                            search._highlightedIndex = Math.max(0, search._highlightedIndex - 1)
                            event.accepted = true
                        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && search.filteredResults.length > 0) {
                            const entry = search.filteredResults[search._highlightedIndex]
                            if (entry) search.selectResult(entry)
                            event.accepted = true
                        }
                    }
                }
            }
        }

        // Budding layer droplets riding with C++ budStates
        Repeater {
            model: search.maxDroplets
            delegate: Item {
                id: budItem
                required property int index
                readonly property var lay: search.layers[index]
                readonly property var st: (index < glassLayer.budStates.length) ? glassLayer.budStates[index] : ({ dx: 0, size: 1, out: 0 })
                readonly property real restX: search.width - (search.maxDroplets - index) * 40 + 4

                x: restX + (st.dx || 0)
                y: 5
                width: 34
                height: 34
                scale: st.size || 0.35
                opacity: st.out || 0.0
                visible: opacity > 0.02

                Text {
                    anchors.centerIn: parent
                    text: budItem.lay ? (budItem.lay.icon || budItem.lay.label.charAt(0)) : ""
                    color: search.fgColor
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: budItem.opacity > 0.5
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        search.activeLayer = budItem.lay.value
                        search._budded = false
                        searchInput.forceActiveFocus()
                    }
                }
            }
        }
    }

    // Results list
    Item {
        visible: search.hasResults
        anchors.top: barRow.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        clip: true

        Flickable {
            id: chipStrip
            width: parent.width
            height: 26
            visible: search.chipHeight > 0
            contentWidth: chips.width
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.HorizontalFlick
            clip: true
            Row {
                id: chips
                spacing: 6
                Repeater {
                    model: search.matches.chips
                    delegate: Rectangle {
                        id: chip
                        required property var modelData
                        width: Math.min(chipStrip.width, chipLbl.implicitWidth + 16)
                        height: 24
                        radius: 12
                        color: chipMouse.containsMouse
                            ? (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10))
                            : (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05))
                        Text {
                            id: chipLbl
                            anchors.centerIn: parent
                            width: Math.max(0, parent.width - 16)
                            elide: Text.ElideRight
                            text: (chip.modelData.icon ? chip.modelData.icon + " " : "") + chip.modelData.label
                            color: search.fgColor
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: chipMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                search.activeLayer = chip.modelData.value
                                searchInput.forceActiveFocus(Qt.MouseFocusReason)
                            }
                        }
                    }
                }
            }
        }

        Text {
            visible: !search.filteredResults.length
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: search.emptyText
            color: search.mutedFg
            font.pixelSize: 13
        }

        ListView {
            visible: search.filteredResults.length > 0
            y: search.chipHeight
            width: parent.width
            height: Math.max(0, parent.height - y)
            model: search.filteredResults
            currentIndex: search._highlightedIndex
            highlightMoveDuration: GlassTheme.reducedMotion ? 0 : 150
            clip: true
            spacing: 2
            delegate: Item {
                id: resultRow
                required property var modelData
                required property int index
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.item.label
                Accessible.selected: index === search._highlightedIndex
                Accessible.onPressAction: search.selectResult(modelData)
                width: ListView.view.width
                height: 44

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: resultRow.index === search._highlightedIndex
                        ? (GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.07))
                        : "transparent"
                }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignHCenter
                        width: 16
                        text: resultRow.modelData.item.icon || resultRow.modelData.layer.icon || "\u2022"
                        color: search.fgColor
                        font.pixelSize: 15
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - 26 - (resultLayer.visible ? resultLayer.width + 10 : 0))
                        Text {
                            text: resultRow.modelData.item.label
                            color: search.fgColor
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            width: parent.width
                        }
                        Text {
                            visible: !!resultRow.modelData.item.description
                            text: resultRow.modelData.item.description || ""
                            color: search.mutedFg
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            width: parent.width
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        id: resultLayer
                        visible: !search.chosen
                        width: Math.min(implicitWidth, Math.max(0, parent.width * 0.3))
                        elide: Text.ElideRight
                        text: resultRow.modelData.layer.label
                        color: search.mutedFg
                        font.pixelSize: 11
                    }
                }

                MouseArea {
                    id: resMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: if (!search._keyboardHighlight) search._highlightedIndex = resultRow.index
                    onPositionChanged: if (containsMouse && !search._keyboardHighlight) search._highlightedIndex = resultRow.index
                    onClicked: search.selectResult(resultRow.modelData)
                }
            }
        }
    }
}
