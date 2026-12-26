# Scripted UI test: libglacierapp runs the steps of glacier-dialer.steps in the app and saves the screenshots in
# build/screenshots, where the CI picks them up. The app runs in a new home folder with its own address book and call
# history, so the data of the user stays untouched. contacts.vcf: invented people of nemomobile-ux/nemo-data.
# Without a system bus no call or USSD code reaches ofono.
find_package(Glacier 1.2.13 COMPONENTS App REQUIRED)

set(HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
set(HOME_ENVIRONMENT HOME=${HOME} XDG_DATA_HOME=${HOME}/.local/share XDG_CONFIG_HOME=${HOME}/.config
    XDG_CACHE_HOME=${HOME}/.cache)

add_test(NAME ui_steps_home COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/prepare-home.sh ${HOME})
set_tests_properties(ui_steps_home PROPERTIES
    FIXTURES_SETUP ui_steps_home
    ENVIRONMENT "${HOME_ENVIRONMENT}")

add_test(NAME ui_steps COMMAND glacier-dialer)
set_tests_properties(ui_steps PROPERTIES
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-dialer.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;${HOME_ENVIRONMENT}")

add_test(NAME ui_steps_tel_url COMMAND glacier-dialer tel:+420%20777-123-456)
set_tests_properties(ui_steps_tel_url PROPERTIES
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-dialer-tel-url.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;${HOME_ENVIRONMENT}")
