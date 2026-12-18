// Copyright (c) 2026 Hachimi2333 — MIT License

#include "GlassEngine.h"
#include "GlassControlController.h"
#include "GlassTheme.h"
#include "GlassViewController.h"
#include "QuickScene.h"

#include <QQmlApplicationEngine>
#include <QInputMethodEvent>
#include <QQuickStyle>
#include <QRegularExpression>
#include <QScreen>
#include <QSignalSpy>

class TestInteractions : public QObject {
    Q_OBJECT

private slots:
    void initTestCase();
    void init();
    void backdropFollowsAncestorAtRest();
    void inheritedBackdropReparenting();
    void cursorTracksStationaryPointer();
    void frostedGlassDisperses_data();
    void frostedGlassDisperses();
    void dragAndKeyboardTabs();
    void interruptedCounterLandsExactly();
    void slideCancelThenComplete();
    void fractionalSliderAndLabels();
    void popupOptionsFitAndAreSelectable();
    void longPopupFollowsKeyboard();
    void menuBindingAndSubmenu();
    void textInputAndSearch();
    void searchEmptyRankingAndCompletion();
    void reelKeepsFocusAndClampsLeapDay();
    void shortCarouselDragReturnsHome();
    void dialogTrapsAndRestoresFocus();
    void toastExpiryAndAction();
    void toastStackScrollAndSwipe();
    void sweepSwapsOncePerRequest();
#ifdef LIQUID_GLASS_WITH_DEMO
    void demoNavigation();
    void demoExportsCurrentOptics();
    void demoAllPreviews();
#endif
};

void TestInteractions::initTestCase() { QQuickStyle::setStyle(QStringLiteral("Basic")); }

void TestInteractions::init()
{
    QTest::failOnWarning(QRegularExpression(QStringLiteral(".*")));
    GlassTheme::instance()->setDarkMode(false);
    GlassTheme::instance()->setTempo(GlassTheme::Default);
    GlassTheme::instance()->setReducedMotion(false);
}

void TestInteractions::backdropFollowsAncestorAtRest()
{
    Scene scene(R"QML(
        GlassBackdropScope {
            width: 440; height: 230
            backgroundData: [
                Rectangle { anchors.fill: parent; color: "#ff0000" },
                Rectangle { x: 220; width: 220; height: 230; color: "#0000ff" }
            ]
            // Only the glass can show the red/blue source through this cover.
            Rectangle { anchors.fill: parent; color: "#202020" }
            Item {
                objectName: "carrier"; x: 40; y: 60; width: 120; height: 100
                GlassCard {
                    anchors.fill: parent
                    enabled: false
                    live: true
                    tint: 0; blur: 0
                    optics: ({refraction: 0, shadow: 0, light: 0, saturation: 1})
                }
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *carrier = scene.item("carrier");
    auto *lens = scene.root->findChild<GlassViewController *>();
    QVERIFY(carrier && lens);
    QTRY_COMPARE(lens->uHasBackdrop(), 1.0f);
    QTRY_VERIFY(!GlassEngine::instance()->running());
    const auto first = lens->uBackRect();
    if (scene.hasShaders()) {
        const auto red = scene.pixel(scene.center(carrier));
        QVERIFY2(red.red() > 190 && red.blue() < 50, qPrintable(red.name()));
    }
    carrier->setX(260);
    QTRY_VERIFY(std::abs(lens->uBackRect().x() - first.x() - 0.5f) < 0.002f);
    if (scene.hasShaders()) {
        const auto blue = scene.pixel(scene.center(carrier));
        QVERIFY2(blue.blue() > 190 && blue.red() < 50, qPrintable(blue.name()));
    }
    carrier->setRotation(90);
    QTRY_VERIFY(lens->uBackCross().x() < -0.1 && lens->uBackCross().y() > 0.1);
    QVERIFY(std::abs(lens->uBackRect().z()) < 0.001);
    carrier->setRotation(180);
    QTRY_VERIFY(lens->uBackRect().z() < 0 && lens->uBackRect().w() < 0);
    QTRY_VERIFY(!GlassEngine::instance()->running());
}

void TestInteractions::inheritedBackdropReparenting()
{
    Scene scene(R"QML(
        Item {
            width: 400; height: 240
            Rectangle { id: red; anchors.fill: parent; color: "red" }
            Rectangle { id: blue; anchors.fill: parent; color: "blue" }
            Rectangle { anchors.fill: parent; color: "black" }
            Item {
                Glass.backdrop: red
                Glass.tempo: GlassTheme.Quick
                Glass.surfaceColor: "#ffeeaa"
                Item {
                    objectName: "wrapper"
                    Item {
                        objectName: "probe"
                        readonly property color surface: Glass.effectiveSurfaceColor
                        readonly property int speed: Glass.effectiveTempo
                        GlassCard { x: 100; y: 30; width: 200; height: 140; tint: 0; blur: 0 }
                    }
                }
            }
            Item { objectName: "dest"; Glass.backdrop: blue }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *probe = scene.item("probe");
    QCOMPARE(probe->property("surface").value<QColor>(), QColor("#ffeeaa"));
    QCOMPARE(probe->property("speed").toInt(), int(GlassTheme::Quick));
    if (scene.hasShaders()) QTRY_VERIFY(scene.pixel({200, 100}).red() > 180);
    scene.item("wrapper")->setParentItem(scene.item("dest"));
    QTRY_COMPARE(probe->property("speed").toInt(), int(GlassTheme::Default));
    if (scene.hasShaders()) QTRY_VERIFY(scene.pixel({200, 100}).blue() > 180);
    GlassTheme::instance()->setDarkMode(true);
    GlassTheme::instance()->setTempo(GlassTheme::Quick);
    QTRY_COMPARE(probe->property("surface").value<QColor>(), GlassTheme::instance()->surfaceColor());
    QCOMPARE(probe->property("speed").toInt(), int(GlassTheme::Quick));
}

void TestInteractions::cursorTracksStationaryPointer()
{
    // An otherwise idle window must notice a parent moving a small control.
    Scene scene(R"QML(
        Item {
            width: 500; height: 380
            Item {
                x: 120; y: 80; width: 22; height: 22; objectName: "group"
                GlassCheckbox { label: "" }
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *group = scene.item("group");
    auto *control = group->findChild<GlassControlController *>();
    QVERIFY(control && control->hostItem());
    auto *engine = GlassEngine::instance();
    const QPoint cursor = scene.center(control->hostItem()) + QPoint(150, 0);
    QTest::mouseMove(&scene.window, cursor);
    engine->updateCursorFromScene(&scene.window, cursor, true);
    QTRY_VERIFY(control->uLightMix() > 0.95f && control->uLightDir().x() > 0.99f);
    QTRY_VERIFY(!engine->running());
    group->setRotation(90);
    QTRY_VERIFY(control->uLightDir().y() < -0.99f);
    QTRY_VERIFY(!engine->running());
    group->setY(group->y() + 150);
    QTRY_VERIFY(control->uLightDir().x() < -0.65f && control->uLightDir().y() < -0.65f);

    Scene lens(R"QML(
        Item {
            width: 460; height: 280
            GlassButton { x: 95; y: 80; width: 142; text: "Play"; objectName: "button" }
        }
    )QML");
    QVERIFY2(lens.ready, qPrintable(lens.error));
    auto *button = lens.item("button");
    auto *view = button->findChild<GlassViewController *>();
    QVERIFY(view);
    const auto secondCursor = lens.center(button) + QPoint(145, 0);
    QTest::mouseMove(&lens.window, secondCursor);
    engine->updateCursorFromScene(&lens.window, secondCursor, true);
    QTRY_VERIFY(view->uLightMix() > 0.95f && view->uLightDir().x() > 0.99f);
    QTRY_COMPARE(control->uLightMix(), 0.0f);
    button->setRotation(-90);
    QTRY_VERIFY(view->uLightDir().y() > 0.99f);
}

void TestInteractions::frostedGlassDisperses_data()
{
    QTest::addColumn<QString>("mode");
    for (const char *m : {"edge", "radial", "bezel"})
        QTest::newRow(m) << QString::fromLatin1(m);
}

void TestInteractions::frostedGlassDisperses()
{
    QFETCH(QString, mode);
    Scene scene(R"QML(
        GlassBackdropScope {
            width: 400; height: 240
            property real split: 0
            property string profile: "radial"
            backgroundData: [
                Rectangle { anchors.fill: parent; color: "#ffffff" },
                Repeater {
                    model: 10
                    Rectangle { required property int index; x: index * 40; width: 20; height: 240; color: "black" }
                }
            ]
            GlassCard {
                x: 100; y: 50; width: 200; height: 140; cornerRadius: 36; blur: 2; tint: 0.1
                optics: ({bendMode: scope.profile, dispersion: scope.split, refraction: 1.2, bendCurve: 3,
                          light: 0, saturation: 1, frostMix: 1, shadow: 0})
            }
            id: scope
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    if (!scene.hasShaders()) QSKIP("The software scene graph has no ShaderEffect implementation");
    scene.root->setProperty("profile", mode);
    QTest::qWait(65);
    const QImage before = scene.window.grabWindow();
    scene.root->setProperty("split", 1.0);
    QTest::qWait(75);
    const QImage after = scene.window.grabWindow();
    QVERIFY(!before.isNull());
    QCOMPARE(before.size(), after.size());
    int changes = 0;
    for (int y = 0; y < before.height(); ++y) {
        for (int x = 0; x < before.width(); ++x) {
            const auto a = before.pixel(x, y);
            const auto b = after.pixel(x, y);
            if (std::abs(qRed(a) - qRed(b)) + std::abs(qBlue(a) - qBlue(b)) > 24)
                ++changes;
        }
    }
    QVERIFY2(changes > 100, qPrintable(QStringLiteral("Only %1 pixels responded to dispersion").arg(changes)));
}

void TestInteractions::dragAndKeyboardTabs()
{
    Scene scene(R"QML(
        Item {
            width: 420; height: 220
            GlassTabs {
                objectName: "tabs"; anchors.centerIn: parent; size: "lg"
                currentValue: "a"
                property int commits: 0
                onValueChangedByUser: commits++
                options: [{ label: "First", value: "a" },
                          { label: "Locked", value: "b", disabled: true },
                          { label: "Third", value: "c" }]
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *tabs = scene.item("tabs");
    const auto center = scene.center(tabs);
    const auto first = center - QPoint(qRound(tabs->width() / 3), 0);
    const auto third = center + QPoint(qRound(tabs->width() / 3), 0);
    QTest::mousePress(&scene.window, Qt::LeftButton, {}, first);
    QTest::mouseMove(&scene.window, third, 20);
    QTest::mouseRelease(&scene.window, Qt::LeftButton, {}, third);
    QCOMPARE(tabs->property("currentValue").toString(), QStringLiteral("c"));
    QCOMPARE(tabs->property("commits").toInt(), 1);
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, center);
    QCOMPARE(tabs->property("commits").toInt(), 1);
    tabs->forceActiveFocus();
    QTest::keyClick(&scene.window, Qt::Key_Left);
    QCOMPARE(tabs->property("currentValue").toString(), QStringLiteral("a"));
    QCOMPARE(tabs->property("commits").toInt(), 2);
    QTest::keyClick(&scene.window, Qt::Key_End);
    QCOMPARE(tabs->property("currentValue").toString(), QStringLiteral("c"));
    QTest::keyClick(&scene.window, Qt::Key_Home);
    QCOMPARE(tabs->property("currentValue").toString(), QStringLiteral("a"));
}

void TestInteractions::interruptedCounterLandsExactly()
{
    Scene scene(R"QML(
        Item {
            width: 300; height: 140
            GlassCounter { anchors.centerIn: parent; objectName: "digits"; font.pixelSize: 40; value: 64 }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *counter = scene.item("digits");
    counter->setProperty("value", 76);
    QTest::qWait(100);
    counter->setProperty("value", 32);
    auto landed = [counter]() {
        int drums = 0;
        auto *wrong = findVisual(counter, [&drums](QQuickItem *item) {
            if (!item->property("drumPos").isValid()) return false;
            ++drums;
            const double displacement = item->property("drumPos").toDouble()
                                        - item->parentItem()->property("targetDigit").toDouble();
            return std::abs(std::remainder(displacement, 10.0)) > 0.0001;
        });
        return !wrong && drums == 2;
    };
    QTRY_VERIFY(landed());
    QCOMPARE(counter->property("formatted").toString(), QStringLiteral("32"));
    counter->setProperty("value", 99);
    QTest::qWait(80);
    GlassTheme::instance()->setReducedMotion(true);
    QVERIFY(landed());
}

void TestInteractions::slideCancelThenComplete()
{
    Scene scene(R"QML(
        Item {
            width: 430; height: 210
            GlassSlideToConfirm {
                objectName: "slide"; anchors.centerIn: parent; width: 320; size: "xl"
                property int commits: 0
                onConfirmed: commits++
                autoResolveMs: 160
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *slide = scene.item("slide");
    const auto center = scene.center(slide);
    const auto start = center - QPoint(112, 0);
    auto drag = [&](int distance) {
        QTest::mousePress(&scene.window, Qt::LeftButton, {}, start);
        QTest::mouseMove(&scene.window, start + QPoint(distance, 0), 15);
        QTest::mouseRelease(&scene.window, Qt::LeftButton, {}, start + QPoint(distance, 0));
    };
    drag(70);
    QCOMPARE(slide->property("commits").toInt(), 0);
    QTRY_VERIFY(slide->property("progress").toDouble() <= 0.0001);
    QTest::qWait(150);
    drag(224);
    QCOMPARE(slide->property("commits").toInt(), 1);
    QCOMPARE(slide->property("slideState").toString(), QStringLiteral("pending"));
    QTest::keyClick(&scene.window, Qt::Key_End);
    QTRY_COMPARE(slide->property("slideState").toString(), QStringLiteral("success"));
    QCOMPARE(slide->property("commits").toInt(), 1);
    GlassTheme::instance()->setReducedMotion(true);
    QVERIFY(QMetaObject::invokeMethod(slide, "reset"));
    QCOMPARE(slide->property("progress").toDouble(), 0.0);
    slide->setProperty("autoResolveMs", 0);
    QTest::keyClick(&scene.window, Qt::Key_End);
    QVERIFY(QMetaObject::invokeMethod(slide, "fail"));
    QCOMPARE(slide->property("slideState").toString(), QStringLiteral("error"));
    QCOMPARE(slide->property("progress").toDouble(), 0.0);
    QCOMPARE(slide->property("commits").toInt(), 2);
}

void TestInteractions::fractionalSliderAndLabels()
{
    Scene scene(R"QML(
        Item {
            width: 440; height: 280
            GlassRangeSlider {
                objectName: "range"; x: 40; y: 20; width: 300
                min: 0; max: 0.8; step: 0.05; value: 0.4
            }
            GlassSwitch { x: 20; y: 125; objectName: "toggle"; label: "Airplane"; checked: false }
            GlassCheckbox { x: 20; y: 195; objectName: "box"; label: "Notify"; checked: true }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *range = scene.item("range");
    range->forceActiveFocus();
    QTest::keyClick(&scene.window, Qt::Key_Right);
    QCOMPARE(range->property("value").toDouble(), 0.45);
    QTest::keyClick(&scene.window, Qt::Key_End);
    QCOMPARE(range->property("value").toDouble(), 0.8);
    QTest::keyClick(&scene.window, Qt::Key_Home);
    QCOMPARE(range->property("value").toDouble(), 0.0);
    range->setProperty("step", 0.3);
    range->setProperty("max", 1.0);
    QTest::keyClick(&scene.window, Qt::Key_End);
    QTest::keyClick(&scene.window, Qt::Key_Left);
    QCOMPARE(range->property("value").toDouble(), 0.9);
    QTest::keyClick(&scene.window, Qt::Key_Right);
    QCOMPARE(range->property("value").toDouble(), 1.0);
    for (const auto &name : {"toggle", "box"}) {
        auto *control = scene.item(name);
        auto *label = withText(control, control->property("label").toString());
        QVERIFY(label);
        const auto initial = control->property("checked").toBool();
        QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(label));
        QCOMPARE(control->property("checked").toBool(), !initial);
        control->setEnabled(false);
        QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(label));
        QCOMPARE(control->property("checked").toBool(), !initial);
    }
}

void TestInteractions::popupOptionsFitAndAreSelectable()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 360; height: 380
            GlassSelect {
                x: 50; y: 298; label: ""; objectName: "select"
                options: [{ label: "Unavailable", value: 0, disabled: true },
                          { label: "Editor", value: 1 }, { label: "Viewer", value: 2 },
                          { label: "Guest", value: 3 }, { label: "Owner", value: 4 }]
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *select = scene.item("select");
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(select));
    QTRY_VERIFY(select->property("_open").toBool());
    auto *last = withText(scene.window.contentItem(), QStringLiteral("Owner"));
    QVERIFY(last);
    QTRY_VERIFY(scene.center(last).y() < select->y() && scene.center(last).y() > 0);
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(last));
    QTRY_COMPARE(select->property("currentValue").toInt(), 4);
    QVERIFY(!select->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTRY_VERIFY(select->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(select->property("currentValue").toInt(), 1);
    QCOMPARE(select->property("selectedLabel").toString(), QStringLiteral("Editor"));
}

void TestInteractions::longPopupFollowsKeyboard()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 332; height: 276
            GlassSelect {
                x: 30; y: 16; label: ""; objectName: "select"
                options: {
                    var options = []
                    for (var i = 0; i <= 30; ++i)
                        options.push({label: "Option " + i, value: i, disabled: i === 0 || i === 30})
                    return options
                }
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *select = scene.item("select");
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(select));
    QTRY_VERIFY(select->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_End);
    auto *last = withText(scene.window.contentItem(), QStringLiteral("Option 29"));
    QVERIFY(last);
    QTRY_VERIFY(scene.center(last).y() < scene.window.height() && scene.center(last).y() > 0);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(select->property("currentValue").toInt(), 29);
    QTest::keyClick(&scene.window, Qt::Key_Up);
    QTRY_VERIFY(select->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Home);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(select->property("currentValue").toInt(), 1);
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTRY_VERIFY(select->property("_open").toBool());
    select->setProperty("disabled", true);
    QTRY_VERIFY(!select->property("_open").toBool());
}

void TestInteractions::menuBindingAndSubmenu()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 630; height: 435
            GlassMenu {
                objectName: "menu"; x: 210; y: 35
                property bool pinned: false
                property string result: ""
                items: [
                    { type: "group", label: "Group" },
                    { type: "checkbox", label: pinned ? "Unpin" : "Pin", checked: pinned },
                    { type: "separator" },
                    { type: "submenu", label: "Move to", children: [
                        {label: "Disabled", disabled: true}, {label: "Home"}, {label: "Work"}
                    ] }
                ]
                onCheckboxToggled: function(item, checked) { pinned = checked }
                onItemTriggered: function(item) { result = item.label }
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *menu = scene.item("menu");
    auto *root = scene.window.contentItem();
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(menu));
    QTRY_VERIFY(menu->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTest::keyClick(&scene.window, Qt::Key_Space);
    QCOMPARE(menu->property("pinned").toBool(), true);
    QTRY_VERIFY(withText(root, QStringLiteral("Unpin")));
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTest::keyClick(&scene.window, Qt::Key_Right);
    QTRY_VERIFY(withText(root, QStringLiteral("Work")));
    QTest::keyClick(&scene.window, Qt::Key_Left);
    QTRY_VERIFY(!withText(root, QStringLiteral("Work")));
    QVERIFY(menu->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Right);
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(menu->property("result").toString(), QStringLiteral("Work"));
    QVERIFY(!menu->property("_open").toBool());
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTRY_VERIFY(menu->property("_open").toBool());
    QVERIFY(!withText(root, QStringLiteral("Work")));
    QTest::keyClick(&scene.window, Qt::Key_Escape);
    QVERIFY(!menu->property("_open").toBool());
}

void TestInteractions::textInputAndSearch()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 480; height: 440
            GlassInput {
                objectName: "editor"; x: 40; y: 20; width: 320
                property int edits: 0; property int clears: 0
                onEdited: edits++
                onCleared: clears++
                onAccepted: showError("Try a different address")
            }
            GlassSearch {
                objectName: "search"; x: 40; y: 148; width: 360
                property string result: ""
                onActionTriggered: function(item, layer) { result = item.label }
                layers: [{value: "files", label: "Files", items: [
                    {label: "One", keywords: ["abc", "doc"]}, {label: "Two", keywords: "abc"}
                ]}]
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *editor = scene.item("editor");
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, {115, 40});
    auto *edit = scene.window.activeFocusItem();
    QVERIFY(edit);
    QInputMethodEvent composing(QStringLiteral("bo"), {});
    QCoreApplication::sendEvent(edit, &composing);
    QVERIFY(edit->property("inputMethodComposing").toBool());
    QVERIFY(!withText(editor, editor->property("placeholder").toString()));
    QInputMethodEvent cancel;
    QCoreApplication::sendEvent(edit, &cancel);
    QVERIFY(withText(editor, editor->property("placeholder").toString()));
    QTest::keyClick(&scene.window, Qt::Key_A);
    QTest::keyClick(&scene.window, Qt::Key_B);
    QCOMPARE(editor->property("text").toString(), QStringLiteral("ab"));
    QCOMPARE(editor->property("edits").toInt(), 2);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QTRY_VERIFY(editor->property("invalid").toBool());
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, {340, 40});
    QVERIFY(!editor->property("invalid").toBool());
    QCOMPARE(editor->property("clears").toInt(), 1);
    QCOMPARE(editor->property("edits").toInt(), 3);
    QVERIFY(editor->property("text").toString().isEmpty());

    auto *search = scene.item("search");
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, {122, 170});
    QTest::keyClick(&scene.window, Qt::Key_A);
    QTest::keyClick(&scene.window, Qt::Key_B);
    QTest::keyClick(&scene.window, Qt::Key_C);
    QCOMPARE(search->property("query").toString(), QStringLiteral("abc"));
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(search->property("result").toString(), QStringLiteral("Two"));
    QVERIFY(search->property("query").toString().isEmpty());
    search->setProperty("query", "doc");
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QCOMPARE(search->property("result").toString(), QStringLiteral("One"));
}

void TestInteractions::searchEmptyRankingAndCompletion()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 340; height: 360
            GlassSearch {
                objectName: "search"; x: 20; y: 20; width: 250; limit: 2
                property string result: ""
                onActionTriggered: function(item, layer) { result = item.label }
                layers: [
                    { value: "docs", label: "Documents", items: [
                        { label: "Map", keywords: ["cafe"] }, { label: "Park Cafe" }
                    ]},
                    { value: "events", label: "A very long calendar layer name", items: [
                        { label: "Caf\u00e9 hours" }
                    ]}
                ]
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *search = scene.item("search");
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, {116, 42});
    search->setProperty("query", "none");
    auto *message = withText(search, QStringLiteral("No results found"));
    QVERIFY(message);
    QTRY_VERIFY(message->height() >= message->implicitHeight());
    QVERIFY(search->boundingRect().contains(message->mapRectToItem(search, message->boundingRect())));
    search->setProperty("query", "cafe");
    QTRY_COMPARE(search->property("completion").toString(), QStringLiteral(" hours"));
    QTest::keyClick(&scene.window, Qt::Key_Tab);
    QCOMPARE(search->property("query").toString(), QStringLiteral("Caf\u00e9 hours"));
    QTest::keyClick(&scene.window, Qt::Key_Enter);
    QCOMPARE(search->property("result").toString(), QStringLiteral("Caf\u00e9 hours"));
    search->setProperty("activeLayer", "docs");
    QTRY_VERIFY(withText(search, QStringLiteral("Map")));
    search->setProperty("query", "cafe");
    QTest::keyClick(&scene.window, Qt::Key_Enter);
    QCOMPARE(search->property("result").toString(), QStringLiteral("Park Cafe"));
    QTest::keyClick(&scene.window, Qt::Key_Escape);
    QCOMPARE(search->property("activeLayer").toString(), QString());
    QCOMPARE(search->height(), 44.0);
}

void TestInteractions::reelKeepsFocusAndClampsLeapDay()
{
    Scene scene(R"QML(
        Item {
            width: 440; height: 290
            GlassDateReel {
                objectName: "date"; anchors.centerIn: parent
                mode: "date"; year: 2024; month: 1; day: 31
                property int edits: 0
                onValueChangedByUser: edits++
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *date = scene.item("date");
    auto *wheel = findVisual(date, [](QQuickItem *i) { return i->property("introRunning").isValid(); });
    QVERIFY(wheel);
    QPointer<QQuickItem> month(wheel);
    QTRY_VERIFY(!month->property("introRunning").toBool());
    QCOMPARE(date->property("edits").toInt(), 0);
    GlassTheme::instance()->setReducedMotion(true);
    QTest::qWait(90);
    month->forceActiveFocus();
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QCOMPARE(date->property("month").toInt(), 2);
    QCOMPARE(date->property("day").toInt(), 29);
    QCOMPARE(date->property("edits").toInt(), 1);
    QVERIFY(month && month->hasActiveFocus());
    QTest::keyClick(&scene.window, Qt::Key_Down);
    QCOMPARE(date->property("month").toInt(), 3);
    QCOMPARE(date->property("edits").toInt(), 2);
    date->setProperty("hourCycle", 24);
    date->setProperty("mode", "time");
    date->setProperty("minuteStep", 0);
    QTest::qWait(50);
    QCOMPARE(date->property("edits").toInt(), 2);
}

void TestInteractions::shortCarouselDragReturnsHome()
{
    Scene scene(R"QML(
        Item {
            width: 520; height: 320
            GlassCarousel {
                anchors.centerIn: parent; objectName: "slides"
                width: 500; height: 266; slideExtent: 200
                slides: [{title: "Alpha"}, {title: "Beta"}, {title: "Gamma"}]
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *slides = scene.item("slides");
    QTest::mousePress(&scene.window, Qt::LeftButton, {}, {240, 140});
    QTest::mouseMove(&scene.window, {197, 140}, 25);
    QVERIFY(slides->property("_scrollPos").toDouble() > 0.1);
    QTest::mouseRelease(&scene.window, Qt::LeftButton, {}, {197, 140});
    QTRY_COMPARE(slides->property("_scrollPos").toDouble(), 0.0);
    QCOMPARE(slides->property("currentIndex").toInt(), 0);
    QTest::keyClick(&scene.window, Qt::Key_Right);
    QCOMPARE(slides->property("currentIndex").toInt(), 1);
    QTRY_COMPARE(slides->property("_scrollPos").toDouble(), 1.0);
}

void TestInteractions::dialogTrapsAndRestoresFocus()
{
    Scene scene(R"QML(
        Item {
            width: 440; height: 340
            GlassButton { objectName: "opener"; text: "Open"; onClicked: modal.open = true }
            GlassDialog {
                id: modal; objectName: "dialog"; title: "Confirm"; destructive: true
                property int confirmations: 0
                onAccepted: confirmations++
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *opener = scene.item("opener");
    auto *dialog = scene.item("dialog");
    opener->forceActiveFocus();
    dialog->setProperty("open", true);
    QTRY_VERIFY(dialog->hasActiveFocus());
    QCOMPARE(scene.window.activeFocusItem()->property("text").toString(), QStringLiteral("Cancel"));
    QTest::keyClick(&scene.window, Qt::Key_Tab);
    QCOMPARE(scene.window.activeFocusItem()->property("text").toString(), QStringLiteral("Save"));
    QTest::keyClick(&scene.window, Qt::Key_Tab);
    QCOMPARE(scene.window.activeFocusItem()->property("text").toString(), QStringLiteral("Cancel"));
    QTest::keyClick(&scene.window, Qt::Key_Backtab);
    QCOMPARE(scene.window.activeFocusItem()->property("text").toString(), QStringLiteral("Save"));
    QTest::keyClick(&scene.window, Qt::Key_Escape);
    QVERIFY(!dialog->property("open").toBool());
    QCOMPARE(scene.window.activeFocusItem(), opener);
    dialog->setProperty("open", true);
    QTest::keyClick(&scene.window, Qt::Key_Tab);
    QTest::keyClick(&scene.window, Qt::Key_Return);
    QTRY_COMPARE(dialog->property("confirmations").toInt(), 1);
    QTRY_VERIFY(!dialog->isVisible());
    QCOMPARE(scene.window.activeFocusItem(), opener);
}

void TestInteractions::toastExpiryAndAction()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            id: root; width: 460; height: 300
            property int calls: 0
            property int token: 0
            GlassToaster { id: toast; objectName: "deck"; align: "center"; gather: false }
            function start() {
                token = toast.show("First", { durationMs: 140 })
                toast.update(token, "Updated", { durationMs: 0, actionLabel: "Undo",
                    onAction: function() { root.calls++ } })
            }
            function again() { toast.show("Short", { durationMs: 80 }) }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *deck = scene.item("deck");
    QVERIFY(QMetaObject::invokeMethod(scene.root.get(), "start"));
    QTest::qWait(240);
    QCOMPARE(deck->property("visibleCount").toInt(), 1);
    auto *action = withText(deck, QStringLiteral("Undo"));
    QVERIFY(action);
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(action));
    QTRY_COMPARE(scene.root->property("calls").toInt(), 1);
    QCOMPARE(deck->property("visibleCount").toInt(), 0);
    QVERIFY(QMetaObject::invokeMethod(scene.root.get(), "again"));
    QTRY_COMPARE(deck->property("visibleCount").toInt(), 0);
}

void TestInteractions::toastStackScrollAndSwipe()
{
    GlassTheme::instance()->setReducedMotion(true);
    Scene scene(R"QML(
        Item {
            width: 340; height: 375
            GlassToaster { id: toast; objectName: "toast"; side: "bottom"; align: "center"; gather: false }
            Component.onCompleted: {
                for (let i = 1; i <= 11; ++i)
                    toast.success("Revision " + i, {durationMs: 0, actionLabel: "Undo"})
            }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    auto *deck = scene.item("toast");
    QCOMPARE(deck->property("visibleCount").toInt(), 3);
    auto *latest = withText(deck, QStringLiteral("Revision 11"));
    QVERIFY(latest);
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(latest));
    QTRY_COMPARE(deck->property("visibleCount").toInt(), 11);
    auto *scroll = findVisual(deck, [](QQuickItem *item) {
        return item->property("contentY").isValid() && item->property("contentHeight").isValid();
    });
    QVERIFY(scroll);
    QTRY_VERIFY(scroll->property("contentY").toDouble() > 0);
    scroll->setProperty("contentY", 0);
    auto *oldest = withText(deck, QStringLiteral("Revision 1"));
    QVERIFY(oldest);
    QTRY_VERIFY(scene.window.geometry().size().height() > scene.center(oldest).y() && scene.center(oldest).y() > 0);
    const auto start = scene.center(oldest);
    QTest::mousePress(&scene.window, Qt::LeftButton, {}, start);
    QTest::mouseMove(&scene.window, start + QPoint(40, 0), 20);
    QTest::mouseMove(&scene.window, start + QPoint(119, 0), 20);
    QTest::mouseRelease(&scene.window, Qt::LeftButton, {}, start + QPoint(119, 0));
    QTRY_COMPARE(deck->property("visibleCount").toInt(), 10);
    QVERIFY(!withText(deck, QStringLiteral("Revision 1")));
    auto *clear = withText(deck, QStringLiteral("Clear"));
    QVERIFY(clear);
    QTRY_VERIFY(scene.center(clear).y() <= scene.window.height() && scene.center(clear).y() > 0);
    QTest::mouseClick(&scene.window, Qt::LeftButton, {}, scene.center(clear));
    QTRY_COMPARE(deck->property("visibleCount").toInt(), 0);
    QVERIFY(!deck->property("expanded").toBool());
}

void TestInteractions::sweepSwapsOncePerRequest()
{
    Scene scene(R"QML(
        Item {
            id: root; width: 380; height: 240
            property int swaps: 0
            property int finishes: 0
            Rectangle { id: surface; anchors.fill: parent; color: root.swaps % 2 === 1 ? "blue" : "red" }
            GlassSweepOverlay {
                id: wave; objectName: "wave"; targetItem: surface; speedScale: 12
                onSweepCompleted: root.finishes++
            }
            function change() { wave.trigger("left", "mono", [], Qt.rect(0,0,0,0), function() { ++root.swaps }) }
        }
    )QML");
    QVERIFY2(scene.ready, qPrintable(scene.error));
    QVERIFY(QMetaObject::invokeMethod(scene.root.get(), "change"));
    QVERIFY(QMetaObject::invokeMethod(scene.root.get(), "change"));
    QTRY_COMPARE(scene.root->property("finishes").toInt(), 2);
    QCOMPARE(scene.root->property("swaps").toInt(), 2);
    QVERIFY(!scene.item("wave")->property("active").toBool());
    GlassTheme::instance()->setReducedMotion(true);
    QVERIFY(QMetaObject::invokeMethod(scene.root.get(), "change"));
    QCOMPARE(scene.root->property("swaps").toInt(), 3);
    QCOMPARE(scene.root->property("finishes").toInt(), 3);
}

#ifdef LIQUID_GLASS_WITH_DEMO
void TestInteractions::demoNavigation()
{
    QQmlApplicationEngine engine;
    engine.loadFromModule(QStringLiteral("LiquidGlassDemo"), QStringLiteral("Main"));
    QCOMPARE(engine.rootObjects().size(), 1);
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
    QVERIFY(window);
    QVERIFY(QTest::qWaitForWindowExposed(window));
    const auto available = window->screen()->availableGeometry().size();
    QVERIFY(window->width() <= qMax(window->minimumWidth(), available.width()));
    QVERIFY(window->height() <= qMax(window->minimumHeight(), available.height()));
    window->requestActivate();
    evaluate(window, "Showcase.zh = false");
    auto *slide = findVisual(window->contentItem(), [](QQuickItem *i) {
        return i->property("slideState").isValid();
    });
    QVERIFY(slide);
    const auto thumb = slide->mapToScene(QPointF(slide->height() / 2, slide->height() / 2)).toPoint();
    const auto end = thumb + QPoint(qRound(slide->width() - slide->height()), 0);
    QTest::mousePress(window, Qt::LeftButton, {}, thumb);
    QTest::mouseMove(window, end, 50);
    QTest::mouseRelease(window, Qt::LeftButton, {}, end);
    QTRY_COMPARE(evaluate(window, "Showcase.page").toString(), QStringLiteral("catalog"));
    QTRY_VERIFY(!evaluate(window, "Showcase.busy").toBool());

    // A real user can find an entry, open its page and return with the filter intact.
    QTest::keyClick(window, Qt::Key_K, Qt::ControlModifier);
    QTRY_VERIFY(window->activeFocusItem() && window->activeFocusItem()->property("placeholderText").isValid());
    for (const char c : QByteArray("switch")) QTest::keyClick(window, c);
    QTRY_COMPARE(evaluate(window, "Showcase.query").toString(), QStringLiteral("switch"));
    QTRY_COMPARE(evaluate(window, "body.item.rowCount").toInt(), 1);
    QTest::keyClick(window, Qt::Key_Return);
    QTRY_COMPARE(evaluate(window, "body.item.entry.type").toString(), QStringLiteral("Switch"));
    QTest::keyClick(window, Qt::Key_Left, Qt::AltModifier);
    QTRY_COMPARE(evaluate(window, "Showcase.page").toString(), QStringLiteral("catalog"));
    QCOMPARE(evaluate(window, "Showcase.query").toString(), QStringLiteral("switch"));
    evaluate(window, "Showcase.query = ''");
    QTest::qWait(70);

    auto *rows = window->findChild<QQuickItem *>("catalogRows");
    QVERIFY(rows);
    rows->setProperty("contentY", 1250.0);
    QTest::qWait(90);
    evaluate(window, "body.item.visit(5)");
    evaluate(window, "Showcase.navigate('catalog')");
    rows = window->findChild<QQuickItem *>("catalogRows");
    QVERIFY(rows);
    QTRY_VERIFY(std::abs(rows->property("contentY").toDouble() - 1250) < 2);
    evaluate(window, "Showcase.navigate('lab')");
    QTest::qWait(100);
    QVERIFY(withText(window->contentItem(), "Refraction"));
    evaluate(window, "body.item.reset()");
    evaluate(window, "Showcase.zh = true");
    window->resize(360, 490);
    QTest::qWait(100);
    QVERIFY(withText(window->contentItem(), QStringLiteral("\u6298\u5c04")));
}

void TestInteractions::demoExportsCurrentOptics()
{
    GlassTheme::instance()->setReducedMotion(true);
    QQmlApplicationEngine engine;
    engine.loadFromModule(QStringLiteral("LiquidGlassDemo"), QStringLiteral("Main"));
    QCOMPARE(engine.rootObjects().size(), 1);
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
    QVERIFY(window);
    QVERIFY(QTest::qWaitForWindowExposed(window));
    evaluate(window, "Showcase.zh = false");
    evaluate(window, "Showcase.navigate('lab')");
    auto *sample = window->findChild<QQuickItem *>("sampleCard");
    auto *bend = window->findChild<QQuickItem *>("bendSlider");
    QVERIFY(sample && bend);
    auto *profile = withText(window->contentItem(), QStringLiteral("Bezel"));
    QVERIFY(profile);
    QTest::mouseClick(window, Qt::LeftButton, {}, profile->mapToScene(profile->boundingRect().center()).toPoint());
    bend->forceActiveFocus();
    QTest::keyClick(window, Qt::Key_Right);
    const auto snippet = [&] { return evaluate(window, "body.item.cardCode()").toString(); };
    QTRY_VERIFY(snippet().contains(QStringLiteral("bendMode: \"bezel\"")));
    QVERIFY(snippet().contains(QStringLiteral("refraction: 1.05,")));
    window->resize(360, 490);
    QTRY_VERIFY(sample->height() < 190);
    QQmlComponent component(&engine);
    component.setData("import QtQuick\nimport LiquidGlass\n" + snippet().toUtf8(), QUrl("qrc:/card.qml"));
    QVERIFY2(component.isReady(), qPrintable(component.errorString()));
    std::unique_ptr<QQuickItem> recreated(qobject_cast<QQuickItem *>(component.create()));
    QVERIFY(recreated);
    QCOMPARE(recreated->size(), sample->size());
    QCOMPARE(recreated->property("tint"), sample->property("tint"));
    QCOMPARE(recreated->property("blur"), sample->property("blur"));
    evaluate(window, "body.item.reset()");
    QCOMPARE(bend->property("value").toDouble(), 1.0);
    QVERIFY(snippet().contains(QStringLiteral("bendMode: \"radial\"")));
}

void TestInteractions::demoAllPreviews()
{
    QQmlApplicationEngine engine;
    engine.loadFromModule(QStringLiteral("LiquidGlassDemo"), QStringLiteral("Main"));
    QCOMPARE(engine.rootObjects().size(), 1);
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
    QVERIFY(window);
    QVERIFY(QTest::qWaitForWindowExposed(window));

    const int count = evaluate(window, "Showcase.entries.length").toInt();
    QVERIFY(count >= 22);
    for (const bool narrow : {false, true}) {
        if (narrow) window->resize(360, 490);
        evaluate(window, narrow ? "Showcase.zh = false" : "Showcase.zh = true");
        GlassTheme::instance()->setDarkMode(narrow);
        GlassTheme::instance()->setReducedMotion(narrow);
        for (int i = 0; i < count; ++i) {
            evaluate(window, QStringLiteral("Showcase.openExample(%1)").arg(i));
            QTest::qWait(25);
            const auto id = evaluate(window, "body.item.entry.type").toString();
            auto *loader = window->findChild<QQuickItem *>("exampleLoader");
            QVERIFY2(loader, qPrintable(id));
            for (const bool alternate : {false, true}) {
                evaluate(window, alternate ? "body.item.alternate = true" : "body.item.alternate = false");
                QTest::qWait(32);
                QVERIFY2(loader->property("item").value<QObject *>(), qPrintable(id));
                const auto rect = loader->mapRectToScene(loader->boundingRect());
                QVERIFY2(rect.width() > 0 && rect.height() > 0, qPrintable(id));
                QVERIFY2(rect.left() >= 0 && rect.right() <= window->width(), qPrintable(id));
                QVERIFY2(rect.top() > 0 && rect.bottom() <= window->height(), qPrintable(id));
            }
        }
    }
}
#endif

QTEST_MAIN(TestInteractions)
#include "tst_interactions.moc"
