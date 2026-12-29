# The contacts that match the number on the dial pad, with a fake address book (qmltestrunner, Nemo.Controls)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)
add_test(NAME qml_contact_matches COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/fake
    -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_contactmatches.qml)
set_tests_properties(qml_contact_matches PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
