cmake_minimum_required(VERSION 3.22)

project(LiquidGlassQml VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

option(LIQUID_GLASS_BUILD_DEMO "Build the LiquidGlass showcase demo application" ${PROJECT_IS_TOP_LEVEL})
option(LIQUID_GLASS_BUILD_TESTS "Build the automated C++ and QML test suite" ${PROJECT_IS_TOP_LEVEL})

find_package(Qt6 6.8 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    QuickEffects
    QuickShapes
    Svg
    ShaderTools
)

qt_standard_project_setup(REQUIRES 6.8)

add_subdirectory(src/liquidglass)

if(LIQUID_GLASS_BUILD_DEMO)
    add_subdirectory(demo)
endif()

if(LIQUID_GLASS_BUILD_TESTS)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Test)
    enable_testing()
    add_subdirectory(tests)
endif()

# Windows loads both linked DLLs and QML style plug-ins. Prepare the shared
# build-tree runtime once, before any of the executables can be run. Scanning
# the common Qt Quick dependency avoids races between concurrent post-builds.
if(WIN32 AND TARGET Qt6::windeployqt AND NOT CMAKE_CROSSCOMPILING
        AND (LIQUID_GLASS_BUILD_DEMO OR LIQUID_GLASS_BUILD_TESTS))
    get_target_property(qt_core_type Qt6::Core TYPE)
    if(qt_core_type STREQUAL "SHARED_LIBRARY")
        set(qml_roots --qmldir "${CMAKE_CURRENT_SOURCE_DIR}/src/liquidglass/qml")
        set(runtime_targets)
        if(LIQUID_GLASS_BUILD_DEMO)
            list(APPEND qml_roots --qmldir "${CMAKE_CURRENT_SOURCE_DIR}/demo/qml")
            list(APPEND runtime_targets LiquidGlassDemo)
        endif()
        if(LIQUID_GLASS_BUILD_TESTS)
            list(APPEND qml_roots --test)
            list(APPEND runtime_targets tst_liquidglass tst_interactions)
        endif()
        list(GET runtime_targets 0 primary_target)
        set(runtime_stamp "${CMAKE_CURRENT_BINARY_DIR}/qt-runtime-$<CONFIG>.stamp")
        add_custom_command(OUTPUT "${runtime_stamp}"
            COMMAND Qt6::windeployqt --no-compiler-runtime --no-translations
                --no-opengl-sw --no-system-d3d-compiler --no-patchqt --verbose 0
                --dir "$<TARGET_FILE_DIR:${primary_target}>" ${qml_roots}
                "$<TARGET_FILE:Qt6::QuickControls2>"
            COMMAND "${CMAKE_COMMAND}" -E touch "${runtime_stamp}"
            DEPENDS Qt6::windeployqt Qt6::QuickControls2
                    "${CMAKE_CURRENT_SOURCE_DIR}/CMakeLists.txt"
            COMMENT "Deploying the Qt Quick runtime for the demo and tests"
            VERBATIM
        )
        add_custom_target(LiquidGlassRuntime DEPENDS "${runtime_stamp}")
        foreach(target IN LISTS runtime_targets)
            add_dependencies(${target} LiquidGlassRuntime)
        endforeach()
    endif()
endif()
