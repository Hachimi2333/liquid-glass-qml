# Copyright (c) 2026 Hachimi2333 — MIT License

qt_add_executable(tst_liquidglass
    tst_liquidglass.cpp
)

set_target_properties(tst_liquidglass PROPERTIES
    AUTOMOC ON
)

target_link_libraries(tst_liquidglass PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Test
    LiquidGlass::LiquidGlass
)

add_test(NAME LiquidGlassTests COMMAND tst_liquidglass)

qt_add_executable(tst_interactions tst_interactions.cpp)
target_link_libraries(tst_interactions PRIVATE Qt6::Test LiquidGlass::LiquidGlass)
if(MSVC)
    # Incremental linking can leave an invalid COFF symbol table (LNK1235)
    # when both the test source and the generated QML cache change.
    target_link_options(tst_interactions PRIVATE "$<$<CONFIG:RelWithDebInfo>:/INCREMENTAL:NO>")
endif()
if(TARGET LiquidGlassDemoUi)
    target_link_libraries(tst_interactions PRIVATE LiquidGlassDemoUi)
    target_compile_definitions(tst_interactions PRIVATE LIQUID_GLASS_WITH_DEMO)
endif()
add_test(NAME LiquidGlassInteractions COMMAND tst_interactions)

# Both suites create real windows, so keep keyboard and pointer ownership deterministic.
set_tests_properties(LiquidGlassTests LiquidGlassInteractions PROPERTIES RESOURCE_LOCK qt_quick_window)

if(WIN32)
    set_tests_properties(LiquidGlassTests LiquidGlassInteractions PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Core>;QT_PLUGIN_PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Core>/../plugins;QML_IMPORT_PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Core>/../qml"
    )
endif()
