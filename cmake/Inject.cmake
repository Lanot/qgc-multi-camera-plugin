include_guard(GLOBAL)

function(multi_camera_check_compatibility)
    file(READ "${_multi_camera_root}/compatibility.json" manifest)
    string(JSON count LENGTH "${manifest}" files)
    math(EXPR last "${count} - 1")
    foreach(index RANGE ${last})
        string(JSON path MEMBER "${manifest}" files ${index})
        if(NOT EXISTS "${CMAKE_SOURCE_DIR}/${path}")
            message(FATAL_ERROR "MultiCamera: missing QGC file ${path}")
        endif()
        file(SHA256 "${CMAKE_SOURCE_DIR}/${path}" actual)
        string(JSON upstream GET "${manifest}" files "${path}" upstream_sha256)
        string(JSON fork GET "${manifest}" files "${path}" fork_sha256)
        if(NOT actual STREQUAL upstream AND NOT actual STREQUAL fork)
            message(FATAL_ERROR
                "MultiCamera: unsupported or locally modified ${path}. "
                "Port the overlay to this QGC revision before updating compatibility.json.")
        endif()
        set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/${path}")
    endforeach()
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
        "${_multi_camera_root}/compatibility.json")
endfunction()

function(multi_camera_replace_source target original replacement)
    get_target_property(sources ${target} SOURCES)
    list(FIND sources "${original}" index)
    if(index EQUAL -1)
        message(FATAL_ERROR "MultiCamera: cannot replace unregistered source ${original}")
    endif()
    list(REMOVE_AT sources ${index})
    set_property(TARGET ${target} PROPERTY SOURCES "${sources}")
    target_sources(${target} PRIVATE "${replacement}")
endfunction()

function(multi_camera_inject)
    get_property(plugin GLOBAL PROPERTY MULTI_CAMERA_ROOT)
    foreach(path IN ITEMS
            src/Settings/VideoSettings.h src/Settings/VideoSettings.cc
            src/VideoManager/VideoManager.h src/VideoManager/VideoManager.cc)
        get_filename_component(name "${path}" NAME)
        multi_camera_replace_source(${CMAKE_PROJECT_NAME}
            "${CMAKE_SOURCE_DIR}/${path}" "${plugin}/src/${name}")
    endforeach()

    # A quoted include prefers its source's directory over -I. Compile a build-tree copy
    # of this one sibling so it also sees the replacement VideoSettings header.
    set(shadow "${CMAKE_BINARY_DIR}/multi-camera-native")
    file(MAKE_DIRECTORY "${shadow}")
    configure_file("${CMAKE_SOURCE_DIR}/src/Settings/SettingsManager.cc"
        "${shadow}/SettingsManager.cc" COPYONLY)
    multi_camera_replace_source(${CMAKE_PROJECT_NAME}
        "${CMAKE_SOURCE_DIR}/src/Settings/SettingsManager.cc" "${shadow}/SettingsManager.cc")
    target_include_directories(${CMAKE_PROJECT_NAME} BEFORE PRIVATE "${plugin}/src")
    multi_camera_add_settings_resources(${CMAKE_PROJECT_NAME})

    if(QGC_BUILD_TESTING)
        include(QGCTest)
        target_sources(${CMAKE_PROJECT_NAME} PRIVATE
            "${plugin}/tests/MultiCameraSettingsTest.cc"
            "${plugin}/tests/MultiCameraSettingsTest.h"
            "${plugin}/tests/MultiCameraViewsTest.cc"
            "${plugin}/tests/MultiCameraViewsTest.h"
        )
        target_include_directories(${CMAKE_PROJECT_NAME} PRIVATE "${plugin}/tests")
        add_qgc_test(MultiCameraSettingsTest LABELS Unit)
        add_qgc_test(MultiCameraViewsTest LABELS Integration TIMEOUT 180)
    endif()
    message(STATUS "MultiCamera: injected external video backend and QML overlays")
endfunction()
