// Copyright (c) 2026 Hachimi2333 — MIT License

#include "GlassBackdrop.h"
#include "GlassConstants.h"
#include "GlassControlController.h"
#include "GlassEngine.h"
#include "GlassSpring.h"
#include "GlassTheme.h"
#include "GlassViewController.h"
#include "GlassWaveModel.h"

#include <QCoreApplication>
#include <QPointer>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QRegularExpression>
#include <QTest>

#include <cmath>

namespace {

void pumpFrames(int count, int msPerFrame = 16)
{
    for (int i = 0; i < count; ++i) {
        QCoreApplication::processEvents(QEventLoop::AllEvents, msPerFrame);
        QTest::qWait(msPerFrame);
    }
}

} // namespace

class TestLiquidGlass : public QObject {
    Q_OBJECT

private slots:
    void initTestCase()
    {
        QQuickStyle::setStyle(QStringLiteral("Basic"));
    }

    void testSpringConvergence()
    {
        using namespace LiquidGlass;

        GlassSpringState s{0.0, 0.0};
        bool moving = false;
        for (int i = 0; i < 240; ++i) {
            moving = stepSpring(s, 1.0, Springs::Press, 1.0 / 60.0);
        }
        QVERIFY(!moving);
        QVERIFY(std::abs(s.x - 1.0) < 1e-3);
        QVERIFY(std::abs(s.v) < 1e-3);

        // Overdamped / critically damped spring should settle cleanly without NaN
        GlassSpringState bud{0.0, 0.0};
        for (int i = 0; i < 120; ++i) {
            stepSpring(bud, 1.0, Springs::BudIn, 1.0 / 60.0);
        }
        QVERIFY(std::isfinite(bud.x));
        QVERIFY(std::abs(bud.x - 1.0) < 1e-3);

        // Rubber band clamps asymptotic growth beyond limit
        const double rb = rubberBand(100.0, 100.0);
        QVERIFY(rb > 0.0 && rb < 100.0);
        QCOMPARE(clampd(1.5, 0.0, 1.0), 1.0);
        QCOMPARE(clampd(-0.5, 0.0, 1.0), 0.0);
        QCOMPARE(smoothstepd(0.0, 1.0, 0.5), 0.5);
        QCOMPARE(lerpd(10.0, 20.0, 0.25), 12.5);
        QVERIFY(bezierSolve(0.25, 0.1, 0.25, 1.0, 0.5) > 0.5);
    }

    void testThemeContrastAndTempo()
    {
        GlassTheme *theme = GlassTheme::instance();
        QVERIFY(theme != nullptr);

        theme->setDarkMode(false);
        theme->setTempo(GlassTheme::Default);
        theme->setReducedMotion(false);
        QVERIFY(!theme->quickTempo());
        QCOMPARE(theme->contrastTone(QColor(Qt::white)), QStringLiteral("light"));
        QCOMPARE(theme->contrastTone(QColor(Qt::black)), QStringLiteral("dark"));
        QVERIFY(theme->luminance(QColor(Qt::white)) > 0.95);
        QVERIFY(theme->luminance(QColor(Qt::black)) < 0.01);

        const int defaultMs = theme->effectiveSwapDurationMs(-1);
        theme->setTempo(GlassTheme::Quick);
        const int quickMs = theme->effectiveSwapDurationMs(-1);
        QVERIFY(quickMs < defaultMs);

        theme->setReducedMotion(true);
        QVERIFY(theme->effectiveSwapDurationMs(-1) <= 120);

        // Restore clean defaults
        theme->setReducedMotion(false);
        theme->setTempo(GlassTheme::Default);
        theme->setDarkMode(false);
    }

    void testWaveModelEvaluations()
    {
        GlassWaveModel wave;
        wave.setFrom(QStringLiteral("top"));
        wave.setPaletteName(QStringLiteral("colorful"));
        wave.setWidth(960.0);
        wave.setHeight(640.0);

        wave.setProgress(0.0);
        QCOMPARE(wave.progress(), 0.0);
        QCOMPARE(wave.uPalCount(), 7.0f);

        wave.setProgress(0.5);
        QVERIFY(!wave.particleSpots().empty());
        QVERIFY(wave.uF0().x() > 0.0f);
        QVERIFY(std::isfinite(wave.uF1().x()));

        wave.setProgress(1.0);
        QCOMPARE(wave.progress(), 1.0);
    }

    void testControlControllerPhysics()
    {
        GlassControlController ctrl;
        ctrl.setKind(GlassControlController::SwitchKind);
        ctrl.setTrackLength(56.0);
        ctrl.setChecked(false);
        ctrl.setPressed(false);
        ctrl.snapToTarget();
        ctrl.step(0.016, false, QPointF(0, 0), 0.0);
        QVERIFY(ctrl.currentValue() < 0.01);

        ctrl.setChecked(true);
        for (int i = 0; i < 60; ++i) {
            ctrl.step(0.016, false, QPointF(0, 0), 0.0);
        }
        QVERIFY(ctrl.currentValue() > 0.9);
        QVERIFY(ctrl.fillOpacity() > 0.9);
    }

    void testCohesionPairing()
    {
        QQuickWindow win;
        win.resize(640, 480);
        win.show();
        QVERIFY(QTest::qWaitForWindowExposed(&win, 5000));

        QQuickItem itemA(win.contentItem());
        itemA.setPosition(QPointF(100, 100));
        itemA.setSize(QSizeF(60, 40));

        QQuickItem itemB(win.contentItem());
        itemB.setPosition(QPointF(163, 100)); // 3px gap -> within Cohesion::softness(40) == 6px
        itemB.setSize(QSizeF(60, 40));

        GlassViewController ctrlA;
        ctrlA.setHostItem(&itemA);
        ctrlA.setGlassItem(&itemA);
        ctrlA.setHostWidth(60);
        ctrlA.setHostHeight(40);
        ctrlA.setButtonMode(true);
        ctrlA.setCohesionGroup(QStringLiteral("test-group"));

        GlassViewController ctrlB;
        ctrlB.setHostItem(&itemB);
        ctrlB.setGlassItem(&itemB);
        ctrlB.setHostWidth(60);
        ctrlB.setHostHeight(40);
        ctrlB.setButtonMode(true);
        ctrlB.setCohesionGroup(QStringLiteral("test-group"));

        ctrlA.syncGeometry();
        ctrlB.syncGeometry();

        // Trigger cursor near A+B so cohesion activates
        GlassEngine::instance()->updateCursorFromScene(&win, QPointF(150, 120), true);
        pumpFrames(5, 16);

        QVERIFY2(ctrlA.uNearCount() >= 1.0f,
                 qPrintable(QStringLiteral("Expected adjacent buttons to cohere, uNearCount=%1").arg(ctrlA.uNearCount())));

        // An equal z value still has a deterministic paint order.
        QCOMPARE(ctrlA.uNearPair0().x(), 1.0f);
        QCOMPARE(ctrlB.uNearPair0().x(), 0.0f);
        itemA.setZ(1);
        QTRY_COMPARE(ctrlA.uNearPair0().x(), 0.0f);
        QCOMPARE(ctrlB.uNearPair0().x(), 1.0f);

        // Gap goes from 3 to 18 px when B shrinks around its centre.
        itemB.setScale(0.5);
        QTRY_COMPARE(ctrlA.uNearCount(), 0.0f);
        itemB.setScale(1);
        QTRY_COMPARE(ctrlA.uNearCount(), 1.0f);
        itemB.setRotation(35);
        QTRY_COMPARE(ctrlA.uNearCount(), 0.0f);
        itemB.setRotation(0);
        QTRY_COMPARE(ctrlA.uNearCount(), 1.0f);

        // Move B far away -> cohesion drops to 0
        itemB.setPosition(QPointF(500, 400));
        ctrlB.syncGeometry();
        pumpFrames(5, 16);
        QCOMPARE(ctrlA.uNearCount(), 0.0f);
    }

    void testAllComponentsQmlSmoke()
    {
        QTest::failOnWarning(QRegularExpression(QStringLiteral(".*")));

        QQmlEngine engine;
        QQuickWindow win;
        win.resize(900, 700);
        win.show();
        QVERIFY(QTest::qWaitForWindowExposed(&win, 5000));

        const char *qmlSource = R"QML(
import QtQuick
import LiquidGlass

Item {
    id: root
    width: 880
    height: 680

    GlassBackdropScope {
        id: scope
        anchors.fill: parent
        surfaceColor: "#ffffff"

        backgroundData: [
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#2b5876" }
                    GradientStop { position: 1.0; color: "#4e4376" }
                }
                Rectangle { x: 80; y: 80; width: 180; height: 180; radius: 90; color: "#ff758c" }
                Rectangle { x: 460; y: 220; width: 220; height: 220; radius: 110; color: "#42e695" }
            }
        ]

        Flow {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            GlassLayer { width: 80; height: 40 }
            GlassSwap { text: "Swap" }
            GlassReveal { word: "Reveal"; shown: true; Text { text: "★" } }
            GlassLens { targetItem: btn }
            GlassCounter { value: 12 }

            GlassButton { id: btn; text: "Button" }
            GlassActionButton { text: "Deploy" }
            GlassTabs {
                options: [
                    { value: "one", label: "One" },
                    { value: "two", label: "Two" }
                ]
                currentValue: "one"
            }
            GlassBadge { text: "Badge"; backgroundColor: "#34d399" }
            GlassSlideToConfirm { width: 220; text: "Slide" }
            GlassCard {
                width: 180
                height: 80
                Text { text: "Card" }
            }
            GlassButtonGroup {
                GlassButtonGroupItem { text: "Cut" }
                GlassButtonGroupSeparator {}
                GlassButtonGroupItem { text: "Copy" }
                GlassButtonGroupText { text: "Group" }
            }
            GlassRangeSlider { id: slider; width: 180; value: 0.45 }
            GlassSwitch { id: sw; checked: true }
            GlassCheckbox { id: cb; checked: true }
            GlassSelect {
                options: [
                    { value: "alpha", label: "Alpha" },
                    { value: "beta", label: "Beta" }
                ]
                currentValue: "alpha"
            }
            GlassDropdownMenu {
                triggerText: "Dropdown"
                items: [{ id: "item1", label: "Item 1" }]
            }
            GlassPopover {
                triggerText: "Popover"
                Text { text: "Inside Popover" }
            }
            GlassMenu {
                items: [
                    { type: "item", label: "File", shortcut: "Ctrl+F" },
                    { type: "item", label: "Edit" }
                ]
            }
            GlassSearch { placeholder: "Search..." }
            GlassInput { placeholder: "Name"; text: "Alice" }
            GlassInputError { id: inputErr; message: "Invalid field" }
            GlassAccordion {
                items: [
                    { value: "first", title: "First", content: "Content 1" },
                    { value: "second", title: "Second", content: "Content 2" }
                ]
            }
            GlassDateReel { width: 200 }
            GlassCarousel {
                width: 240
                height: 110
                slides: [
                    { title: "Slide A", color: "#5b86e5" },
                    { title: "Slide B", color: "#36d1dc" }
                ]
            }
        }

        GlassDialog {
            id: dlg
            title: "Dialog"
            Text { text: "Dialog body" }
        }
        GlassToaster { id: toaster; gatherOverlay: gatherOverlay }
        GlassPopup { id: popup; anchorItem: btn }
        GlassGatherOverlay { id: gatherOverlay; targetItem: scope }
        GlassSweepOverlay { id: sweepOverlay; targetItem: scope }
        GlassSweep {
            id: sweep
            sweepOverlay: sweepOverlay
            gatherOverlay: gatherOverlay
            targetItem: scope
        }
    }

    function exerciseInteractive() {
        sw.checked = false
        slider.value = 0.72
        toaster.show("Hello Glass", { description: "Toast verified" })
        inputErr.show("Checked error")
        dlg.open = true
        dlg.open = false
        sweep.sweepPage({ from: "top", palette: "colorful" })
    }
}
)QML";

        QQmlComponent comp(&engine);
        comp.setData(QByteArray(qmlSource), QUrl(QStringLiteral("qrc:/test_smoke.qml")));
        if (comp.isError()) {
            QFAIL(qPrintable(QStringLiteral("QML compilation failed:\n") + comp.errorString()));
        }

        QObject *obj = comp.create();
        QVERIFY2(obj != nullptr, qPrintable(comp.errorString()));

        auto *rootItem = qobject_cast<QQuickItem *>(obj);
        QVERIFY(rootItem != nullptr);
        rootItem->setParentItem(win.contentItem());

        pumpFrames(6, 16);

        QVERIFY(QMetaObject::invokeMethod(rootItem, "exerciseInteractive"));
        pumpFrames(8, 16);

        delete rootItem;
    }
};

QTEST_MAIN(TestLiquidGlass)
#include "tst_liquidglass.moc"
