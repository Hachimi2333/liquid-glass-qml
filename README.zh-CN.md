<div align="center">

# Liquid Glass QML

用 C++ 和 QML 实现的 Qt Quick 液态玻璃组件库。

[English](README.md) · **简体中文**

</div>

![Qt Quick 示例中透过玻璃卡片看到的彩色色带](docs/screenshots/optics-zh.png)

[组件预览](docs/screenshots/components-zh.png) · [深色模式](docs/screenshots/optics-dark.png) · [构建示例](#构建示例)

## 快速开始

准备好 Qt 6.8+、C++17 和 CMake 3.22+，在 Qt Quick 项目根目录引入本仓库。

```sh
git submodule add https://github.com/Hachimi2333/liquid-glass-qml.git third_party/liquid-glass-qml
```

在 `CMakeLists.txt` 中链接组件库，将 `my_app` 换成你的应用目标名。

```cmake
add_subdirectory(third_party/liquid-glass-qml)
target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

在 QML 文件中导入模块即可使用。

```qml
import QtQuick
import LiquidGlass

GlassButton {
    text: "播放"
}
```

<details>
<summary>新建应用的完整配置</summary>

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

## 使用示例

在 `Main.qml` 中，把需要折射的内容放入 `backgroundData`。拖动卡片穿过蓝色条纹，观察条纹在玻璃边缘的弯曲。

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

在[示例应用](#构建示例)中打开「调校」，调整玻璃效果后点「复制 QML」，即可复用当前参数。

## 组件

| 分类 | QML 源码 |
| --- | --- |
| 操作 | [`GlassButton`](src/liquidglass/qml/GlassButton.qml) · [`GlassActionButton`](src/liquidglass/qml/GlassActionButton.qml) · [`GlassButtonGroup`](src/liquidglass/qml/GlassButtonGroup.qml) · [`GlassSlideToConfirm`](src/liquidglass/qml/GlassSlideToConfirm.qml) |
| 选择 | [`GlassTabs`](src/liquidglass/qml/GlassTabs.qml) · [`GlassSwitch`](src/liquidglass/qml/GlassSwitch.qml) · [`GlassCheckbox`](src/liquidglass/qml/GlassCheckbox.qml) · [`GlassRangeSlider`](src/liquidglass/qml/GlassRangeSlider.qml) · [`GlassSelect`](src/liquidglass/qml/GlassSelect.qml) · [`GlassDateReel`](src/liquidglass/qml/GlassDateReel.qml) |
| 输入与查找 | [`GlassInput`](src/liquidglass/qml/GlassInput.qml) · [`GlassSearch`](src/liquidglass/qml/GlassSearch.qml) |
| 内容展示 | [`GlassCard`](src/liquidglass/qml/GlassCard.qml) · [`GlassBadge`](src/liquidglass/qml/GlassBadge.qml) · [`GlassAccordion`](src/liquidglass/qml/GlassAccordion.qml) · [`GlassCarousel`](src/liquidglass/qml/GlassCarousel.qml) |
| 菜单与浮层 | [`GlassDropdownMenu`](src/liquidglass/qml/GlassDropdownMenu.qml) · [`GlassMenu`](src/liquidglass/qml/GlassMenu.qml) · [`GlassPopover`](src/liquidglass/qml/GlassPopover.qml) · [`GlassDialog`](src/liquidglass/qml/GlassDialog.qml) · [`GlassToaster`](src/liquidglass/qml/GlassToaster.qml) |
| 转场 | [`GlassSweep`](src/liquidglass/qml/GlassSweep.qml) |

[查看组件用法](demo/qml/Example.qml) · [全部 QML 类型](src/liquidglass/qml)

## 构建示例

Qt 桌面套件需包含 Quick、Quick Controls、Quick Effects、Quick Shapes、SVG、Shader Tools 和 Qt Test。在仓库根目录执行以下命令，将 Qt 路径换成本机的安装路径。

```sh
cmake -S . -B build/demo -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build build/demo --parallel
```

| Windows | Linux | macOS |
| --- | --- | --- |
| `build/demo/LiquidGlassDemo.exe` | `./build/demo/LiquidGlassDemo` | `open build/demo/LiquidGlassDemo.app` |

玻璃效果需要支持着色器的 Qt Quick 渲染后端。已在 Windows 上使用 Qt 6.12.1 验证 Direct3D 11、Direct3D 12、OpenGL 和 Vulkan。

<details>
<summary>测试、Windows 打包与排错</summary>

测试会创建真实窗口，检查渲染像素、拖动手势、键盘焦点和 所有组件示例，请在图形桌面下运行。

```sh
cmake --build build/demo --target all_qmllint
ctest --test-dir build/demo --output-on-failure
```

Windows 下使用 MSVC x64 开发者终端。执行 `cmake --install build/demo --prefix build/standalone` 后，复制整个 `standalone` 目录，运行其中的 `bin/LiquidGlassDemo.exe`。

如果 MSVC 输出的包含路径出现乱码，Ninja 可能会漏掉头文件变更。先运行 `chcp.com 65001`，再用新目录配置。

</details>

## 致谢与许可

本项目移植自 Bilal Abdullah Gürşen 的 [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)。

[MIT 许可](LICENSE) · [第三方署名与字体许可](NOTICE)
