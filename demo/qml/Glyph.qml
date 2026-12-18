// Copyright (c) 2026 Hachimi2333 — MIT License
import QtQuick
import QtQuick.Shapes
import LiquidGlassDemo

Item {
    id: icon
    property string name
    property color color: Showcase.ink
    property real stroke: 1.75
    implicitWidth: 18
    implicitHeight: width

    function pathFor(key) {
        switch (key) {
        case "moon": return "M20.9 14.1A9.1 9.1 0 0 1 9.9 3.1A9.1 9.1 0 1 0 20.9 14.1Z"
        case "sun": return "M12 2V4M12 20V22M2 12H4M20 12H22M4.9 4.9L6.4 6.4M17.6 17.6L19.1 19.1M4.9 19.1L6.4 17.6M17.6 6.4L19.1 4.9M17 12A5 5 0 1 1 7 12A5 5 0 1 1 17 12Z"
        case "tempo": return "M3.4 18A9.5 9.5 0 1 1 20.6 18M12 14L17 9M13.5 14A1.5 1.5 0 1 1 10.5 14A1.5 1.5 0 1 1 13.5 14Z"
        case "language": return "M3 5H14M8.5 2V5M12 5C11.7 10 8 14 3 16M5 9C5.7 11 8 13 11 14M12 21L16.5 10L21 21M13.5 17.4H19.5"
        case "search": return "M18 10.5A7.5 7.5 0 1 1 3 10.5A7.5 7.5 0 1 1 18 10.5ZM16 16L21 21"
        case "right": return "M9 5L16 12L9 19"
        case "left": return "M15 5L8 12L15 19"
        case "back": return "M20 12H4M11 5L4 12L11 19"
        case "next": return "M4 12H20M13 5L20 12L13 19"
        case "close": return "M6 6L18 18M6 18L18 6"
        case "check": return "M4.5 12L9.5 17L19.5 7"
        case "reset": return "M3 4V10H9M3 10A9 9 0 1 1 4 16"
        case "play": return "M7 4L20 12L7 20Z"
        case "pause": return "M7 5V19M17 5V19"
        case "home": return "M3 9L12 2L21 9V20H15V13H9V20H3Z"
        case "catalog": return "M3 3H10V10H3ZM14 3H21V10H14ZM3 14H10V21H3ZM14 14H21V21H14Z"
        case "lab": return "M3 7H6M12 7H21M3 17H13M19 17H21M12 7A3 3 0 1 1 6 7A3 3 0 1 1 12 7ZM19 17A3 3 0 1 1 13 17A3 3 0 1 1 19 17Z"
        case "cloud": return "M7 19H17A4.8 4.8 0 0 0 18 9.5A6.5 6.5 0 0 0 5.3 10A4.6 4.6 0 0 0 7 19Z"
        case "copy": return "M9 9H20V21H9ZM15 6V3H4V15H6"
        default: return ""
        }
    }

    Shape {
        width: 24
        height: 24
        scale: icon.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: icon.color
            strokeWidth: icon.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: icon.pathFor(icon.name) }
        }
    }
}
