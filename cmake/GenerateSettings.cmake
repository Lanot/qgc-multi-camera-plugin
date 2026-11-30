cmake_minimum_required(VERSION 3.25)

foreach(name IN ITEMS MULTI_CAMERA_PLUGIN MULTI_CAMERA_QGC_SOURCE MULTI_CAMERA_SETTINGS_STAGING
        MULTI_CAMERA_SETTINGS_OUTPUT MULTI_CAMERA_PYTHON)
    if(NOT DEFINED ${name} OR "${${name}}" STREQUAL "")
        message(FATAL_ERROR "MultiCamera: missing ${name} for settings generation")
    endif()
endforeach()

# Recreate these owned inputs so removed upstream definitions cannot survive a rebuild.
file(REMOVE_RECURSE "${MULTI_CAMERA_SETTINGS_STAGING}")
file(MAKE_DIRECTORY "${MULTI_CAMERA_SETTINGS_STAGING}/src/AppSettings" "${MULTI_CAMERA_SETTINGS_OUTPUT}")
file(COPY "${MULTI_CAMERA_QGC_SOURCE}/src/AppSettings/pages"
    DESTINATION "${MULTI_CAMERA_SETTINGS_STAGING}/src/AppSettings")
file(COPY "${MULTI_CAMERA_QGC_SOURCE}/src/Settings"
    DESTINATION "${MULTI_CAMERA_SETTINGS_STAGING}/src")
foreach(name IN ITEMS SettingsPages.json Video.SettingsUI.json)
    configure_file("${MULTI_CAMERA_PLUGIN}/res/json/${name}"
        "${MULTI_CAMERA_SETTINGS_STAGING}/src/AppSettings/pages/${name}" COPYONLY)
endforeach()
configure_file("${MULTI_CAMERA_PLUGIN}/res/json/MultiCameraVideo.SettingsGroup.json"
    "${MULTI_CAMERA_SETTINGS_STAGING}/src/Settings/Video.SettingsGroup.json" COPYONLY)

execute_process(
    COMMAND "${CMAKE_COMMAND}" -E env
        "PYTHONPATH=${MULTI_CAMERA_QGC_SOURCE}" PYTHONDONTWRITEBYTECODE=1
        "${MULTI_CAMERA_PYTHON}" -m tools.generators.settings_qml.generate_pages
        --output-dir "${MULTI_CAMERA_SETTINGS_OUTPUT}"
    WORKING_DIRECTORY "${MULTI_CAMERA_SETTINGS_STAGING}"
    RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error)
if(NOT result STREQUAL "0")
    message(FATAL_ERROR "MultiCamera: settings generation failed (${result}):\n${output}\n${error}")
endif()

# The overlay is outside the upstream module's directory and needs an explicit import.
set(video "${MULTI_CAMERA_SETTINGS_OUTPUT}/VideoSettings.qml")
file(READ "${video}" qml)
string(REPLACE "import QGroundControl\n"
    "import QGroundControl\nimport QGroundControl.AppSettings\n" qml "${qml}")
file(WRITE "${video}" "${qml}")
file(TOUCH "${MULTI_CAMERA_SETTINGS_OUTPUT}/settings.stamp")
