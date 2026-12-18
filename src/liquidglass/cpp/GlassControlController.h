// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/glass/physics.ts & runtime.ts (MIT)

#pragma once

#include "GlassConstants.h"
#include "GlassSpring.h"

#include <QColor>
#include <QObject>
#include <QPointF>
#include <QPointer>
#include <QQmlEngine>
#include <QQuickItem>
#include <QVector2D>
#include <QVector3D>
#include <QVector4D>

class GlassControlController : public QObject {
    Q_OBJECT
    QML_ELEMENT

public:
    enum ControlKind {
        SliderKind = 0,
        SwitchKind = 1,
        CheckboxKind = 2
    };
    Q_ENUM(ControlKind)

    Q_PROPERTY(ControlKind kind READ kind WRITE setKind NOTIFY configChanged)
    Q_PROPERTY(QQuickItem *hostItem READ hostItem WRITE setHostItem NOTIFY hostItemChanged)

    // Common inputs
    Q_PROPERTY(double unit READ unit WRITE setUnit NOTIFY configChanged)
    Q_PROPERTY(double canvasWidth READ canvasWidth WRITE setCanvasWidth NOTIFY configChanged)
    Q_PROPERTY(double canvasHeight READ canvasHeight WRITE setCanvasHeight NOTIFY configChanged)
    Q_PROPERTY(double trackLength READ trackLength WRITE setTrackLength NOTIFY configChanged) // design units or px depending on kind
    Q_PROPERTY(bool pressed READ pressed WRITE setPressed NOTIFY stateChanged)
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY stateChanged)
    Q_PROPERTY(double targetFraction READ targetFraction WRITE setTargetFraction NOTIFY stateChanged)
    Q_PROPERTY(bool dragging READ dragging WRITE setDragging NOTIFY stateChanged)
    Q_PROPERTY(double dragPosition READ dragPosition WRITE setDragPosition NOTIFY stateChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor WRITE setSurfaceColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor frostCenterColor READ frostCenterColor WRITE setFrostCenterColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor frostEdgeColor READ frostEdgeColor WRITE setFrostEdgeColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool cursorLight READ cursorLight WRITE setCursorLight NOTIFY configChanged)

    // Tunable optics
    Q_PROPERTY(double restFrost READ restFrost WRITE setRestFrost NOTIFY appearanceChanged)
    Q_PROPERTY(double lensScale READ lensScale WRITE setLensScale NOTIFY appearanceChanged)
    Q_PROPERTY(double refraction READ refraction WRITE setRefraction NOTIFY appearanceChanged)
    Q_PROPERTY(double dispersion READ dispersion WRITE setDispersion NOTIFY appearanceChanged)
    Q_PROPERTY(double rimIntensity READ rimIntensity WRITE setRimIntensity NOTIFY appearanceChanged)
    Q_PROPERTY(double magnification READ magnification WRITE setMagnification NOTIFY appearanceChanged)
    Q_PROPERTY(double motionStretch READ motionStretch WRITE setMotionStretch NOTIFY configChanged)
    Q_PROPERTY(double motionSmoothing READ motionSmoothing WRITE setMotionSmoothing NOTIFY configChanged)
    Q_PROPERTY(double pressSpeed READ pressSpeed WRITE setPressSpeed NOTIFY configChanged)
    Q_PROPERTY(double pressBounce READ pressBounce WRITE setPressBounce NOTIFY configChanged)
    Q_PROPERTY(double knobBounce READ knobBounce WRITE setKnobBounce NOTIFY configChanged)
    Q_PROPERTY(double checkboxSwell READ checkboxSwell WRITE setCheckboxSwell NOTIFY configChanged)
    Q_PROPERTY(double checkboxRadius READ checkboxRadius WRITE setCheckboxRadius NOTIFY configChanged)

    // Outputs for QML track / fill / checkmark rendering
    Q_PROPERTY(double currentValue READ currentValue NOTIFY frameUpdated)
    Q_PROPERTY(double fillProgress READ fillProgress NOTIFY frameUpdated)
    Q_PROPERTY(double fillOpacity READ fillOpacity NOTIFY frameUpdated)
    Q_PROPERTY(double pressProgress READ pressProgress NOTIFY frameUpdated)

    // Shader uniforms (matching controls/glass/runtime.ts FRAGMENT)
    Q_PROPERTY(QVector2D uSize READ uSize NOTIFY frameUpdated)
    Q_PROPERTY(float uUnit READ uUnit NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uCenter READ uCenter NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uStretch READ uStretch NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uHalf READ uHalf NOTIFY frameUpdated)
    Q_PROPERTY(float uRadius READ uRadius NOTIFY frameUpdated)
    Q_PROPERTY(float uBevel READ uBevel NOTIFY frameUpdated)
    Q_PROPERTY(float uRefract READ uRefract NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uShift READ uShift NOTIFY frameUpdated)
    Q_PROPERTY(float uMag READ uMag NOTIFY frameUpdated)
    Q_PROPERTY(float uDisp READ uDisp NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurC READ uBlurC NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurE READ uBlurE NOTIFY frameUpdated)
    Q_PROPERTY(float uBlurShift READ uBlurShift NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uSurface READ uSurface NOTIFY frameUpdated)
    Q_PROPERTY(float uTopRefl READ uTopRefl NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uFrostCenter READ uFrostCenter NOTIFY frameUpdated)
    Q_PROPERTY(QVector3D uFrostEdge READ uFrostEdge NOTIFY frameUpdated)
    Q_PROPERTY(float uFrost READ uFrost NOTIFY frameUpdated)
    Q_PROPERTY(float uInner READ uInner NOTIFY frameUpdated)
    Q_PROPERTY(QVector2D uLightDir READ uLightDir NOTIFY frameUpdated)
    Q_PROPERTY(float uLightMix READ uLightMix NOTIFY frameUpdated)
    Q_PROPERTY(float uDevicePx READ uDevicePx NOTIFY frameUpdated)
    Q_PROPERTY(float uRim READ uRim NOTIFY frameUpdated)
    Q_PROPERTY(float uCaustic READ uCaustic NOTIFY frameUpdated)
    Q_PROPERTY(QVector4D uLight READ uLight NOTIFY frameUpdated)
    Q_PROPERTY(float uLensOn READ uLensOn NOTIFY frameUpdated)
    Q_PROPERTY(float uFgHide READ uFgHide NOTIFY frameUpdated)
    Q_PROPERTY(float uShSoft READ uShSoft NOTIFY frameUpdated)
    Q_PROPERTY(float uShOff READ uShOff NOTIFY frameUpdated)
    Q_PROPERTY(float uShOp READ uShOp NOTIFY frameUpdated)

public:
    explicit GlassControlController(QObject *parent = nullptr);
    ~GlassControlController() override;

    ControlKind kind() const { return m_kind; }
    void setKind(ControlKind k);

    QQuickItem *hostItem() const { return m_hostItem.data(); }
    void setHostItem(QQuickItem *item);

    double unit() const { return m_unit; }
    void setUnit(double u);
    double canvasWidth() const { return m_canvasWidth; }
    void setCanvasWidth(double w);
    double canvasHeight() const { return m_canvasHeight; }
    void setCanvasHeight(double h);
    double trackLength() const { return m_trackLength; }
    void setTrackLength(double l);

    bool pressed() const { return m_pressed; }
    void setPressed(bool p);
    bool checked() const { return m_checked; }
    void setChecked(bool c);
    double targetFraction() const { return m_targetFraction; }
    void setTargetFraction(double f);
    bool dragging() const { return m_dragging; }
    void setDragging(bool d);
    double dragPosition() const { return m_dragPosition; }
    void setDragPosition(double p);

    QColor surfaceColor() const { return m_surfaceColor; }
    void setSurfaceColor(const QColor &c);
    QColor frostCenterColor() const { return m_frostCenterColor; }
    void setFrostCenterColor(const QColor &c);
    QColor frostEdgeColor() const { return m_frostEdgeColor; }
    void setFrostEdgeColor(const QColor &c);
    bool cursorLight() const { return m_cursorLight; }
    void setCursorLight(bool c);

    double restFrost() const { return m_restFrost; }
    void setRestFrost(double f);
    double lensScale() const { return m_lensScale; }
    void setLensScale(double s);
    double refraction() const { return m_refraction; }
    void setRefraction(double r);
    double dispersion() const { return m_dispersion; }
    void setDispersion(double d);
    double rimIntensity() const { return m_rimIntensity; }
    void setRimIntensity(double r);
    double magnification() const { return m_magnification; }
    void setMagnification(double m);
    double motionStretch() const { return m_motionStretch; }
    void setMotionStretch(double s);
    double motionSmoothing() const { return m_motionSmoothing; }
    void setMotionSmoothing(double s);
    double pressSpeed() const { return m_pressSpeed; }
    void setPressSpeed(double s);
    double pressBounce() const { return m_pressBounce; }
    void setPressBounce(double b);
    double knobBounce() const { return m_knobBounce; }
    void setKnobBounce(double b);
    double checkboxSwell() const { return m_checkboxSwell; }
    void setCheckboxSwell(double s);
    double checkboxRadius() const { return m_checkboxRadius; }
    void setCheckboxRadius(double r);

    Q_INVOKABLE void pointerPressed(double localX, double localY);
    Q_INVOKABLE void pointerReleased();
    Q_INVOKABLE void snapToTarget();

    bool step(double dt, bool reducedMotion, const QPointF &cursorScene, double cursorMix);
    bool sceneGeometryChanged(const QPointF &cursorScene, double cursorMix) const;

    double currentValue() const { return m_valueSpring.x; }
    double fillProgress() const { return m_fillSpring.x; }
    double fillOpacity() const { return LiquidGlass::clampd(m_valueSpring.x); }
    double pressProgress() const { return m_pressSpring.x; }

    QVector2D uSize() const { return m_uSize; }
    float uUnit() const { return m_uUnit; }
    QVector2D uCenter() const { return m_uCenter; }
    QVector2D uStretch() const { return m_uStretch; }
    QVector2D uHalf() const { return m_uHalf; }
    float uRadius() const { return m_uRadius; }
    float uBevel() const { return m_uBevel; }
    float uRefract() const { return m_uRefract; }
    QVector2D uShift() const { return m_uShift; }
    float uMag() const { return m_uMag; }
    float uDisp() const { return m_uDisp; }
    float uBlurC() const { return m_uBlurC; }
    float uBlurE() const { return m_uBlurE; }
    float uBlurShift() const { return m_uBlurShift; }
    QVector3D uSurface() const { return m_uSurface; }
    float uTopRefl() const { return m_uTopRefl; }
    QVector3D uFrostCenter() const { return m_uFrostCenter; }
    QVector3D uFrostEdge() const { return m_uFrostEdge; }
    float uFrost() const { return m_uFrost; }
    float uInner() const { return m_uInner; }
    QVector2D uLightDir() const { return m_uLightDir; }
    float uLightMix() const { return m_uLightMix; }
    float uDevicePx() const { return m_uDevicePx; }
    float uRim() const { return m_uRim; }
    float uCaustic() const { return m_uCaustic; }
    QVector4D uLight() const { return m_uLight; }
    float uLensOn() const { return m_uLensOn; }
    float uFgHide() const { return m_uFgHide; }
    float uShSoft() const { return m_uShSoft; }
    float uShOff() const { return m_uShOff; }
    float uShOp() const { return m_uShOp; }

signals:
    void configChanged();
    void hostItemChanged();
    void stateChanged();
    void appearanceChanged();
    void frameUpdated();

private:
    void recompute(const QPointF &cursorScene, double cursorMix);

    ControlKind m_kind = SliderKind;
    QPointer<QQuickItem> m_hostItem;
    QPointF m_localCursor;
    double m_dpr = 1.0;

    double m_unit = 0.375;
    double m_canvasWidth = 300.0;
    double m_canvasHeight = 120.0;
    double m_trackLength = 240.0;
    bool m_pressed = false;
    bool m_checked = false;
    double m_targetFraction = 0.5;
    bool m_dragging = false;
    double m_dragPosition = 0.0;

    QColor m_surfaceColor{QStringLiteral("#dedfe2")};
    QColor m_frostCenterColor{QStringLiteral("#f9fafc")};
    QColor m_frostEdgeColor{QStringLiteral("#e2e4e9")};
    bool m_cursorLight = true;

    double m_restFrost = 1.0;
    double m_lensScale = 1.0;
    double m_refraction = 37.0;
    double m_dispersion = 0.12;
    double m_rimIntensity = 0.55;
    double m_magnification = 0.0;
    double m_motionStretch = 3.0;
    double m_motionSmoothing = 30.0;
    double m_pressSpeed = 16.0;
    double m_pressBounce = 0.4;
    double m_knobBounce = 0.3;
    double m_checkboxSwell = 1.18;
    double m_checkboxRadius = 30.0;

    LiquidGlass::GlassSpringState m_valueSpring{0.5, 0.0};
    LiquidGlass::GlassSpringState m_pressSpring{0.0, 0.0};
    LiquidGlass::GlassSpringState m_fillSpring{0.0, 0.0};
    LiquidGlass::GlassSpringState m_lightSpring{0.0, 0.0};
    double m_stretch = 0.0;
    double m_lightX = 0.0;
    double m_lightY = 0.0;

    QVector2D m_uSize{300.0f, 120.0f};
    float m_uUnit = 0.375f;
    QVector2D m_uCenter{150.0f, 60.0f};
    QVector2D m_uStretch{1.0f, 1.0f};
    QVector2D m_uHalf{66.0f, 34.0f};
    float m_uRadius = 34.0f;
    float m_uBevel = 28.56f;
    float m_uRefract = 6.0f;
    QVector2D m_uShift{0.0f, 0.0f};
    float m_uMag = 0.0f;
    float m_uDisp = 0.12f;
    float m_uBlurC = 4.0f;
    float m_uBlurE = 4.0f;
    float m_uBlurShift = 0.0f;
    QVector3D m_uSurface{0.87f, 0.87f, 0.89f};
    float m_uTopRefl = 0.0f;
    QVector3D m_uFrostCenter{0.98f, 0.98f, 0.99f};
    QVector3D m_uFrostEdge{0.89f, 0.89f, 0.91f};
    float m_uFrost = 1.0f;
    float m_uInner = 0.0f;
    QVector2D m_uLightDir{0.0f, -1.0f};
    float m_uLightMix = 0.0f;
    float m_uDevicePx = 1.0f;
    float m_uRim = 0.02f;
    float m_uCaustic = 0.0f;
    QVector4D m_uLight{0.0f, 0.0f, 1.0f, 0.0f};
    float m_uLensOn = 1.0f;
    float m_uFgHide = 0.0f;
    float m_uShSoft = 34.0f;
    float m_uShOff = 22.0f;
    float m_uShOp = 0.0f;
};
