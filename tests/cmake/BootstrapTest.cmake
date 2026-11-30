cmake_minimum_required(VERSION 3.25)

set(source "${MULTI_CAMERA_TEST_ROOT}/source with spaces")
set(build "${MULTI_CAMERA_TEST_ROOT}/build with spaces")
file(REMOVE_RECURSE "${MULTI_CAMERA_TEST_ROOT}")
file(MAKE_DIRECTORY "${source}/src/API")
file(WRITE "${source}/src/API/QGCCorePlugin.h" "")
file(WRITE "${source}/CMakeLists.txt"
    "cmake_minimum_required(VERSION 3.25)\nproject(Attachment NONE)\n"
    "file(WRITE \"\${CMAKE_BINARY_DIR}/configured.txt\" "
    "\"\${CMAKE_BUILD_TYPE}|\${QGC_BUILD_TESTING}|\${QGC_CUSTOM_DIR}|\${CUSTOM_SENTINEL}\")\n")

function(run_bootstrap expected)
    execute_process(COMMAND "${CMAKE_COMMAND}"
        "-DMULTI_CAMERA_QGC_SOURCE_DIR=${source}"
        "-DMULTI_CAMERA_BUILD_DIR=${build}"
        "-DMULTI_CAMERA_CMAKE_ARGS=-DCUSTOM_SENTINEL=preserved"
        ${ARGN}
        -P "${MULTI_CAMERA_PLUGIN}/CMakeLists.txt"
        RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error)
    if(expected STREQUAL success AND NOT result STREQUAL "0")
        message(FATAL_ERROR "Bootstrap failed: ${output}\n${error}")
    elseif(expected STREQUAL failure AND result STREQUAL "0")
        message(FATAL_ERROR "Bootstrap unexpectedly accepted conflicting content")
    endif()
endfunction()

find_program(ninja NAMES ninja ninja-build)
if(ninja)
    run_bootstrap(success -DCMAKE_GENERATOR=Ninja)
else()
    run_bootstrap(success)
endif()
file(READ "${build}/configured.txt" configured)
if(NOT configured STREQUAL "Release|OFF|custom-multi-camera|preserved")
    message(FATAL_ERROR "Unexpected defaults: ${configured}")
endif()
# A second configuration must retain the build's chosen generator.
run_bootstrap(success -DCMAKE_BUILD_TYPE=Debug -DQGC_BUILD_TESTING=ON)
file(READ "${build}/configured.txt" configured)
if(NOT configured STREQUAL "Debug|ON|custom-multi-camera|preserved")
    message(FATAL_ERROR "Explicit options were lost: ${configured}")
endif()

set(link "${source}/custom-multi-camera")
file(REAL_PATH "${link}" attached)
file(REAL_PATH "${MULTI_CAMERA_PLUGIN}" expected)
if(NOT attached STREQUAL expected)
    message(FATAL_ERROR "Plugin link points to ${attached}")
endif()
file(REMOVE "${link}")
file(CREATE_LINK "${MULTI_CAMERA_TEST_ROOT}/missing-plugin" "${link}" SYMBOLIC)
run_bootstrap(failure)
if(NOT IS_SYMLINK "${link}")
    message(FATAL_ERROR "A conflicting link was overwritten")
endif()
file(REMOVE "${link}")
file(MAKE_DIRECTORY "${link}")
file(WRITE "${link}/sentinel.txt" "preserved")
run_bootstrap(failure)
file(READ "${link}/sentinel.txt" sentinel)
if(NOT sentinel STREQUAL "preserved")
    message(FATAL_ERROR "Existing custom build content was overwritten")
endif()
file(REMOVE_RECURSE "${link}")
file(WRITE "${link}" "preserved file")
run_bootstrap(failure)
file(READ "${link}" sentinel)
if(NOT sentinel STREQUAL "preserved file")
    message(FATAL_ERROR "An existing file was overwritten")
endif()
file(REMOVE "${source}/src/API/QGCCorePlugin.h")
run_bootstrap(failure)
