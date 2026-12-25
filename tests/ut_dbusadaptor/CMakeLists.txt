# The test gets its own session bus without service activation
find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(ut_dbusadaptor ut_dbusadaptor.cpp ${CMAKE_SOURCE_DIR}/src/dbusadaptor.cpp)
target_include_directories(ut_dbusadaptor PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(ut_dbusadaptor Qt6::DBus Qt6::Quick Qt6::Test)
add_test(NAME ut_dbusadaptor COMMAND dbus-run-session
    --config-file=${CMAKE_SOURCE_DIR}/tests/ut_messagesinterface/session-bus.conf -- $<TARGET_FILE:ut_dbusadaptor>)
set_tests_properties(ut_dbusadaptor PROPERTIES ENVIRONMENT QT_QPA_PLATFORM=offscreen)
