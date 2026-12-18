// Copyright (c) 2026 Hachimi2333 — MIT License

#pragma once

#include "GlassWaveModel.h"

#include <QPointer>
#include <QQmlEngine>
#include <QQuickPaintedItem>

class GlassDotParticlesItem : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(GlassWaveModel *model READ model WRITE setModel NOTIFY modelChanged)
    Q_PROPERTY(bool lightSurface READ lightSurface WRITE setLightSurface NOTIFY lightSurfaceChanged)

public:
    explicit GlassDotParticlesItem(QQuickItem *parent = nullptr);

    GlassWaveModel *model() const { return m_model.data(); }
    void setModel(GlassWaveModel *m);

    bool lightSurface() const { return m_lightSurface; }
    void setLightSurface(bool l);

    void paint(QPainter *painter) override;

signals:
    void modelChanged();
    void lightSurfaceChanged();

private:
    QPointer<GlassWaveModel> m_model;
    bool m_lightSurface = false;
};
