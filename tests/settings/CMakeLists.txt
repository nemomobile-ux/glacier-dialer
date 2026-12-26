# The "Phone" page of glacier-settings with a fake oFono (qmltestrunner, Nemo.Controls)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)
add_test(NAME qml_phone_settings COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/fake
    -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_phonesettings.qml)
set_tests_properties(qml_phone_settings PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
