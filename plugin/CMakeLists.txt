add_subdirectory(libdbusmenuqt)

ecm_add_qml_module(appmenuplugin
    URI "org.kde.private.windowAppMenu"
    VERSION 1.0
    GENERATE_PLUGIN_SOURCE
    DEPENDENCIES QtCore QtQml
)

target_sources(appmenuplugin PRIVATE
    appmenumodel.cpp
    appmenumodel.h
    commontools.cpp
    commontools.h
    schemecolors.cpp
    schemecolors.h
    schemesmodel.cpp
    schemesmodel.h
)

target_link_libraries(appmenuplugin PRIVATE
                      Qt6::Core
                      Qt6::Widgets
                      Qt6::Quick
                      Qt6::Qml
                      Qt6::DBus
                      KF6::CoreAddons
                      KF6::ConfigCore
                      dbusmenuqt)

ecm_finalize_qml_module(appmenuplugin)
