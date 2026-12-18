# Copyright (c) 2026 Hachimi2333 — MIT License

qt_add_library(LiquidGlass STATIC)
add_library(LiquidGlass::LiquidGlass ALIAS LiquidGlass)

qt_add_qml_module(LiquidGlass
    URI LiquidGlass
    VERSION 1.0
    PLUGIN_TARGET LiquidGlass
    OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/LiquidGlass"
    SOURCES
        cpp/GlassConstants.h
        cpp/GlassSpring.h
        cpp/GlassSpring.cpp
        cpp/GlassTheme.h
        cpp/GlassTheme.cpp
        cpp/GlassBackdrop.h
        cpp/GlassBackdrop.cpp
        cpp/GlassEngine.h
        cpp/GlassEngine.cpp
        cpp/GlassViewController.h
        cpp/GlassViewController.cpp
        cpp/GlassControlController.h
        cpp/GlassControlController.cpp
        cpp/GlassWaveModel.h
        cpp/GlassWaveModel.cpp
        cpp/GlassDotParticlesItem.h
        cpp/GlassDotParticlesItem.cpp
    QML_FILES
        qml/GlassBackdropScope.qml
        qml/GlassLayer.qml
        qml/GlassSwap.qml
        qml/GlassReveal.qml
        qml/GlassLens.qml
        qml/GlassCounter.qml
        qml/GlassPopup.qml
        qml/GlassGatherOverlay.qml
        qml/GlassSweepOverlay.qml
        qml/GlassButton.qml
        qml/GlassActionButton.qml
        qml/GlassTabs.qml
        qml/GlassBadge.qml
        qml/GlassSlideToConfirm.qml
        qml/GlassCard.qml
        qml/GlassButtonGroup.qml
        qml/GlassButtonGroupItem.qml
        qml/GlassButtonGroupSeparator.qml
        qml/GlassButtonGroupText.qml
        qml/GlassRangeSlider.qml
        qml/GlassSwitch.qml
        qml/GlassCheckbox.qml
        qml/GlassSelect.qml
        qml/GlassDropdownMenu.qml
        qml/GlassPopover.qml
        qml/GlassMenu.qml
        qml/GlassSearch.qml
        qml/GlassInput.qml
        qml/GlassInputError.qml
        qml/GlassDialog.qml
        qml/GlassAccordion.qml
        qml/GlassToaster.qml
        qml/GlassDateReel.qml
        qml/GlassCarousel.qml
        qml/GlassSweep.qml
)

qt6_add_shaders(LiquidGlass "liquidglass_shaders"
    BATCHABLE
    PRECOMPILE
    OPTIMIZED
    PREFIX
        "/qt/qml/LiquidGlass"
    FILES
        shaders/glass_lens.frag
        shaders/glass_control.frag
        shaders/glass_gather.frag
        shaders/glass_wave_blur.frag
        shaders/glass_wave_main.frag
        shaders/glass_carousel_bend.frag
)

target_compile_definitions(LiquidGlass PRIVATE
    QT_STATICPLUGIN
)

target_include_directories(LiquidGlass
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/cpp
)

target_link_libraries(LiquidGlass
    PUBLIC
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickEffects
        Qt6::QuickShapes
        Qt6::Svg
)
