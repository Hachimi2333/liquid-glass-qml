// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#pragma once

#include <QElapsedTimer>
#include <QHash>
#include <QObject>
#include <QPointF>
#include <QPointer>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QSet>
#include <QTimer>

class GlassViewController;
class GlassControlController;

class GlassEngine : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QPointF cursorPos READ cursorPos NOTIFY frameStepped)
    Q_PROPERTY(bool cursorActive READ cursorActive NOTIFY cursorActiveChanged)
    Q_PROPERTY(double cursorMix READ cursorMix NOTIFY frameStepped)
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)

public:
    static GlassEngine *instance();
    static GlassEngine *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    void registerView(GlassViewController *view);
    void unregisterView(GlassViewController *view);

    void registerControl(GlassControlController *ctrl);
    void unregisterControl(GlassControlController *ctrl);

    void trackWindow(QQuickWindow *window);

    Q_INVOKABLE void wake();

    QPointF cursorPos() const { return m_cursorPos; }
    bool cursorActive() const { return m_cursorActive; }
    double cursorMix() const { return m_cursorMix; }
    double cursorMixFor(QQuickWindow *window) const { return window == m_cursorWindow ? m_cursorMix : 0.0; }
    bool running() const { return m_running; }

    Q_INVOKABLE void updateCursorFromScene(QQuickWindow *window, const QPointF &scenePos, bool active);

signals:
    void frameStepped(double dt);
    void cursorActiveChanged();
    void runningChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private slots:
    void tick();

private:
    explicit GlassEngine(QObject *parent = nullptr);
    ~GlassEngine() override;

    void solveCohesion();
    void setRunning(bool r);

    QSet<GlassViewController *> m_views;
    QSet<GlassControlController *> m_controls;
    QSet<QQuickWindow *> m_trackedWindows;

    QTimer m_timer;
    QElapsedTimer m_clock;
    qint64 m_lastNsec = 0;
    bool m_running = false;
    bool m_wakePending = false;

    QPointF m_cursorPos{0.0, 0.0};
    QPointer<QQuickWindow> m_cursorWindow;
    bool m_cursorActive = false;
    double m_cursorMix = 0.0;
};
