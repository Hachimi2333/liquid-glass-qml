// Copyright (c) 2026 Hachimi2333 — MIT License

#include "GlassDotParticlesItem.h"

#include <QPainter>

GlassDotParticlesItem::GlassDotParticlesItem(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    setRenderTarget(QQuickPaintedItem::FramebufferObject);
    setAntialiasing(true);
}

void GlassDotParticlesItem::setModel(GlassWaveModel *m)
{
    if (m_model == m) return;
    if (m_model) {
        disconnect(m_model, nullptr, this, nullptr);
    }
    m_model = m;
    if (m_model) {
        connect(m_model, &GlassWaveModel::stateUpdated, this, [this]() { update(); });
    }
    emit modelChanged();
    update();
}

void GlassDotParticlesItem::setLightSurface(bool l)
{
    if (m_lightSurface == l) return;
    m_lightSurface = l;
    emit lightSurfaceChanged();
    update();
}

void GlassDotParticlesItem::paint(QPainter *painter)
{
    if (!m_model) return;
    const auto &spots = m_model->particleSpots();
    if (spots.empty()) return;

    painter->setPen(Qt::NoPen);
    const QColor base = m_lightSurface ? QColor(13, 13, 13) : QColor(255, 255, 255);
    for (const auto &s : spots) {
        if (s.a <= 0.005f) continue;
        QColor c = base;
        c.setAlphaF(std::clamp(static_cast<double>(s.a), 0.0, 1.0));
        painter->setBrush(c);
        const double r = std::max(0.6, static_cast<double>(s.size) * 0.55);
        painter->drawEllipse(QPointF(s.x, s.y), r, r);
    }
}
