// Copyright (c) 2026 Hachimi2333 — MIT License

#pragma once

#include <QImage>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlExpression>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSGRendererInterface>
#include <QTest>

#include <cmath>
#include <memory>

namespace {
class Scene {
public:
    explicit Scene(const QByteArray &body)
    {
        QQmlComponent component(&engine);
        component.setData("import QtQuick\nimport LiquidGlass\n" + body, QUrl(QStringLiteral("qrc:/interaction.qml")));
        if (!component.isReady()) {
            error = component.errorString();
            return;
        }
        root.reset(qobject_cast<QQuickItem *>(component.create()));
        if (!root) {
            error = component.errorString();
            return;
        }
        window.resize(qRound(root->width()), qRound(root->height()));
        root->setParentItem(window.contentItem());
        window.show();
        if (!QTest::qWaitForWindowExposed(&window)) {
            error = QStringLiteral("Test window did not become visible");
            return;
        }
        window.requestActivate();
        QTest::qWait(45);
        ready = true;
    }

    QQuickItem *item(const char *name) const
    {
        return root->findChild<QQuickItem *>(QString::fromLatin1(name));
    }

    QPoint center(QQuickItem *target) const
    {
        return target->mapToScene(target->boundingRect().center()).toPoint();
    }

    QColor pixel(QPoint point)
    {
        const QImage image = window.grabWindow();
        if (image.isNull()) return {};
        return image.pixelColor(qRound(point.x() * image.width() / double(window.width())),
                                qRound(point.y() * image.height() / double(window.height())));
    }

    bool hasShaders() const
    {
        return window.rendererInterface()->graphicsApi() != QSGRendererInterface::Software;
    }

    QQuickWindow window;
    QQmlEngine engine;
    std::unique_ptr<QQuickItem> root;
    QString error;
    bool ready = false;
};

// Repeater and Loader delegates are visual children but need not be QObject children.
template<typename Predicate>
QQuickItem *findVisual(QQuickItem *item, Predicate match)
{
    if (match(item)) return item;
    for (auto *child : item->childItems()) {
        if (auto *found = findVisual(child, match)) return found;
    }
    return nullptr;
}

QQuickItem *withText(QQuickItem *parent, const QString &text)
{
    return findVisual(parent, [&](QQuickItem *item) {
        return item->isVisible() && item->property("text").toString() == text;
    });
}

QVariant evaluate(QObject *root, const QString &code)
{
    QQmlExpression expression(qmlContext(root), root, code);
    auto result = expression.evaluate();
    if (expression.hasError()) QTest::qFail(qPrintable(expression.error().toString()), __FILE__, __LINE__);
    return result;
}

} // namespace
