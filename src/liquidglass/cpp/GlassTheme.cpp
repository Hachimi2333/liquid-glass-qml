// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#include "GlassTheme.h"
#include "GlassConstants.h"

#include <QCoreApplication>
#include <QJSEngine>

namespace {
GlassTheme *s_themeInstance = nullptr;
}

GlassTheme::GlassTheme(QObject *parent)
    : QObject(parent)
{
    s_themeInstance = this;
}

GlassTheme::~GlassTheme()
{
    if (s_themeInstance == this) {
        s_themeInstance = nullptr;
    }
}

GlassTheme *GlassTheme::instance()
{
    if (!s_themeInstance) {
        s_themeInstance = new GlassTheme(QCoreApplication::instance());
    }
    return s_themeInstance;
}

GlassTheme *GlassTheme::create(QQmlEngine *qmlEngine, QJSEngine *jsEngine)
{
    Q_UNUSED(qmlEngine)
    Q_UNUSED(jsEngine)
    GlassTheme *inst = instance();
    QJSEngine::setObjectOwnership(inst, QJSEngine::CppOwnership);
    return inst;
}

void GlassTheme::setDarkMode(bool dark)
{
    if (m_darkMode == dark) {
        return;
    }
    m_darkMode = dark;
    emit darkModeChanged();
}

void GlassTheme::setTempo(Tempo t)
{
    if (m_tempo == t) {
        return;
    }
    m_tempo = t;
    emit tempoChanged();
}

void GlassTheme::setReducedMotion(bool reduced)
{
    if (m_reducedMotion == reduced) {
        return;
    }
    m_reducedMotion = reduced;
    emit reducedMotionChanged();
}

QColor GlassTheme::surfaceColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#17181c")) : QColor(QStringLiteral("#dedfe2"));
}

QColor GlassTheme::trackColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#34353b")) : QColor(QStringLiteral("#c6c5c9"));
}

QColor GlassTheme::accentColor() const
{
    return QColor(QStringLiteral("#3291FF"));
}

QColor GlassTheme::accentDeepColor() const
{
    return QColor(QStringLiteral("#02458f"));
}

QColor GlassTheme::frostCenterColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#2a2c31")) : QColor(QStringLiteral("#f9fafc"));
}

QColor GlassTheme::frostEdgeColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#1c1d21")) : QColor(QStringLiteral("#e2e4e9"));
}

QColor GlassTheme::textColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#f5f5f7")) : QColor(QStringLiteral("#1d1d1f"));
}

QColor GlassTheme::textMutedColor() const
{
    return m_darkMode ? QColor(QStringLiteral("#8d8d95")) : QColor(QStringLiteral("#6e6e75"));
}

QColor GlassTheme::wellColor() const
{
    return m_darkMode ? QColor::fromRgbF(1.0f, 1.0f, 1.0f, 0.06f) : QColor::fromRgbF(0.0f, 0.0f, 0.0f, 0.055f);
}

double GlassTheme::luminance(const QColor &color) const
{
    return 0.2126 * color.redF() + 0.7152 * color.greenF() + 0.0722 * color.blueF();
}

QString GlassTheme::contrastTone(const QColor &color) const
{
    return luminance(color) > 0.5 ? QStringLiteral("light") : QStringLiteral("dark");
}

int GlassTheme::effectiveSwapDurationMs(int ownTempo) const
{
    if (m_reducedMotion) {
        return 0;
    }
    const bool isQuick = (ownTempo == Quick) || (ownTempo < 0 && m_tempo == Quick);
    return isQuick ? static_cast<int>(LiquidGlass::Quick::SwapMs)
                   : static_cast<int>(LiquidGlass::Quick::DefaultSwapMs);
}
