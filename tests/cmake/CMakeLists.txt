cmake_minimum_required(VERSION 3.25)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(MultiCameraCMakeTests LANGUAGES NONE)
    include(CTest)
endif()

get_filename_component(plugin "${CMAKE_CURRENT_LIST_DIR}/../.." REALPATH)
foreach(name IN ITEMS Bootstrap Compatibility)
    add_test(NAME MultiCameraCMake${name}Test COMMAND "${CMAKE_COMMAND}"
        "-DMULTI_CAMERA_PLUGIN=${plugin}"
        "-DMULTI_CAMERA_TEST_ROOT=${CMAKE_CURRENT_BINARY_DIR}/${name}"
        -P "${CMAKE_CURRENT_LIST_DIR}/${name}Test.cmake")
    set_tests_properties(MultiCameraCMake${name}Test PROPERTIES LABELS Unit TIMEOUT 60)
endforeach()

if(MULTI_CAMERA_QGC_SOURCE_DIR)
    add_test(NAME MultiCameraCMakeSettingsTest COMMAND "${CMAKE_COMMAND}"
        "-DMULTI_CAMERA_PLUGIN=${plugin}"
        "-DMULTI_CAMERA_QGC_SOURCE=${MULTI_CAMERA_QGC_SOURCE_DIR}"
        "-DMULTI_CAMERA_TEST_ROOT=${CMAKE_CURRENT_BINARY_DIR}/Settings"
        "-DMULTI_CAMERA_TEST_QT_PREFIX=${CMAKE_PREFIX_PATH}"
        -P "${CMAKE_CURRENT_LIST_DIR}/SettingsTest.cmake")
    set_tests_properties(MultiCameraCMakeSettingsTest PROPERTIES LABELS Unit TIMEOUT 60)
    add_test(NAME MultiCameraCMakeIntegrationTest COMMAND "${CMAKE_COMMAND}"
        "-DMULTI_CAMERA_PLUGIN=${plugin}"
        "-DMULTI_CAMERA_QGC_SOURCE=${MULTI_CAMERA_QGC_SOURCE_DIR}"
        "-DMULTI_CAMERA_TEST_ROOT=${CMAKE_CURRENT_BINARY_DIR}/Integration"
        "-DMULTI_CAMERA_TEST_QT_PREFIX=${CMAKE_PREFIX_PATH}"
        -P "${CMAKE_CURRENT_LIST_DIR}/IntegrationTest.cmake")
    set_tests_properties(MultiCameraCMakeIntegrationTest PROPERTIES LABELS Unit TIMEOUT 60)
endif()
