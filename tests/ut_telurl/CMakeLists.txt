find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(ut_telurl ut_telurl.cpp ${CMAKE_SOURCE_DIR}/src/telurl.cpp)
target_include_directories(ut_telurl PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_link_libraries(ut_telurl Qt6::Core Qt6::Test)
add_test(NAME ut_telurl COMMAND ut_telurl)
