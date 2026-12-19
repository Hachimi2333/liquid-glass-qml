# Liquid Glass QML

[English](README.md) · **简体中文**　 /　 Qt 6.8+ · C++17 · [MIT](LICENSE)

**22 个原生 Qt Quick 组件，让玻璃随手势和背景一起变化。** 拖动选项卡上的镜片，看文字在边缘放大。把两个按钮拉近，看轮廓连成一片。

移植自 [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)。玻璃效果由 C++、QML 和 Qt Quick 着色器实现，无需嵌入浏览器。

[运行示例](#运行示例) · [接入项目](#接入项目) · [组件索引](#组件索引)

![调校页中，玻璃卡片下的彩色色带在边缘弯曲](docs/screenshots/optics-zh.png)

## 运行示例

打开 **调校**，暂停背景，把卡片拖到两种颜色的交界处。依次切换 **边缘、径向、倒角**，观察色带从哪里开始弯曲。点 **复制 QML**，就能把当前尺寸和光学参数带回项目。

在 **组件** 页按 **Ctrl+K**，输入「选项卡」或 `tabs`，按 **Enter** 打开详情。按 **Alt+←** 返回时，筛选条件和滚动位置都会保留。[查看深色模式](docs/screenshots/optics-dark.png)。

需要 CMake 3.22+、C++17 编译器和 Qt 6.8+ 桌面开发套件。请安装 Qt Quick、Quick Controls、Quick Effects、Quick Shapes、SVG 和 Shader Tools，运行测试还需要 Qt Test。

在已加载编译器环境的终端中进入仓库根目录，将 Qt 路径换成本机套件路径。

```sh
cmake -S . -B build/demo -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build build/demo --parallel
```

按平台启动

| Windows | Linux | macOS |
| --- | --- | --- |
| `build/demo/LiquidGlassDemo.exe` | `./build/demo/LiquidGlassDemo` | `open build/demo/LiquidGlassDemo.app` |

<details>
<summary>测试、Windows 打包与排错</summary>

测试会创建真实窗口，检查渲染像素、拖动手势、键盘焦点和 22 个示例，请在图形桌面下运行。

```sh
cmake --build build/demo --target all_qmllint
ctest --test-dir build/demo --output-on-failure
```

Windows 下使用 MSVC x64 开发者终端。执行 `cmake --install build/demo --prefix build/standalone` 后，复制整个 `standalone` 目录，运行其中的 `bin/LiquidGlassDemo.exe`。

如果 MSVC 输出的包含路径出现乱码，Ninja 可能会漏掉头文件变更。先运行 `chcp.com 65001`，再用新目录配置。

</details>

## 接入项目

将仓库放在 `third_party/liquid-glass-qml` 下。在已有 Qt Quick 工程中创建应用目标后，链接静态模块。作为子目录引入时默认只构建组件库。

```cmake
add_subdirectory(third_party/liquid-glass-qml)
target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

<details>
<summary>新建项目所需的完整 CMakeLists.txt 和 main.cpp</summary>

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

### 在 Main.qml 中拖动玻璃

把需要折射的内容放进 `backgroundData`，前景里的多个控件会共享同一张背景纹理。拖动卡片穿过蓝色条纹，观察条纹在玻璃边缘的变化。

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

**看不到折射？** 检查背景源是否包含了玻璃自身。Qt Quick 软件渲染模式无法运行这些着色器。项目在 Windows 上使用 Qt 6.12.1 验证了 Direct3D 11、Direct3D 12、Vulkan 和 OpenGL。

背景很少变化时，可在 `GlassBackdropScope` 上设置 `live: false`，内容改变后调用 `scheduleBackdropUpdate()` 刷新。

## 组件索引

![组件目录中的按钮、操作按钮和选项卡](docs/screenshots/components-zh.png)

| 用途 | QML 源码 |
| --- | --- |
| 操作 | [`GlassButton`](src/liquidglass/qml/GlassButton.qml) · [`GlassActionButton`](src/liquidglass/qml/GlassActionButton.qml) · [`GlassButtonGroup`](src/liquidglass/qml/GlassButtonGroup.qml) · [`GlassSlideToConfirm`](src/liquidglass/qml/GlassSlideToConfirm.qml) |
| 选择 | [`GlassTabs`](src/liquidglass/qml/GlassTabs.qml) · [`GlassSwitch`](src/liquidglass/qml/GlassSwitch.qml) · [`GlassCheckbox`](src/liquidglass/qml/GlassCheckbox.qml) · [`GlassRangeSlider`](src/liquidglass/qml/GlassRangeSlider.qml) · [`GlassSelect`](src/liquidglass/qml/GlassSelect.qml) · [`GlassDateReel`](src/liquidglass/qml/GlassDateReel.qml) |
| 输入与查找 | [`GlassInput`](src/liquidglass/qml/GlassInput.qml) · [`GlassSearch`](src/liquidglass/qml/GlassSearch.qml) |
| 内容展示 | [`GlassCard`](src/liquidglass/qml/GlassCard.qml) · [`GlassBadge`](src/liquidglass/qml/GlassBadge.qml) · [`GlassAccordion`](src/liquidglass/qml/GlassAccordion.qml) · [`GlassCarousel`](src/liquidglass/qml/GlassCarousel.qml) |
| 菜单与浮层 | [`GlassDropdownMenu`](src/liquidglass/qml/GlassDropdownMenu.qml) · [`GlassMenu`](src/liquidglass/qml/GlassMenu.qml) · [`GlassPopover`](src/liquidglass/qml/GlassPopover.qml) · [`GlassDialog`](src/liquidglass/qml/GlassDialog.qml) · [`GlassToaster`](src/liquidglass/qml/GlassToaster.qml) |
| 转场 | [`GlassSweep`](src/liquidglass/qml/GlassSweep.qml) |

各组件的实际用法见 [Example.qml](demo/qml/Example.qml)。自定义控件可以从 [GlassLayer](src/liquidglass/qml/GlassLayer.qml) 和[折射着色器](src/liquidglass/shaders/glass_lens.frag) 入手。

## 许可与致谢

本项目采用 [MIT 许可](LICENSE)。感谢 Bilal Abdullah Gürşen 创作的 [React 原版](https://github.com/bilalgursen/liquid-glass)。上游项目署名和示例字体 Cal Sans、Geist 的 SIL Open Font License 信息见 [NOTICE](NOTICE)。
