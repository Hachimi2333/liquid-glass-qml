// Copyright (c) 2026 Hachimi2333 — MIT License
// Liquid Glass QML Showcase Demo — Ported from bilalgursen/liquid-glass (MIT)

#include <QGuiApplication>
#include <QFontDatabase>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("LiquidGlassQml"));
    app.setApplicationName(QStringLiteral("LiquidGlassDemo"));

#ifdef Q_OS_WIN
    // Use the Windows UI typeface for Han characters absent from the Latin fonts.
    QFontDatabase::addApplicationFallbackFontFamily(QChar::Script_Han, QStringLiteral("Microsoft YaHei UI"));
#endif
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection
    );
    engine.loadFromModule(QStringLiteral("LiquidGlassDemo"), QStringLiteral("Main"));

    return app.exec();
}
