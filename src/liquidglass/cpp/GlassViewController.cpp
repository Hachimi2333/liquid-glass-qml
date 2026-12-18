// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#include "GlassViewController.h"
#include "GlassEngine.h"
#include "GlassTheme.h"

#include <QVariantMap>
#include <algorithm>
#include <cmath>

namespace {

constexpr double PI = 3.14159265358979323846;

QVector3D colorToVec3(const QColor &c)
{
    return QVector3D(static_cast<float>(c.redF()),
                     static_cast<float>(c.greenF()),
                     static_cast<float>(c.blueF()));
}

LiquidGlass::GlowSpec blendGlow(double small, bool brief)
{
    using namespace LiquidGlass;
    GlowSpec out = GlowDefault;
    if (small > 0.0 && small < 1.0) {
        out.amount = lerpd(GlowDefault.amount, GlowSmall.amount, small);
        out.stack = lerpd(GlowDefault.stack, GlowSmall.stack, small);
        out.select = lerpd(GlowDefault.select, GlowSmall.select, small);
        out.selectReach = lerpd(GlowDefault.selectReach, GlowSmall.selectReach, small);
        out.selectSpread = lerpd(GlowDefault.selectSpread, GlowSmall.selectSpread, small);
        out.selectLeave = lerpd(GlowDefault.selectLeave, GlowSmall.selectLeave, small);
        out.reach = lerpd(GlowDefault.reach, GlowSmall.reach, small);
        out.spread = lerpd(GlowDefault.spread, GlowSmall.spread, small);
        out.hold = lerpd(GlowDefault.hold, GlowSmall.hold, small);
        out.riseSpeed = lerpd(GlowDefault.riseSpeed, GlowSmall.riseSpeed, small);
        out.fadeSpeed = lerpd(GlowDefault.fadeSpeed, GlowSmall.fadeSpeed, small);
        out.spreadSpeed = lerpd(GlowDefault.spreadSpeed, GlowSmall.spreadSpeed, small);
        out.cover = lerpd(GlowDefault.cover, GlowSmall.cover, small);
        out.coverUntil = lerpd(GlowDefault.coverUntil, GlowSmall.coverUntil, small);
        out.coverFadeSpeed = lerpd(GlowDefault.coverFadeSpeed, GlowSmall.coverFadeSpeed, small);
        out.halo = lerpd(GlowDefault.halo, GlowSmall.halo, small);
    } else if (small >= 1.0) {
        out = GlowSmall;
    }
    if (brief) {
        out.hold = GlowBrief::Hold;
        out.riseSpeed = GlowBrief::RiseSpeed;
        out.fadeSpeed = GlowBrief::FadeSpeed;
        out.spreadSpeed = GlowBrief::SpreadSpeed;
    }
    return out;
}

} // namespace

GlassViewController::GlassViewController(QObject *parent)
    : QObject(parent)
{
    if (auto *eng = GlassEngine::instance()) {
        eng->registerView(this);
    }
}

GlassViewController::~GlassViewController()
{
    if (auto *eng = GlassEngine::instance()) {
        eng->unregisterView(this);
    }
}

void GlassViewController::setHostItem(QQuickItem *item)
{
    if (m_hostItem == item) {
        return;
    }
    if (m_hostItem) {
        disconnect(m_hostItem, nullptr, this, nullptr);
    }
    m_hostItem = item;
    if (m_hostItem) {
        connect(m_hostItem, &QQuickItem::windowChanged, this, [this](QQuickWindow *w) {
            if (w && GlassEngine::instance()) {
                GlassEngine::instance()->trackWindow(w);
            }
            if (GlassEngine::instance()) {
                GlassEngine::instance()->wake();
            }
        });
        connect(m_hostItem, &QQuickItem::xChanged, this, [this]() {
            updateSceneMetrics();
            if (GlassEngine::instance()) GlassEngine::instance()->wake();
        });
        connect(m_hostItem, &QQuickItem::yChanged, this, [this]() {
            updateSceneMetrics();
            if (GlassEngine::instance()) GlassEngine::instance()->wake();
        });
        const auto wake = [] { GlassEngine::instance()->wake(); };
        connect(m_hostItem, &QQuickItem::visibleChanged, this, wake);
        connect(m_hostItem, &QQuickItem::zChanged, this, wake);
        connect(m_hostItem, &QQuickItem::opacityChanged, this, wake);
        if (m_hostItem->window() && GlassEngine::instance()) {
            GlassEngine::instance()->trackWindow(m_hostItem->window());
        }
    }
    emit hostItemChanged();
    if (GlassEngine::instance()) {
        GlassEngine::instance()->registerView(this);
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::setGlassItem(QQuickItem *item)
{
    if (m_glassItem == item) {
        return;
    }
    m_glassItem = item;
    emit glassItemChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBackdropItem(QQuickItem *item)
{
    if (m_backdropItem == item) {
        return;
    }
    m_backdropItem = item;
    emit backdropItemChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCohesionGroup(const QString &group)
{
    if (m_cohesionGroup == group) {
        return;
    }
    m_cohesionGroup = group;
    emit cohesionGroupChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setEnabled(bool e)
{
    if (m_enabled == e) return;
    m_enabled = e;
    if (!e) {
        pointerCanceled();
        m_hovered = false;
        emit hoveredChanged();
    }
    emit enabledChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setClearMaterial(bool c)
{
    if (m_clearMaterial == c) return;
    m_clearMaterial = c;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setSwell(bool s)
{
    if (m_swell == s) return;
    m_swell = s;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setPullEnabled(bool p)
{
    if (m_pullEnabled == p) return;
    m_pullEnabled = p;
    if (!m_pullEnabled) {
        m_pullHolding = false;
    }
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setButtonMode(bool b)
{
    if (m_buttonMode == b) return;
    m_buttonMode = b;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setPointerLightEnabled(bool p)
{
    if (m_pointerLightEnabled == p) return;
    m_pointerLightEnabled = p;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCursorLightEnabled(bool c)
{
    if (m_cursorLightEnabled == c) return;
    m_cursorLightEnabled = c;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setHovered(bool h)
{
    if (m_hovered == h) return;
    m_hovered = h;
    emit hoveredChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setPressed(bool p)
{
    if (m_pressed == p) return;
    m_pressed = p;
    emit pressedChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setLive(bool l)
{
    if (m_live == l) return;
    m_live = l;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setHostWidth(double w)
{
    if (qFuzzyCompare(m_hostWidth, w)) return;
    m_hostWidth = w;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setHostHeight(double h)
{
    if (qFuzzyCompare(m_hostHeight, h)) return;
    m_hostHeight = h;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setRestHeight(double h)
{
    if (qFuzzyCompare(m_restHeight, h)) return;
    m_restHeight = h;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCornerRadius(double r)
{
    if (qFuzzyCompare(m_cornerRadius, r)) return;
    m_cornerRadius = r;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCorners(const QVector4D &c)
{
    if (m_corners == c) return;
    m_corners = c;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setHasExplicitCorners(bool h)
{
    if (m_hasExplicitCorners == h) return;
    m_hasExplicitCorners = h;
    emit geometryConfigChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setSurfaceColor(const QColor &c)
{
    if (m_surfaceColor == c) return;
    m_surfaceColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setTintColor(const QColor &c)
{
    if (m_tintColor == c) return;
    m_tintColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setTintAmount(double t)
{
    if (qFuzzyCompare(m_tintAmount, t)) return;
    m_tintAmount = t;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlurRadius(double b)
{
    if (qFuzzyCompare(m_blurRadius, b)) return;
    m_blurRadius = b;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBorderColor(const QColor &c)
{
    if (m_borderColor == c) return;
    m_borderColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBorderAlpha(double a)
{
    if (qFuzzyCompare(m_borderAlpha, a)) return;
    m_borderAlpha = a;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBorderWidth(double w)
{
    if (qFuzzyCompare(m_borderWidth, w)) return;
    m_borderWidth = w;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setOutlineColor(const QColor &c)
{
    if (m_outlineColor == c) return;
    m_outlineColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setOutlineAlpha(double a)
{
    if (qFuzzyCompare(m_outlineAlpha, a)) return;
    m_outlineAlpha = a;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setOutlineWidth(double w)
{
    if (qFuzzyCompare(m_outlineWidth, w)) return;
    m_outlineWidth = w;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBendMode(int m)
{
    if (m_bendMode == m) return;
    m_bendMode = m;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setRefraction(double r)
{
    if (qFuzzyCompare(m_refraction, r)) return;
    m_refraction = r;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setDispersion(double d)
{
    if (qFuzzyCompare(m_dispersion, d)) return;
    m_dispersion = d;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setMagnification(double m)
{
    if (qFuzzyCompare(m_magnification, m)) return;
    m_magnification = m;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setClearBlur(double b)
{
    if (qFuzzyCompare(m_clearBlur, b)) return;
    m_clearBlur = b;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setClearBlurEdge(double b)
{
    if (qFuzzyCompare(m_clearBlurEdge, b)) return;
    m_clearBlurEdge = b;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setFrostMix(double m)
{
    if (qFuzzyCompare(m_frostMix, m)) return;
    m_frostMix = m;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setFrostEdge(double e)
{
    if (qFuzzyCompare(m_frostEdge, e)) return;
    m_frostEdge = e;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setSaturation(double s)
{
    if (qFuzzyCompare(m_saturation, s)) return;
    m_saturation = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBendDepth(double d)
{
    if (qFuzzyCompare(m_bendDepth, d)) return;
    m_bendDepth = d;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBendCurve(double c)
{
    if (qFuzzyCompare(m_bendCurve, c)) return;
    m_bendCurve = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setZoom(double z)
{
    if (qFuzzyCompare(m_zoom, z)) return;
    m_zoom = z;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setRimShine(double s)
{
    if (qFuzzyCompare(m_rimShine, s)) return;
    m_rimShine = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setLightStrength(double s)
{
    if (qFuzzyCompare(m_lightStrength, s)) return;
    m_lightStrength = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setRimIntensity(double r)
{
    if (qFuzzyCompare(m_rimIntensity, r)) return;
    m_rimIntensity = r;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setRimWidth(double w)
{
    if (qFuzzyCompare(m_rimWidth, w)) return;
    m_rimWidth = w;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBevelScale(double s)
{
    if (qFuzzyCompare(m_bevelScale, s)) return;
    m_bevelScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setFresnelScale(double s)
{
    if (qFuzzyCompare(m_fresnelScale, s)) return;
    m_fresnelScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setInnerScale(double s)
{
    if (qFuzzyCompare(m_innerScale, s)) return;
    m_innerScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setReflectionScale(double s)
{
    if (qFuzzyCompare(m_reflectionScale, s)) return;
    m_reflectionScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCausticScale(double s)
{
    if (qFuzzyCompare(m_causticScale, s)) return;
    m_causticScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setMirrorScale(double s)
{
    if (qFuzzyCompare(m_mirrorScale, s)) return;
    m_mirrorScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setShadowScale(double s)
{
    if (qFuzzyCompare(m_shadowScale, s)) return;
    m_shadowScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setShadowSoftness(double s)
{
    if (qFuzzyCompare(m_shadowSoftness, s)) return;
    m_shadowSoftness = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setShadowOffset(double o)
{
    if (qFuzzyCompare(m_shadowOffset, o)) return;
    m_shadowOffset = o;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setShadowFlush(bool f)
{
    if (m_shadowFlush == f) return;
    m_shadowFlush = f;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setDropletMode(int m)
{
    if (m_dropletMode == m) return;
    const int prev = m_dropletMode;
    m_dropletMode = m;
    if (m == 0) {
        m_dropSpring = {};
        m_budSprings = {};
        m_nodDue = false;
    }
    if (prev != m && prev != 0 && m != 0) {
        if (m == 2 && m_dropSpring.x >= LiquidGlass::Layer::NodAt) {
            m_nodDue = true;
        } else {
            if (m_hovered) {
                m_hoverXSpring.v += LiquidGlass::Layer::PulseKickX;
                m_hoverYSpring.v += LiquidGlass::Layer::PulseKickY;
            } else {
                m_nod = LiquidGlass::Layer::PulseDuration;
            }
        }
    }
    m_lastDropletMode = m;
    emit dropletChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBudSpecs(const QVariantList &specs)
{
    if (m_budSpecs == specs) return;
    m_budSpecs = specs;
    emit dropletChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobEnabled(bool e)
{
    if (m_blobEnabled == e) return;
    m_blobEnabled = e;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobRect(const QVector4D &r)
{
    if (m_blobRect == r) return;
    m_blobRect = r;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobRadius(double r)
{
    if (qFuzzyCompare(m_blobRadius, r)) return;
    m_blobRadius = r;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobSoftness(double s)
{
    if (qFuzzyCompare(m_blobSoftness, s)) return;
    m_blobSoftness = s;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobNeck(const QVector2D &n)
{
    if (m_blobNeck == n) return;
    m_blobNeck = n;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobFade(const QVector2D &f)
{
    if (m_blobFade == f) return;
    m_blobFade = f;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobMaterial(const QVector4D &m)
{
    if (m_blobMaterial == m) return;
    m_blobMaterial = m;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobLine(const QVector4D &l)
{
    if (m_blobLine == l) return;
    m_blobLine = l;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobColor(const QColor &c)
{
    if (m_blobColor == c) return;
    m_blobColor = c;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setBlobSaturation(double s)
{
    if (qFuzzyCompare(m_blobSaturation, s)) return;
    m_blobSaturation = s;
    emit blobChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCustomGlow(const QVector4D &g)
{
    if (m_customGlow == g) return;
    m_customGlow = g;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCustomGlowHalo(const QVector2D &h)
{
    if (m_customGlowHalo == h) return;
    m_customGlowHalo = h;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setCustomGlowBlob(double b)
{
    if (qFuzzyCompare(m_customGlowBlob, b)) return;
    m_customGlowBlob = b;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::setUseCustomGlow(bool u)
{
    if (m_useCustomGlow == u) return;
    m_useCustomGlow = u;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassViewController::pointerPressed(double localX, double localY)
{
    if (!m_enabled) return;
    updateSceneMetrics();

    m_pressed = true;
    emit pressedChanged();

    const double cx = m_hostWidth * 0.5;
    const double cy = m_hostHeight * 0.5;
    m_lightX = localX - cx;
    m_lightY = localY - cy;
    m_pointerHeld = true;

    if (m_buttonMode) {
        if (m_flashGlow.x < 0.08) {
            m_flashSpread = {};
        }
        m_flashX = LiquidGlass::clampd(localX - cx, -cx, cx);
        m_flashY = LiquidGlass::clampd(localY - cy, -cy, cy);
        m_flashChoice = false;
        m_flashHalo = false;
        m_flashBrief = false;
        m_flashHeight = std::max(1.0, m_hostHeight);
        m_flashSmall = 1.0 - LiquidGlass::smoothstepd(2.0, 2.4, m_hostWidth / m_flashHeight);
        const auto tune = blendGlow(m_flashSmall, false);
        m_flashLevel = std::min(std::max(m_flashGlow.x, 0.0) + 1.0, tune.stack);
        m_flashHold = tune.hold;
    }

    if (m_pullEnabled && m_swell && LiquidGlass::Pull::On) {
        QPointF scenePos(localX, localY);
        if (m_hostItem) {
            scenePos = m_hostItem->mapToScene(scenePos);
        }
        m_pullHolding = true;
        m_pullPressScene = scenePos;
        m_pullNowScene = scenePos;
        m_pullStartCenterScene = m_sceneCenter - QPointF(m_pullX.x, m_pullY.x);
        m_pullLastRestScene = m_pullStartCenterScene;
    }

    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::pointerMoved(double localX, double localY)
{
    if (!m_pullHolding) return;
    QPointF scenePos(localX, localY);
    if (m_hostItem) {
        scenePos = m_hostItem->mapToScene(scenePos);
    }
    m_pullNowScene = scenePos;
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::pointerReleased(double localX, double localY)
{
    Q_UNUSED(localX)
    Q_UNUSED(localY)
    m_pressed = false;
    m_pointerHeld = false;
    m_pullHolding = false;
    emit pressedChanged();
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::pointerCanceled()
{
    m_keyHeld = false;
    m_pressed = false;
    m_pointerHeld = false;
    m_pullHolding = false;
    emit pressedChanged();
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::keyPressed()
{
    if (!m_enabled) return;
    m_keyHeld = true;
    m_pressed = true;
    emit pressedChanged();
    m_lightX = 0.0;
    m_lightY = 0.0;
    if (m_buttonMode) {
        triggerChoiceLight(m_hostWidth * 0.5, m_hostHeight * 0.5, false, false);
        m_flashChoice = false;
        const auto tune = blendGlow(m_flashSmall, false);
        m_flashLevel = std::min(std::max(m_flashGlow.x, 0.0) + 1.0, tune.stack);
    }
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::keyReleased()
{
    m_keyHeld = false;
    m_pressed = false;
    emit pressedChanged();
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::triggerPulse(double holdSeconds)
{
    const bool reduced = GlassTheme::instance() ? GlassTheme::instance()->reducedMotion() : false;
    if (reduced || !m_enabled) return;
    m_settle = holdSeconds > 0.0 ? holdSeconds : LiquidGlass::Layer::PulseDuration;
    triggerChoiceLight(m_hostWidth * 0.5, m_hostHeight * 0.5, false, false);
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::triggerChoiceLight(double localX, double localY, bool brief, bool halo)
{
    if (!m_enabled) return;
    const double cx = m_hostWidth * 0.5;
    const double cy = m_hostHeight * 0.5;
    if (m_flashGlow.x < 0.08) {
        m_flashSpread = {};
    }
    m_flashX = LiquidGlass::clampd(localX - cx, -cx, cx);
    m_flashY = LiquidGlass::clampd(localY - cy, -cy, cy);
    m_flashChoice = !m_buttonMode;
    m_flashHalo = halo;
    m_flashBrief = brief;
    m_flashHeight = std::max(1.0, m_hostHeight);
    m_flashSmall = m_flashChoice ? 0.0 : (1.0 - LiquidGlass::smoothstepd(2.0, 2.4, m_hostWidth / m_flashHeight));
    const auto tune = blendGlow(m_flashSmall, m_flashBrief);
    m_flashLevel = std::min(std::max(m_flashGlow.x, 0.0) + (m_flashChoice ? tune.select : 1.0), tune.stack);
    m_flashHold = tune.hold;
    if (GlassEngine::instance()) {
        GlassEngine::instance()->wake();
    }
}

void GlassViewController::syncGeometry()
{
    updateSceneMetrics();
    const QPointF cursor = GlassEngine::instance() ? GlassEngine::instance()->cursorPos() : QPointF{};
    const double mix = GlassEngine::instance()->cursorMixFor(window());
    recompute(cursor, mix);
    emit frameUpdated();
    updateBackdropMapping();
}

bool GlassViewController::step(double dt, bool reducedMotion, const QPointF &cursorScene, double cursorMix)
{
    if (m_hostItem && !m_hostItem->isVisible()) {
        return false;
    }

    updateSceneMetrics();

    bool moving = false;
    if (reducedMotion || !m_enabled) {
        m_pressSpring = {};
        m_hoverXSpring = {};
        m_hoverYSpring = {};
        m_scaleSpring = {1.0, 0.0};
        m_dropSpring = {m_dropletMode == 1 ? 1.0 : 0.0, 0.0};
        for (int i = 0; i < 4; ++i) {
            m_budSprings[i] = {m_dropSpring.x, 0.0};
        }
        m_closing = m_dropSpring.x > 0.0 ? 0.0 : 1.0;
        m_bendFrom = m_hovered ? 1.0 : 0.0;
        m_settle = m_nod = m_bend = 0.0;
        m_nodDue = false;
        m_pullX = {};
        m_pullY = {};
        m_driftX = m_driftY = 0.0;
        m_lightSpring = {(m_pointerHeld || m_keyHeld) ? 1.0 : 0.0, 0.0};
        m_flashGlow = {};
        m_flashSpread = {};
        m_flashHold = 0.0;
    } else {
        using namespace LiquidGlass;

        const bool greeting = m_settle > 0.0;
        m_settle = std::max(0.0, m_settle - dt);
        const bool nodding = m_nod > 0.0;
        m_nod = std::max(0.0, m_nod - dt);
        const double hov = (m_hovered || greeting || nodding) ? 1.0 : 0.0;

        const bool down = m_pressed || (m_swell && m_pullHolding) || greeting;
        const double maxScale = 1.0 + (2.0 * Layer::MaxGrowPx) / std::max(m_hostWidth, 1.0);
        const double targetScale = !m_swell ? 1.0
            : down ? std::min(Layer::PressScale, maxScale)
            : hov > 0.5 ? std::min(Layer::HoverScale, maxScale)
            : 1.0;

        moving |= stepSpring(m_pressSpring, (m_swell && down) ? 1.0 : 0.0, Springs::Press, dt);
        moving |= stepSpring(m_hoverXSpring, m_swell ? hov : 0.0, Springs::HoverX, dt);
        moving |= stepSpring(m_hoverYSpring, m_swell ? hov : 0.0, Springs::HoverY, dt);
        moving |= stepSpring(m_scaleSpring, targetScale, Springs::Press, dt);

        const int budCount = std::min(4, static_cast<int>(m_budSpecs.size()));
        const bool hasRow = budCount > 0;
        const bool hasDroplet = (m_dropletMode != 0);
        const bool apart = (m_dropletMode == 1) && (!m_buttonMode || !m_pressed || hasRow);

        if (hasDroplet) {
            const SpringSpec dSpec = hasRow ? (apart ? Springs::BudBody : Springs::BudIn) : (apart ? Springs::DropletOut : Springs::DropletIn);
            moving |= stepSpring(m_dropSpring, apart ? 1.0 : 0.0, dSpec, dt);
        }

        m_budClock = (hasRow && apart) ? (m_budClock + dt) : 0.0;
        for (int i = 0; i < budCount; ++i) {
            const double delay = Bud::Wait + (i > 0 ? Bud::Lead + (i - 1) * Bud::Stagger : 0.0);
            const bool out = apart && m_budClock >= delay;
            moving |= stepSpring(m_budSprings[i], out ? 1.0 : 0.0, out ? Springs::BudOut : Springs::BudIn, dt);
            if (apart && !out) {
                moving = true;
            }
        }
        m_closing = clampd(m_closing + (apart ? -1.0 : 1.0) * dt * 12.0);
        if (m_nodDue && (apart || m_dropSpring.x < Layer::NodAt)) {
            m_nodDue = false;
            if (m_hovered) {
                m_hoverXSpring.v += Layer::PulseKickX;
                m_hoverYSpring.v += Layer::PulseKickY;
            } else {
                m_nod = Layer::PulseDuration;
            }
        }

        m_bend = clampd(m_bend + ((greeting ? 1.0 : 0.0) - m_bend) * std::min(1.0, dt * (greeting ? Layer::PulseBendIn : Layer::PulseBendOut)));
        if (!greeting && m_bend < 0.004) m_bend = 0.0;
        m_bendFrom = clampd(m_bendFrom + (hov - m_bendFrom) * std::min(1.0, dt * (hov > m_bendFrom ? Layer::PulseBendEven : Layer::PulseBendBack)));

        if (greeting || nodding || m_nodDue || m_bend > 0.0) {
            moving = true;
        }

        // Pull physics
        if (m_pullHolding || m_pullX.x != 0.0 || m_pullY.x != 0.0 || m_pullX.v != 0.0 || m_pullY.v != 0.0 || m_driftX != 0.0 || m_driftY != 0.0) {
            const double w = std::max(m_hostWidth, 1.0);
            const double h = std::max(m_hostHeight, 1.0);
            const double size = std::max(w, h);
            const bool small = size <= Pull::SmallUntil;
            double tx = 0.0;
            double ty = 0.0;
            if (m_pullHolding) {
                const QPointF rest(m_sceneCenter.x() - m_pullX.x, m_sceneCenter.y() - m_pullY.x);
                const double dx = small
                    ? (m_pullNowScene.x() - m_pullPressScene.x()) - (rest.x() - m_pullStartCenterScene.x())
                    : m_pullNowScene.x() - clampd(m_pullNowScene.x(), rest.x() - w * 0.5, rest.x() + w * 0.5);
                const double dy = small
                    ? (m_pullNowScene.y() - m_pullPressScene.y()) - (rest.y() - m_pullStartCenterScene.y())
                    : m_pullNowScene.y() - clampd(m_pullNowScene.y(), rest.y() - h * 0.5, rest.y() + h * 0.5);
                const double limit = small
                    ? (Pull::SmallReach + Pull::SmallReachPerPx * size)
                    : std::min(Pull::ReachMax, Pull::Reach + Pull::ReachPerPx * size);
                tx = rubberBand(dx, limit, Pull::Resistance);
                ty = rubberBand(dy, limit, Pull::Resistance);
                if (dt > 0.0) {
                    m_driftX += ((rest.x() - m_pullLastRestScene.x()) / dt - m_driftX) * std::min(1.0, dt * Pull::DriftIn);
                    m_driftY += ((rest.y() - m_pullLastRestScene.y()) / dt - m_driftY) * std::min(1.0, dt * Pull::DriftIn);
                }
                m_pullLastRestScene = rest;
            } else {
                m_driftX = std::abs(m_driftX) < 1.0 ? 0.0 : m_driftX * std::exp(-dt * Pull::DriftOut);
                m_driftY = std::abs(m_driftY) < 1.0 ? 0.0 : m_driftY * std::exp(-dt * Pull::DriftOut);
            }
            const SpringSpec pullSpring = m_pullHolding
                ? SpringSpec{(2.0 * PI) / (Pull::Follow + Pull::FollowPerPx * size), 1.0}
                : SpringSpec{(2.0 * PI) / Pull::Release, 1.0 - Pull::ReleaseBounce};
            const bool mx = stepSpring(m_pullX, tx, pullSpring, dt);
            const bool my = stepSpring(m_pullY, ty, pullSpring, dt);
            if (m_pullHolding || mx || my || m_driftX != 0.0 || m_driftY != 0.0) {
                moving = true;
            }
        }

        // Pointer light (LIGHT)
        const bool held = m_pointerHeld || m_keyHeld;
        const double lightTarget = (Light::On && m_pointerLightEnabled && held) ? Light::Press : 0.0;
        const SpringSpec lightSpec = held
            ? SpringSpec{(2.0 * PI) / std::max(Light::Rise, 0.01), clampd(1.0 - Light::RiseBounce, 0.05, 1.0)}
            : SpringSpec{(2.0 * PI) / std::max(Light::Fade, 0.01), 1.0};
        moving |= stepSpring(m_lightSpring, lightTarget, lightSpec, dt);

        // Flash glow (GLOW)
        if (m_flashGlow.x > 0.0 || m_flashHold > 0.0 || m_pointerHeld || m_keyHeld) {
            const bool lit = (m_buttonMode && held) || m_flashHold > 0.0;
            const bool holding = m_flashHold > 0.0;
            m_flashHold = std::max(0.0, m_flashHold - dt);
            const auto tune = blendGlow(m_flashSmall, m_flashBrief);
            const bool ga = stepSpring(m_flashGlow, lit ? m_flashLevel : 0.0, lit ? tune.riseSpeed : tune.fadeSpeed, 1.0, dt);
            const bool gb = stepSpring(m_flashSpread, (lit || m_flashGlow.x > 0.004) ? 1.0 : 0.0, tune.spreadSpeed, 1.0, dt);
            if (holding || ga || (gb && m_flashGlow.x > 0.004)) {
                moving = true;
            }
        }
    }

    recompute(cursorScene, cursorMix);
    emit frameUpdated();
    // frameUpdated applies padding and the pull transforms synchronously.
    // Sampling before it would put the refracted picture a frame behind.
    updateSceneMetrics();
    updateBackdropMapping();

    // ShaderEffectSource already invalidates the material when its texture
    // changes. A live texture does not require a perpetual CPU spring timer.
    return moving;
}

bool GlassViewController::refreshSceneGeometry()
{
    if (!m_hostItem || !m_hostItem->isVisible())
        return false;
    const auto oldCenter = m_sceneCenter;
    const auto oldDpr = m_dpr;
    const auto oldTransform = m_lensToScene;
    updateSceneMetrics();
    updateBackdropMapping();
    return oldCenter != m_sceneCenter || oldDpr != m_dpr || oldTransform != m_lensToScene;
}

void GlassViewController::updateSceneMetrics()
{
    if (!m_hostItem) {
        m_sceneCenter = QPointF(m_hostWidth * 0.5, m_hostHeight * 0.5);
        m_dpr = 1.0;
        return;
    }

    if (auto *w = m_hostItem->window()) {
        m_dpr = w->effectiveDevicePixelRatio();
        auto *lens = m_glassItem ? m_glassItem.data() : m_hostItem.data();
        bool ok = false;
        m_lensToScene = lens->itemTransform(w->contentItem(), &ok);
        if (!ok)
            m_lensToScene = QTransform::fromScale(0, 0);
    } else {
        m_dpr = 1.0;
    }
    m_sceneCenter = m_hostItem->mapToScene(QPointF(m_hostWidth * 0.5, m_hostHeight * 0.5));

}

void GlassViewController::updateBackdropMapping()
{
    QVector4D rect(0, 0, 1, 1);
    QVector2D cross;
    float valid = 0;
    if (m_backdropItem && m_glassItem && m_backdropItem->window() == m_glassItem->window()
        && m_backdropItem->width() > 0 && m_backdropItem->height() > 0
        && m_glassItem->width() > 0 && m_glassItem->height() > 0) {
        const auto uv = [this](const QPointF &p) {
            const auto mapped = m_glassItem->mapToItem(m_backdropItem, p);
            return QPointF(mapped.x() / m_backdropItem->width(), mapped.y() / m_backdropItem->height());
        };
        // Keep both signed axes. A bounding rectangle loses rotation and flips.
        const auto origin = uv({});
        const auto x = uv({m_glassItem->width(), 0}) - origin;
        const auto y = uv({0, m_glassItem->height()}) - origin;
        rect = QVector4D(origin.x(), origin.y(), x.x(), y.y());
        cross = QVector2D(y.x(), x.y());
        valid = 1;
    }
    if (rect != m_uBackRect || cross != m_uBackCross || valid != m_uHasBackdrop) {
        m_uBackRect = rect;
        m_uBackCross = cross;
        m_uHasBackdrop = valid;
        emit backdropMappingChanged();
    }
}

void GlassViewController::recompute(const QPointF &cursorScene, double cursorMix)
{
    using namespace LiquidGlass;

    const double w = std::max(m_hostWidth, 2.0);
    const double h = std::max(m_hostHeight, 2.0);
    const double sh = std::max(1.0, m_restHeight > 0.0 ? m_restHeight : h);
    m_restHeightPx = sh;

    // Pull host displacement & stretch
    const double size = std::max(w, h);
    const bool small = size <= Pull::SmallUntil;
    const double mostStretch = (!m_pullEnabled || !m_swell) ? 0.0 : (small ? Pull::SmallStretchMax : Pull::StretchMax);
    auto stretchAlong = [&](const GlassSpringState &pull, double length, double drift) {
        return std::min(mostStretch, (Pull::Stretch * std::abs(pull.x)) / length
                                         + Pull::StretchPerSpeed * std::abs(pull.v)
                                         + Pull::StretchPerDrift * std::abs(drift));
    };
    const double kx = (!m_pullEnabled || !m_swell) ? 0.0 : stretchAlong(m_pullX, w, m_driftX);
    const double ky = (!m_pullEnabled || !m_swell) ? 0.0 : stretchAlong(m_pullY, h, m_driftY);
    const double psx = (1.0 + kx) / std::sqrt(1.0 + ky);
    const double psy = (1.0 + ky) / std::sqrt(1.0 + kx);

    const bool pullOn = std::abs(m_pullX.x) > 0.01 || std::abs(m_pullY.x) > 0.01;
    const bool evenPull = std::abs(psx - 1.0) < 1e-4 && std::abs(psy - 1.0) < 1e-4;
    const double growScale = std::max(0.5, m_scaleSpring.x);

    m_hostTx = pullOn ? m_pullX.x : 0.0;
    m_hostTy = pullOn ? m_pullY.x : 0.0;
    m_hostSx = growScale * (evenPull ? 1.0 : psx);
    m_hostSy = growScale * (evenPull ? 1.0 : psy);
    m_undoSx = evenPull ? 1.0 : (1.0 / psx);
    m_undoSy = evenPull ? 1.0 : (1.0 / psy);

    const double bendBy = m_bend * Layer::PulseBendAmount * 2.0 * Layer::HoverGrow;
    if (m_bend > 0.0) {
        m_bendSx = 1.0 + (bendBy * (m_hoverXSpring.x - m_bendFrom) * h) / w;
        m_bendSy = 1.0 + bendBy * (m_hoverYSpring.x - m_bendFrom);
    } else {
        m_bendSx = 1.0;
        m_bendSy = 1.0;
    }

    // Body dimensions
    const double p = clampd(m_pressSpring.x, -0.12, 1.15);
    const double pc = clampd(m_pressSpring.x);
    const double maxScale = 1.0 + (2.0 * Layer::MaxGrowPx) / w;
    const double k = m_swell ? (lerpd(1.0, std::min(Layer::PressScale, maxScale), p) / growScale) : 1.0;
    const double grow = m_swell ? ((h * Layer::HoverGrow) / growScale) : 0.0;

    const int budCount = std::min(4, static_cast<int>(m_budSpecs.size()));
    const bool isRow = budCount > 0;
    const bool hasDroplet = (m_dropletMode != 0);
    const double t = hasDroplet ? clampd(m_dropSpring.x, 0.0, isRow ? 1.2 : 1.06) : 0.0;

    // Budding layout calculation
    double budPull = 0.0;
    std::array<QPointF, 4> budPos{};
    std::array<double, 4> budRad{};
    if (isRow) {
        for (int i = 0; i < budCount; ++i) {
            const QVariantMap mp = m_budSpecs.at(i).toMap();
            budPos[i] = QPointF(mp.value(QStringLiteral("x")).toDouble(), mp.value(QStringLiteral("y")).toDouble());
            budRad[i] = mp.value(QStringLiteral("r"), 16.0).toDouble();
        }
        if (budCount > 1) {
            const double gapBetween = std::max(0.0, (budPos[1].x() - budRad[1]) - (budPos[0].x() + budRad[0]));
            budPull = std::max(0.0, w * 0.5 - ((budPos[0].x() - budRad[0]) - gapBetween));
        } else {
            budPull = std::max(0.0, w * 0.5 - (budPos[0].x() - budRad[0]));
        }
    }

    const double pullDist = isRow ? (budPull * t) : (h * (1.0 + Layer::DropletGap) * t);
    const double hy = ((h * 0.5) * k + grow * m_hoverYSpring.x) * (evenPull ? 1.0 : psy);
    const double hx = ((w * 0.5 - pullDist * 0.5) * k + grow * m_hoverXSpring.x) * (evenPull ? 1.0 : psx);
    const double dropX = ((w * 0.5 - h * 0.5) * k + grow * lerpd(m_hoverXSpring.x - m_hoverYSpring.x, m_hoverXSpring.x * 0.5, smoothstepd(0.0, 0.15, t))) * (evenPull ? 1.0 : psx);

    const double swing = isRow ? (std::ceil((budPos[budCount - 1].x() - (w * 0.5 - budPull)) * Bud::Overshoot) + 2.0) : 0.0;
    const double reach = std::max((w * 0.5) * k + grow * m_hoverXSpring.x, (!isRow && t > 0.001) ? (dropX + hy) : 0.0);

    const double meltPad = m_swell ? (std::ceil(Cohesion::softness(h) / 4.0) + 3.0) : 0.0;
    const bool castShadow = m_shadowScale > 0.0;
    const double softly = (m_swell ? 34.0 : 34.0 * 0.6) * std::max(0.05, m_shadowSoftness) * 1.5;
    const double below = ((m_swell ? 22.0 : 22.0 * 0.5) * std::max(0.0, m_shadowOffset) * 1.6 + softly) / DESIGN_HEIGHT;
    const double besideShadow = (castShadow && m_shadowSoftness > 1.0) ? (std::ceil((sh * softly) / DESIGN_HEIGHT) + 8.0) : 0.0;

    // Bezel metrics
    double bezelWidthPx = 0.0;
    if (m_bendMode == 2) {
        bezelWidthPx = (m_bendDepth <= 0.0)
            ? std::min(0.3 * std::min(w, h), 36.0)
            : (clampd(m_bendDepth) * std::min(w, h) * 0.5);
    }
    const double bezelBendPx = (bezelWidthPx > 0.0) ? (m_refraction * 0.5 * bezelWidthPx) : 0.0;
    const double outward = (bezelWidthPx > 0.0 && bezelBendPx < 0.0) ? (std::ceil(-bezelBendPx) + 2.0) : 0.0;

    auto besideFor = [&](double stretch) {
        return std::max({8.0, std::ceil(reach * (1.0 + stretch) - w * 0.5 + 2.0), meltPad, swing, besideShadow, outward});
    };
    auto aboveFor = [&](double stretch) {
        return std::max({10.0, std::ceil(hy * (1.0 + stretch) - h * 0.5 + 2.0), meltPad, std::ceil(besideShadow / 3.0), outward});
    };

    const double padX = besideFor(mostStretch);
    const double above = aboveFor(mostStretch);
    const double padBottom = std::max(!castShadow ? above : (std::round(sh * std::max(0.8, below + 0.08) + 4.0) + (besideShadow > 0.0 ? 8.0 : 0.0)), outward);
    const double padTop = above;

    m_padLeft = padX;
    m_padRight = padX;
    m_padTop = padTop;
    m_padBottom = padBottom;
    m_canvasW = w + 2.0 * padX;
    m_canvasH = h + padTop + padBottom;

    const double unit = sh / DESIGN_HEIGHT;
    m_designUnitPx = unit;

    const double pullRoomX = mostStretch > 0.0 ? (padX - besideFor(0.0)) : 0.0;
    const double pullRoomTop = mostStretch > 0.0 ? (above - aboveFor(0.0)) : 0.0;

    const double cxPx = padX + w * 0.5;
    const double cyPx = padTop + h * 0.5;
    const double bodyXPx = (-pullDist * 0.5) * k * (evenPull ? 1.0 : psx);

    m_bodyHxPx = std::max(hx, 0.5 * unit);
    m_bodyHyPx = std::max(hy, 0.5 * unit);
    m_bodyOffsetPx = bodyXPx;

    const double cornerPx = m_cornerRadius >= std::min(w, h) * 0.5 - 0.5 ? 999.0 : (m_cornerRadius * (hy / (h * 0.5)));
    const double bevelRaw = lerpd(DESIGN_HEIGHT * 0.42, 62.0, pc);
    const double radiusUnits = std::max(0.0, std::min({cornerPx, hx - 0.5, hy - 0.5}) / unit);
    m_bodyRadiusPx = radiusUnits * unit;
    const bool isPill = !m_hasExplicitCorners && m_cornerRadius >= std::min(w, h) * 0.5 - 0.5;
    const double bevelUnits = (isPill ? bevelRaw : std::min(bevelRaw, (radiusUnits) * 1.2)) * std::max(0.05, m_bevelScale);
    const double bandUnits = (m_clearMaterial && m_bendMode == 2 && bezelWidthPx > 0.0)
        ? (bezelWidthPx / unit)
        : (m_clearMaterial && !isPill && !hasDroplet ? bevelUnits * 0.35 * std::max(0.05, m_bendDepth) : 0.0);

    auto fieldCorner = [&](double r) {
        return std::min(std::max(r, bandUnits), std::max(0.0, (std::min(hx, hy) - 0.5) / unit));
    };

    double tl = radiusUnits, tr = radiusUnits, br = radiusUnits, bl = radiusUnits;
    if (m_hasExplicitCorners) {
        const double ratio = hy / (h * 0.5);
        tl = std::max(0.0, std::min({m_corners.x() * ratio, hx - 0.5, hy - 0.5}) / unit);
        tr = std::max(0.0, std::min({m_corners.y() * ratio, hx - 0.5, hy - 0.5}) / unit);
        br = std::max(0.0, std::min({m_corners.z() * ratio, hx - 0.5, hy - 0.5}) / unit);
        bl = std::max(0.0, std::min({m_corners.w() * ratio, hx - 0.5, hy - 0.5}) / unit);
    }
    m_fieldRadiusPx = fieldCorner(radiusUnits) * unit;
    m_bevelDesignUnits = std::max(bevelUnits, 2.0);

    const double strength = clampd(m_lightStrength, 0.0, 3.0);
    const double effectiveStrength = std::max(strength, 1e-4);

    m_uSize = QVector2D(static_cast<float>(m_canvasW), static_cast<float>(m_canvasH));
    m_uRoom = QVector2D(static_cast<float>(pullRoomX), static_cast<float>(pullRoomTop));
    m_uUnit = static_cast<float>(unit);
    m_uDevicePx = static_cast<float>(1.0 / (unit * m_dpr));
    m_uCssPx = static_cast<float>(1.0 / unit);
    m_uCenter = QVector2D(static_cast<float>(cxPx / unit), static_cast<float>(cyPx / unit));
    m_uHalf = QVector2D(static_cast<float>(std::max(hx / unit, 0.5)), static_cast<float>(std::max(hy / unit, 0.5)));
    m_uRadius = static_cast<float>(radiusUnits);
    m_uBevel = static_cast<float>(m_bevelDesignUnits);
    m_uBodyX = static_cast<float>(bodyXPx / unit);
    m_uBand = static_cast<float>(bandUnits);
    m_uCorners = QVector4D(static_cast<float>(tl), static_cast<float>(tr), static_cast<float>(br), static_cast<float>(bl));
    m_uFieldCorners = QVector4D(static_cast<float>(fieldCorner(tl)), static_cast<float>(fieldCorner(tr)), static_cast<float>(fieldCorner(br)), static_cast<float>(fieldCorner(bl)));

    // Single droplet vs budding chain
    const double bridge = h * 0.34 * (evenPull ? 1.0 : psy) * smoothstepd(0.0, 0.15, t) * (1.0 - smoothstepd(0.8, 1.0, t));
    const double dip = std::hypot(hy, (pullDist * k * (evenPull ? 1.0 : psx)) * 0.5) - hy;

    if (!isRow && t > 0.001) {
        const double dropK = lerpd(bridge, std::min(bridge, 4.0 * dip), m_closing);
        m_uDrop = QVector3D(static_cast<float>(dropX / unit), static_cast<float>(hy / unit), static_cast<float>(dropK / unit));
    } else {
        m_uDrop = QVector3D(0.0f, 0.0f, 0.0f);
    }

    m_budStates.clear();
    int activeDrops = 0;
    for (int i = 0; i < 4; ++i) {
        m_uDrops[i] = QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
    }
    if (isRow) {
        for (int i = 0; i < budCount; ++i) {
            const double d = std::min(m_budSprings[i].x, 1.0 + Bud::Overshoot);
            const double sz = lerpd(Bud::Seed, 1.0, smoothstepd(0.0, std::min(1.0, Bud::Grown + i * Bud::GrownStep), d));
            const double bx = lerpd(lerpd(budPos[0].x(), budPos[i].x(), clampd(Bud::From)), budPos[i].x(), d);
            QVariantMap st;
            st.insert(QStringLiteral("dx"), bx - budPos[i].x());
            st.insert(QStringLiteral("size"), sz);
            st.insert(QStringLiteral("out"), clampd(d));
            m_budStates.append(st);
            if (d > 0.001) {
                const double soft = sh * Bud::Softness * smoothstepd(0.0, 0.15, d) * (1.0 - smoothstepd(0.8, 1.0, d));
                m_uDrops[activeDrops++] = QVector4D(
                    static_cast<float>(bx / unit),
                    static_cast<float>(budPos[i].y() / unit),
                    static_cast<float>((budRad[i] * sz) / unit),
                    static_cast<float>((soft * (1.0 - 0.6 * m_closing)) / unit)
                );
            }
        }
    }
    m_uDropCount = static_cast<float>(activeDrops);

    // Melted blob
    if (m_blobEnabled && m_blobSoftness > 0.0) {
        m_uBlob = QVector4D(
            static_cast<float>(m_blobRect.x() / unit),
            static_cast<float>(m_blobRect.y() / unit),
            static_cast<float>(m_blobRect.z() / unit),
            static_cast<float>(m_blobRect.w() / unit)
        );
        m_uBlobShape = QVector2D(static_cast<float>(m_blobRadius / unit), static_cast<float>(m_blobSoftness / unit));
        m_uBlobNeck = QVector2D(static_cast<float>(m_blobNeck.x() / unit), static_cast<float>(m_blobNeck.y() / unit));
        m_uBlobFade = m_blobFade;
        m_uBlobMat = QVector4D(
            static_cast<float>(clampd(m_blobMaterial.x())),
            static_cast<float>(std::max(0.0f, m_blobMaterial.y()) / unit),
            std::max(0.05f, m_blobMaterial.z()),
            0.35f * std::max(0.05f, m_blobMaterial.w())
        );
        m_uBlobLine = QVector4D(
            static_cast<float>(std::max(0.0f, m_blobLine.x()) / unit),
            static_cast<float>(clampd(m_blobLine.y())),
            m_blobLine.z(),
            static_cast<float>(clampd(m_blobLine.w()))
        );
        m_uBlobLook = QVector4D(
            static_cast<float>(m_blobColor.redF()),
            static_cast<float>(m_blobColor.greenF()),
            static_cast<float>(m_blobColor.blueF()),
            static_cast<float>(std::max(0.0, m_blobSaturation))
        );
    } else {
        m_uBlob = QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        m_uBlobShape = QVector2D(0.0f, 0.0f);
        m_uBlobNeck = QVector2D(0.0f, 0.0f);
        m_uBlobFade = QVector2D(0.0f, 0.5f);
        m_uBlobMat = QVector4D(0.0f, 0.0f, 1.6f, 0.35f);
        m_uBlobLine = QVector4D(0.0f, 0.0f, 0.0f, 1.0f);
        m_uBlobLook = QVector4D(1.0f, 1.0f, 1.0f, 1.0f);
    }

    // Lighting & shadows
    m_uRim = static_cast<float>(0.55 * strength * m_rimIntensity);
    m_uCaustic = static_cast<float>(0.08 * strength * m_causticScale);
    m_uInner = static_cast<float>(0.1 * strength * m_innerScale);
    m_uTopRefl = static_cast<float>(0.3 * strength * m_reflectionScale);
    m_uTopBase = static_cast<float>(0.02 * strength * m_reflectionScale);
    m_uRimWidth = static_cast<float>(std::max(0.05, m_rimWidth));
    m_uFresnel = static_cast<float>(0.02 * m_fresnelScale);

    m_shadowNorm = (0.12 * lerpd(0.55, 1.0, pc) * std::max(0.0, m_shadowScale)) / effectiveStrength;
    m_shadowSoftNorm = 34.0 * lerpd(0.6, 1.0, pc) * std::max(0.05, m_shadowSoftness);
    m_shadowOffsetNorm = 22.0 * lerpd(0.5, 1.0, pc) * std::max(0.0, m_shadowOffset);
    m_uShadow = static_cast<float>(m_shadowNorm * effectiveStrength);
    m_uShadowSoft = static_cast<float>(m_shadowSoftNorm);
    m_uShadowOffset = static_cast<float>(m_shadowOffsetNorm);
    m_uShadowFlush = m_shadowFlush ? 1.0f : 0.0f;

    // Colors, border, outline
    m_uSurface = colorToVec3(m_surfaceColor);
    m_uColor = colorToVec3(m_tintColor);
    m_uEdgeClear = 0.2f;

    const double outlined = m_outlineAlpha > 0.0 ? std::max(0.0, m_outlineWidth) : 0.0;
    m_uBorder = (m_borderAlpha > 0.0) ? colorToVec3(m_borderColor) : m_uColor;
    m_uBorderWidth = (m_borderAlpha > 0.0) ? static_cast<float>((std::max(0.0, m_borderWidth) + outlined) / unit) : 0.0f;
    m_uBorderAlpha = static_cast<float>(clampd(m_borderAlpha));
    m_uOutline = QVector4D(colorToVec3(m_outlineColor), outlined > 0.0 ? static_cast<float>(clampd(m_outlineAlpha)) : 0.0f);
    m_uOutlineWidth = static_cast<float>(outlined / unit);

    // Refraction / blur / bend mode
    m_uTextured = m_clearMaterial ? 1.0f : 0.0f;
    m_refractDesignUnits = lerpd(44.0, 37.0, pc) * std::max(0.0, m_refraction);
    m_uRefract = m_clearMaterial ? static_cast<float>(m_refractDesignUnits) : 0.0f;
    m_uMag = static_cast<float>(std::max(0.0, m_magnification));
    m_uDisp = static_cast<float>(std::max(0.0, m_dispersion));
    m_uBlurCenter = static_cast<float>(std::max(0.0, m_clearBlur));
    m_uBlurEdge = static_cast<float>(std::max(0.0, m_clearBlurEdge));
    m_uBlurShift = static_cast<float>(std::log2(std::max((unit * m_dpr) / SHADER_DPR_REF, 1e-3)));
    m_uFrost = m_clearMaterial ? static_cast<float>(clampd(m_tintAmount)) : 0.0f;
    m_uFrostBlur = static_cast<float>(std::max(0.0, m_blurRadius) / unit);
    m_uFrostMix = static_cast<float>(clampd(m_frostMix));
    m_uFrostEdge = static_cast<float>(std::max(0.05, m_frostEdge));
    m_uSaturation = static_cast<float>(std::max(0.0, m_saturation));
    m_uBendCurve = static_cast<float>(std::max(0.05, m_bendCurve));
    m_uEdgeBand = static_cast<float>(0.35 * std::max(0.05, m_bendDepth));

    if (m_clearMaterial && m_bendMode == 1) {
        const double winW = m_hostItem && m_hostItem->window() ? m_hostItem->window()->width() : 1280.0;
        const double winH = m_hostItem && m_hostItem->window() ? m_hostItem->window()->height() : 800.0;
        const double rad = 0.065 * std::max(0.0, m_refraction);
        m_uRadial = QVector2D(static_cast<float>((rad * winW) / unit), static_cast<float>((rad * winH) / unit));
    } else {
        m_uRadial = QVector2D(0.0f, 0.0f);
    }

    if (m_clearMaterial && m_bendMode == 2 && bezelWidthPx > 0.0) {
        m_uBezel = QVector4D(
            static_cast<float>(bezelWidthPx / unit),
            static_cast<float>(bezelBendPx / unit),
            static_cast<float>(clampd(m_zoom, 0.25, 8.0)),
            static_cast<float>(0.2 * std::max(0.0, m_dispersion))
        );
        m_uBezelShine = static_cast<float>(clampd(m_rimShine));
    } else {
        m_uBezel = QVector4D(0.0f, 0.0f, 1.0f, 0.0f);
        m_uBezelShine = 0.0f;
    }

    // The shader normal is in lens space. Use the same basis for the light,
    // including when an ancestor rotates, mirrors or scales the control.
    const double mix = m_cursorLightEnabled ? cursorMix : 0.0;
    m_aimRad = -PI * 0.5;
    if (mix > 0.0) {
        auto *lens = m_glassItem ? m_glassItem.data() : m_hostItem.data();
        const QPointF delta = lens ? lens->mapFromScene(cursorScene) - lens->mapFromScene(m_sceneCenter)
                                   : cursorScene - m_sceneCenter;
        if (std::hypot(delta.x(), delta.y()) > 0.5)
            m_aimRad = std::round(std::atan2(delta.y(), delta.x()) * (360.0 / PI)) * PI / 360.0;
    }
    m_uLightDir = QVector2D(static_cast<float>(std::cos(m_aimRad)), static_cast<float>(std::sin(m_aimRad)));
    m_uLightMix = static_cast<float>(mix);

    // Glow & Light
    if (m_useCustomGlow) {
        m_uGlow = QVector4D(
            static_cast<float>(m_customGlow.x() / unit),
            static_cast<float>(m_customGlow.y() / unit),
            static_cast<float>(m_customGlow.z() / unit),
            std::max(0.0f, m_customGlow.w())
        );
        m_uGlowHalo = m_customGlowHalo;
        m_uGlowBlob = static_cast<float>(clampd(m_customGlowBlob));
    } else if (m_flashGlow.x > 0.004) {
        const auto tune = blendGlow(m_flashSmall, m_flashBrief);
        const double far = clampd(m_flashSpread.x);
        const double rScale = m_flashChoice ? (tune.selectReach + tune.selectSpread * far) : (tune.reach + tune.spread * far);
        const double gx = m_flashX / growScale;
        const double gy = m_flashY / growScale;
        const double gr = m_flashHeight * rScale;
        const double ga = std::max(0.0, m_flashGlow.x) * tune.amount;
        m_uGlow = QVector4D(static_cast<float>(gx / unit), static_cast<float>(gy / unit), static_cast<float>(gr / unit), static_cast<float>(ga));
        m_uGlowHalo = m_flashHalo ? QVector2D(1.0f, static_cast<float>(tune.halo)) : QVector2D(0.0f, 0.0f);
        m_uGlowBlob = 1.0f;
    } else {
        m_uGlow = QVector4D(0.0f, 0.0f, 1.0f, 0.0f);
        m_uGlowHalo = QVector2D(0.0f, 0.0f);
        m_uGlowBlob = 1.0f;
    }

    const double shine = (Light::On && m_pointerLightEnabled) ? clampd(m_lightSpring.x) : 0.0;
    if (shine > 0.0) {
        const double pageL = 0.2126 * m_surfaceColor.redF() + 0.7152 * m_surfaceColor.greenF() + 0.0722 * m_surfaceColor.blueF();
        const double side = std::max(hx, hy);
        const double span = clampd(Light::Size * 2.0 * side, Light::SizeMin, std::max(Light::SizeMin, Light::SizeMax));
        const double lw = shine * clampd(lerpd(Light::StrengthDark, Light::Strength, smoothstepd(0.25, 0.6, pageL)));
        m_uLight = QVector4D(static_cast<float>(m_lightX / unit), static_cast<float>(m_lightY / unit), static_cast<float>(span / unit), static_cast<float>(lw));
    } else {
        m_uLight = QVector4D(0.0f, 0.0f, 1.0f, 0.0f);
    }

    // Mirror constants
    const double mf = mirrorFactor();
    const double reached = mirrorReachPx();
    const double deep = mirrorDepthPx();
    const double clearFactor = m_clearMaterial ? clampd((1.0 - clampd(m_tintAmount)) / 0.4) : 0.0;
    const double shares = std::max(Mirror::Near + Mirror::Mid + Mirror::Far, 1e-3);
    m_uMirror = QVector4D(
        static_cast<float>(clampd(Mirror::Line) * mf),
        static_cast<float>(Mirror::Band * mf),
        static_cast<float>(deep / unit),
        static_cast<float>(clampd(Mirror::Dim))
    );
    m_uReach = static_cast<float>(reached / unit);
    m_uSoft = static_cast<float>((std::max(0.0, Mirror::Soft) * reached) / unit);
    m_uSeen = QVector4D(
        static_cast<float>(Mirror::Near / shares),
        static_cast<float>(Mirror::Mid / shares),
        static_cast<float>(Mirror::Far / shares),
        static_cast<float>(std::max(0.0, Mirror::Gain))
    );
    m_uBounce = QVector2D(static_cast<float>(std::max(0.0, Mirror::Bounce)), static_cast<float>(clampd(Mirror::Tint) * clearFactor));
    m_uFall = static_cast<float>(std::max(0.05, Mirror::Fall));
    m_uUnder = QVector2D(static_cast<float>(std::max(0.0, Mirror::Under)), static_cast<float>(std::max(Mirror::Under + 1e-3, Mirror::UnderFull)));
}

double GlassViewController::mirrorFactor() const
{
    if (!m_clearMaterial || m_uHasBackdrop < 0.5f) {
        return 0.0;
    }
    const double clear = LiquidGlass::clampd((1.0 - LiquidGlass::clampd(m_tintAmount)) / 0.4);
    return LiquidGlass::clampd(m_lightStrength, 0.0, 3.0) * std::max(0.0, m_mirrorScale) * clear;
}

double GlassViewController::mirrorReachPx() const
{
    if (mirrorFactor() <= 1e-3) {
        return 0.0;
    }
    return LiquidGlass::clampd(m_restHeightPx * LiquidGlass::Mirror::Reach, LiquidGlass::Mirror::ReachMin, std::max(LiquidGlass::Mirror::ReachMin, LiquidGlass::Mirror::ReachMax));
}

double GlassViewController::mirrorDepthPx() const
{
    const double reached = mirrorReachPx();
    return std::max(0.01, LiquidGlass::Mirror::Depth) * std::max(1.0, std::min({m_bodyHxPx, m_bodyHyPx, reached > 0.0 ? reached : 1e9}));
}

bool GlassViewController::canCohere() const
{
    if (!m_enabled || !m_buttonMode || !m_hostItem || !m_hostItem->window()
        || !m_hostItem->isVisible() || m_hostWidth < 2.0 || m_hostHeight < 2.0
        || !m_lensToScene.isAffine() || !m_lensToScene.isInvertible())
        return false;
    for (auto *item = m_hostItem.data(); item; item = item->parentItem()) {
        if (item->opacity() <= 0) return false;
    }
    return true;
}

QQuickWindow *GlassViewController::window() const
{
    return m_hostItem ? m_hostItem->window() : nullptr;
}

void GlassViewController::clearCohesion()
{
    if (m_uNearCount == 0.0f) {
        return;
    }
    m_uNearCount = 0.0f;
    for (int i = 0; i < 4; ++i) {
        m_uNear[i] = {};
        m_uNearShape[i] = {};
        m_uNearTint[i] = {};
        m_uNearLine[i] = {};
        m_uNearLook[i] = {};
        m_uNearShade[i] = {};
        m_uNearMirror[i] = {};
        m_uNearGlow[i] = {};
        m_uNearLight[i] = {};
        m_uNearPair[i] = {};
    }
    emit frameUpdated();
}

void GlassViewController::applyCohesion(const std::array<NeighborInput, 4> &neighbors, int count)
{
    const double duA = m_designUnitPx;
    const double to = 1.0 / std::max(duA, 1e-4);
    const double mineMirror = mirrorFactor();

    m_uNearCount = static_cast<float>(count);
    for (int i = 0; i < 4; ++i) {
        if (i >= count || !neighbors[i].other) {
            m_uNear[i] = {};
            m_uNearShape[i] = {};
            m_uNearTint[i] = {};
            m_uNearLine[i] = {};
            m_uNearLook[i] = {};
            m_uNearShade[i] = {};
            m_uNearMirror[i] = {};
            m_uNearGlow[i] = {};
            m_uNearLight[i] = {};
            m_uNearPair[i] = {};
            continue;
        }
        GlassViewController *b = neighbors[i].other;
        const auto &neighbor = neighbors[i];
        const double sx = neighbor.scaleX;
        const double sy = neighbor.scaleY;
        const double size = std::min(std::abs(sx), std::abs(sy));
        const double duB = b->m_designUnitPx * size;
        const auto delta = neighbor.centerDelta;

        m_uNear[i] = QVector4D(
            static_cast<float>((delta.x() + b->m_bodyOffsetPx * sx) * to),
            static_cast<float>(delta.y() * to),
            static_cast<float>(b->m_bodyHxPx * std::abs(sx) * to),
            static_cast<float>(b->m_bodyHyPx * std::abs(sy) * to)
        );
        m_uNearShape[i] = QVector4D(
            static_cast<float>(b->m_bodyRadiusPx * size * to),
            static_cast<float>(b->m_fieldRadiusPx * size * to),
            static_cast<float>(std::max(neighbors[i].k * to, 1e-3)),
            static_cast<float>(b->m_bevelDesignUnits * duB * to)
        );
        m_uNearTint[i] = QVector4D(b->m_uColor, b->m_clearMaterial ? b->m_uFrost : 0.0f);
        m_uNearLine[i] = QVector4D(b->m_uBorder, b->m_uBorderWidth > 0.0f ? b->m_uBorderAlpha : 0.0f);
        m_uNearLook[i] = QVector4D(
            static_cast<float>(b->m_refractDesignUnits * duB * to),
            b->m_clearMaterial ? 1.0f : 0.0f,
            static_cast<float>(b->m_borderWidth * size * to),
            static_cast<float>(b->m_aimRad)
        );
        m_uNearShade[i] = QVector4D(
            b->m_uShadow,
            static_cast<float>(b->m_shadowSoftNorm * duB * to),
            static_cast<float>(b->m_shadowOffsetNorm * duB * to),
            static_cast<float>(duB * to)
        );
        m_uNearMirror[i] = QVector4D(
            static_cast<float>(b->mirrorDepthPx() * size * to),
            static_cast<float>(b->mirrorReachPx() * size * to),
            static_cast<float>(std::max(0.0, LiquidGlass::Mirror::Soft) * b->mirrorReachPx() * size * to),
            mineMirror > 0.0 ? static_cast<float>(b->mirrorFactor() / mineMirror) : 0.0f
        );
        m_uNearGlow[i] = QVector4D(
            static_cast<float>((delta.x() + b->m_uGlow.x() * b->m_designUnitPx * sx) * to),
            static_cast<float>((delta.y() + b->m_uGlow.y() * b->m_designUnitPx * sy) * to),
            static_cast<float>(b->m_uGlow.z() * duB * to),
            b->m_uGlow.w()
        );
        m_uNearLight[i] = QVector4D(
            static_cast<float>((delta.x() + b->m_uLight.x() * b->m_designUnitPx * sx) * to),
            static_cast<float>((delta.y() + b->m_uLight.y() * b->m_designUnitPx * sy) * to),
            static_cast<float>(b->m_uLight.z() * duB * to),
            b->m_uLight.w()
        );
        m_uNearPair[i] = QVector2D(neighbor.above ? 1.0f : 0.0f, static_cast<float>(neighbor.join));
    }
    emit frameUpdated();
}
