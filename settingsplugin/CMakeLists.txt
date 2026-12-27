# The "Phone" page of glacier-settings
set(PLUGIN phone)

find_path(GLACIER_SETTINGS_INCLUDE_DIR glaciersettingsplugin.h PATH_SUFFIXES glacier-settings REQUIRED)
find_library(GLACIER_SETTINGS_LIBRARY glaciersettings REQUIRED)

add_library(${PLUGIN}settings MODULE ${PLUGIN}settingsplugin.cpp ${PLUGIN}settingsplugin.h)
target_compile_definitions(${PLUGIN}settings PRIVATE QT_PLUGIN)
target_include_directories(${PLUGIN}settings PRIVATE ${GLACIER_SETTINGS_INCLUDE_DIR})
target_link_libraries(${PLUGIN}settings
    Qt6::Qml
    Qt6::DBus
    PkgConfig::QOFONO
    ${GLACIER_SETTINGS_LIBRARY})

install(TARGETS ${PLUGIN}settings
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}/glacier-settings)
install(FILES ${PLUGIN}.qml SimCallSettings.qml
    DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-settings/plugins/${PLUGIN})
