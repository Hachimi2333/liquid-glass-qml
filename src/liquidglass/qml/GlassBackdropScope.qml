// Copyright (c) 2026 Hachimi2333 — MIT License
// Shared GPU backdrop capture container providing automatic Glass.backdrop inheritance.

import QtQuick
import LiquidGlass

Item {
    id: scope

    default property alias foregroundData: foregroundContainer.data
    property alias backgroundData: backgroundContainer.data

    property color surfaceColor: GlassTheme.surfaceColor
    property bool live: true
    property string cohesionGroup: ""

    readonly property alias backdropSource: backdropCapture
    readonly property alias backdropItem: backgroundContainer

    Item {
        id: backgroundContainer
        anchors.fill: parent
    }

    ShaderEffectSource {
        id: backdropCapture
        anchors.fill: parent
        sourceItem: backgroundContainer
        live: scope.live
        mipmap: true
        hideSource: false
        visible: false
    }

    Item {
        id: foregroundContainer
        anchors.fill: parent
        Glass.backdrop: backdropCapture
        Glass.backdropItem: backgroundContainer
        Glass.surfaceColor: scope.surfaceColor
        Glass.cohesionGroup: scope.cohesionGroup
    }

    function scheduleBackdropUpdate() {
        backdropCapture.scheduleUpdate()
    }
}
