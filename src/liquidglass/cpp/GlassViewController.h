// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#pragma once

#include "GlassConstants.h"
#include "GlassSpring.h"

#include <QColor>
#include <QObject>
#include <QPointF>
#include <QPointer>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSizeF>
#include <QTransform>
#include <QVariantList>
#include <QVector2D>
#include <QVector3D>
#include <QVector4D>
#include <array>

class GlassViewController : public QObject {
    Q_OBJECT
    QML_ELEMENT

    // Host & scene integration
    Q_PROPERTY(QQuickItem *hostItem READ hostItem WRITE setHostItem NOTIFY hostItemChanged)
    Q_PROPERTY(QQuickItem *glassItem READ glassItem WRITE setGlassItem NOTIFY glassItemChanged)
    Q_PROPERTY(QQuickItem *backdropItem READ backdropItem WRITE setBackdropItem NOTIFY backdropItemChanged)
    Q_PROPERTY(QString cohesionGroup READ cohesionGroup WRITE setCohesionGroup NOTIFY cohesionGroupChanged)

    // Interaction & configuration
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    Q_PROPERTY(bool clearMaterial READ clearMaterial WRITE setClearMaterial NOTIFY configChanged)
    Q_PROPERTY(bool swell READ swell WRITE setSwell NOTIFY configChanged)
    Q_PROPERTY(bool pullEnabled READ pullEnabled WRITE setPullEnabled NOTIFY configChanged)
    Q_PROPERTY(bool buttonMode READ buttonMode WRITE setButtonMode NOTIFY configChanged)
    Q_PROPERTY(bool pointerLightEnabled READ pointerLightEnabled WRITE setPointerLightEnabled NOTIFY configChanged)
    Q_PROPERTY(bool cursorLightEnabled READ cursorLightEnabled WRITE setCursorLightEnabled NOTIFY configChanged)
    Q_PROPERTY(bool hovered READ hovered WRITE setHovered NOTIFY hoveredChanged)
    Q_PROPERTY(bool pressed READ pressed WRITE setPressed NOTIFY pressedChanged)
    Q_PROPERTY(bool live READ live WRITE setLive NOTIFY configChanged)

    // Shape & appearance inputs
    Q_PROPERTY(double hostWidth READ hostWidth WRITE setHostWidth NOTIFY geometryConfigChanged)
    Q_PROPERTY(double hostHeight READ hostHeight WRITE setHostHeight NOTIFY geometryConfigChanged)
    Q_PROPERTY(double restHeight READ restHeight WRITE setRestHeight NOTIFY geometryConfigChanged)
    Q_PROPERTY(double cornerRadius READ cornerRadius WRITE setCornerRadius NOTIFY geometryConfigChanged)
    Q_PROPERTY(QVector4D corners READ corners WRITE setCorners NOTIFY geometryConfigChanged)
    Q_PROPERTY(bool hasExplicitCorners READ hasExplicitCorners WRITE setHasExplicitCorners NOTIFY geometryConfigChanged)

    Q_PROPERTY(QColor surfaceColor READ surfaceColor WRITE setSurfaceColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor tintColor READ tintColor WRITE setTintColor NOTIFY appearanceChanged)
    Q_PROPERTY(double tintAmount READ tintAmount WRITE setTintAmount NOTIFY appearanceChanged)
    Q_PROPERTY(double blurRadius READ blurRadius WRITE setBlurRadius NOTIFY appearanceChanged)
    Q_PROPERTY(QColor borderColor READ borderColor WRITE setBorderColor NOTIFY appearanceChanged)
    Q_PROPERTY(double borderAlpha READ borderAlpha WRITE setBorderAlpha NOTIFY appearanceChanged)
    Q_PROPERTY(double borderWidth READ borderWidth WRITE setBorderWidth NOTIFY appearanceChanged)
    Q_PROPERTY(QColor outlineColor READ outlineColor WRITE setOutlineColor NOTIFY appearanceChanged)
    Q_PROPERTY(double outlineAlpha READ outlineAlpha WRITE setOutlineAlpha NOTIFY appearanceChanged)
    Q_PROPERTY(double outlineWidth READ outlineWidth WRITE setOutlineWidth NOTIFY appearanceChanged)

    // Optics overrides (GlassOptics parity)
    Q_PROPERTY(int bendMode READ bendMode WRITE setBendMode NOTIFY appearanceChanged) // 0=edge, 1=radial, 2=bezel
    Q_PROPERTY(double refraction READ refraction WRITE setRefraction NOTIFY appearanceChanged)
    Q_PROPERTY(double dispersion READ dispersion WRITE setDispersion NOTIFY appearanceChanged)
    Q_PROPERTY(double magnification READ magnification WRITE setMagnification NOTIFY appearanceChanged)
    Q_PROPERTY(double clearBlur READ clearBlur WRITE setClearBlur NOTIFY appearanceChanged)
    Q_PROPERTY(double clearBlurEdge READ clearBlurEdge WRITE setClearBlurEdge NOTIFY appearanceChanged)
    Q_PROPERTY(double frostMix READ frostMix WRITE setFrostMix NOTIFY appearanceChanged)
    Q_PROPERTY(double frostEdge READ frostEdge WRITE setFrostEdge NOTIFY appearanceChanged)
    Q_PROPERTY(double saturation READ saturation WRITE setSaturation NOTIFY appearanceChanged)
    Q_PROPERTY(double bendDepth READ bendDepth WRITE setBendDepth NOTIFY appearanceChanged)
    Q_PROPERTY(double bendCurve READ bendCurve WRITE setBendCurve NOTIFY appearanceChanged)
    Q_PROPERTY(double zoom READ zoom WRITE setZoom NOTIFY appearanceChanged)
    Q_PROPERTY(double rimShine READ rimShine WRITE setRimShine NOTIFY appearanceChanged)
    Q_PROPERTY(double lightStrength READ lightStrength WRITE setLightStrength NOTIFY appearanceChanged)
    Q_PROPERTY(double rimIntensity READ rimIntensity WRITE setRimIntensity NOTIFY appearanceChanged)
    Q_PROPERTY(double rimWidth READ rimWidth WRITE setRimWidth NOTIFY appearanceChanged)
    Q_PROPERTY(double bevelScale READ bevelScale WRITE setBevelScale NOTIFY appearanceChanged)
    Q_PROPERTY(double fresnelScale READ fresnelScale WRITE setFresnelScale NOTIFY appearanceChanged)
    Q_PROPERTY(double innerScale READ innerScale WRITE setInnerScale NOTIFY appearanceChanged)
    Q_PROPERTY(double reflectionScale READ reflectionScale WRITE setReflectionScale NOTIFY appearanceChanged)
    Q_PROPERTY(double causticScale READ causticScale WRITE setCausticScale NOTIFY appearanceChanged)
    Q_PROPERTY(double mirrorScale READ mirrorScale WRITE setMirrorScale NOTIFY appearanceChanged)
    Q_PROPERTY(double shadowScale READ shadowScale WRITE setShadowScale NOTIFY appearanceChanged)
    Q_PROPERTY(double shadowSoftness READ shadowSoftness WRITE setShadowSoftness NOTIFY appearanceChanged)
    Q_PROPERTY(double shadowOffset READ shadowOffset WRITE setShadowOffset NOTIFY appearanceChanged)
    Q_PROPERTY(bool shadowFlush READ shadowFlush WRITE setShadowFlush NOTIFY appearanceChanged)

    // Droplet & budding chain & melted blob
    Q_PROPERTY(int dropletMode READ dropletMode WRITE setDropletMode NOTIFY dropletChanged) // 0=none, 1=apart, 2=merged
    Q_PROPERTY(QVariantList budSpecs READ budSpecs WRITE setBudSpecs NOTIFY dropletChanged) // [{x,y,r}]
    Q_PROPERTY(QVariantList budStates READ budStates NOTIFY frameUpdated) // [{dx, size, out}]

    Q_PROPERTY(bool blobEnabled READ blobEnabled WRITE setBlobEnabled NOTIFY blobChanged)
    Q_PROPERTY(QVector4D blobRect READ blobRect WRITE setBlobRect NOTIFY blobChanged) // x, y, hx, hy in px relative to center
    Q_PROPERTY(double blobRadius READ blobRadius WRITE setBlobRadius NOTIFY blobChanged)
    Q_PROPERTY(double blobSoftness READ blobSoftness WRITE setBlobSoftness NOTIFY blobChanged)
    Q_PROPERTY(QVector2D blobNeck READ blobNeck WRITE setBlobNeck NOTIFY blobChanged) // x, w in px
    Q_PROPERTY(QVector2D blobFade READ blobFade WRITE setBlobFade NOTIFY blobChanged) // amount, reach
    Q_PROPERTY(QVector4D blobMaterial READ blobMaterial WRITE setBlobMaterial NOTIFY blobChanged) // frost, blurPx, bendCurve, bendDepth
    Q_PROPERTY(QVector4D blobLine READ blobLine WRITE setBlobLine NOTIFY blobChanged) // borderWidthPx, borderAlpha, hasOwnMat(0/1), borderShade
    Q_PROPERTY(QColor blobColor READ blobColor WRITE setBlobColor NOTIFY blobChanged)
    Q_PROPERTY(double blobSaturation READ blobSaturation WRITE setBlobSaturation NOTIFY blobChanged)

    // Optional external override for glow (used by GlassPopup / GlassSlideToConfirm)
    Q_PROPERTY(QVector4D customGlow READ customGlow WRITE setCustomGlow NOTIFY configChanged)
    Q_PROPERTY(QVector2D customGlowHalo READ customGlowHalo WRITE setCustomGlowHalo NOTIFY configChanged)
    Q_PROPERTY(double customGlowBlob READ customGlowBlob WRITE setCustomGlowBlob NOTIFY configChanged)
    Q_PROPERTY(bool useCustomGlow READ useCustomGlow WRITE setUseCustomGlow NOTIFY configChanged)

    // Host transform outputs (applied to hostItem)
    Q_PROPERTY(double hostTranslateX READ hostTranslateX NOTIFY frameUpdated)
    Q_PROPERTY(double hostTranslateY READ hostTranslateY NOTIFY frameUpdated)
    Q_PROPERTY(double hostScaleX READ hostScaleX NOTIFY frameUpdated)
    Q_PROPERTY(double hostScaleY READ hostScaleY NOTIFY frameUpdated)
    Q_PROPERTY(double undoScaleX READ undoScaleX NOTIFY frameUpdated)
    Q_PROPERTY(double undoScaleY READ undoScaleY NOTIFY frameUpdated)
    Q_PROPERTY(double bendScaleX READ bendScaleX NOTIFY frameUpdated)
    Q_PROPERTY(double bendScaleY READ bendScaleY NOTIFY frameUpdated)

    // Canvas padding / layout outputs
    Q_PROPERTY(double padLeft READ padLeft NOTIFY frameUpdated)
    Q_PROPERTY(double padTop READ padTop NOTIFY frameUpdated)
    Q_PROPERTY(double padRight READ padRight NOTIFY frameUpdated)
    Q_PROPERTY(double padBottom READ padBottom NOTIFY frameUpdated)
    Q_PROPERTY(double canvasWidth READ canvasWidth NOTIFY frameUpdated)
    Q_PROPERTY(double canvasHeight READ canvasHeight NOTIFY frameUpdated)

    // Shader uniform outputs (design units / normalized)
    Q_PROPERTY(QVector2D uSize READ uSize NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uCenter READ uCenter NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uHalf READ uHalf NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uLightDir READ uLightDir NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uRoom READ uRoom NOTIFY frameUpdated)
    Q_PROPERTY(float uUnit READ uUnit NOTIFY frameUpdated)
    Q_PROPERTY(float uDevicePx READ uDevicePx NOTIFY frameUpdated)
    Q_PROPERTY(float uRadius READ uRadius NOTIFY frameUpdated)
    Q_PROPERTY(float uBevel READ uBevel NOTIFY frameUpdated)
    Q_PROPERTY(float uBodyX READ uBodyX NOTIFY frameUpdated)
    Q_PROPERTY(float uBand READ uBand NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uCorners READ uCorners NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uFieldCorners READ uFieldCorners NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uDrop READ uDrop NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uDrops0 READ uDrops0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uDrops1 READ uDrops1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uDrops2 READ uDrops2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uDrops3 READ uDrops3 NOTIFY frameUpdated)
    Q_PROPERTY(float uDropCount READ uDropCount NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBlob READ uBlob NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uBlobShape READ uBlobShape NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uBlobNeck READ uBlobNeck NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uBlobFade READ uBlobFade NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBlobMat READ uBlobMat NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBlobLine READ uBlobLine NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBlobLook READ uBlobLook NOTIFY frameUpdated)

    Q_PROPERTY(float uRim READ uRim NOTIFY frameUpdated)
    Q_PROPERTY(float uCaustic READ uCaustic NOTIFY frameUpdated)
    Q_PROPERTY(float uInner READ uInner NOTIFY frameUpdated)
    Q_PROPERTY(float uTopRefl READ uTopRefl NOTIFY frameUpdated)
    Q_PROPERTY(float uTopBase READ uTopBase NOTIFY frameUpdated)
    Q_PROPERTY(float uRimWidth READ uRimWidth NOTIFY frameUpdated)
    Q_PROPERTY(float uFresnel READ uFresnel NOTIFY frameUpdated)
    Q_PROPERTY(float uShadow READ uShadow NOTIFY frameUpdated)
    Q_PROPERTY(float uShadowSoft READ uShadowSoft NOTIFY frameUpdated)
    Q_PROPERTY(float uShadowOffset READ uShadowOffset NOTIFY frameUpdated)
    Q_PROPERTY(float uShadowFlush READ uShadowFlush NOTIFY frameUpdated)
    Q_PROPERTY(float uLightMix READ uLightMix NOTIFY frameUpdated)
    Q_PROPERTY(float uEdgeClear READ uEdgeClear NOTIFY frameUpdated)

    Q_PROPERTY(QVector3D uSurface READ uSurface NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uColor READ uColor NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uBorder READ uBorder NOTIFY frameUpdated)
    Q_PROPERTY(float uBorderWidth READ uBorderWidth NOTIFY frameUpdated)
    Q_PROPERTY(float uBorderAlpha READ uBorderAlpha NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uOutline READ uOutline NOTIFY frameUpdated)
    Q_PROPERTY(float uOutlineWidth READ uOutlineWidth NOTIFY frameUpdated)

    Q_PROPERTY(float uTextured READ uTextured NOTIFY frameUpdated)
    Q_PROPERTY(float uRefract READ uRefract NOTIFY frameUpdated)
    Q_PROPERTY(float uMag READ uMag NOTIFY frameUpdated)
    Q_PROPERTY(float uDisp READ uDisp NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurCenter READ uBlurCenter NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurEdge READ uBlurEdge NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurShift READ uBlurShift NOTIFY frameUpdated)
    Q_PROPERTY(float uFrost READ uFrost NOTIFY frameUpdated)
    Q_PROPERTY(float uFrostBlur READ uFrostBlur NOTIFY frameUpdated)
    Q_PROPERTY(float uFrostMix READ uFrostMix NOTIFY frameUpdated)
    Q_PROPERTY(float uFrostEdge READ uFrostEdge NOTIFY frameUpdated)
    Q_PROPERTY(float uSaturation READ uSaturation NOTIFY frameUpdated)
    Q_PROPERTY(float uBendCurve READ uBendCurve NOTIFY frameUpdated)
    Q_PROPERTY(float uEdgeBand READ uEdgeBand NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uRadial READ uRadial NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBezel READ uBezel NOTIFY frameUpdated)
    Q_PROPERTY(float uBezelShine READ uBezelShine NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uGlow READ uGlow NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uGlowHalo READ uGlowHalo NOTIFY frameUpdated)
    Q_PROPERTY(float uGlowBlob READ uGlowBlob NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uLight READ uLight NOTIFY frameUpdated)
    Q_PROPERTY(float uCssPx READ uCssPx NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uBackRect READ uBackRect NOTIFY backdropMappingChanged)
    Q_PROPERTY(QVector2D uBackCross READ uBackCross NOTIFY backdropMappingChanged)
    Q_PROPERTY(float uHasBackdrop READ uHasBackdrop NOTIFY backdropMappingChanged)

    // Mirror constants
    Q_PROPERTY(QVector4D uMirror READ uMirror NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uSeen READ uSeen NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uBounce READ uBounce NOTIFY frameUpdated)
    Q_PROPERTY(float uFall READ uFall NOTIFY frameUpdated)
    Q_PROPERTY(float uSoft READ uSoft NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uUnder READ uUnder NOTIFY frameUpdated)
    Q_PROPERTY(float uReach READ uReach NOTIFY frameUpdated)

    // Cohesion outputs (up to 4 neighbors)
    Q_PROPERTY(float uNearCount READ uNearCount NOTIFY frameUpdated)
    Q_PROPERTY(float uNearFade READ uNearFade NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNear0 READ uNear0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNear1 READ uNear1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNear2 READ uNear2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNear3 READ uNear3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShape0 READ uNearShape0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShape1 READ uNearShape1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShape2 READ uNearShape2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShape3 READ uNearShape3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearTint0 READ uNearTint0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearTint1 READ uNearTint1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearTint2 READ uNearTint2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearTint3 READ uNearTint3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLine0 READ uNearLine0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLine1 READ uNearLine1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLine2 READ uNearLine2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLine3 READ uNearLine3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLook0 READ uNearLook0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLook1 READ uNearLook1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLook2 READ uNearLook2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLook3 READ uNearLook3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShade0 READ uNearShade0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShade1 READ uNearShade1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShade2 READ uNearShade2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearShade3 READ uNearShade3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearMirror0 READ uNearMirror0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearMirror1 READ uNearMirror1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearMirror2 READ uNearMirror2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearMirror3 READ uNearMirror3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearGlow0 READ uNearGlow0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearGlow1 READ uNearGlow1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearGlow2 READ uNearGlow2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearGlow3 READ uNearGlow3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLight0 READ uNearLight0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLight1 READ uNearLight1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLight2 READ uNearLight2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uNearLight3 READ uNearLight3 NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uNearPair0 READ uNearPair0 NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uNearPair1 READ uNearPair1 NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uNearPair2 READ uNearPair2 NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uNearPair3 READ uNearPair3 NOTIFY frameUpdated)

public:
    struct NeighborInput {
        GlassViewController *other = nullptr;
        double k = 0.0;
        double join = 0.0;
        QPointF centerDelta;
        double scaleX = 1.0;
        double scaleY = 1.0;
        bool above = false;
    };

    explicit GlassViewController(QObject *parent = nullptr);
    ~GlassViewController() override;

    QQuickItem *hostItem() const { return m_hostItem.data(); }
    void setHostItem(QQuickItem *item);

    QQuickItem *glassItem() const { return m_glassItem.data(); }
    void setGlassItem(QQuickItem *item);

    QQuickItem *backdropItem() const { return m_backdropItem.data(); }
    void setBackdropItem(QQuickItem *item);

    QString cohesionGroup() const { return m_cohesionGroup; }
    void setCohesionGroup(const QString &group);

    bool enabled() const { return m_enabled; }
    void setEnabled(bool e);

    bool clearMaterial() const { return m_clearMaterial; }
    void setClearMaterial(bool c);

    bool swell() const { return m_swell; }
    void setSwell(bool s);

    bool pullEnabled() const { return m_pullEnabled; }
    void setPullEnabled(bool p);

    bool buttonMode() const { return m_buttonMode; }
    void setButtonMode(bool b);

    bool pointerLightEnabled() const { return m_pointerLightEnabled; }
    void setPointerLightEnabled(bool p);

    bool cursorLightEnabled() const { return m_cursorLightEnabled; }
    void setCursorLightEnabled(bool c);

    bool hovered() const { return m_hovered; }
    void setHovered(bool h);

    bool pressed() const { return m_pressed; }
    void setPressed(bool p);

    bool live() const { return m_live; }
    void setLive(bool l);

    double hostWidth() const { return m_hostWidth; }
    void setHostWidth(double w);

    double hostHeight() const { return m_hostHeight; }
    void setHostHeight(double h);

    double restHeight() const { return m_restHeight; }
    void setRestHeight(double h);

    double cornerRadius() const { return m_cornerRadius; }
    void setCornerRadius(double r);

    QVector4D corners() const { return m_corners; }
    void setCorners(const QVector4D &c);

    bool hasExplicitCorners() const { return m_hasExplicitCorners; }
    void setHasExplicitCorners(bool h);

    QColor surfaceColor() const { return m_surfaceColor; }
    void setSurfaceColor(const QColor &c);

    QColor tintColor() const { return m_tintColor; }
    void setTintColor(const QColor &c);

    double tintAmount() const { return m_tintAmount; }
    void setTintAmount(double t);

    double blurRadius() const { return m_blurRadius; }
    void setBlurRadius(double b);

    QColor borderColor() const { return m_borderColor; }
    void setBorderColor(const QColor &c);

    double borderAlpha() const { return m_borderAlpha; }
    void setBorderAlpha(double a);

    double borderWidth() const { return m_borderWidth; }
    void setBorderWidth(double w);

    QColor outlineColor() const { return m_outlineColor; }
    void setOutlineColor(const QColor &c);

    double outlineAlpha() const { return m_outlineAlpha; }
    void setOutlineAlpha(double a);

    double outlineWidth() const { return m_outlineWidth; }
    void setOutlineWidth(double w);

    int bendMode() const { return m_bendMode; }
    void setBendMode(int m);

    double refraction() const { return m_refraction; }
    void setRefraction(double r);

    double dispersion() const { return m_dispersion; }
    void setDispersion(double d);

    double magnification() const { return m_magnification; }
    void setMagnification(double m);

    double clearBlur() const { return m_clearBlur; }
    void setClearBlur(double b);

    double clearBlurEdge() const { return m_clearBlurEdge; }
    void setClearBlurEdge(double b);

    double frostMix() const { return m_frostMix; }
    void setFrostMix(double m);

    double frostEdge() const { return m_frostEdge; }
    void setFrostEdge(double e);

    double saturation() const { return m_saturation; }
    void setSaturation(double s);

    double bendDepth() const { return m_bendDepth; }
    void setBendDepth(double d);

    double bendCurve() const { return m_bendCurve; }
    void setBendCurve(double c);

    double zoom() const { return m_zoom; }
    void setZoom(double z);

    double rimShine() const { return m_rimShine; }
    void setRimShine(double s);

    double lightStrength() const { return m_lightStrength; }
    void setLightStrength(double s);

    double rimIntensity() const { return m_rimIntensity; }
    void setRimIntensity(double r);

    double rimWidth() const { return m_rimWidth; }
    void setRimWidth(double w);

    double bevelScale() const { return m_bevelScale; }
    void setBevelScale(double s);

    double fresnelScale() const { return m_fresnelScale; }
    void setFresnelScale(double s);

    double innerScale() const { return m_innerScale; }
    void setInnerScale(double s);

    double reflectionScale() const { return m_reflectionScale; }
    void setReflectionScale(double s);

    double causticScale() const { return m_causticScale; }
    void setCausticScale(double s);

    double mirrorScale() const { return m_mirrorScale; }
    void setMirrorScale(double s);

    double shadowScale() const { return m_shadowScale; }
    void setShadowScale(double s);

    double shadowSoftness() const { return m_shadowSoftness; }
    void setShadowSoftness(double s);

    double shadowOffset() const { return m_shadowOffset; }
    void setShadowOffset(double o);

    bool shadowFlush() const { return m_shadowFlush; }
    void setShadowFlush(bool f);

    int dropletMode() const { return m_dropletMode; }
    void setDropletMode(int m);

    QVariantList budSpecs() const { return m_budSpecs; }
    void setBudSpecs(const QVariantList &specs);
    QVariantList budStates() const { return m_budStates; }

    bool blobEnabled() const { return m_blobEnabled; }
    void setBlobEnabled(bool e);
    QVector4D blobRect() const { return m_blobRect; }
    void setBlobRect(const QVector4D &r);
    double blobRadius() const { return m_blobRadius; }
    void setBlobRadius(double r);
    double blobSoftness() const { return m_blobSoftness; }
    void setBlobSoftness(double s);
    QVector2D blobNeck() const { return m_blobNeck; }
    void setBlobNeck(const QVector2D &n);
    QVector2D blobFade() const { return m_blobFade; }
    void setBlobFade(const QVector2D &f);
    QVector4D blobMaterial() const { return m_blobMaterial; }
    void setBlobMaterial(const QVector4D &m);
    QVector4D blobLine() const { return m_blobLine; }
    void setBlobLine(const QVector4D &l);
    QColor blobColor() const { return m_blobColor; }
    void setBlobColor(const QColor &c);
    double blobSaturation() const { return m_blobSaturation; }
    void setBlobSaturation(double s);

    QVector4D customGlow() const { return m_customGlow; }
    void setCustomGlow(const QVector4D &g);
    QVector2D customGlowHalo() const { return m_customGlowHalo; }
    void setCustomGlowHalo(const QVector2D &h);
    double customGlowBlob() const { return m_customGlowBlob; }
    void setCustomGlowBlob(double b);
    bool useCustomGlow() const { return m_useCustomGlow; }
    void setUseCustomGlow(bool u);

    // Interaction slots callable from QML
    Q_INVOKABLE void pointerPressed(double localX, double localY);
    Q_INVOKABLE void pointerMoved(double localX, double localY);
    Q_INVOKABLE void pointerReleased(double localX, double localY);
    Q_INVOKABLE void pointerCanceled();
    Q_INVOKABLE void keyPressed();
    Q_INVOKABLE void keyReleased();
    Q_INVOKABLE void triggerPulse(double holdSeconds = 0.16);
    Q_INVOKABLE void triggerChoiceLight(double localX, double localY, bool brief = false, bool halo = false);
    Q_INVOKABLE void syncGeometry();
    bool refreshSceneGeometry();

    // Called by GlassEngine
    bool step(double dt, bool reducedMotion, const QPointF &cursorScene, double cursorMix);
    bool canCohere() const;
    QQuickWindow *window() const;
    QPointF sceneCenter() const { return m_sceneCenter; }
    const QTransform &lensToScene() const { return m_lensToScene; }
    QPointF bodyHalfPx() const { return QPointF(m_bodyHxPx, m_bodyHyPx); }
    double bodyOffsetPx() const { return m_bodyOffsetPx; }
    double restHeightPx() const { return m_restHeightPx; }
    void clearCohesion();
    void applyCohesion(const std::array<NeighborInput, 4> &neighbors, int count);

    // Property getters
    double hostTranslateX() const { return m_hostTx; }
    double hostTranslateY() const { return m_hostTy; }
    double hostScaleX() const { return m_hostSx; }
    double hostScaleY() const { return m_hostSy; }
    double undoScaleX() const { return m_undoSx; }
    double undoScaleY() const { return m_undoSy; }
    double bendScaleX() const { return m_bendSx; }
    double bendScaleY() const { return m_bendSy; }

    double padLeft() const { return m_padLeft; }
    double padTop() const { return m_padTop; }
    double padRight() const { return m_padRight; }
    double padBottom() const { return m_padBottom; }
    double canvasWidth() const { return m_canvasW; }
    double canvasHeight() const { return m_canvasH; }

    QVector2D uSize() const { return m_uSize; }
    QVector2D uCenter() const { return m_uCenter; }
    QVector2D uHalf() const { return m_uHalf; }
    QVector2D uLightDir() const { return m_uLightDir; }
    QVector2D uRoom() const { return m_uRoom; }
    float uUnit() const { return m_uUnit; }
    float uDevicePx() const { return m_uDevicePx; }
    float uRadius() const { return m_uRadius; }
    float uBevel() const { return m_uBevel; }
    float uBodyX() const { return m_uBodyX; }
    float uBand() const { return m_uBand; }
    QVector4D uCorners() const { return m_uCorners; }
    QVector4D uFieldCorners() const { return m_uFieldCorners; }
    QVector3D uDrop() const { return m_uDrop; }
    QVector4D uDrops0() const { return m_uDrops[0]; }
    QVector4D uDrops1() const { return m_uDrops[1]; }
    QVector4D uDrops2() const { return m_uDrops[2]; }
    QVector4D uDrops3() const { return m_uDrops[3]; }
    float uDropCount() const { return m_uDropCount; }
    QVector4D uBlob() const { return m_uBlob; }
    QVector2D uBlobShape() const { return m_uBlobShape; }
    QVector2D uBlobNeck() const { return m_uBlobNeck; }
    QVector2D uBlobFade() const { return m_uBlobFade; }
    QVector4D uBlobMat() const { return m_uBlobMat; }
    QVector4D uBlobLine() const { return m_uBlobLine; }
    QVector4D uBlobLook() const { return m_uBlobLook; }

    float uRim() const { return m_uRim; }
    float uCaustic() const { return m_uCaustic; }
    float uInner() const { return m_uInner; }
    float uTopRefl() const { return m_uTopRefl; }
    float uTopBase() const { return m_uTopBase; }
    float uRimWidth() const { return m_uRimWidth; }
    float uFresnel() const { return m_uFresnel; }
    float uShadow() const { return m_uShadow; }
    float uShadowSoft() const { return m_uShadowSoft; }
    float uShadowOffset() const { return m_uShadowOffset; }
    float uShadowFlush() const { return m_uShadowFlush; }
    float uLightMix() const { return m_uLightMix; }
    float uEdgeClear() const { return m_uEdgeClear; }

    QVector3D uSurface() const { return m_uSurface; }
    QVector3D uColor() const { return m_uColor; }
    QVector3D uBorder() const { return m_uBorder; }
    float uBorderWidth() const { return m_uBorderWidth; }
    float uBorderAlpha() const { return m_uBorderAlpha; }
    QVector4D uOutline() const { return m_uOutline; }
    float uOutlineWidth() const { return m_uOutlineWidth; }

    float uTextured() const { return m_uTextured; }
    float uRefract() const { return m_uRefract; }
    float uMag() const { return m_uMag; }
    float uDisp() const { return m_uDisp; }
    float uBlurCenter() const { return m_uBlurCenter; }
    float uBlurEdge() const { return m_uBlurEdge; }
    float uBlurShift() const { return m_uBlurShift; }
    float uFrost() const { return m_uFrost; }
    float uFrostBlur() const { return m_uFrostBlur; }
    float uFrostMix() const { return m_uFrostMix; }
    float uFrostEdge() const { return m_uFrostEdge; }
    float uSaturation() const { return m_uSaturation; }
    float uBendCurve() const { return m_uBendCurve; }
    float uEdgeBand() const { return m_uEdgeBand; }
    QVector2D uRadial() const { return m_uRadial; }
    QVector4D uBezel() const { return m_uBezel; }
    float uBezelShine() const { return m_uBezelShine; }
    QVector4D uGlow() const { return m_uGlow; }
    QVector2D uGlowHalo() const { return m_uGlowHalo; }
    float uGlowBlob() const { return m_uGlowBlob; }
    QVector4D uLight() const { return m_uLight; }
    float uCssPx() const { return m_uCssPx; }
    QVector4D uBackRect() const { return m_uBackRect; }
    QVector2D uBackCross() const { return m_uBackCross; }
    float uHasBackdrop() const { return m_uHasBackdrop; }

    QVector4D uMirror() const { return m_uMirror; }
    QVector4D uSeen() const { return m_uSeen; }
    QVector2D uBounce() const { return m_uBounce; }
    float uFall() const { return m_uFall; }
    float uSoft() const { return m_uSoft; }
    QVector2D uUnder() const { return m_uUnder; }
    float uReach() const { return m_uReach; }

    float uNearCount() const { return m_uNearCount; }
    float uNearFade() const { return static_cast<float>(LiquidGlass::Cohesion::LightFade); }
    QVector4D uNear0() const { return m_uNear[0]; }
    QVector4D uNear1() const { return m_uNear[1]; }
    QVector4D uNear2() const { return m_uNear[2]; }
    QVector4D uNear3() const { return m_uNear[3]; }
    QVector4D uNearShape0() const { return m_uNearShape[0]; }
    QVector4D uNearShape1() const { return m_uNearShape[1]; }
    QVector4D uNearShape2() const { return m_uNearShape[2]; }
    QVector4D uNearShape3() const { return m_uNearShape[3]; }
    QVector4D uNearTint0() const { return m_uNearTint[0]; }
    QVector4D uNearTint1() const { return m_uNearTint[1]; }
    QVector4D uNearTint2() const { return m_uNearTint[2]; }
    QVector4D uNearTint3() const { return m_uNearTint[3]; }
    QVector4D uNearLine0() const { return m_uNearLine[0]; }
    QVector4D uNearLine1() const { return m_uNearLine[1]; }
    QVector4D uNearLine2() const { return m_uNearLine[2]; }
    QVector4D uNearLine3() const { return m_uNearLine[3]; }
    QVector4D uNearLook0() const { return m_uNearLook[0]; }
    QVector4D uNearLook1() const { return m_uNearLook[1]; }
    QVector4D uNearLook2() const { return m_uNearLook[2]; }
    QVector4D uNearLook3() const { return m_uNearLook[3]; }
    QVector4D uNearShade0() const { return m_uNearShade[0]; }
    QVector4D uNearShade1() const { return m_uNearShade[1]; }
    QVector4D uNearShade2() const { return m_uNearShade[2]; }
    QVector4D uNearShade3() const { return m_uNearShade[3]; }
    QVector4D uNearMirror0() const { return m_uNearMirror[0]; }
    QVector4D uNearMirror1() const { return m_uNearMirror[1]; }
    QVector4D uNearMirror2() const { return m_uNearMirror[2]; }
    QVector4D uNearMirror3() const { return m_uNearMirror[3]; }
    QVector4D uNearGlow0() const { return m_uNearGlow[0]; }
    QVector4D uNearGlow1() const { return m_uNearGlow[1]; }
    QVector4D uNearGlow2() const { return m_uNearGlow[2]; }
    QVector4D uNearGlow3() const { return m_uNearGlow[3]; }
    QVector4D uNearLight0() const { return m_uNearLight[0]; }
    QVector4D uNearLight1() const { return m_uNearLight[1]; }
    QVector4D uNearLight2() const { return m_uNearLight[2]; }
    QVector4D uNearLight3() const { return m_uNearLight[3]; }
    QVector2D uNearPair0() const { return m_uNearPair[0]; }
    QVector2D uNearPair1() const { return m_uNearPair[1]; }
    QVector2D uNearPair2() const { return m_uNearPair[2]; }
    QVector2D uNearPair3() const { return m_uNearPair[3]; }

signals:
    void hostItemChanged();
    void glassItemChanged();
    void backdropItemChanged();
    void backdropMappingChanged();
    void cohesionGroupChanged();
    void enabledChanged();
    void configChanged();
    void hoveredChanged();
    void pressedChanged();
    void geometryConfigChanged();
    void appearanceChanged();
    void dropletChanged();
    void blobChanged();
    void frameUpdated();

private:
    void recompute(const QPointF &cursorScene, double cursorMix);
    void updateSceneMetrics();
    void updateBackdropMapping();
    double mirrorFactor() const;
    double mirrorReachPx() const;
    double mirrorDepthPx() const;

    QPointer<QQuickItem> m_hostItem;
    QPointer<QQuickItem> m_glassItem;
    QPointer<QQuickItem> m_backdropItem;
    QString m_cohesionGroup;

    bool m_enabled = true;
    bool m_clearMaterial = true;
    bool m_swell = true;
    bool m_pullEnabled = true;
    bool m_buttonMode = true;
    bool m_pointerLightEnabled = true;
    bool m_cursorLightEnabled = true;
    bool m_hovered = false;
    bool m_pressed = false;
    bool m_live = false;

    double m_hostWidth = 100.0;
    double m_hostHeight = 40.0;
    double m_restHeight = 0.0;
    double m_cornerRadius = 999.0;
    QVector4D m_corners{999.0f, 999.0f, 999.0f, 999.0f};
    bool m_hasExplicitCorners = false;

    QColor m_surfaceColor{QStringLiteral("#dedfe2")};
    QColor m_tintColor{QStringLiteral("#ffffff")};
    double m_tintAmount = 0.6;
    double m_blurRadius = 0.0;
    QColor m_borderColor{QStringLiteral("#000000")};
    double m_borderAlpha = 0.0;
    double m_borderWidth = 1.0;
    QColor m_outlineColor{QStringLiteral("#000000")};
    double m_outlineAlpha = 0.0;
    double m_outlineWidth = 1.0;

    int m_bendMode = 0; // 0=edge, 1=radial, 2=bezel
    double m_refraction = 1.0;
    double m_dispersion = 0.12;
    double m_magnification = 0.0;
    double m_clearBlur = 0.35;
    double m_clearBlurEdge = 2.2;
    double m_frostMix = 1.0;
    double m_frostEdge = 1.0;
    double m_saturation = 1.0;
    double m_bendDepth = 1.0;
    double m_bendCurve = 1.6;
    double m_zoom = 1.0;
    double m_rimShine = 0.0;
    double m_lightStrength = 1.0;
    double m_rimIntensity = 1.0;
    double m_rimWidth = 1.0;
    double m_bevelScale = 1.0;
    double m_fresnelScale = 1.0;
    double m_innerScale = 1.0;
    double m_reflectionScale = 1.0;
    double m_causticScale = 1.0;
    double m_mirrorScale = 1.0;
    double m_shadowScale = 1.0;
    double m_shadowSoftness = 1.0;
    double m_shadowOffset = 1.0;
    bool m_shadowFlush = false;

    int m_dropletMode = 0; // 0=none, 1=apart, 2=merged
    int m_lastDropletMode = 0;
    QVariantList m_budSpecs;
    QVariantList m_budStates;

    bool m_blobEnabled = false;
    QVector4D m_blobRect{0.0f, 0.0f, 0.0f, 0.0f};
    double m_blobRadius = 24.0;
    double m_blobSoftness = 0.0;
    QVector2D m_blobNeck{0.0f, 0.0f};
    QVector2D m_blobFade{0.0f, 0.5f};
    QVector4D m_blobMaterial{0.0f, 0.0f, 1.6f, 0.35f};
    QVector4D m_blobLine{0.0f, 0.0f, 0.0f, 1.0f};
    QColor m_blobColor{QStringLiteral("#ffffff")};
    double m_blobSaturation = 1.0;

    QVector4D m_customGlow{0.0f, 0.0f, 1.0f, 0.0f};
    QVector2D m_customGlowHalo{0.0f, 0.0f};
    double m_customGlowBlob = 1.0;
    bool m_useCustomGlow = false;

    // Springs
    LiquidGlass::GlassSpringState m_pressSpring{};
    LiquidGlass::GlassSpringState m_hoverXSpring{};
    LiquidGlass::GlassSpringState m_hoverYSpring{};
    LiquidGlass::GlassSpringState m_scaleSpring{1.0, 0.0};
    LiquidGlass::GlassSpringState m_dropSpring{};
    std::array<LiquidGlass::GlassSpringState, 4> m_budSprings{};
    double m_budClock = 0.0;
    double m_closing = 1.0;
    double m_settle = 0.0;
    double m_nod = 0.0;
    bool m_nodDue = false;
    double m_bend = 0.0;
    double m_bendFrom = 0.0;

    // Pull state
    LiquidGlass::GlassSpringState m_pullX{};
    LiquidGlass::GlassSpringState m_pullY{};
    bool m_pullHolding = false;
    QPointF m_pullPressScene;
    QPointF m_pullNowScene;
    QPointF m_pullStartCenterScene;
    QPointF m_pullLastRestScene;
    double m_driftX = 0.0;
    double m_driftY = 0.0;

    // Pointer light & flash glow
    LiquidGlass::GlassSpringState m_lightSpring{};
    double m_lightX = 0.0;
    double m_lightY = 0.0;
    bool m_pointerHeld = false;
    bool m_keyHeld = false;

    LiquidGlass::GlassSpringState m_flashGlow{};
    LiquidGlass::GlassSpringState m_flashSpread{};
    double m_flashX = 0.0;
    double m_flashY = 0.0;
    double m_flashHold = 0.0;
    double m_flashLevel = 0.0;
    double m_flashSmall = 0.0;
    double m_flashHeight = 40.0;
    bool m_flashChoice = false;
    bool m_flashHalo = false;
    bool m_flashBrief = false;

    // Cached scene metrics & intermediate outputs
    QPointF m_sceneCenter{0.0, 0.0};
    QTransform m_lensToScene;
    double m_dpr = 1.0;
    double m_bodyHxPx = 50.0;
    double m_bodyHyPx = 20.0;
    double m_bodyOffsetPx = 0.0;
    double m_restHeightPx = 40.0;
    double m_designUnitPx = 40.0 / 120.0;
    double m_bodyRadiusPx = 20.0;
    double m_fieldRadiusPx = 20.0;
    double m_bevelDesignUnits = 50.4;
    double m_refractDesignUnits = 44.0;
    double m_shadowNorm = 0.12;
    double m_shadowSoftNorm = 34.0;
    double m_shadowOffsetNorm = 22.0;
    double m_aimRad = -1.5707963;

    double m_hostTx = 0.0;
    double m_hostTy = 0.0;
    double m_hostSx = 1.0;
    double m_hostSy = 1.0;
    double m_undoSx = 1.0;
    double m_undoSy = 1.0;
    double m_bendSx = 1.0;
    double m_bendSy = 1.0;

    double m_padLeft = 8.0;
    double m_padTop = 10.0;
    double m_padRight = 8.0;
    double m_padBottom = 26.0;
    double m_canvasW = 116.0;
    double m_canvasH = 76.0;

    // Shader uniforms
    QVector2D m_uSize{116.0f, 76.0f};
    QVector2D m_uCenter{174.0f, 150.0f};
    QVector2D m_uHalf{150.0f, 60.0f};
    QVector2D m_uLightDir{0.0f, -1.0f};
    QVector2D m_uRoom{0.0f, 0.0f};
    float m_uUnit = 1.0f;
    float m_uDevicePx = 1.0f;
    float m_uRadius = 60.0f;
    float m_uBevel = 50.4f;
    float m_uBodyX = 0.0f;
    float m_uBand = 0.0f;
    QVector4D m_uCorners{60.0f, 60.0f, 60.0f, 60.0f};
    QVector4D m_uFieldCorners{60.0f, 60.0f, 60.0f, 60.0f};
    QVector3D m_uDrop{0.0f, 0.0f, 0.0f};
    std::array<QVector4D, 4> m_uDrops{};
    float m_uDropCount = 0.0f;
    QVector4D m_uBlob{0.0f, 0.0f, 0.0f, 0.0f};
    QVector2D m_uBlobShape{0.0f, 0.0f};
    QVector2D m_uBlobNeck{0.0f, 0.0f};
    QVector2D m_uBlobFade{0.0f, 0.5f};
    QVector4D m_uBlobMat{0.0f, 0.0f, 1.6f, 0.35f};
    QVector4D m_uBlobLine{0.0f, 0.0f, 0.0f, 1.0f};
    QVector4D m_uBlobLook{1.0f, 1.0f, 1.0f, 1.0f};

    float m_uRim = 0.55f;
    float m_uCaustic = 0.08f;
    float m_uInner = 0.1f;
    float m_uTopRefl = 0.3f;
    float m_uTopBase = 0.02f;
    float m_uRimWidth = 1.0f;
    float m_uFresnel = 0.02f;
    float m_uShadow = 0.12f;
    float m_uShadowSoft = 34.0f;
    float m_uShadowOffset = 22.0f;
    float m_uShadowFlush = 0.0f;
    float m_uLightMix = 0.0f;
    float m_uEdgeClear = 0.2f;

    QVector3D m_uSurface{0.87f, 0.87f, 0.89f};
    QVector3D m_uColor{1.0f, 1.0f, 1.0f};
    QVector3D m_uBorder{0.0f, 0.0f, 0.0f};
    float m_uBorderWidth = 0.0f;
    float m_uBorderAlpha = 1.0f;
    QVector4D m_uOutline{0.0f, 0.0f, 0.0f, 0.0f};
    float m_uOutlineWidth = 0.0f;

    float m_uTextured = 1.0f;
    float m_uRefract = 44.0f;
    float m_uMag = 0.0f;
    float m_uDisp = 0.12f;
    float m_uBlurCenter = 0.35f;
    float m_uBlurEdge = 2.2f;
    float m_uBlurShift = 0.0f;
    float m_uFrost = 0.6f;
    float m_uFrostBlur = 0.0f;
    float m_uFrostMix = 1.0f;
    float m_uFrostEdge = 1.0f;
    float m_uSaturation = 1.0f;
    float m_uBendCurve = 1.6f;
    float m_uEdgeBand = 0.35f;
    QVector2D m_uRadial{0.0f, 0.0f};
    QVector4D m_uBezel{0.0f, 0.0f, 1.0f, 0.0f};
    float m_uBezelShine = 0.0f;
    QVector4D m_uGlow{0.0f, 0.0f, 1.0f, 0.0f};
    QVector2D m_uGlowHalo{0.0f, 0.0f};
    float m_uGlowBlob = 1.0f;
    QVector4D m_uLight{0.0f, 0.0f, 1.0f, 0.0f};
    float m_uCssPx = 1.0f;
    QVector4D m_uBackRect{0.0f, 0.0f, 1.0f, 1.0f};
    QVector2D m_uBackCross;
    float m_uHasBackdrop = 0.0f;

    QVector4D m_uMirror{1.0f, 0.7f, 34.0f, 0.65f};
    QVector4D m_uSeen{0.25f, 0.35f, 0.4f, 1.8f};
    QVector2D m_uBounce{0.6f, 1.0f};
    float m_uFall = 1.0f;
    float m_uSoft = 0.0f;
    QVector2D m_uUnder{0.08f, 0.24f};
    float m_uReach = 0.0f;

    float m_uNearCount = 0.0f;
    std::array<QVector4D, 4> m_uNear{};
    std::array<QVector4D, 4> m_uNearShape{};
    std::array<QVector4D, 4> m_uNearTint{};
    std::array<QVector4D, 4> m_uNearLine{};
    std::array<QVector4D, 4> m_uNearLook{};
    std::array<QVector4D, 4> m_uNearShade{};
    std::array<QVector4D, 4> m_uNearMirror{};
    std::array<QVector4D, 4> m_uNearGlow{};
    std::array<QVector4D, 4> m_uNearLight{};
    std::array<QVector2D, 4> m_uNearPair{};
};
