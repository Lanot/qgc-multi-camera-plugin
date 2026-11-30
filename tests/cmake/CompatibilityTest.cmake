cmake_minimum_required(VERSION 3.25)

set(source "${MULTI_CAMERA_TEST_ROOT}/source")
set(manifest "${MULTI_CAMERA_TEST_ROOT}/manifest")
file(REMOVE_RECURSE "${MULTI_CAMERA_TEST_ROOT}")
file(MAKE_DIRECTORY "${source}" "${manifest}")
string(SHA256 upstream "upstream\n")
string(SHA256 fork "fork\n")
file(WRITE "${manifest}/compatibility.json"
    "{\"files\":{\"native.cc\":{\"upstream_sha256\":\"${upstream}\","
    "\"fork_sha256\":\"${fork}\"}}}")
file(WRITE "${source}/CMakeLists.txt"
    "cmake_minimum_required(VERSION 3.25)\nproject(Compatibility NONE)\n"
    "set(_multi_camera_root \"${manifest}\")\n"
    "include(\"${MULTI_CAMERA_PLUGIN}/cmake/Inject.cmake\")\n"
    "multi_camera_check_compatibility()\n")
foreach(contents IN ITEMS "upstream\n" "fork\n" "unreviewed changes\n")
    file(WRITE "${source}/native.cc" "${contents}")
    execute_process(COMMAND "${CMAKE_COMMAND}" -S "${source}" -B "${MULTI_CAMERA_TEST_ROOT}/build"
        RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error)
    if(contents STREQUAL "unreviewed changes\n")
        if(result STREQUAL "0" OR NOT error MATCHES "unsupported or locally modified native.cc")
            message(FATAL_ERROR "Unknown source content was accepted: ${output}\n${error}")
        endif()
    elseif(NOT result STREQUAL "0")
        message(FATAL_ERROR "Known content was rejected: ${output}\n${error}")
    endif()
    file(READ "${source}/native.cc" actual)
    if(NOT actual STREQUAL contents)
        message(FATAL_ERROR "Compatibility validation modified the source")
    endif()
endforeach()
