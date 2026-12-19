<div align="center">

# Liquid Glass QML

Liquid Glass for Qt Quick, built with C++ and QML.

**English** · [简体中文](README.zh-CN.md)

</div>

![Glass refracting colored bands in the Qt Quick demo](docs/screenshots/optics-en.png)

[Components](docs/screenshots/components-en.png) · [Dark mode](docs/screenshots/optics-dark.png) · [Build the demo](#build-the-demo)

## Quick start

With Qt 6.8+, C++17 and CMake 3.22+, add this repository to your Qt Quick project and link the library to your application target.

```sh
git submodule add https://github.com/Hachimi2333/liquid-glass-qml.git third_party/liquid-glass-qml
```

In `CMakeLists.txt`, replace `my_app` with your target name.

```cmake
add_subdirectory(third_party/liquid-glass-qml)
target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

Import the module in any QML file.

```qml
import QtQuick
import LiquidGlass

GlassButton {
    text: "Play"
}
```

<details>
<summary>Complete setup for a new application</summary>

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

## Example

In `Main.qml`, put the content you want to refract in `backgroundData`. Drag the card across the blue stripe to see the glass bend its edges.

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

In the [demo](#build-the-demo), open **Tune** to adjust the glass and choose **Copy QML** to reuse the settings.

## Components

| Category | QML source |
| --- | --- |
| Actions | [`GlassButton`](src/liquidglass/qml/GlassButton.qml) · [`GlassActionButton`](src/liquidglass/qml/GlassActionButton.qml) · [`GlassButtonGroup`](src/liquidglass/qml/GlassButtonGroup.qml) · [`GlassSlideToConfirm`](src/liquidglass/qml/GlassSlideToConfirm.qml) |
| Selection | [`GlassTabs`](src/liquidglass/qml/GlassTabs.qml) · [`GlassSwitch`](src/liquidglass/qml/GlassSwitch.qml) · [`GlassCheckbox`](src/liquidglass/qml/GlassCheckbox.qml) · [`GlassRangeSlider`](src/liquidglass/qml/GlassRangeSlider.qml) · [`GlassSelect`](src/liquidglass/qml/GlassSelect.qml) · [`GlassDateReel`](src/liquidglass/qml/GlassDateReel.qml) |
| Text and search | [`GlassInput`](src/liquidglass/qml/GlassInput.qml) · [`GlassSearch`](src/liquidglass/qml/GlassSearch.qml) |
| Content | [`GlassCard`](src/liquidglass/qml/GlassCard.qml) · [`GlassBadge`](src/liquidglass/qml/GlassBadge.qml) · [`GlassAccordion`](src/liquidglass/qml/GlassAccordion.qml) · [`GlassCarousel`](src/liquidglass/qml/GlassCarousel.qml) |
| Menus and overlays | [`GlassDropdownMenu`](src/liquidglass/qml/GlassDropdownMenu.qml) · [`GlassMenu`](src/liquidglass/qml/GlassMenu.qml) · [`GlassPopover`](src/liquidglass/qml/GlassPopover.qml) · [`GlassDialog`](src/liquidglass/qml/GlassDialog.qml) · [`GlassToaster`](src/liquidglass/qml/GlassToaster.qml) |
| Transitions | [`GlassSweep`](src/liquidglass/qml/GlassSweep.qml) |

[Browse examples](demo/qml/Example.qml) · [All QML types](src/liquidglass/qml)

## Build the demo

Use a Qt desktop kit with Quick, Quick Controls, Quick Effects, Quick Shapes, SVG, Shader Tools and Qt Test. Run these commands from the repository root with the path to your Qt kit.

```sh
cmake -S . -B build/demo -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build build/demo --parallel
```

| Windows | Linux | macOS |
| --- | --- | --- |
| `build/demo/LiquidGlassDemo.exe` | `./build/demo/LiquidGlassDemo` | `open build/demo/LiquidGlassDemo.app` |

The glass requires a shader-capable Qt Quick backend. Tested on Windows with Qt 6.12.1 using Direct3D 11, Direct3D 12, OpenGL and Vulkan.

<details>
<summary>Tests, Windows deployment and troubleshooting</summary>

Run the tests on a graphical desktop. They open real windows to sample pixels and exercise gestures, keyboard focus and all component previews.

```sh
cmake --build build/demo --target all_qmllint
ctest --test-dir build/demo --output-on-failure
```

On Windows, use an x64 MSVC developer shell. For a portable build, run `cmake --install build/demo --prefix build/standalone` and copy the entire `standalone` folder. Launch `bin/LiquidGlassDemo.exe` inside it.

If Ninja misses header changes and MSVC prints garbled include paths, run `chcp.com 65001` before configuring in a fresh directory.

</details>

## Credits and license

Ported from [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass) by Bilal Abdullah Gürşen.

[MIT License](LICENSE) · [Third-party credits and font licenses](NOTICE)
