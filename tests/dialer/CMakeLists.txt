# The dial pad with a fake oFono and a fake address book (qmltestrunner, Nemo.Controls and the theme)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)
add_test(NAME qml_dialer COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/fake
    -import ${CMAKE_CURRENT_SOURCE_DIR}/../contactmatches/fake -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_dialer.qml)
set_tests_properties(qml_dialer PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
