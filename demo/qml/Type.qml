// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import LiquidGlassDemo

Text {
    property bool heading: false
    font.family: heading ? Showcase.display : Showcase.body
    font.weight: heading ? Font.Bold : Font.Normal
    font.pixelSize: 14
    color: Showcase.ink
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    renderType: Text.QtRendering
}
