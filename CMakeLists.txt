cmake_minimum_required(VERSION 3.25)

if(CMAKE_SCRIPT_MODE_FILE)
    include("${CMAKE_CURRENT_LIST_DIR}/cmake/Bootstrap.cmake")
    multi_camera_bootstrap()
    return()
endif()

if(NOT QGC_CUSTOM_BUILD)
    message(FATAL_ERROR "Use QGC_CUSTOM_DIR or run this file with cmake -P; see README.md")
endif()

set(_multi_camera_root "${CMAKE_CURRENT_SOURCE_DIR}")
include("${_multi_camera_root}/cmake/Inject.cmake")
multi_camera_check_compatibility()
include("${_multi_camera_root}/cmake/Settings.cmake")
multi_camera_add_settings("${_multi_camera_root}" "${CMAKE_SOURCE_DIR}")

set(CUSTOM_SOURCES
    "${_multi_camera_root}/src/MultiCameraPlugin.cc"
    "${_multi_camera_root}/src/MultiCameraPlugin.h"
    CACHE INTERNAL "Multi-camera plugin sources" FORCE
)
set(CUSTOM_INCLUDE_DIRECTORIES "${_multi_camera_root}/src"
    CACHE INTERNAL "Multi-camera plugin headers" FORCE)
set(CUSTOM_DEFINITIONS
    QGC_CUSTOM_BUILD
    CUSTOMHEADER="MultiCameraPlugin.h"
    CUSTOMCLASS=MultiCameraPlugin
    CACHE INTERNAL "Multi-camera core plugin" FORCE
)
set(CUSTOM_LIBRARIES "" CACHE INTERNAL "Multi-camera libraries" FORCE)
set(CUSTOM_QT_COMPONENTS "" CACHE INTERNAL "Multi-camera Qt components" FORCE)

list(APPEND QGC_RESOURCES "${_multi_camera_root}/multi-camera.qrc")
set(QGC_RESOURCES "${QGC_RESOURCES}" PARENT_SCOPE)

if(QGC_BUILD_TESTING)
    set(MULTI_CAMERA_QGC_SOURCE_DIR "${CMAKE_SOURCE_DIR}")
    set_property(GLOBAL PROPERTY MULTI_CAMERA_CMAKE_TEST_DIR "${CMAKE_CURRENT_BINARY_DIR}/cmake-tests")
    add_subdirectory(tests/cmake cmake-tests)
endif()

set_property(GLOBAL PROPERTY MULTI_CAMERA_ROOT "${_multi_camera_root}")
# The executable and test framework do not exist until the rest of QGC has configured.
cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL multi_camera_inject)
