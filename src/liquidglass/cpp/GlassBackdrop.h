// Copyright (c) 2026 Hachimi2333 — MIT License
// Contextual QML attached property `Glass.*` for inheriting backdrop, surface color, tempo, and cohesion group.

#pragma once

#include <QColor>
#include <QObject>
#include <QPointer>
#include <QQmlEngine>
#include <QQuickItem>

class GlassBackdropAttached : public QObject {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *backdrop READ backdrop WRITE setBackdrop NOTIFY backdropChanged)
    Q_PROPERTY(QQuickItem *backdropItem READ backdropItem WRITE setBackdropItem NOTIFY backdropItemChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor WRITE setSurfaceColor RESET resetSurfaceColor NOTIFY surfaceColorChanged)
    Q_PROPERTY(QString cohesionGroup READ cohesionGroup WRITE setCohesionGroup NOTIFY cohesionGroupChanged)
    Q_PROPERTY(int tempo READ tempo WRITE setTempo NOTIFY tempoChanged)

    Q_PROPERTY(QQuickItem *effectiveBackdrop READ effectiveBackdrop NOTIFY effectiveChanged)
    Q_PROPERTY(QQuickItem *effectiveBackdropItem READ effectiveBackdropItem NOTIFY effectiveChanged)
    Q_PROPERTY(QColor effectiveSurfaceColor READ effectiveSurfaceColor NOTIFY effectiveChanged)
    Q_PROPERTY(QString effectiveCohesionGroup READ effectiveCohesionGroup NOTIFY effectiveChanged)
    Q_PROPERTY(int effectiveTempo READ effectiveTempo NOTIFY effectiveChanged)

public:
    explicit GlassBackdropAttached(QObject *parent = nullptr);

    QQuickItem *backdrop() const { return m_backdrop.data(); }
    void setBackdrop(QQuickItem *item);

    QQuickItem *backdropItem() const { return m_backdropItem.data(); }
    void setBackdropItem(QQuickItem *item);

    QColor surfaceColor() const { return m_surfaceColor; }
    void setSurfaceColor(const QColor &color);
    void resetSurfaceColor();

    QString cohesionGroup() const { return m_cohesionGroup; }
    void setCohesionGroup(const QString &group);

    int tempo() const { return m_tempo; }
    void setTempo(int tempo);

    QQuickItem *effectiveBackdrop() const;
    QQuickItem *effectiveBackdropItem() const;
    QColor effectiveSurfaceColor() const;
    QString effectiveCohesionGroup() const;
    int effectiveTempo() const;

    Q_INVOKABLE void notifyHierarchyChanged();

signals:
    void backdropChanged();
    void backdropItemChanged();
    void surfaceColorChanged();
    void cohesionGroupChanged();
    void tempoChanged();
    void effectiveChanged();

private:
    void propagateEffectiveChanged();
    void watchAncestors();

    QList<QMetaObject::Connection> m_ancestorConnections;
    QMetaObject::Connection m_backdropDestroyed;
    QMetaObject::Connection m_backdropItemDestroyed;
    QPointer<QQuickItem> m_owner;
    QPointer<QQuickItem> m_backdrop;
    QPointer<QQuickItem> m_backdropItem;
    QColor m_surfaceColor;
    bool m_hasSurfaceColor = false;
    QString m_cohesionGroup;
    int m_tempo = -1; // -1 = inherit
};

class Glass : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Glass is an attached property container")
    QML_ATTACHED(GlassBackdropAttached)

public:
    static GlassBackdropAttached *qmlAttachedProperties(QObject *object);
};
