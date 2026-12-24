cmake_minimum_required(VERSION 3.20 FATAL_ERROR)

project(applet_window_appmenu VERSION 0.9.2 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(AUTHOR "Michail Vourlakos")
set(EMAIL "mvourlakos@gmail.com")
set(MAINTAINER "George Smith")
set(MAINTAINER_EMAIL "georgy.smith.rus@gmail.com")

set(QT_MIN_VERSION "6.5.0")
set(KF6_MIN_VERSION "6.0.0")

find_package(ECM ${KF6_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH} ${ECM_KDE_MODULE_DIR})

include(ECMQtDeclareLoggingCategory)
include(ECMQmlModule)
include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings)

find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Core Gui Widgets Quick Qml DBus)
find_package(KF6 ${KF6_MIN_VERSION} REQUIRED COMPONENTS CoreAddons Config ColorScheme Package)
find_package(Plasma 6.0 REQUIRED)
find_package(KDecoration3 REQUIRED)

message(STATUS "Qt6 VERSION : ${Qt6_VERSION}")
message(STATUS "KF6 VERSION : ${KF6_VERSION}")
message(STATUS "Plasma VERSION : ${Plasma_VERSION}")

add_subdirectory(lib)
add_subdirectory(plugin)
plasma_install_package(package org.kde.windowappmenu)
