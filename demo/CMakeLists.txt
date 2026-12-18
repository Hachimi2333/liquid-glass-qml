# Copyright (c) 2026 Hachimi2333 — MIT License

# The executable and the interaction tests load the same compiled QML module.
qt_add_library(LiquidGlassDemoUi STATIC)

set_source_files_properties(qml/Showcase.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(LiquidGlassDemoUi
    PLUGIN_TARGET LiquidGlassDemoUi
    URI LiquidGlassDemo
    VERSION 1.0
    IMPORT_PATH "${CMAKE_CURRENT_BINARY_DIR}/../src/liquidglass"
    OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/LiquidGlassDemo"
    QML_FILES
        qml/Main.qml
        qml/Showcase.qml
        qml/Type.qml
        qml/Glyph.qml
        qml/ChromeButton.qml
        qml/Header.qml
        qml/Home.qml
        qml/Catalog.qml
        qml/Detail.qml
        qml/Example.qml
        qml/ColorBands.qml
        qml/Widgets.qml
        qml/PressGrid.qml
        qml/OpticsPlayground.qml
    RESOURCES
        assets/wordmark.svg
        fonts/CalSans.ttf
        fonts/CalSans-OFL.txt
        fonts/Geist.ttf
        fonts/Geist-OFL.txt
)

target_compile_definitions(LiquidGlassDemoUi PRIVATE QT_STATICPLUGIN)
target_link_libraries(LiquidGlassDemoUi PUBLIC LiquidGlass::LiquidGlass)

qt_add_executable(LiquidGlassDemo main.cpp)
target_link_libraries(LiquidGlassDemo PRIVATE LiquidGlassDemoUi)
set_target_properties(LiquidGlassDemo PROPERTIES
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE TRUE
)

include(GNUInstallDirs)
install(TARGETS LiquidGlassDemo
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(FILES
    ../LICENSE ../NOTICE fonts/CalSans-OFL.txt fonts/Geist-OFL.txt
    DESTINATION ${CMAKE_INSTALL_DATADIR}/LiquidGlassDemo/licenses
)
qt_generate_deploy_qml_app_script(
    TARGET LiquidGlassDemo
    OUTPUT_SCRIPT demo_deploy_script
    NO_TRANSLATIONS
    NO_UNSUPPORTED_PLATFORM_ERROR
)
install(SCRIPT ${demo_deploy_script})
