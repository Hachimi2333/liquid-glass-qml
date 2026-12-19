# Liquid Glass QML

**English** · [简体中文](README.zh-CN.md)　 /　 Qt 6.8+ · C++17 · [MIT](LICENSE)

**22 native Qt Quick components that bend the scene behind them.** Drag a lens across a row of tabs, pull two buttons together, or slide a frosted card over a moving background.

A C++ and QML port of [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass). The effects run in the Qt Quick scene graph without a browser.

[Run the demo](#run-the-demo) · [Add to your app](#add-to-your-app) · [Components](#components)

![A glass card refracting rows of color in the Tune view](docs/screenshots/optics-en.png)

## Run the demo

Open **Tune** and pause the background. Drag the card across the join between two colors. Switch between **Edge**, **Radial** and **Bezel** to see where each profile bends the image. Choose **Copy QML** to reuse the current dimensions and optical settings.

In **Components**, press **Ctrl+K** and type `tabs`. Press **Enter** to open the example and **Alt+Left** to return to the same spot. [Preview dark mode](docs/screenshots/optics-dark.png).

Build with CMake 3.22+, a C++17 compiler and a Qt 6.8+ desktop kit with Qt Quick, Quick Controls, Quick Effects, Quick Shapes, SVG and Shader Tools. The tests also use Qt Test.

From the repository root, run these commands in a terminal configured for your compiler. Replace the Qt path with your kit.

```sh
cmake -S . -B build/demo -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build build/demo --parallel
```

Launch the app from

| Windows | Linux | macOS |
| --- | --- | --- |
| `build/demo/LiquidGlassDemo.exe` | `./build/demo/LiquidGlassDemo` | `open build/demo/LiquidGlassDemo.app` |

<details>
<summary>Tests, Windows deployment and troubleshooting</summary>

Run the tests on a graphical desktop. They open real windows to sample pixels and exercise gestures, keyboard focus and all 22 previews.

```sh
cmake --build build/demo --target all_qmllint
ctest --test-dir build/demo --output-on-failure
```

On Windows, use an x64 MSVC developer shell. For a portable build, run `cmake --install build/demo --prefix build/standalone` and copy the entire `standalone` folder. Launch `bin/LiquidGlassDemo.exe` inside it.

If Ninja misses header changes and MSVC prints garbled include paths, run `chcp.com 65001` before configuring in a fresh directory.

</details>

## Add to your app

Place the repository in `third_party/liquid-glass-qml`. After creating your Qt Quick target, link the static module. As a subdirectory it builds only the library by default.

```cmake
add_subdirectory(third_party/liquid-glass-qml)
target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

<details>
<summary>Starting from scratch? Complete CMakeLists.txt and main.cpp</summary>

**CMakeLists.txt**

```cmake
cmake_minimum_required(VERSION 3.22)
project(MyApp LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
find_package(Qt6 6.8 REQUIRED COMPONENTS Quick QuickControls2 QuickEffects QuickShapes Svg ShaderTools)
qt_standard_project_setup(REQUIRES 6.8)

add_subdirectory(third_party/liquid-glass-qml)
qt_add_executable(my_app main.cpp)
qt_add_qml_module(my_app
    URI MyApp
    QML_FILES Main.qml
)
target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

**main.cpp**

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    QQmlApplicationEngine engine;
    engine.loadFromModule(QStringLiteral("MyApp"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty()) return 1;
    return app.exec();
}
```

</details>

### A draggable lens in Main.qml

Put the scene you want to refract in `backgroundData`. Controls in the foreground share one texture. Drag the card across the stripe to see the refraction follow the pointer.

```qml
import QtQuick
import LiquidGlass

Window {
    width: 640
    height: 400
    visible: true

    GlassBackdropScope {
        id: scene
        anchors.fill: parent
        backgroundData: [
            Rectangle { anchors.fill: parent; color: "#eef2ff" },
            Rectangle {
                anchors.centerIn: parent
                width: 96
                height: parent.height
                color: "#1684ff"
            }
        ]

        GlassCard {
            id: card
            x: 200
            y: 120
            width: 240
            height: 160
            cornerRadius: 40
            blur: 3
            tint: 0.4

            DragHandler {
                target: card
                xAxis.minimum: 0
                xAxis.maximum: scene.width - card.width
                yAxis.minimum: 0
                yAxis.maximum: scene.height - card.height
            }
        }
    }
}
```

**No refraction?** Check that the source does not contain the glass itself. Qt Quick’s software renderer cannot run the shaders. The Windows tests cover Direct3D 11, Direct3D 12, Vulkan and OpenGL on Qt 6.12.1.

For a static scene, set `live: false` on `GlassBackdropScope` and call `scheduleBackdropUpdate()` when the source changes.

## Components

![Interactive button, action button and tabs in the component browser](docs/screenshots/components-en.png)

| Use | QML source |
| --- | --- |
| Actions | [`GlassButton`](src/liquidglass/qml/GlassButton.qml) · [`GlassActionButton`](src/liquidglass/qml/GlassActionButton.qml) · [`GlassButtonGroup`](src/liquidglass/qml/GlassButtonGroup.qml) · [`GlassSlideToConfirm`](src/liquidglass/qml/GlassSlideToConfirm.qml) |
| Selection | [`GlassTabs`](src/liquidglass/qml/GlassTabs.qml) · [`GlassSwitch`](src/liquidglass/qml/GlassSwitch.qml) · [`GlassCheckbox`](src/liquidglass/qml/GlassCheckbox.qml) · [`GlassRangeSlider`](src/liquidglass/qml/GlassRangeSlider.qml) · [`GlassSelect`](src/liquidglass/qml/GlassSelect.qml) · [`GlassDateReel`](src/liquidglass/qml/GlassDateReel.qml) |
| Text and search | [`GlassInput`](src/liquidglass/qml/GlassInput.qml) · [`GlassSearch`](src/liquidglass/qml/GlassSearch.qml) |
| Content | [`GlassCard`](src/liquidglass/qml/GlassCard.qml) · [`GlassBadge`](src/liquidglass/qml/GlassBadge.qml) · [`GlassAccordion`](src/liquidglass/qml/GlassAccordion.qml) · [`GlassCarousel`](src/liquidglass/qml/GlassCarousel.qml) |
| Menus and overlays | [`GlassDropdownMenu`](src/liquidglass/qml/GlassDropdownMenu.qml) · [`GlassMenu`](src/liquidglass/qml/GlassMenu.qml) · [`GlassPopover`](src/liquidglass/qml/GlassPopover.qml) · [`GlassDialog`](src/liquidglass/qml/GlassDialog.qml) · [`GlassToaster`](src/liquidglass/qml/GlassToaster.qml) |
| Transitions | [`GlassSweep`](src/liquidglass/qml/GlassSweep.qml) |

See [Example.qml](demo/qml/Example.qml) for working examples. For custom controls, start with [GlassLayer](src/liquidglass/qml/GlassLayer.qml) and the [lens shader](src/liquidglass/shaders/glass_lens.frag).

## License and credits

Released under the [MIT License](LICENSE). Thanks to Bilal Abdullah Gürşen for the [original React project](https://github.com/bilalgursen/liquid-glass). See [NOTICE](NOTICE) for upstream credits and the SIL Open Font Licenses covering Cal Sans and Geist in the demo.
