include_guard(GLOBAL)

function(multi_camera_add_settings plugin qgc_source)
    if(NOT TARGET Python3::Interpreter)
        find_package(Python3 REQUIRED COMPONENTS Interpreter)
    endif()
    set(generated "${CMAKE_CURRENT_BINARY_DIR}/multi-camera-settings/generated")
    set(staging "${CMAKE_CURRENT_BINARY_DIR}/multi-camera-settings/inputs")
    file(MAKE_DIRECTORY "${generated}")
    file(GLOB page_inputs CONFIGURE_DEPENDS "${qgc_source}/src/AppSettings/pages/*.json")
    file(GLOB metadata_inputs CONFIGURE_DEPENDS "${qgc_source}/src/Settings/*.SettingsGroup.json")
    file(GLOB_RECURSE generator_inputs CONFIGURE_DEPENDS
        "${qgc_source}/tools/generators/*.py"
        "${qgc_source}/tools/generators/*.j2")
    set(outputs "${generated}/VideoSettings.qml" "${generated}/SettingsPagesModel.qml")
    set(stamp "${generated}/settings.stamp")
    add_custom_command(
        OUTPUT ${outputs} "${stamp}"
        COMMAND "${CMAKE_COMMAND}"
            "-DMULTI_CAMERA_PLUGIN=${plugin}"
            "-DMULTI_CAMERA_QGC_SOURCE=${qgc_source}"
            "-DMULTI_CAMERA_SETTINGS_STAGING=${staging}"
            "-DMULTI_CAMERA_SETTINGS_OUTPUT=${generated}"
            "-DMULTI_CAMERA_PYTHON=$<TARGET_FILE:Python3::Interpreter>"
            -P "${plugin}/cmake/GenerateSettings.cmake"
        DEPENDS ${page_inputs} ${metadata_inputs} ${generator_inputs}
            "${plugin}/res/json/SettingsPages.json"
            "${plugin}/res/json/Video.SettingsUI.json"
            "${plugin}/res/json/MultiCameraVideo.SettingsGroup.json"
            "${plugin}/cmake/GenerateSettings.cmake"
        COMMENT "Generating multi-camera settings QML"
        VERBATIM
    )
    add_custom_target(GenerateMultiCameraSettingsQml DEPENDS ${outputs} "${stamp}")
    set_source_files_properties(${outputs} PROPERTIES GENERATED TRUE)
    set_property(GLOBAL PROPERTY MULTI_CAMERA_SETTINGS_OUTPUTS "${outputs}")
endfunction()

function(multi_camera_add_settings_resources target)
    get_property(outputs GLOBAL PROPERTY MULTI_CAMERA_SETTINGS_OUTPUTS)
    add_dependencies(${target} GenerateMultiCameraSettingsQml)
    foreach(output IN LISTS outputs)
        get_filename_component(name "${output}" NAME)
        set_source_files_properties("${output}" PROPERTIES
            GENERATED TRUE
            QT_RESOURCE_ALIAS "QGroundControl/AppSettings/${name}")
    endforeach()
    qt_add_resources(${target} multi_camera_settings
        PREFIX "/MultiCamera/qml"
        FILES ${outputs})
endfunction()
