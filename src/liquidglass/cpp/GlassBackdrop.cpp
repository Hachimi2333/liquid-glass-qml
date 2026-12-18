// Copyright (c) 2026 Hachimi2333 — MIT License

#include "GlassBackdrop.h"
#include "GlassTheme.h"

GlassBackdropAttached::GlassBackdropAttached(QObject *parent)
    : QObject(parent)
    , m_owner(qobject_cast<QQuickItem *>(parent))
{
    if (m_owner) {
        watchAncestors();
    }
    auto *theme = GlassTheme::instance();
    connect(theme, &GlassTheme::darkModeChanged, this, &GlassBackdropAttached::effectiveChanged);
    connect(theme, &GlassTheme::tempoChanged, this, &GlassBackdropAttached::effectiveChanged);
}

void GlassBackdropAttached::watchAncestors()
{
    // Loaders, delegates and overlays often reparent an ordinary Item between two
    // scopes. No attached property is needed on that intermediate Item.
    for (const auto &connection : std::as_const(m_ancestorConnections))
        disconnect(connection);
    m_ancestorConnections.clear();
    for (auto *item = m_owner.data(); item; item = item->parentItem()) {
        m_ancestorConnections.append(connect(item, &QQuickItem::parentChanged, this, [this] {
            watchAncestors();
            emit effectiveChanged();
        }));
    }
}

void GlassBackdropAttached::setBackdrop(QQuickItem *item)
{
    if (m_backdrop == item) {
        return;
    }
    disconnect(m_backdropDestroyed);
    m_backdrop = item;
    if (item) {
        m_backdropDestroyed = connect(item, &QObject::destroyed, this, [this] {
            m_backdrop = nullptr;
            emit backdropChanged();
            propagateEffectiveChanged();
        });
    }
    emit backdropChanged();
    propagateEffectiveChanged();
}

void GlassBackdropAttached::setBackdropItem(QQuickItem *item)
{
    if (m_backdropItem == item) {
        return;
    }
    disconnect(m_backdropItemDestroyed);
    m_backdropItem = item;
    if (item) {
        m_backdropItemDestroyed = connect(item, &QObject::destroyed, this, [this] {
            m_backdropItem = nullptr;
            emit backdropItemChanged();
            propagateEffectiveChanged();
        });
    }
    emit backdropItemChanged();
    propagateEffectiveChanged();
}

void GlassBackdropAttached::setSurfaceColor(const QColor &color)
{
    if (m_hasSurfaceColor && m_surfaceColor == color) {
        return;
    }
    m_surfaceColor = color;
    m_hasSurfaceColor = color.isValid();
    emit surfaceColorChanged();
    propagateEffectiveChanged();
}

void GlassBackdropAttached::resetSurfaceColor()
{
    if (!m_hasSurfaceColor) {
        return;
    }
    m_hasSurfaceColor = false;
    m_surfaceColor = QColor();
    emit surfaceColorChanged();
    propagateEffectiveChanged();
}

void GlassBackdropAttached::setCohesionGroup(const QString &group)
{
    if (m_cohesionGroup == group) {
        return;
    }
    m_cohesionGroup = group;
    emit cohesionGroupChanged();
    propagateEffectiveChanged();
}

void GlassBackdropAttached::setTempo(int tempo)
{
    if (m_tempo == tempo) {
        return;
    }
    m_tempo = tempo;
    emit tempoChanged();
    propagateEffectiveChanged();
}

QQuickItem *GlassBackdropAttached::effectiveBackdrop() const
{
    if (m_backdrop) {
        return m_backdrop.data();
    }
    for (QQuickItem *p = m_owner ? m_owner->parentItem() : nullptr; p != nullptr; p = p->parentItem()) {
        if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(p, false))) {
            if (att->m_backdrop) {
                return att->m_backdrop.data();
            }
        }
    }
    return nullptr;
}

QQuickItem *GlassBackdropAttached::effectiveBackdropItem() const
{
    if (m_backdropItem) {
        return m_backdropItem.data();
    }
    if (m_backdrop) return nullptr;
    for (QQuickItem *p = m_owner ? m_owner->parentItem() : nullptr; p != nullptr; p = p->parentItem()) {
        if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(p, false))) {
            if (att->m_backdropItem) {
                return att->m_backdropItem.data();
            }
            if (att->m_backdrop) return nullptr;
        }
    }
    return nullptr;
}

QColor GlassBackdropAttached::effectiveSurfaceColor() const
{
    if (m_hasSurfaceColor && m_surfaceColor.isValid()) {
        return m_surfaceColor;
    }
    for (QQuickItem *p = m_owner ? m_owner->parentItem() : nullptr; p != nullptr; p = p->parentItem()) {
        if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(p, false))) {
            if (att->m_hasSurfaceColor && att->m_surfaceColor.isValid()) {
                return att->m_surfaceColor;
            }
        }
    }
    if (auto *theme = GlassTheme::instance()) {
        return theme->surfaceColor();
    }
    return QColor(QStringLiteral("#dedfe2"));
}

QString GlassBackdropAttached::effectiveCohesionGroup() const
{
    if (!m_cohesionGroup.isEmpty()) {
        return m_cohesionGroup;
    }
    for (QQuickItem *p = m_owner ? m_owner->parentItem() : nullptr; p != nullptr; p = p->parentItem()) {
        if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(p, false))) {
            if (!att->m_cohesionGroup.isEmpty()) {
                return att->m_cohesionGroup;
            }
        }
    }
    return QString();
}

int GlassBackdropAttached::effectiveTempo() const
{
    if (m_tempo >= 0) {
        return m_tempo;
    }
    for (QQuickItem *p = m_owner ? m_owner->parentItem() : nullptr; p != nullptr; p = p->parentItem()) {
        if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(p, false))) {
            if (att->m_tempo >= 0) {
                return att->m_tempo;
            }
        }
    }
    if (auto *theme = GlassTheme::instance()) {
        return static_cast<int>(theme->tempo());
    }
    return 0;
}

void GlassBackdropAttached::notifyHierarchyChanged()
{
    propagateEffectiveChanged();
}

void GlassBackdropAttached::propagateEffectiveChanged()
{
    emit effectiveChanged();
    if (!m_owner) {
        return;
    }
    auto walk = [](auto &self, QQuickItem *parentItem) -> void {
        const auto children = parentItem->childItems();
        for (QQuickItem *child : children) {
            if (auto *att = qobject_cast<GlassBackdropAttached *>(qmlAttachedPropertiesObject<Glass>(child, false))) {
                emit att->effectiveChanged();
            }
            self(self, child);
        }
    };
    walk(walk, m_owner.data());
}

GlassBackdropAttached *Glass::qmlAttachedProperties(QObject *object)
{
    return new GlassBackdropAttached(object);
}
