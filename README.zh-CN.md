<div align="center">

# Liquid Glass QML

**原生 C++ & Qt 6 Quick (`import LiquidGlass`) 版 [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass) 液态玻璃组件库**

[![Qt 6.8+](https://img.shields.io/badge/Qt-6.8%2B-41CD52?logo=qt&logoColor=white)](https://www.qt.io/)
[![C++17](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus&logoColor=white)](#cmake-集成)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[English](README.md) | **简体中文**

</div>

---

**Liquid Glass QML** 将 [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass) 的玻璃光效与交互迁移到 Qt Quick。C++ 负责弹簧、相邻控件的融合和波纹模型，六个片元着色器由 Qt Shader Tools 编译为 `.qsb`。应用链接静态模块后即可 `import LiquidGlass`。

## 试用 Demo

![在调校页拖动玻璃并调节光学参数](docs/screenshots/optics-zh.png)

- 在**首页**拖动滑块进入组件目录，也可以用顶部导航直接切换页面。键盘聚焦滑块后按 End 即可确认。
- 在**组件**页直接操作 22 个示例，或点卡片下方的名称进入详情。按 Ctrl+K 可按中英文名称搜索，按回车打开首个结果，Alt+左方向键返回并保留筛选和滚动位置。
- 在**调校**页拖动玻璃卡片，对比边缘、径向和倒角折射。可以暂停背景、调节五项参数，或复制当前 `GlassCard` 代码到已有背景的场景。
- 右上角可切换中英文、深浅主题和动画节奏，也能开启减弱动效。可查看[组件目录](docs/screenshots/components-zh.png)和[深色模式](docs/screenshots/optics-dark.png)。

## 核心特性

- **原生 C++ 物理与流体融合引擎（`GlassEngine`、`GlassViewController`、`GlassControlController`）**
  - 弹簧运动时定时器间隔为 8 毫秒，静止后停止。祖先节点滚动或变换时，背景采样坐标会跟随更新。
  - 支持最多 4 个相邻 `GlassButton`、`GlassActionButton` 与 `GlassButtonGroup` 控件之间的 **SDF 平滑并集（Smooth-Union）融合桥接**。
  - 非对称拖拽拉伸、橡皮筋阻尼、果冻悬停弹性、Clear/Tinted 材质切换以及跟随光标与按压方向的镜面高光。
- **跨平台 Qt RHI 着色器流水线（`qt6_add_shaders`）**
  - 6 个 `#version 440` 片段着色器（`glass_lens.frag`、`glass_control.frag`、`glass_gather.frag`、`glass_wave_blur.frag`、`glass_wave_main.frag`、`glass_carousel_bend.frag`），预编译打包为 `qrc:/qt/qml/LiquidGlass/shaders/*.frag.qsb`。
- **上下文背景自动继承（`GlassBackdropScope` 与 `Glass.*` 附加属性）**
  - 只需将界面放入 `GlassBackdropScope { backgroundData: [ ... ] }`，或在任意祖先节点设置 `Glass.backdrop`、`Glass.surfaceColor`、`Glass.cohesionGroup`、`Glass.tempo`，子树即可自动继承。

---

## 原项目来源与致谢

本项目移植自开源项目 **[bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)**（MIT 协议，Copyright © 2026 Bilal Abdullah Gürşen）。

原版的参考项目与 Demo 内嵌字体的授权信息见 [`NOTICE`](NOTICE)。

- **Distortion Waves（全屏波纹转场）** — [Jakub Antalik / Libraries.dev](https://github.com/Jakubantalik/Libraries.dev) (MIT)
- **Light、Pull 与 Menu 弹簧参数拟合** — [Glass-HQ / liquid-glass](https://github.com/Glass-HQ/liquid-glass) (MIT)
- **SDF 平滑并集（Smooth-Union）融合** — [iyinchao / liquid-glass-studio](https://github.com/iyinchao/liquid-glass-studio) (MIT)
- **斜边光学（Bezel Optics）与深色染色调校** — [0kzh / glisse](https://github.com/0kzh/glisse) (MIT)

---

## 环境要求

- **Qt 6.8+**（已在 **Qt 6.12.1 MSVC 2022 x64** 实测通过），需包含组件：
  - `Core`、`Gui`、`Qml`、`Quick`、`QuickControls2`、`QuickEffects`、`QuickShapes`、`Svg`、`ShaderTools`
  - `Test`（仅在 `LIQUID_GLASS_BUILD_TESTS=ON` 时需要）
- **CMake 3.22+** 与支持 C++17 的编译器（MSVC 2022/2026、Clang 或 GCC）

---

## CMake 集成

应用链接 `LiquidGlass::LiquidGlass` 即可使用静态 QML 模块与着色器。通过 `add_subdirectory` 集成时，默认只构建组件库。

### 通过 `add_subdirectory` 集成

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

### 通过 `FetchContent` 集成

```cmake
include(FetchContent)
set(LIQUID_GLASS_BUILD_DEMO OFF CACHE BOOL "" FORCE)
set(LIQUID_GLASS_BUILD_TESTS OFF CACHE BOOL "" FORCE)

FetchContent_Declare(
    liquid_glass_qml
    GIT_REPOSITORY https://github.com/Hachimi2333/liquid-glass-qml.git
    GIT_TAG        main
)
FetchContent_MakeAvailable(liquid_glass_qml)

target_link_libraries(my_app PRIVATE LiquidGlass::LiquidGlass)
```

### 最小 C++ 入口示例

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

### 最小 QML 使用示例

```qml
import QtQuick
import QtQuick.Controls.Basic
import LiquidGlass

ApplicationWindow {
    width: 720
    height: 480
    visible: true

    GlassBackdropScope {
        anchors.fill: parent

        // 放入 backgroundData 中的任意动态内容都会被内部玻璃组件实时折射
        backgroundData: [
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#ff758c" }
                    GradientStop { position: 0.5; color: "#3291FF" }
                    GradientStop { position: 1.0; color: "#42e695" }
                }
            }
        ]

        GlassCard {
            anchors.centerIn: parent
            width: 380
            height: 156
            tint: 0.4
            padding: 24

            Column {
                anchors.centerIn: parent
                spacing: 14
                Text {
                    text: "Hello Liquid Glass"
                    color: GlassTheme.textColor
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }
                Row {
                    spacing: 12
                    GlassButton { text: "清透按钮" }
                    GlassButton {
                        text: "染色按钮"
                        material: "tinted"
                        tintColor: "#3291FF"
                    }
                    GlassSwitch { label: ""; checked: true; anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
    }
}
```

把可折射的内容放进 `backgroundData`，把玻璃放在同一个 `GlassBackdropScope` 的前景中。这样多个控件可以共享背景纹理。静态背景可设置 `GlassBackdropScope.live: false`，内容改变后调用 `scheduleBackdropUpdate()`。直接指定 `backdrop` 时可传普通 `Item` 或 `ShaderEffectSource`，请避免让背景源包含玻璃本身。

玻璃效果需要支持着色器的 Qt Quick 渲染后端。这里的 Windows 验证覆盖了 Qt 6.12.1 下的 Direct3D 11、Direct3D 12、OpenGL 和 Vulkan。Qt Quick 软件渲染模式无法显示这些着色器效果。

---

## 组件一览（22 个交互组件与核心原语）

### 核心引擎与底层原语

| QML / C++ 类型 | 功能说明 |
|---|---|
| `GlassTheme` | 全局单例主题令牌（`darkMode`、`tempo`、`reducedMotion`、`luminance`、`contrastTone`） |
| `GlassEngine` | 全局 ~120 Hz 弹簧调度器、窗口指针追踪与邻接融合解算器 |
| `Glass`（附加属性） | 上下文继承 `Glass.backdrop`、`Glass.backdropItem`、`Glass.surfaceColor`、`Glass.tempo`、`Glass.cohesionGroup` |
| `GlassBackdropScope` | 便捷背景容器，自动将 `backgroundData` 绑定至共享 GPU `ShaderEffectSource` |
| `GlassLayer` | 核心折射玻璃层，由 `GlassViewController` + `glass_lens.frag.qsb` 驱动 |
| `GlassLens` | 平滑滑动放大透镜，用于分段控制器与选择器 |
| `GlassPopup` | 支持 `stretch` / `morph` / `grow` 打开方式与粘性颈部拉伸的弹出浮层 |
| `GlassCounter`、`GlassSwap`、`GlassReveal` | 3D 圆柱滚动计数器、逐字交替动画与胶囊延展显隐文本 |
| `GlassGatherOverlay`、`GlassSweepOverlay` | 全局页面聚拢微缩畸变层与五色 OkLab 全屏波纹转场渲染层 |

### 全部 22 个交互组件

| 动作 | 组件名称 | 功能说明 |
|---|---|---|
| Press | `GlassButton` | 支持 Clear/Tinted 材质、悬停膨胀、拖拽跟随及邻居融合的玻璃按钮 |
| Merge | `GlassActionButton` | 异步操作按钮，进入处理中或成功状态时右侧液滴平滑融入主体 |
| Travel | `GlassTabs` | 横向/纵向分段控制器，支持点击与拖曳平滑移动放大透镜 |
| Flow | `GlassBadge` | 曲率玻璃边缘之下连续滚动与色散模糊的跑马灯徽章 |
| Drag | `GlassSlideToConfirm` | 滑动确认控件，支持尾部颜色填充与到达边缘膨胀 |
| Hold | `GlassCard` | 边缘径向折弯实时背景的磨砂液态玻璃卡片 |
| Share | `GlassButtonGroup` | 多按钮分组工具栏（含 `Item`、`Separator`、`Text`），共享无缝融合透镜 |
| Slide | `GlassRangeSlider` | 按住滑块膨胀为清透放大透镜的滑动条（支持配合 `GlassCounter`） |
| Flip | `GlassSwitch` | 开关控件，旋钮跨越轨道时瞬态转为通透折射玻璃 |
| Tick | `GlassCheckbox` | 清透玻璃帽盖下弹性绘制对勾的复选框 |
| Stretch | `GlassSelect` | 从触发框伴随粘性拉伸颈部弹出的下拉选择器 |
| Open | `GlassDropdownMenu` | 支持粘性拉伸或居中/边缘就地变形的动作菜单 |
| Unfold | `GlassPopover` | 直接从触发按钮原地展开的小型磨砂玻璃浮层 |
| Grow | `GlassMenu` | 带分组、分隔线、复选、单选及子菜单的操作菜单 |
| Rise | `GlassDialog` | 模态与警示弹窗（Alert 模式禁止点击外部关闭），伴随背景变暗等待 |
| Arrive | `GlassToaster` | 支持堆叠展开、左滑关闭与页面聚拢波纹的悬浮通知 |
| Find | `GlassSearch` | 支持分类液滴、匹配排序、Tab 或右方向键补全的本地搜索框 |
| Type | `GlassInput` & `GlassInputError` | 带分离式清除液滴与左右抖动错误提示条的玻璃输入框 |
| Expand | `GlassAccordion` | 支持胶囊卡片展开与弹跳分离瓦片两种形态的折叠面板 |
| Spin | `GlassDateReel` | 3D 圆柱惯性滚轮日期与时间选择器 |
| Browse | `GlassCarousel` | 边缘具备厚玻璃弯曲折射的轮播组件，支持自动播放与指示点 |
| Turn | `GlassSweep` | 五色光谱折射波纹与星火粒子的全屏主题/状态转场调度器 |

---

## 构建 Demo 与运行自动化测试

### Windows (MSVC + Ninja)

在启用 MSVC x64 工具链的 PowerShell 中运行以下命令。预设使用 `$env:USERPROFILE/Dev/Qt/6.12.1/msvc2022_64`，也可以像下面这样指定自己的 Qt 路径。

如果中文 MSVC 的编译日志中出现大量“注意: 包含文件”或乱码，Ninja 可能没有记录头文件依赖。可先在当前终端运行 `chcp.com 65001`，再用新的构建目录配置项目。CMake 3.24 及以上也可给首次配置命令加上 `--fresh` 重新检测编译器。

```powershell
cmake --preset windows-msvc-relwithdebinfo -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build --preset windows-msvc-relwithdebinfo --parallel
ctest --test-dir build/msvc-relwithdebinfo --output-on-failure
.\build\msvc-relwithdebinfo\LiquidGlassDemo.exe
```

使用动态 Qt 构建时，Windows 构建会用 `windeployqt` 准备 Demo 和测试程序的运行依赖。要生成可单独复制的目录，请执行

```powershell
cmake --install build/msvc-relwithdebinfo --prefix build/standalone
.\build\standalone\bin\LiquidGlassDemo.exe
```

复制时保留整个 `standalone` 文件夹，其中包括 Qt 动态库、QML 模块、插件和许可文件。测试会创建真实窗口，需在图形桌面下运行。

### Linux / macOS

按本机工具链修改 Qt 路径。macOS 构建生成应用包，可使用 `open build/release/LiquidGlassDemo.app` 启动。

```bash
cmake -S . -B build/release -G Ninja -DCMAKE_PREFIX_PATH="$HOME/Qt/6.8.0/gcc_64" -DCMAKE_BUILD_TYPE=Release
cmake --build build/release --parallel
cmake --build build/release --target all_qmllint
ctest --test-dir build/release --output-on-failure
./build/release/LiquidGlassDemo
```

`LiquidGlassTests` 覆盖弹簧、融合和组件加载。`LiquidGlassInteractions` 检查实际窗口像素、拖动、键盘焦点、列表与弹层、滚轮和转场。启用 Demo 后还会在两种窗口尺寸下加载所有示例。

---

## 目录结构

```text
liquid-glass-qml/
├── CMakeLists.txt              # 根 CMake 构建配置
├── CMakePresets.json           # MSVC / Ninja 预设配置
├── LICENSE                     # MIT 开源协议
├── NOTICE                      # 原项目及各上游组件署名声明
├── README.md                   # 英文文档（默认）
├── README.zh-CN.md             # 简体中文文档
├── src/liquidglass/
│   ├── CMakeLists.txt          # LiquidGlass 静态 QML 模块与 qt6_add_shaders
│   ├── cpp/                    # C++ 物理引擎、波纹模型与控制器
│   ├── qml/                    # 35 个 QML 原语与组件
│   └── shaders/                # 6 个 Vulkan 风格 #version 440 片元着色器
├── demo/
│   ├── main.cpp
│   ├── assets/                 # 原版标志的 QML 适配图
│   ├── fonts/                  # Cal Sans、Geist 及字体授权
│   └── qml/                    # 首页、组件目录、详情页和调校页
└── tests/
    ├── QuickScene.h            # 真实窗口与像素取样工具
    ├── tst_liquidglass.cpp     # 物理与组件加载测试
    └── tst_interactions.cpp    # 渲染、交互与 Demo 回归测试
```

## 开源协议

本项目基于 **MIT License** 开源，详细信息请查阅 [`LICENSE`](LICENSE) 与 [`NOTICE`](NOTICE)。内嵌的 Cal Sans 和 Geist 字体使用 SIL Open Font License 1.1。
