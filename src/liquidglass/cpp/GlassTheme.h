// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#pragma once

#include <QColor>
#include <QObject>
#include <QQmlEngine>

class GlassTheme : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool darkMode READ darkMode WRITE setDarkMode NOTIFY darkModeChanged)
    Q_PROPERTY(Tempo tempo READ tempo WRITE setTempo NOTIFY tempoChanged)
    Q_PROPERTY(bool quickTempo READ quickTempo NOTIFY tempoChanged)
    Q_PROPERTY(bool reducedMotion READ reducedMotion WRITE setReducedMotion NOTIFY reducedMotionChanged)

    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor trackColor READ trackColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor accentColor READ accentColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor accentDeepColor READ accentDeepColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor frostCenterColor READ frostCenterColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor frostEdgeColor READ frostEdgeColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor textColor READ textColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor textMutedColor READ textMutedColor NOTIFY darkModeChanged)
    Q_PROPERTY(QColor wellColor READ wellColor NOTIFY darkModeChanged)

public:
    enum Tempo {
        Default = 0,
        Quick = 1,
    };
    Q_ENUM(Tempo)

    static GlassTheme *instance();
    static GlassTheme *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    bool darkMode() const { return m_darkMode; }
    void setDarkMode(bool dark);

    Tempo tempo() const { return m_tempo; }
    void setTempo(Tempo t);
    bool quickTempo() const { return m_tempo == Quick; }

    bool reducedMotion() const { return m_reducedMotion; }
    void setReducedMotion(bool reduced);

    QColor surfaceColor() const;
    QColor trackColor() const;
    QColor accentColor() const;
    QColor accentDeepColor() const;
    QColor frostCenterColor() const;
    QColor frostEdgeColor() const;
    QColor textColor() const;
    QColor textMutedColor() const;
    QColor wellColor() const;

    Q_INVOKABLE double luminance(const QColor &color) const;
    Q_INVOKABLE QString contrastTone(const QColor &color) const;
    Q_INVOKABLE int effectiveSwapDurationMs(int ownTempo = -1) const;

signals:
    void darkModeChanged();
    void tempoChanged();
    void reducedMotionChanged();

private:
    explicit GlassTheme(QObject *parent = nullptr);
    ~GlassTheme() override;

    bool m_darkMode = false;
    Tempo m_tempo = Default;
    bool m_reducedMotion = false;
};
