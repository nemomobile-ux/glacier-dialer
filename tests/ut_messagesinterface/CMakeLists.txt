# The test gets its own session bus without service activation, so the real glacier-messages never starts
find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(ut_messagesinterface ut_messagesinterface.cpp)
target_compile_definitions(ut_messagesinterface PRIVATE QML_DIR="${CMAKE_SOURCE_DIR}/src/qml")
target_link_libraries(ut_messagesinterface Qt6::DBus Qt6::Qml Qt6::Test)
add_test(NAME ut_messagesinterface COMMAND dbus-run-session
    --config-file=${CMAKE_CURRENT_SOURCE_DIR}/session-bus.conf -- $<TARGET_FILE:ut_messagesinterface>)
