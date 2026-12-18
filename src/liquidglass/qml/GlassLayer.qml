// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-layer.tsx (MIT — https://github.com/bilalgursen/liquid-glass)

import QtQuick
import LiquidGlass

Item {
    id: glassRoot

    // Host & material config
    property Item hostItem: parent
    property string material: "clear" // "clear" | "tinted"
    property real tint: 0.6
    property color tintColor: "transparent"
    property real blur: 0.0
    property real cornerRadius: -1 // < 0 means pill (min(w, h) / 2)
    property var corners: null     // optional [tl, tr, br, bl]
    property bool swell: true
    property bool pull: true
    property bool button: true
    property bool live: false
    property real restHeight: 0
    property string droplet: "none" // "none" | "apart" | "merged"
    property var budSpecs: []
    property var optics: ({})
    property Item frontItem: null
    property bool refractFront: false
    property vector4d frontRect: Qt.vector4d(0, 0, 1, 1)
    property Item backdrop: null
    property Item backdropItem: null
    property string cohesionGroup: ""

    // Blob support (used by GlassPopup stretching neck)
    property bool blobEnabled: false
    property vector4d blobRect: Qt.vector4d(0, 0, 0, 0)
    property real blobRadius: 24
    property real blobSoftness: 0
    property vector2d blobNeck: Qt.vector2d(0, 0)
    property vector2d blobFade: Qt.vector2d(0, 0.5)
    property vector4d blobMaterial: Qt.vector4d(0, 0, 1.6, 0.35)
    property vector4d blobLine: Qt.vector4d(0, 0, 0, 1)
    property color blobColor: "white"
    property real blobSaturation: 1.0

    // Custom glow override
    property bool useCustomGlow: false
    property vector4d customGlow: Qt.vector4d(0, 0, 1, 0)
    property vector2d customGlowHalo: Qt.vector2d(0, 0)
    property real customGlowBlob: 1.0

    // Interaction state inputs (can be driven by host MouseArea/TapHandler)
    property bool hovered: false
    property bool pressed: false

    // Outputs
    readonly property string tone: {
        var lum = GlassTheme.luminance(effectiveTintColor)
        return lum > 0.5 ? "light" : "dark"
    }
    readonly property bool isDarkGlass: tone === "dark"
    readonly property real bendScaleX: ctrl.bendScaleX
    readonly property real bendScaleY: ctrl.bendScaleY
    readonly property var budStates: ctrl.budStates
    readonly property alias controller: ctrl

    readonly property Item resolvedBackdrop: glassRoot.backdrop ? glassRoot.backdrop : glassRoot.Glass.effectiveBackdrop
    readonly property Item resolvedBackdropItem: {
        if (glassRoot.backdropItem) return glassRoot.backdropItem
        if (!glassRoot.backdrop && glassRoot.Glass.effectiveBackdropItem) return glassRoot.Glass.effectiveBackdropItem
        if (resolvedBackdrop instanceof ShaderEffectSource)
            return (resolvedBackdrop as ShaderEffectSource).sourceItem
        return resolvedBackdrop
    }
    // ShaderEffect accepts texture providers only. A plain Item supplied as
    // backdrop needs its own capture. Scopes continue to share a single texture.
    readonly property Item backdropTexture: {
        const source = resolvedBackdrop
        if (!source) return null
        const capture = source instanceof ShaderEffectSource
        const contents = capture ? (source as ShaderEffectSource).sourceItem : source
        if (!contents) return null
        if (glassRoot.Window.window && source.Window.window && source.Window.window !== glassRoot.Window.window)
            return null
        // A texture containing this lens would create a recursive render pass.
        for (let p = glassRoot; p; p = p.parent)
            if (p === contents) return null
        return capture || source.layer.enabled ? source : itemCapture
    }
    readonly property color resolvedSurfaceColor: glassRoot.Glass.effectiveSurfaceColor
    readonly property string resolvedCohesionGroup: glassRoot.cohesionGroup !== "" ? glassRoot.cohesionGroup : glassRoot.Glass.effectiveCohesionGroup

    readonly property color effectiveTintColor: {
        var o = glassRoot.optics || ({})
        var surfLum = GlassTheme.luminance(resolvedSurfaceColor)
        var pageDark = surfLum <= 0.5
        if (glassRoot.material !== "clear") {
            return glassRoot.tintColor.a > 0 ? glassRoot.tintColor : resolvedSurfaceColor
        }
        if (glassRoot.tintColor.a > 0) return glassRoot.tintColor
        if (o.tintColor !== undefined) return Qt.color(o.tintColor)
        if (pageDark && o.dark && o.dark.tintColor !== undefined) return Qt.color(o.dark.tintColor)
        return pageDark ? Qt.rgba(0, 0, 0, 1) : Qt.rgba(1, 1, 1, 1)
    }

    readonly property real effectiveTintAmount: {
        var o = glassRoot.optics || ({})
        var surfLum = GlassTheme.luminance(resolvedSurfaceColor)
        var pageDark = surfLum <= 0.5
        if (pageDark && o.dark && o.dark.tint !== undefined && glassRoot.tintColor.a === 0 && o.tintColor === undefined) {
            return o.dark.tint
        }
        return glassRoot.tint
    }

    readonly property var resolvedLineOptics: {
        var o = glassRoot.optics || ({})
        if (!isDarkGlass || !o.dark) return o
        var merged = Object.assign({}, o, o.dark)
        return merged
    }

    function optNum(key, fallback) {
        var o = glassRoot.optics
        if (o && o[key] !== undefined && o[key] !== null) return Number(o[key])
        return fallback
    }

    function optBool(key, fallback) {
        var o = glassRoot.optics
        if (o && o[key] !== undefined && o[key] !== null) return Boolean(o[key])
        return fallback
    }

    function optColor(obj, key, fallback) {
        if (obj && obj[key] !== undefined && obj[key] !== null) return Qt.color(obj[key])
        return fallback
    }

    function bendModeInt() {
        var m = glassRoot.optics ? glassRoot.optics.bendMode : "edge"
        if (m === "radial") return 1
        if (m === "bezel") return 2
        return 0
    }

    function pointerPressed(x, y) { ctrl.pointerPressed(x, y) }
    function pointerMoved(x, y) { ctrl.pointerMoved(x, y) }
    function pointerReleased(x, y) { ctrl.pointerReleased(x, y) }
    function pointerCanceled() { ctrl.pointerCanceled() }
    function keyPressed() { ctrl.keyPressed() }
    function keyReleased() { ctrl.keyReleased() }
    function pulse(holdSeconds) { ctrl.triggerPulse(holdSeconds !== undefined ? holdSeconds : 0.16) }
    function choiceLight(x, y, brief, halo) { ctrl.triggerChoiceLight(x, y, !!brief, !!halo) }

    // Apply swell & pull transforms directly to hostItem
    readonly property Translate hostTranslate: Translate {
        x: ctrl.hostTranslateX
        y: ctrl.hostTranslateY
    }
    readonly property Scale hostScale: Scale {
        origin.x: glassRoot.hostItem ? glassRoot.hostItem.width * 0.5 : 0
        origin.y: glassRoot.hostItem ? glassRoot.hostItem.height * 0.5 : 0
        xScale: ctrl.hostScaleX
        yScale: ctrl.hostScaleY
    }

    property Item _transformHost: null
    function detachHostTransforms() {
        var old = _transformHost
        if (!old) return
        var remaining = []
        for (let i = 0; i < old.transform.length; ++i) {
            const t = old.transform[i]
            if (t !== hostTranslate && t !== hostScale) remaining.push(t)
        }
        old.transform = remaining
        _transformHost = null
    }
    function attachHostTransforms() {
        if (_transformHost === hostItem) return
        detachHostTransforms()
        if (!hostItem || !hostTranslate || !hostScale) return
        hostItem.transform.push(hostTranslate, hostScale)
        _transformHost = hostItem
    }

    onHostItemChanged: attachHostTransforms()
    Component.onCompleted: {
        attachHostTransforms()
        ctrl.syncGeometry()
    }

    Connections {
        target: glassRoot.hostItem
        ignoreUnknownSignals: true
        function onWidthChanged() { ctrl.syncGeometry() }
        function onHeightChanged() { ctrl.syncGeometry() }
        function onXChanged() { ctrl.syncGeometry() }
        function onYChanged() { ctrl.syncGeometry() }
    }

    ShaderEffectSource {
        id: itemCapture
        sourceItem: glassRoot.backdropTexture === itemCapture ? glassRoot.resolvedBackdrop : null
        live: true
        mipmap: true
        visible: false
    }

    // 1x1 transparent dummy item so unused sampler2D slots in ShaderEffect are never null
    Rectangle {
        id: dummySourceItem
        width: 1
        height: 1
        color: "transparent"
        visible: false
    }

    ShaderEffectSource {
        id: dummyTex
        sourceItem: dummySourceItem
        live: false
        visible: false
    }

    GlassViewController {
        id: ctrl
        hostItem: glassRoot.hostItem
        glassItem: shaderEffect
        backdropItem: glassRoot.resolvedBackdropItem
        cohesionGroup: glassRoot.resolvedCohesionGroup

        enabled: glassRoot.enabled
        clearMaterial: glassRoot.material === "clear"
        swell: glassRoot.swell
        pullEnabled: glassRoot.pull
        buttonMode: glassRoot.button && glassRoot.swell
        cursorLightEnabled: glassRoot.optBool("cursorLight", true)
        hovered: glassRoot.hovered
        pressed: glassRoot.pressed
        live: glassRoot.live

        hostWidth: glassRoot.hostItem ? glassRoot.hostItem.width : glassRoot.width
        hostHeight: glassRoot.hostItem ? glassRoot.hostItem.height : glassRoot.height
        restHeight: glassRoot.restHeight
        cornerRadius: glassRoot.cornerRadius >= 0 ? glassRoot.cornerRadius : 999
        hasExplicitCorners: Array.isArray(glassRoot.corners) && glassRoot.corners.length === 4
        corners: (Array.isArray(glassRoot.corners) && glassRoot.corners.length === 4)
            ? Qt.vector4d(glassRoot.corners[0], glassRoot.corners[1], glassRoot.corners[2], glassRoot.corners[3])
            : Qt.vector4d(999, 999, 999, 999)

        surfaceColor: glassRoot.resolvedSurfaceColor
        tintColor: glassRoot.effectiveTintColor
        tintAmount: glassRoot.effectiveTintAmount
        blurRadius: glassRoot.blur

        borderColor: glassRoot.optColor(glassRoot.resolvedLineOptics, "borderColor", "#000000")
        borderAlpha: {
            var line = glassRoot.resolvedLineOptics
            return (line && line.borderAlpha !== undefined) ? Number(line.borderAlpha) : 0.0
        }
        borderWidth: glassRoot.optNum("borderWidth", 1.0)
        outlineColor: glassRoot.optColor(glassRoot.resolvedLineOptics, "outlineColor", "#000000")
        outlineAlpha: {
            var line = glassRoot.resolvedLineOptics
            return (line && line.outlineAlpha !== undefined) ? Number(line.outlineAlpha) : 0.0
        }
        outlineWidth: glassRoot.optNum("outlineWidth", 1.0)

        bendMode: glassRoot.bendModeInt()
        refraction: glassRoot.optNum("refraction", 1.0)
        dispersion: glassRoot.optNum("dispersion", 0.12)
        magnification: glassRoot.optNum("magnify", 0.0)
        clearBlur: glassRoot.optNum("clearBlur", 0.35)
        clearBlurEdge: glassRoot.optNum("clearBlurEdge", 2.2)
        frostMix: glassRoot.optNum("frostMix", 1.0)
        frostEdge: glassRoot.optNum("frostEdge", 1.0)
        saturation: glassRoot.optNum("saturation", 1.0)
        bendDepth: glassRoot.optNum("bendDepth", 1.0)
        bendCurve: glassRoot.optNum("bendCurve", 1.6)
        zoom: glassRoot.optNum("zoom", 1.0)
        rimShine: glassRoot.optNum("rimShine", 0.0)
        lightStrength: glassRoot.optNum("light", 1.0)
        rimIntensity: glassRoot.optNum("rim", 1.0)
        rimWidth: glassRoot.optNum("rimWidth", 1.0)
        bevelScale: glassRoot.optNum("bevel", 1.0)
        fresnelScale: glassRoot.optNum("fresnel", 1.0)
        innerScale: glassRoot.optNum("inner", 1.0)
        reflectionScale: glassRoot.optNum("reflection", 1.0)
        causticScale: glassRoot.optNum("caustic", 1.0)
        mirrorScale: glassRoot.optNum("mirror", 1.0)
        shadowScale: glassRoot.optNum("shadow", 1.0)
        shadowSoftness: glassRoot.optNum("shadowSoftness", 1.0)
        shadowOffset: glassRoot.optNum("shadowOffset", 1.0)
        shadowFlush: glassRoot.optBool("shadowFlush", false)

        dropletMode: glassRoot.droplet === "apart" ? 1 : (glassRoot.droplet === "merged" ? 2 : 0)
        budSpecs: glassRoot.budSpecs

        blobEnabled: glassRoot.blobEnabled
        blobRect: glassRoot.blobRect
        blobRadius: glassRoot.blobRadius
        blobSoftness: glassRoot.blobSoftness
        blobNeck: glassRoot.blobNeck
        blobFade: glassRoot.blobFade
        blobMaterial: glassRoot.blobMaterial
        blobLine: glassRoot.blobLine
        blobColor: glassRoot.blobColor
        blobSaturation: glassRoot.blobSaturation

        useCustomGlow: glassRoot.useCustomGlow
        customGlow: glassRoot.customGlow
        customGlowHalo: glassRoot.customGlowHalo
        customGlowBlob: glassRoot.customGlowBlob
    }

    ShaderEffect {
        id: shaderEffect
        visible: glassRoot.width > 0 && glassRoot.height > 0
        x: -ctrl.padLeft
        y: -ctrl.padTop
        width: ctrl.canvasWidth
        height: ctrl.canvasHeight

        transform: Scale {
            origin.x: ctrl.padLeft + (glassRoot.hostItem ? glassRoot.hostItem.width * 0.5 : 0)
            origin.y: ctrl.padTop + (glassRoot.hostItem ? glassRoot.hostItem.height * 0.5 : 0)
            xScale: ctrl.undoScaleX
            yScale: ctrl.undoScaleY
        }

        property variant uBack: glassRoot.backdropTexture || dummyTex
        property variant uFront: glassRoot.frontItem ? glassRoot.frontItem : dummyTex
        property variant uFrostPic: dummyTex
        property real uHasFront: glassRoot.frontItem ? (glassRoot.refractFront ? 2.0 : 1.0) : 0.0
        property vector4d uFrontRect: glassRoot.frontRect
        property real uHasBackdrop: glassRoot.backdropTexture ? ctrl.uHasBackdrop : 0
        property vector4d uBackRect: ctrl.uBackRect
        property vector2d uBackCross: ctrl.uBackCross

        property vector2d uSize: ctrl.uSize
        property vector2d uCenter: ctrl.uCenter
        property vector2d uHalf: ctrl.uHalf
        property vector2d uLightDir: ctrl.uLightDir
        property vector2d uRoom: ctrl.uRoom

        property real uUnit: ctrl.uUnit
        property real uDevicePx: ctrl.uDevicePx
        property real uRadius: ctrl.uRadius
        property real uBevel: ctrl.uBevel
        property real uBodyX: ctrl.uBodyX
        property real uBand: ctrl.uBand
        property real uCssPx: ctrl.uCssPx

        property vector4d uCorners: ctrl.uCorners
        property vector4d uFieldCorners: ctrl.uFieldCorners
        property vector3d uDrop: ctrl.uDrop
        property real uDropCount: ctrl.uDropCount
        property vector4d uDrops0: ctrl.uDrops0
        property vector4d uDrops1: ctrl.uDrops1
        property vector4d uDrops2: ctrl.uDrops2
        property vector4d uDrops3: ctrl.uDrops3

        property vector4d uBlob: ctrl.uBlob
        property vector2d uBlobShape: ctrl.uBlobShape
        property vector2d uBlobNeck: ctrl.uBlobNeck
        property vector2d uBlobFade: ctrl.uBlobFade
        property vector4d uBlobMat: ctrl.uBlobMat
        property vector4d uBlobLine: ctrl.uBlobLine
        property vector4d uBlobLook: ctrl.uBlobLook

        property real uRim: ctrl.uRim
        property real uCaustic: ctrl.uCaustic
        property real uInner: ctrl.uInner
        property real uTopRefl: ctrl.uTopRefl
        property real uTopBase: ctrl.uTopBase
        property real uRimWidth: ctrl.uRimWidth
        property real uFresnel: ctrl.uFresnel
        property real uShadow: ctrl.uShadow
        property real uShadowSoft: ctrl.uShadowSoft
        property real uShadowOffset: ctrl.uShadowOffset
        property real uShadowFlush: ctrl.uShadowFlush
        property real uLightMix: ctrl.uLightMix
        property real uEdgeClear: ctrl.uEdgeClear

        property vector3d uSurface: ctrl.uSurface
        property vector3d uColor: ctrl.uColor
        property vector3d uBorder: ctrl.uBorder
        property real uBorderWidth: ctrl.uBorderWidth
        property real uBorderAlpha: ctrl.uBorderAlpha
        property vector4d uOutline: ctrl.uOutline
        property real uOutlineWidth: ctrl.uOutlineWidth

        property real uTextured: ctrl.uTextured
        property real uRefract: ctrl.uRefract
        property real uMag: ctrl.uMag
        property real uDisp: ctrl.uDisp
        property real uBlurCenter: ctrl.uBlurCenter
        property real uBlurEdge: ctrl.uBlurEdge
        property real uBlurShift: ctrl.uBlurShift
        property real uFrost: ctrl.uFrost
        property real uFrostBlur: ctrl.uFrostBlur
        property real uFrostMix: ctrl.uFrostMix
        property real uFrostEdge: ctrl.uFrostEdge
        property real uSaturation: ctrl.uSaturation
        property real uBendCurve: ctrl.uBendCurve
        property real uEdgeBand: ctrl.uEdgeBand

        property vector2d uRadial: ctrl.uRadial
        property vector4d uBezel: ctrl.uBezel
        property real uBezelShine: ctrl.uBezelShine
        property vector4d uGlow: ctrl.uGlow
        property vector2d uGlowHalo: ctrl.uGlowHalo
        property real uGlowBlob: ctrl.uGlowBlob
        property vector4d uLight: ctrl.uLight

        property vector4d uFrostPass: Qt.vector4d(0, 1, 0, 0)
        property vector4d uMirror: ctrl.uMirror
        property vector4d uSeen: ctrl.uSeen
        property vector2d uBounce: ctrl.uBounce
        property real uFall: ctrl.uFall
        property real uSoft: ctrl.uSoft
        property vector2d uUnder: ctrl.uUnder
        property real uReach: ctrl.uReach

        property real uNearCount: ctrl.uNearCount
        property real uNearFade: ctrl.uNearFade
        property vector4d uNear0: ctrl.uNear0
        property vector4d uNear1: ctrl.uNear1
        property vector4d uNear2: ctrl.uNear2
        property vector4d uNear3: ctrl.uNear3
        property vector4d uNearShape0: ctrl.uNearShape0
        property vector4d uNearShape1: ctrl.uNearShape1
        property vector4d uNearShape2: ctrl.uNearShape2
        property vector4d uNearShape3: ctrl.uNearShape3
        property vector4d uNearTint0: ctrl.uNearTint0
        property vector4d uNearTint1: ctrl.uNearTint1
        property vector4d uNearTint2: ctrl.uNearTint2
        property vector4d uNearTint3: ctrl.uNearTint3
        property vector4d uNearLine0: ctrl.uNearLine0
        property vector4d uNearLine1: ctrl.uNearLine1
        property vector4d uNearLine2: ctrl.uNearLine2
        property vector4d uNearLine3: ctrl.uNearLine3
        property vector4d uNearLook0: ctrl.uNearLook0
        property vector4d uNearLook1: ctrl.uNearLook1
        property vector4d uNearLook2: ctrl.uNearLook2
        property vector4d uNearLook3: ctrl.uNearLook3
        property vector4d uNearShade0: ctrl.uNearShade0
        property vector4d uNearShade1: ctrl.uNearShade1
        property vector4d uNearShade2: ctrl.uNearShade2
        property vector4d uNearShade3: ctrl.uNearShade3
        property vector4d uNearMirror0: ctrl.uNearMirror0
        property vector4d uNearMirror1: ctrl.uNearMirror1
        property vector4d uNearMirror2: ctrl.uNearMirror2
        property vector4d uNearMirror3: ctrl.uNearMirror3
        property vector4d uNearGlow0: ctrl.uNearGlow0
        property vector4d uNearGlow1: ctrl.uNearGlow1
        property vector4d uNearGlow2: ctrl.uNearGlow2
        property vector4d uNearGlow3: ctrl.uNearGlow3
        property vector4d uNearLight0: ctrl.uNearLight0
        property vector4d uNearLight1: ctrl.uNearLight1
        property vector4d uNearLight2: ctrl.uNearLight2
        property vector4d uNearLight3: ctrl.uNearLight3
        property vector2d uNearPair0: ctrl.uNearPair0
        property vector2d uNearPair1: ctrl.uNearPair1
        property vector2d uNearPair2: ctrl.uNearPair2
        property vector2d uNearPair3: ctrl.uNearPair3

        fragmentShader: "qrc:/qt/qml/LiquidGlass/shaders/glass_lens.frag.qsb"
    }
}
