// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#include "GlassEngine.h"
#include "GlassConstants.h"
#include "GlassControlController.h"
#include "GlassSpring.h"
#include "GlassTheme.h"
#include "GlassViewController.h"

#include <QCoreApplication>
#include <QEvent>
#include <QHoverEvent>
#include <QJSEngine>
#include <QMouseEvent>
#include <algorithm>
#include <cmath>
#include <vector>

namespace {
GlassEngine *s_engineInstance = nullptr;

// Resolve stacking at the first pair of siblings under the common parent.
// Equal z values are common in Rows and must still have a single top layer.
bool paintsAbove(QQuickItem *item, QQuickItem *other)
{
    if (!item || !other || item == other)
        return false;
    auto depth = [](QQuickItem *p) {
        int n = 0;
        for (; p; p = p->parentItem()) ++n;
        return n;
    };
    const auto depthDelta = depth(item) - depth(other);
    for (int i = 0; i < depthDelta; ++i) {
        if (item->parentItem() == other) return item->z() >= 0;
        item = item->parentItem();
    }
    for (int i = 0; i < -depthDelta; ++i) {
        if (other->parentItem() == item) return other->z() < 0;
        other = other->parentItem();
    }
    while (item->parentItem() != other->parentItem()) {
        item = item->parentItem();
        other = other->parentItem();
    }
    if (item->z() != other->z()) return item->z() > other->z();
    if (!item->parentItem()) return false;
    const auto siblings = item->parentItem()->childItems();
    return siblings.indexOf(item) > siblings.indexOf(other);
}
}

GlassEngine::GlassEngine(QObject *parent)
    : QObject(parent)
{
    s_engineInstance = this;
    m_timer.setTimerType(Qt::PreciseTimer);
    m_timer.setInterval(8); // ~120Hz smooth spring & VSync alignment; stops when idle
    connect(&m_timer, &QTimer::timeout, this, &GlassEngine::tick);
    connect(GlassTheme::instance(), &GlassTheme::reducedMotionChanged, this, &GlassEngine::wake);
    m_clock.start();
}

GlassEngine::~GlassEngine()
{
    if (s_engineInstance == this) {
        s_engineInstance = nullptr;
    }
}

GlassEngine *GlassEngine::instance()
{
    if (!s_engineInstance) {
        s_engineInstance = new GlassEngine(QCoreApplication::instance());
    }
    return s_engineInstance;
}

GlassEngine *GlassEngine::create(QQmlEngine *qmlEngine, QJSEngine *jsEngine)
{
    Q_UNUSED(qmlEngine)
    Q_UNUSED(jsEngine)
    GlassEngine *inst = instance();
    QJSEngine::setObjectOwnership(inst, QJSEngine::CppOwnership);
    return inst;
}

void GlassEngine::registerView(GlassViewController *view)
{
    if (!view || m_views.contains(view)) {
        return;
    }
    m_views.insert(view);
    wake();
}

void GlassEngine::unregisterView(GlassViewController *view)
{
    if (!view) {
        return;
    }
    m_views.remove(view);
    wake();
}

void GlassEngine::registerControl(GlassControlController *ctrl)
{
    if (!ctrl || m_controls.contains(ctrl)) {
        return;
    }
    m_controls.insert(ctrl);
    wake();
}

void GlassEngine::unregisterControl(GlassControlController *ctrl)
{
    if (!ctrl) {
        return;
    }
    m_controls.remove(ctrl);
}

void GlassEngine::trackWindow(QQuickWindow *window)
{
    if (!window || m_trackedWindows.contains(window)) {
        return;
    }
    m_trackedWindows.insert(window);
    window->installEventFilter(this);
    // Qt Quick animations and Flickable move the host's ancestors without
    // changing its x/y. Sample the final transform on the GUI thread, before
    // scene graph sync, even when every spring is asleep.
    connect(window, &QQuickWindow::afterAnimating, this, [this, window] {
        bool changed = false;
        const auto views = m_views;
        for (auto *v : views) {
            if (m_views.contains(v) && v->window() == window)
                changed |= v->refreshSceneGeometry();
        }
        // A moving ancestor changes the light direction under a stationary
        // pointer even when no control spring is active.
        if (!changed && !m_running) {
            for (auto *control : m_controls) {
                auto *host = control->hostItem();
                if (host && host->window() == window
                    && control->sceneGeometryChanged(m_cursorPos, cursorMixFor(window))) {
                    changed = true;
                    break;
                }
            }
        }
        if (changed)
            wake();
    });
    connect(window, &QObject::destroyed, this, [this, window]() {
        m_trackedWindows.remove(window);
        if (!m_cursorWindow || m_cursorWindow == window)
            updateCursorFromScene(nullptr, m_cursorPos, false);
    });
}

void GlassEngine::wake()
{
    if (m_wakePending) {
        return;
    }
    m_wakePending = true;
    if (!m_running) {
        m_lastNsec = m_clock.nsecsElapsed();
        setRunning(true);
        m_timer.start();
    }
}

void GlassEngine::setRunning(bool r)
{
    if (m_running == r) {
        return;
    }
    m_running = r;
    emit runningChanged();
}

void GlassEngine::updateCursorFromScene(QQuickWindow *window, const QPointF &scenePos, bool active)
{
    if (!active && window && window != m_cursorWindow)
        return;
    const bool posChanged = (m_cursorPos != scenePos || m_cursorWindow != window);
    m_cursorWindow = window;
    const bool actChanged = (m_cursorActive != active);
    m_cursorPos = scenePos;
    if (actChanged) {
        m_cursorActive = active;
        emit cursorActiveChanged();
    }
    if (posChanged || actChanged) {
        wake();
    }
}

bool GlassEngine::eventFilter(QObject *watched, QEvent *event)
{
    if (auto *win = qobject_cast<QQuickWindow *>(watched)) {
        switch (event->type()) {
        case QEvent::MouseMove:
        case QEvent::MouseButtonPress: {
            auto *me = static_cast<QMouseEvent *>(event);
            updateCursorFromScene(win, me->scenePosition(), true);
            break;
        }
        case QEvent::HoverMove: {
            auto *he = static_cast<QHoverEvent *>(event);
            updateCursorFromScene(win, he->scenePosition(), true);
            break;
        }
        case QEvent::WindowDeactivate:
        case QEvent::Leave:
            updateCursorFromScene(win, m_cursorPos, false);
            break;
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
}

void GlassEngine::tick()
{
    m_wakePending = false;
    const qint64 now = m_clock.nsecsElapsed();
    double dt = m_lastNsec > 0 ? static_cast<double>(now - m_lastNsec) / 1e9 : (1.0 / 60.0);
    m_lastNsec = now;
    dt = std::clamp(dt, 0.0, 1.0 / 30.0);

    const bool reduced = GlassTheme::instance() ? GlassTheme::instance()->reducedMotion() : false;
    const double targetMix = (m_cursorActive && !reduced) ? 1.0 : 0.0;
    const double beforeMix = m_cursorMix;
    m_cursorMix += (targetMix - m_cursorMix) * std::min(1.0, dt * 6.0);
    if (std::abs(m_cursorMix - targetMix) < 0.002) {
        m_cursorMix = targetMix;
    }

    bool anyMoving = (m_cursorMix != targetMix) || (m_cursorMix != beforeMix);

    const auto viewsSnapshot = m_views;
    for (GlassViewController *v : viewsSnapshot) {
        if (m_views.contains(v) && v->step(dt, reduced, m_cursorPos, cursorMixFor(v->window()))) {
            anyMoving = true;
        }
    }

    const auto ctrlsSnapshot = m_controls;
    for (GlassControlController *c : ctrlsSnapshot) {
        if (!m_controls.contains(c)) continue;
        auto *host = c->hostItem();
        if (c->step(dt, reduced, m_cursorPos, cursorMixFor(host ? host->window() : nullptr))) {
            anyMoving = true;
        }
    }

    solveCohesion();
    emit frameStepped(dt);

    if (!anyMoving && !m_wakePending) {
        m_timer.stop();
        m_lastNsec = 0;
        setRunning(false);
    }
}

void GlassEngine::solveCohesion()
{
    using Input = GlassViewController::NeighborInput;
    struct Candidate {
        QPointer<GlassViewController> view;
        QQuickWindow *window;
        QQuickItem *backdrop;
        QString group;
        QTransform toScene;
        QTransform fromScene;
        QPointF center;
        QPointF half;
        double offset;
        double restHeight;
    };

    std::vector<Candidate> pool;
    pool.reserve(static_cast<size_t>(m_views.size()));
    const auto views = m_views;
    for (auto *view : views) {
        if (!m_views.contains(view)) continue;
        if (!LiquidGlass::Cohesion::On || !view->canCohere()) {
            view->clearCohesion();
            continue;
        }
        const auto transform = view->lensToScene();
        pool.push_back({view, view->window(), view->backdropItem(), view->cohesionGroup(),
                        transform, transform.inverted(), view->sceneCenter(), view->bodyHalfPx(),
                        view->bodyOffsetPx(), view->restHeightPx()});
    }

    struct Match {
        Input input;
        double gap;
    };
    std::vector<Match> matches;
    for (const auto &a : pool) {
        if (!a.view) continue;
        matches.clear();
        for (const auto &b : pool) {
            if (!b.view || b.view == a.view || b.window != a.window || b.group != a.group
                || b.backdrop != a.backdrop || b.view->hostItem() == a.view->hostItem())
                continue;

            // Work in the receiving shader's pixels, including parent scale,
            // common rotation, and the temporary transforms during a press.
            const auto relative = b.toScene * a.fromScene;
            // The SDF accepts axis-aligned neighbours. A different rotation
            // would draw a phantom, unrotated button through the foreground.
            if (std::abs(relative.m12()) > 0.0001 || std::abs(relative.m21()) > 0.0001)
                continue;
            const double sx = relative.m11();
            const double sy = relative.m22();
            const auto delta = a.fromScene.map(b.center) - a.fromScene.map(a.center);
            const double gapX = std::abs(delta.x() + b.offset * sx - a.offset) - a.half.x() - b.half.x() * std::abs(sx);
            const double gapY = std::abs(delta.y()) - a.half.y() - b.half.y() * std::abs(sy);
            const double gap = std::max(gapX, gapY);
            const double soft = LiquidGlass::Cohesion::softness(std::min(a.restHeight, b.restHeight * std::abs(sy)));
            if (soft <= 0 || gap >= soft) continue;
            const double k = soft * (1.0 - LiquidGlass::smoothstepd(0.5, 1.0, gap / soft));
            if (k <= 0.05) continue;
            const double join = (1.0 - LiquidGlass::smoothstepd(soft * 0.25, soft * 0.5, gap))
                * LiquidGlass::clampd(LiquidGlass::Cohesion::LightShare);
            const bool above = paintsAbove(b.view->hostItem(), a.view->hostItem());
            matches.push_back({{b.view.data(), k, join, delta, sx, sy, above}, gap});
        }
        if (matches.empty()) {
            a.view->clearCohesion();
            continue;
        }

        std::sort(matches.begin(), matches.end(), [](const Match &p, const Match &q) {
            if (p.gap != q.gap) return p.gap < q.gap;
            if (p.input.centerDelta.x() != q.input.centerDelta.x())
                return p.input.centerDelta.x() < q.input.centerDelta.x();
            return p.input.centerDelta.y() < q.input.centerDelta.y();
        });
        std::array<Input, LiquidGlass::Cohesion::MaxNeighbors> inputs{};
        const auto count = std::min(matches.size(), inputs.size());
        for (size_t i = 0; i < count; ++i)
            inputs[i] = matches[i].input;
        a.view->applyCohesion(inputs, static_cast<int>(count));
    }
}
