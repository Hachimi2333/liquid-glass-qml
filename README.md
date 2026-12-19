<div align="center">

# Liquid Glass QML

**Native C++ & Qt 6 Quick (`import LiquidGlass`) port of [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)**

[![Qt 6.8+](https://img.shields.io/badge/Qt-6.8%2B-41CD52?logo=qt&logoColor=white)](https://www.qt.io/)
[![C++17](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus&logoColor=white)](#cmake-integration)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**English** | [简体中文](README.zh-CN.md)

</div>

---

**Liquid Glass QML** brings the optics and interactions of [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass) to Qt Quick. C++ handles springs, cohesion between neighboring surfaces, and the wave model. Qt Shader Tools compiles six fragment shaders into `.qsb` resources. Link the static module and use `import LiquidGlass`.

## Try the demo

![Tuning a glass card against moving bands of color](docs/screenshots/optics-en.png)

- **Home** opens with a draggable slider. Slide it to the end, press End while it has focus, or use the top navigation.
- **Components** has 22 interactive examples. Select a caption to open its detail view. Press Ctrl+K to search by English or Chinese name, Enter to open the first match, and Alt+Left to go back with the filter and scroll position intact.
- **Tune** lets you drag the glass across a moving backdrop, pause it, compare edge, radial and bezel refraction, adjust five parameters, and copy the current `GlassCard` snippet into a scene with a backdrop.
- The header switches between English and Chinese, light and dark themes, and motion settings. Preview the [catalog](docs/screenshots/components-en.png) and [dark theme](docs/screenshots/optics-dark.png).

## Features

- **Native C++ Physics & Cohesion Engine (`GlassEngine`, `GlassViewController`, `GlassControlController`)**
  - The spring timer runs at an 8 ms interval while active. It stops once the springs settle. Ancestor transforms and scrolling still update the background mapping.
  - Real-time SDF **smooth-union cohesion** (`GlassEngine::solveCohesion`) across up to 4 neighboring `GlassButton`, `GlassActionButton`, and `GlassButtonGroup` surfaces.
  - Asymmetric drag pull, rubber-band deformation, hover jelly stretch, clear/tinted material switching, and cursor/press specular highlights.
- **Cross-Backend Qt RHI Shaders (`qt6_add_shaders`)**
  - Precompiled Vulkan-style GLSL `#version 440` fragment shaders (`glass_lens.frag`, `glass_control.frag`, `glass_gather.frag`, `glass_wave_blur.frag`, `glass_wave_main.frag`, `glass_carousel_bend.frag`) deployed via `qrc:/qt/qml/LiquidGlass/shaders/*.frag.qsb`.
- **Contextual Backdrop Inheritance (`GlassBackdropScope` & `Glass.*`)**
  - Drop UI inside `GlassBackdropScope { backgroundData: [ ... ] }` or attach `Glass.backdrop` / `Glass.surfaceColor` / `Glass.cohesionGroup` / `Glass.tempo` on any ancestor `Item`.

---

## Upstream Attribution & Acknowledgments

This project is a C++ / QML port of **[bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)** (MIT License, Copyright © 2026 Bilal Abdullah Gürşen).

See [`NOTICE`](NOTICE) for upstream credits and the licenses of the embedded demo fonts.

- **Distortion Waves** — [Jakub Antalik / Libraries.dev](https://github.com/Jakubantalik/Libraries.dev) (MIT)
- **Light, Pull & Menu Spring Physics** — [Glass-HQ / liquid-glass](https://github.com/Glass-HQ/liquid-glass) (MIT)
- **SDF Smooth-Union Cohesion** — [iyinchao / liquid-glass-studio](https://github.com/iyinchao/liquid-glass-studio) (MIT)
- **Bezel Optics & Dark Tints** — [0kzh / glisse](https://github.com/0kzh/glisse) (MIT)

---

## Requirements

- **Qt 6.8+** (tested on **Qt 6.12.1 MSVC 2022 x64**) with components:
  - `Core`, `Gui`, `Qml`, `Quick`, `QuickControls2`, `QuickEffects`, `QuickShapes`, `Svg`, `ShaderTools`
  - `Test` (only required when `LIQUID_GLASS_BUILD_TESTS=ON`)
- **CMake 3.22+** and a C++17 compiler (MSVC 2022/2026, Clang, or GCC)

---

## CMake Integration

Link `LiquidGlass::LiquidGlass` to use the static QML module and shaders. As a subdirectory, the project builds only the library by default.

### Using `add_subdirectory`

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

### Using `FetchContent`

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

### Minimal C++ Entry Point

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

### Minimal QML Usage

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

        // Any live content in backgroundData is refracted by child Glass components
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
                    GlassButton { text: "Clear Action" }
                    GlassButton {
                        text: "Primary"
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

Put the content to refract in `backgroundData` and place glass controls in the foreground of the same `GlassBackdropScope`. The controls share a single background texture. For a static background, set `live: false` on the scope and call `scheduleBackdropUpdate()` after changes. An explicit `backdrop` can also be an ordinary `Item` or a `ShaderEffectSource`. Keep the lens outside its own source subtree.

The glass requires a shader-capable Qt Quick backend. Rendering tests on Windows with Qt 6.12.1 cover Direct3D 11, Direct3D 12, OpenGL and Vulkan. The Qt Quick software adaptation cannot render these shaders.

---

## Component Catalog (22 Components + Core Primitives)

### Core Engine & Building Blocks

| QML / C++ Type | Role |
|---|---|
| `GlassTheme` | Singleton theme tokens (`darkMode`, `tempo`, `reducedMotion`, `luminance`, `contrastTone`) |
| `GlassEngine` | Global ~120 Hz spring scheduler, window pointer tracker, and cohesion solver |
| `Glass` (attached) | Contextual `Glass.backdrop`, `Glass.backdropItem`, `Glass.surfaceColor`, `Glass.tempo`, `Glass.cohesionGroup` |
| `GlassBackdropScope` | Convenience container pairing `backgroundData` with a live `ShaderEffectSource` |
| `GlassLayer` | Core refracting lens surface driven by `GlassViewController` + `glass_lens.frag.qsb` |
| `GlassLens` | Smoothly traveling magnifying pill lens for segmented tabs & selectors |
| `GlassPopup` | Morph / Stretch / Grow popup surface with stretchy neck & outside-click dismissal |
| `GlassCounter`, `GlassSwap`, `GlassReveal` | 3D rolling digit drum, letter-by-letter swap, and kinetic pill reveal |
| `GlassGatherOverlay`, `GlassSweepOverlay` | Page lean/gather pinch & 5-color OkLab distortion wave post-process overlays |

### Interactive Components

| Verb | QML Component | Description |
|---|---|---|
| Press | `GlassButton` | Clear or tinted glass button with swell, pull, and neighbor melting |
| Merge | `GlassActionButton` | Async button whose droplet merges cleanly during pending/success states |
| Travel | `GlassTabs` | Horizontal or vertical segmented control with draggable magnifying lens |
| Flow | `GlassBadge` | Curved marquee badge bending typography under edge optics |
| Drag | `GlassSlideToConfirm` | Slide-to-confirm control with trailing fill and membrane bulge |
| Hold | `GlassCard` | Frosted card container with radial bezel light refraction |
| Share | `GlassButtonGroup` | Grouped toolbar actions (`Item`, `Separator`, `Text`) sharing one lens |
| Slide | `GlassRangeSlider` | Slider whose thumb opens into a clear lens + `GlassCounter` |
| Flip | `GlassSwitch` | Toggle switch whose knob liquefies while crossing the track |
| Tick | `GlassCheckbox` | Animated checkmark under a suspended clear glass cap |
| Stretch | `GlassSelect` | Option selector stretching outward on a cohesive liquid neck |
| Open | `GlassDropdownMenu` | Action menu supporting `stretch`, `center` morph, or `edge` morph |
| Unfold | `GlassPopover` | Contextual frosted surface unfolding directly from its trigger |
| Grow | `GlassMenu` | Menu with groups, separators, checkboxes, radio items and a submenu |
| Rise | `GlassDialog` | Modal / alert dialog over a dimmed backdrop |
| Arrive | `GlassToaster` | Stackable swipe-to-dismiss notifications with page-gather ripple arrival |
| Find | `GlassSearch` | Local search with ranked results, layer filters and Tab or Right completion |
| Type | `GlassInput` & `GlassInputError` | Text field with separating clear droplet and shake error pill |
| Expand | `GlassAccordion` | Pills & bouncy parting tiles with per-item blur transitions |
| Spin | `GlassDateReel` | 3D cylindrical date/time drum wheels with wheel/drag inertia |
| Browse | `GlassCarousel` | Edge-bending slide carousel with auto-play and indicators |
| Turn | `GlassSweep` | Full-viewport OkLab distortion-wave theme/state transition helper |

---

## Building the Demo & Running Tests

### Windows (MSVC + Ninja)

Use a PowerShell session with the MSVC x64 developer environment. The preset defaults to `$env:USERPROFILE/Dev/Qt/6.12.1/msvc2022_64`. Override the path for your Qt installation as shown below.

If a localized MSVC build prints every included header or displays garbled names, Ninja may miss header dependencies. Run `chcp.com 65001` in that terminal before configuring in a new build directory. With CMake 3.24 or later, you can also add `--fresh` to the configure command to repeat compiler detection.

```powershell
cmake --preset windows-msvc-relwithdebinfo -DCMAKE_PREFIX_PATH="C:/Qt/6.12.1/msvc2022_64"
cmake --build --preset windows-msvc-relwithdebinfo --parallel
ctest --test-dir build/msvc-relwithdebinfo --output-on-failure
.\build\msvc-relwithdebinfo\LiquidGlassDemo.exe
```

For shared Qt on Windows, the build uses `windeployqt` to stage the runtime for the demo and tests. To create a separate folder for distribution, run

```powershell
cmake --install build/msvc-relwithdebinfo --prefix build/standalone
.\build\standalone\bin\LiquidGlassDemo.exe
```

Keep the entire `standalone` folder together. It includes the Qt libraries, QML modules, plugins and license files. Run the tests in a graphical desktop session because they create real windows.

### Linux / macOS

Set the Qt prefix for your local kit. On macOS use `open build/release/LiquidGlassDemo.app` to launch the application bundle.

```bash
cmake -S . -B build/release -G Ninja -DCMAKE_PREFIX_PATH="$HOME/Qt/6.8.0/gcc_64" -DCMAKE_BUILD_TYPE=Release
cmake --build build/release --parallel
cmake --build build/release --target all_qmllint
ctest --test-dir build/release --output-on-failure
./build/release/LiquidGlassDemo
```

`LiquidGlassTests` checks the springs, cohesion and component loading. `LiquidGlassInteractions` verifies rendered pixels, drag gestures, keyboard focus, menus, scrolling, wheels and transitions. With the demo enabled it also exercises all previews at two window sizes.

---

## Project Structure

```text
liquid-glass-qml/
├── CMakeLists.txt              # Root CMake configuration
├── CMakePresets.json           # MSVC / Ninja configure & build presets
├── LICENSE                     # MIT License
├── NOTICE                      # Upstream attributions
├── README.md                   # English documentation (default)
├── README.zh-CN.md             # Simplified Chinese documentation
├── src/liquidglass/
│   ├── CMakeLists.txt          # LiquidGlass static QML module + qt6_add_shaders
│   ├── cpp/                    # C++ physics engine, wave model, controllers
│   ├── qml/                    # 35 QML primitives & components
│   └── shaders/                # 6 Vulkan-style #version 440 fragment shaders
├── demo/
│   ├── main.cpp
│   ├── assets/                 # Adapted upstream wordmark
│   ├── fonts/                  # Cal Sans, Geist and their licenses
│   └── qml/                    # Home, catalog, detail and tuning pages
└── tests/
    ├── QuickScene.h            # Real windows and pixel sampling
    ├── tst_liquidglass.cpp     # Physics and component loading
    └── tst_interactions.cpp    # Rendering, interactions and demo navigation
```

## License

Licensed under the **MIT License** — see [`LICENSE`](LICENSE) and [`NOTICE`](NOTICE) for details. The embedded Cal Sans and Geist fonts use the SIL Open Font License 1.1.
