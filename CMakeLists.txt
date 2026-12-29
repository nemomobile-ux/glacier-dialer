cmake_minimum_required(VERSION 3.13.0)

project(glacier-dialer
        VERSION 0.3.0
	DESCRIPTION "The Glacier dialer")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX /usr)

option(QML_DEBUG "Don't pack QML into binary for debug and develop" OFF)

include(FeatureSummary)
include(GNUInstallDirs)

set(QT_MIN_VERSION "6.0.0")
find_package(Qt6 COMPONENTS Gui Qml Quick DBus LinguistTools REQUIRED)
find_package(Glacier 1.2.14 COMPONENTS App REQUIRED)

find_package(PkgConfig REQUIRED)
pkg_check_modules(QOFONO qofono-qt6 REQUIRED IMPORTED_TARGET)

add_subdirectory(src)

option(BUILD_SETTINGS_PLUGIN "Build the Phone page of glacier-settings" ON)
if(BUILD_SETTINGS_PLUGIN)
    add_subdirectory(settingsplugin)
endif()

option(BUILD_TESTS "Build the tests" OFF)
if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# Translations
qt6_create_translation(QM_FILES ${CMAKE_SOURCE_DIR}
    translations/glacier-dialer_en.ts
    translations/glacier-dialer_ru.ts)

file(GLOB TS_FILES translations/*.ts)
qt6_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-dialer translations)

install(FILES voicecall-ui-prestart.service
        DESTINATION ${CMAKE_INSTALL_PREFIX}/lib/systemd/user/)

install(FILES glacier-dialer.service
        DESTINATION ${CMAKE_INSTALL_PREFIX}/lib/systemd/user/)

install(FILES com.jolla.voicecall.ui.service com.nokia.telephony.callhistory.service org.glacier.voicecall.ui.service
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/dbus-1/services)

install(FILES ${QM_FILES}
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-dialer/translations)

install(FILES glacier-dialer.desktop
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)

install(FILES images/glacier-dialer.png
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-dialer/images)

# The icons of the call log: the theme image provider finds them in hicolor and paints them in the text color
install(FILES images/phone-in.svg
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/scalable/status
        RENAME glacier-dialer-phone-in.svg)
install(FILES images/phone-out.svg
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/scalable/status
        RENAME glacier-dialer-phone-out.svg)
install(FILES images/phone-missed.svg
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/scalable/status
        RENAME glacier-dialer-phone-missed.svg)
