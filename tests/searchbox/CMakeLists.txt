# The search box of the contacts page draws its theme icons in the text color (qmltestrunner, Nemo.Controls)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)
add_test(NAME qml_search_box COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_searchbox.qml)
set_tests_properties(qml_search_box PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
