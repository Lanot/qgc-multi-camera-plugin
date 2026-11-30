cmake_minimum_required(VERSION 3.25)

if(NOT QGC_CUSTOM_BUILD)
    message(FATAL_ERROR "Inject this directory through QGC_CUSTOM_DIR; see README.md")
endif()

set(_multi_camera_root "${CMAKE_CURRENT_SOURCE_DIR}")
include("${_multi_camera_root}/cmake/Inject.cmake")
multi_camera_check_compatibility()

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

set_property(GLOBAL PROPERTY MULTI_CAMERA_ROOT "${_multi_camera_root}")
# The executable and test framework do not exist until the rest of QGC has configured.
cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL multi_camera_inject)
