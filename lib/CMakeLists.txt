kcoreaddons_add_plugin(org.kde.windowappmenu
    SOURCES
        appmenuapplet.cpp
        appmenuapplet.h
        decorationpalette.cpp
        decorationpalette.h
    INSTALL_NAMESPACE "plasma/applets"
)

target_link_libraries(org.kde.windowappmenu
                      Qt6::Widgets
                      Qt6::Quick
                      Qt6::DBus
                      Plasma::Plasma
                      KF6::CoreAddons
                      KF6::ConfigCore
                      KF6::ColorScheme
                      KDecoration3::KDecoration)
