cmake_minimum_required(VERSION 3.25)

file(REMOVE_RECURSE "${MULTI_CAMERA_TEST_ROOT}")
set(source "${MULTI_CAMERA_TEST_ROOT}/source")
file(MAKE_DIRECTORY "${source}")
foreach(name IN ITEMS src tools)
    file(CREATE_LINK "${MULTI_CAMERA_QGC_SOURCE}/${name}" "${source}/${name}" SYMBOLIC RESULT result)
    if(NOT result STREQUAL "0")
        message(FATAL_ERROR "Cannot expose upstream inputs for integration fixture: ${result}")
    endif()
endforeach()
configure_file("${CMAKE_CURRENT_LIST_DIR}/IntegrationFixture.cmake.in" "${source}/CMakeLists.txt" @ONLY)
foreach(testing IN ITEMS OFF ON)
    execute_process(COMMAND "${CMAKE_COMMAND}" -S "${source}" -B "${MULTI_CAMERA_TEST_ROOT}/build-${testing}"
        "-DCMAKE_PREFIX_PATH=${MULTI_CAMERA_TEST_QT_PREFIX}"
        -DCMAKE_BUILD_TYPE=Debug "-DQGC_BUILD_TESTING=${testing}"
        RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error)
    if(NOT result STREQUAL "0")
        message(FATAL_ERROR "Integration configuration failed with testing ${testing}:\n${output}\n${error}")
    endif()
endforeach()
