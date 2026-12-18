// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/glass/physics.ts & runtime.ts (MIT)

#include "GlassControlController.h"
#include "GlassEngine.h"

#include <QQuickWindow>
#include <algorithm>
#include <cmath>

namespace {
constexpr double PI = 3.14159265358979323846;

QVector3D toVec3(const QColor &c)
{
    return QVector3D(static_cast<float>(c.redF()),
                     static_cast<float>(c.greenF()),
                     static_cast<float>(c.blueF()));
}

struct ScaledOptics {
    double refraction = 37.0;
    double restRefraction = 6.0;
    double bevelWidth = 62.0;
    double cornerRadius = 126.0;
    double magnification = 0.0;
    double dispersion = 0.12;
    double blurCenter = 0.35;
    double blurEdge = 2.2;
    double frostBlur = 4.0;
    double rimIntensity = 0.55;
    double topReflection = 0.3;
    double innerShading = 0.1;
    double causticStrength = 0.08;
    double shadowOpacity = 0.12;
    double shadowSoftness = 34.0;
    double shadowOffset = 22.0;
};

ScaledOptics scaleOptics(const ScaledOptics &base, double k)
{
    ScaledOptics out = base;
    out.refraction *= k;
    out.restRefraction *= k;
    out.bevelWidth *= k;
    out.cornerRadius *= k;
    out.shadowSoftness *= k;
    out.shadowOffset *= k;
    return out;
}
} // namespace

GlassControlController::GlassControlController(QObject *parent)
    : QObject(parent)
{
    if (auto *eng = GlassEngine::instance()) {
        eng->registerControl(this);
    }
}

GlassControlController::~GlassControlController()
{
    if (auto *eng = GlassEngine::instance()) {
        eng->unregisterControl(this);
    }
}

void GlassControlController::setKind(ControlKind k)
{
    if (m_kind == k) return;
    m_kind = k;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setHostItem(QQuickItem *item)
{
    if (m_hostItem == item) return;
    if (m_hostItem) disconnect(m_hostItem, nullptr, this, nullptr);
    m_hostItem = item;
    if (m_hostItem) {
        connect(m_hostItem, &QQuickItem::windowChanged, this, [this](QQuickWindow *w) {
            if (w && GlassEngine::instance()) GlassEngine::instance()->trackWindow(w);
            GlassEngine::instance()->wake();
        });
        connect(m_hostItem, &QQuickItem::visibleChanged, this, [] { GlassEngine::instance()->wake(); });
        if (m_hostItem->window() && GlassEngine::instance()) {
            GlassEngine::instance()->trackWindow(m_hostItem->window());
        }
    }
    emit hostItemChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setUnit(double u)
{
    if (qFuzzyCompare(m_unit, u)) return;
    m_unit = std::max(0.05, u);
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setCanvasWidth(double w)
{
    if (qFuzzyCompare(m_canvasWidth, w)) return;
    m_canvasWidth = w;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setCanvasHeight(double h)
{
    if (qFuzzyCompare(m_canvasHeight, h)) return;
    m_canvasHeight = h;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setTrackLength(double l)
{
    if (qFuzzyCompare(m_trackLength, l)) return;
    m_trackLength = l;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setPressed(bool p)
{
    if (m_pressed == p) return;
    m_pressed = p;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setChecked(bool c)
{
    if (m_checked == c) return;
    m_checked = c;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setTargetFraction(double f)
{
    const double clamped = LiquidGlass::clampd(f);
    if (qFuzzyCompare(m_targetFraction, clamped)) return;
    m_targetFraction = clamped;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setDragging(bool d)
{
    if (m_dragging == d) return;
    m_dragging = d;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setDragPosition(double p)
{
    const double clamped = LiquidGlass::clampd(p);
    if (qFuzzyCompare(m_dragPosition, clamped)) return;
    m_dragPosition = clamped;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setSurfaceColor(const QColor &c)
{
    if (m_surfaceColor == c) return;
    m_surfaceColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setFrostCenterColor(const QColor &c)
{
    if (m_frostCenterColor == c) return;
    m_frostCenterColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setFrostEdgeColor(const QColor &c)
{
    if (m_frostEdgeColor == c) return;
    m_frostEdgeColor = c;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setCursorLight(bool c)
{
    if (m_cursorLight == c) return;
    m_cursorLight = c;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setRestFrost(double f)
{
    if (qFuzzyCompare(m_restFrost, f)) return;
    m_restFrost = f;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setLensScale(double s)
{
    if (qFuzzyCompare(m_lensScale, s)) return;
    m_lensScale = s;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setRefraction(double r)
{
    if (qFuzzyCompare(m_refraction, r)) return;
    m_refraction = r;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setDispersion(double d)
{
    if (qFuzzyCompare(m_dispersion, d)) return;
    m_dispersion = d;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setRimIntensity(double r)
{
    if (qFuzzyCompare(m_rimIntensity, r)) return;
    m_rimIntensity = r;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setMagnification(double m)
{
    if (qFuzzyCompare(m_magnification, m)) return;
    m_magnification = m;
    emit appearanceChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setMotionStretch(double s)
{
    if (qFuzzyCompare(m_motionStretch, s)) return;
    m_motionStretch = s;
    emit configChanged();
}

void GlassControlController::setMotionSmoothing(double s)
{
    if (qFuzzyCompare(m_motionSmoothing, s)) return;
    m_motionSmoothing = s;
    emit configChanged();
}

void GlassControlController::setPressSpeed(double s)
{
    if (qFuzzyCompare(m_pressSpeed, s)) return;
    m_pressSpeed = s;
    emit configChanged();
}

void GlassControlController::setPressBounce(double b)
{
    if (qFuzzyCompare(m_pressBounce, b)) return;
    m_pressBounce = b;
    emit configChanged();
}

void GlassControlController::setKnobBounce(double b)
{
    if (qFuzzyCompare(m_knobBounce, b)) return;
    m_knobBounce = b;
    emit configChanged();
}

void GlassControlController::setCheckboxSwell(double s)
{
    if (qFuzzyCompare(m_checkboxSwell, s)) return;
    m_checkboxSwell = s;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::setCheckboxRadius(double r)
{
    if (qFuzzyCompare(m_checkboxRadius, r)) return;
    m_checkboxRadius = r;
    emit configChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::pointerPressed(double localX, double localY)
{
    m_pressed = true;
    m_lightX = localX / std::max(m_unit, 1e-4) - m_uCenter.x();
    m_lightY = localY / std::max(m_unit, 1e-4) - m_uCenter.y();
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::pointerReleased()
{
    m_pressed = false;
    emit stateChanged();
    if (GlassEngine::instance()) GlassEngine::instance()->wake();
}

void GlassControlController::snapToTarget()
{
    if (m_kind == SliderKind) {
        m_valueSpring = {m_targetFraction, 0.0};
    } else if (m_kind == SwitchKind) {
        m_valueSpring = {m_checked ? 1.0 : 0.0, 0.0};
    } else {
        m_fillSpring = {m_checked ? 1.0 : 0.0, 0.0};
    }
    auto *engine = GlassEngine::instance();
    recompute(engine->cursorPos(), engine->cursorMixFor(m_hostItem ? m_hostItem->window() : nullptr));
    emit frameUpdated();
}

bool GlassControlController::sceneGeometryChanged(const QPointF &cursorScene, double cursorMix) const
{
    if (!m_hostItem || !m_hostItem->isVisible() || !m_hostItem->window())
        return false;
    if (m_dpr != m_hostItem->window()->effectiveDevicePixelRatio())
        return true;
    return m_cursorLight && cursorMix > 0.0 && m_hostItem->mapFromScene(cursorScene) != m_localCursor;
}

bool GlassControlController::step(double dt, bool reducedMotion, const QPointF &cursorScene, double cursorMix)
{
    using namespace LiquidGlass;
    if (m_hostItem && !m_hostItem->isVisible()) return false;
    bool moving = false;

    if (reducedMotion) {
        if (m_kind == SliderKind) {
            m_valueSpring = {m_targetFraction, 0.0};
            m_pressSpring = {m_pressed ? 1.0 : 0.0, 0.0};
            m_stretch = 0.0;
        } else if (m_kind == SwitchKind) {
            const double t = m_dragging ? m_dragPosition : (m_checked ? 1.0 : 0.0);
            m_valueSpring = {t, 0.0};
            m_pressSpring = {m_pressed ? 1.0 : 0.0, 0.0};
        } else {
            m_fillSpring = {m_checked ? 1.0 : 0.0, 0.0};
            m_pressSpring = {m_pressed ? 1.0 : 0.0, 0.0};
        }
        m_lightSpring = {m_pressed ? Light::Press : 0.0, 0.0};
    } else {
        if (m_kind == SliderKind) {
            moving |= stepSpring(m_valueSpring, m_targetFraction, std::max(m_motionSmoothing, 0.01), 1.0, dt);
            const double len = std::max(m_trackLength / m_unit, 1.0);
            const double speed = m_valueSpring.v * len;
            const double targetStretch = std::clamp(speed * 3e-5 * m_motionStretch, -0.04, 0.04);
            m_stretch += (targetStretch - m_stretch) * std::min(1.0, dt * 18.0);
            const double zeta = std::clamp(1.0 - m_pressBounce, 0.05, 1.0);
            moving |= stepSpring(m_pressSpring, m_pressed ? 1.0 : 0.0, std::max(m_pressSpeed, 0.01), zeta, dt);
            if (std::abs(m_stretch) > 1e-4) moving = true;
        } else if (m_kind == SwitchKind) {
            const double target = m_dragging ? m_dragPosition : (m_checked ? 1.0 : 0.0);
            const bool travelling = !m_dragging && std::abs(m_valueSpring.x - target) > 0.08;
            moving |= m_dragging
                ? stepSpring(m_valueSpring, target, 40.0, 1.0, dt)
                : stepSpring(m_valueSpring, target, 15.0, std::clamp(1.0 - m_knobBounce, 0.05, 1.0), dt);
            moving |= stepSpring(m_pressSpring, (m_pressed || travelling) ? 1.0 : 0.0, Springs::Press, dt);
        } else {
            moving |= stepSpring(m_fillSpring, m_checked ? 1.0 : 0.0, 18.0, 1.0, dt);
            moving |= stepSpring(m_pressSpring, m_pressed ? 1.0 : 0.0, Springs::Press, dt);
        }

        const SpringSpec lSpec = m_pressed
            ? SpringSpec{(2.0 * PI) / std::max(Light::Rise, 0.01), clampd(1.0 - Light::RiseBounce, 0.05, 1.0)}
            : SpringSpec{(2.0 * PI) / std::max(Light::Fade, 0.01), 1.0};
        moving |= stepSpring(m_lightSpring, (Light::On && m_pressed) ? Light::Press : 0.0, lSpec, dt);
    }

    recompute(cursorScene, cursorMix);
    emit frameUpdated();
    return moving;
}

void GlassControlController::recompute(const QPointF &cursorScene, double cursorMix)
{
    using namespace LiquidGlass;

    const double dpr = (m_hostItem && m_hostItem->window())
        ? m_hostItem->window()->effectiveDevicePixelRatio()
        : 1.0;
    m_dpr = dpr;

    ScaledOptics baseOptics;
    baseOptics.refraction = m_refraction;
    baseOptics.dispersion = m_dispersion;
    baseOptics.rimIntensity = m_rimIntensity;
    baseOptics.magnification = m_magnification;

    double cx = 0.0, cy = 0.0, hx = 50.0, hy = 25.0, radius = 25.0;
    double bevel = 40.0, refract = 20.0, mag = 0.0, disp = 0.12;
    double blurC = 0.35, blurE = 2.2, frost = 0.0, rim = 0.55;
    double caustic = 0.08, inner = 0.1, topRefl = 0.3;
    double shOp = 0.12, shSoft = 34.0, shOff = 22.0;
    double sx = 1.0, sy = 1.0;

    auto applyPressed = [&](double press, double restW, double restH, double lensW, double lensH, double restFrost, const ScaledOptics &o) {
        const double p = std::clamp(press, -0.12, 1.15);
        const double pc = clampd(press);
        hx = lerpd(restW * 0.5, lensW * 0.5, p);
        hy = lerpd(restH * 0.5, lensH * 0.5, p);
        frost = restFrost * (1.0 - pc);
        const double clear = 1.0 - frost;
        radius = std::min(lerpd(restH * 0.5, o.cornerRadius, pc), std::min(hx, hy) - 1.0);
        bevel = std::max(lerpd(restH * 0.42, o.bevelWidth, pc), 2.0);
        refract = lerpd(o.restRefraction, o.refraction, pc) * lerpd(0.06, 1.0, clear);
        mag = o.magnification * pc;
        disp = o.dispersion * clear;
        blurC = lerpd(o.blurCenter, o.frostBlur, frost);
        blurE = lerpd(o.blurEdge, o.frostBlur, frost);
        rim = o.rimIntensity * lerpd(0.04, 1.0, clear);
        caustic = o.causticStrength * clear;
        inner = o.innerShading * clear;
        topRefl = o.topReflection * clear;
        shOp = o.shadowOpacity * lerpd(0.55, 1.0, pc) * clear;
        shSoft = o.shadowSoftness * lerpd(0.6, 1.0, pc);
        shOff = o.shadowOffset * lerpd(0.5, 1.0, pc);
    };

    if (m_kind == SliderKind) {
        constexpr double restW = 132.0, restH = 68.0, lensW = 245.0, lensH = 120.0, pressLead = 22.0;
        const double minScale = restH / lensH;
        const double scale = std::clamp(m_lensScale, minScale, 1.0);
        const ScaledOptics o = qFuzzyCompare(scale, 1.0) ? baseOptics : scaleOptics(baseOptics, scale);
        applyPressed(m_pressSpring.x, restW, restH, lensW * scale, lensH * scale, m_restFrost, o);
        const double pc = clampd(m_pressSpring.x);
        const double inset = hx * (1.0 - 0.44 * pc);
        const double marginX = 80.0;
        const double len = std::max(m_trackLength / m_unit, 1.0);
        cx = marginX + (len <= 2 * inset ? len / 2 : std::clamp(m_valueSpring.x * len - pressLead * scale * pc, inset, len - inset));
        cy = 80.0; // MARGIN.top
        sx = 1.0 + m_stretch;
        sy = 1.0 - m_stretch * 0.45;
    } else if (m_kind == SwitchKind) {
        constexpr double trackW = 137.0, trackH = 60.0, knobW = 81.0, knobH = 51.0;
        constexpr double pad = (trackH - knobH) * 0.5;
        constexpr double travel = trackW - knobW - pad * 2.0;
        constexpr double marginX = 60.0, marginTop = 50.0;
        const double k = (knobH * m_lensScale) / 120.0;
        ScaledOptics o = scaleOptics(baseOptics, k);
        o.cornerRadius = 999.0;
        applyPressed(m_pressSpring.x, knobW, knobH, knobW * m_lensScale, knobH * m_lensScale, 1.0, o);
        cx = marginX + pad + knobW * 0.5 + m_valueSpring.x * travel;
        cy = marginTop + trackH * 0.5;
    } else {
        constexpr double box = 100.0, marginX = 40.0, marginTop = 40.0, cap = 1.2, restBend = 0.55;
        const double k = (box * cap * m_checkboxSwell) / 120.0;
        ScaledOptics o = scaleOptics(baseOptics, k);
        o.restRefraction = o.refraction * restBend;
        o.cornerRadius = m_checkboxRadius * cap * m_checkboxSwell;
        applyPressed(m_pressSpring.x, box * cap, box * cap, box * cap * m_checkboxSwell, box * cap * m_checkboxSwell, 0.0, o);
        radius = m_checkboxRadius * (hy / (box * 0.5));
        cx = marginX + box * 0.5;
        cy = marginTop + box * 0.5;
    }

    // Cursor aim
    double aim = -PI * 0.5;
    double lMix = m_cursorLight ? cursorMix : 0.0;
    if (m_hostItem && lMix > 0.0) {
        // The texture includes a margin around the track. The actual host does not.
        const double x = m_kind == SliderKind ? cx - 80 : (m_kind == SwitchKind ? cx - 60 : cx - 40);
        m_localCursor = m_hostItem->mapFromScene(cursorScene);
        const double dx = m_localCursor.x() - x * m_unit;
        const double dy = m_localCursor.y() - m_hostItem->height() / 2;
        if (std::hypot(dx, dy) > 0.5) {
            aim = (std::round(std::atan2(dy, dx) * (360.0 / PI)) * PI) / 360.0;
        }
    }

    const double shine = Light::On ? clampd(m_lightSpring.x) : 0.0;
    const double pageL = 0.2126 * m_surfaceColor.redF() + 0.7152 * m_surfaceColor.greenF() + 0.0722 * m_surfaceColor.blueF();
    const double span = clampd(Light::Size * 2.0 * std::max(hx, hy) * m_unit, Light::SizeMin, std::max(Light::SizeMin, Light::SizeMax)) / m_unit;
    const double lw = shine * clampd(lerpd(Light::StrengthDark, Light::Strength, smoothstepd(0.25, 0.6, pageL)));

    m_uSize = QVector2D(static_cast<float>(m_canvasWidth), static_cast<float>(m_canvasHeight));
    m_uUnit = static_cast<float>(m_unit);
    m_uDevicePx = static_cast<float>(1.0 / (m_unit * dpr));
    m_uBlurShift = static_cast<float>(std::log2(std::max((m_unit * dpr) / SHADER_DPR_REF, 1e-3)));
    m_uCenter = QVector2D(static_cast<float>(cx), static_cast<float>(cy));
    m_uStretch = QVector2D(static_cast<float>(sx), static_cast<float>(sy));
    m_uHalf = QVector2D(static_cast<float>(hx), static_cast<float>(hy));
    m_uRadius = static_cast<float>(radius);
    m_uBevel = static_cast<float>(bevel);
    m_uRefract = static_cast<float>(refract);
    m_uShift = QVector2D(0.0f, 0.0f);
    m_uMag = static_cast<float>(mag);
    m_uDisp = static_cast<float>(disp);
    m_uBlurC = static_cast<float>(blurC);
    m_uBlurE = static_cast<float>(blurE);
    m_uFrost = static_cast<float>(frost);
    m_uRim = static_cast<float>(rim);
    m_uCaustic = static_cast<float>(caustic);
    m_uInner = static_cast<float>(inner);
    m_uTopRefl = static_cast<float>(topRefl);
    m_uShSoft = static_cast<float>(shSoft);
    m_uShOff = static_cast<float>(shOff);
    m_uShOp = static_cast<float>(shOp);
    m_uSurface = toVec3(m_surfaceColor);
    m_uFrostCenter = toVec3(m_frostCenterColor);
    m_uFrostEdge = toVec3(m_frostEdgeColor);
    m_uLightDir = QVector2D(static_cast<float>(std::cos(aim)), static_cast<float>(std::sin(aim)));
    m_uLightMix = static_cast<float>(lMix);
    m_uLight = QVector4D(static_cast<float>(m_lightX), static_cast<float>(m_lightY), static_cast<float>(span), static_cast<float>(lw));
    m_uLensOn = 1.0f;
    m_uFgHide = 0.0f;
}
