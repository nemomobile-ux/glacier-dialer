# The dialer runs on its own session bus without service activation, in a new home folder
find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(prestart_test prestart_test.cpp)
target_compile_definitions(prestart_test PRIVATE DIALER="$<TARGET_FILE:glacier-dialer>"
    STEPS="${CMAKE_CURRENT_SOURCE_DIR}/close-window.steps")
target_link_libraries(prestart_test Qt6::DBus Qt6::Test)
add_test(NAME prestart COMMAND dbus-run-session
    --config-file=${CMAKE_SOURCE_DIR}/tests/ut_messagesinterface/session-bus.conf -- $<TARGET_FILE:prestart_test>)
# A failed QTRY waits twice its timeout more, beyond the 300 s of Qt Test
set_tests_properties(prestart PROPERTIES TIMEOUT 900 ENVIRONMENT
    "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;QTEST_FUNCTION_TIMEOUT=600000")
