import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.AppSettings
import QGroundControl.FactControls
import QGroundControl.Controls

SettingsPage {
    objectName: "settingsPage_Video"
    property real _stringFieldWidth: ScreenTools.defaultFontPixelWidth * 30
    property var videoSource: QGroundControl.settingsManager.videoSettings.videoSource.rawValue
    property var autoStreamConfig: QGroundControl.videoManager.autoStreamConfigured
    property bool sourceDisabled: videoSource === QGroundControl.settingsManager.videoSettings.disabledVideoSource
    property var isStreamSource: QGroundControl.videoManager.isStreamSource
    property var rtpLatencyVisible: !QGroundControl.settingsManager.videoSettings.lowLatencyMode.rawValue
    property var videoSource2: QGroundControl.settingsManager.videoSettings.videoSource2.rawValue
    property var videoSource3: QGroundControl.settingsManager.videoSettings.videoSource3.rawValue
    property var videoSource4: QGroundControl.settingsManager.videoSettings.videoSource4.rawValue
    property bool anySourceEnabled: !sourceDisabled || (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 2 && videoSource2 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource) || (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 3 && videoSource3 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource) || (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 4 && videoSource4 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource)
    property bool streamSettingsVisible: isStreamSource || QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue > 1

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoSettings"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Settings")
        visible: (sectionFilter === -1 || sectionFilter === 0) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.userVisible || QGroundControl.settingsManager.videoSettings.cameraDisplayMode.userVisible || QGroundControl.settingsManager.videoSettings.transparentVideoBackground.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.numberOfCameras.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.numberOfCameras
                objectName: "settingsTextField_numberOfCameras"
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.numberOfCameras.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.cameraDisplayMode.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.cameraDisplayMode
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.cameraDisplayMode.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.transparentVideoBackground.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_transparentVideoBackground"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.transparentVideoBackground
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.transparentVideoBackground.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoSource1"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Source #1")
        headingDescription: autoStreamConfig ? qsTr("Mavlink camera stream is automatically configured") : ""
        visible: (sectionFilter === -1 || sectionFilter === 1) && (QGroundControl.settingsManager.videoSettings.videoSource.userVisible)
        enabled: !autoStreamConfig

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.videoSource.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.videoSource
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.videoSource.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoConnection1"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Connection #1")
        visible: (sectionFilter === -1 || sectionFilter === 2) && (!sourceDisabled && !autoStreamConfig) && (QGroundControl.settingsManager.videoSettings.rtspUrl.userVisible || QGroundControl.settingsManager.videoSettings.tcpUrl.userVisible || QGroundControl.settingsManager.videoSettings.udpUrl.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource === QGroundControl.settingsManager.videoSettings.rtspVideoSource) && QGroundControl.settingsManager.videoSettings.rtspUrl.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.rtspUrl
                objectName: "settingsTextField_rtspUrl"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtspUrl.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource === QGroundControl.settingsManager.videoSettings.tcpVideoSource) && QGroundControl.settingsManager.videoSettings.tcpUrl.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.tcpUrl
                objectName: "settingsTextField_tcpUrl"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.tcpUrl.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource === QGroundControl.settingsManager.videoSettings.udp264VideoSource || videoSource === QGroundControl.settingsManager.videoSettings.udp265VideoSource || videoSource === QGroundControl.settingsManager.videoSettings.mpegtsVideoSource) && QGroundControl.settingsManager.videoSettings.udpUrl.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.udpUrl
                objectName: "settingsTextField_udpUrl"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.udpUrl.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoSource2"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Source #2")
        visible: (sectionFilter === -1 || sectionFilter === 3) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 2) && (QGroundControl.settingsManager.videoSettings.videoSource2.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.videoSource2.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.videoSource2
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.videoSource2.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoConnection2"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Connection #2")
        visible: (sectionFilter === -1 || sectionFilter === 4) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 2 && videoSource2 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource) && (QGroundControl.settingsManager.videoSettings.rtspUrl2.userVisible || QGroundControl.settingsManager.videoSettings.tcpUrl2.userVisible || QGroundControl.settingsManager.videoSettings.udpUrl2.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource2 === QGroundControl.settingsManager.videoSettings.rtspVideoSource) && QGroundControl.settingsManager.videoSettings.rtspUrl2.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.rtspUrl2
                objectName: "settingsTextField_rtspUrl2"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtspUrl2.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource2 === QGroundControl.settingsManager.videoSettings.tcpVideoSource) && QGroundControl.settingsManager.videoSettings.tcpUrl2.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.tcpUrl2
                objectName: "settingsTextField_tcpUrl2"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.tcpUrl2.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource2 === QGroundControl.settingsManager.videoSettings.udp264VideoSource || videoSource2 === QGroundControl.settingsManager.videoSettings.udp265VideoSource || videoSource2 === QGroundControl.settingsManager.videoSettings.mpegtsVideoSource) && QGroundControl.settingsManager.videoSettings.udpUrl2.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.udpUrl2
                objectName: "settingsTextField_udpUrl2"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.udpUrl2.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoSource3"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Source #3")
        visible: (sectionFilter === -1 || sectionFilter === 5) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 3) && (QGroundControl.settingsManager.videoSettings.videoSource3.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.videoSource3.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.videoSource3
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.videoSource3.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoConnection3"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Connection #3")
        visible: (sectionFilter === -1 || sectionFilter === 6) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 3 && videoSource3 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource) && (QGroundControl.settingsManager.videoSettings.rtspUrl3.userVisible || QGroundControl.settingsManager.videoSettings.tcpUrl3.userVisible || QGroundControl.settingsManager.videoSettings.udpUrl3.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource3 === QGroundControl.settingsManager.videoSettings.rtspVideoSource) && QGroundControl.settingsManager.videoSettings.rtspUrl3.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.rtspUrl3
                objectName: "settingsTextField_rtspUrl3"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtspUrl3.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource3 === QGroundControl.settingsManager.videoSettings.tcpVideoSource) && QGroundControl.settingsManager.videoSettings.tcpUrl3.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.tcpUrl3
                objectName: "settingsTextField_tcpUrl3"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.tcpUrl3.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource3 === QGroundControl.settingsManager.videoSettings.udp264VideoSource || videoSource3 === QGroundControl.settingsManager.videoSettings.udp265VideoSource || videoSource3 === QGroundControl.settingsManager.videoSettings.mpegtsVideoSource) && QGroundControl.settingsManager.videoSettings.udpUrl3.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.udpUrl3
                objectName: "settingsTextField_udpUrl3"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.udpUrl3.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoSource4"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Source #4")
        visible: (sectionFilter === -1 || sectionFilter === 7) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 4) && (QGroundControl.settingsManager.videoSettings.videoSource4.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.videoSource4.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.videoSource4
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.videoSource4.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_VideoConnection4"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Video Connection #4")
        visible: (sectionFilter === -1 || sectionFilter === 8) && (QGroundControl.settingsManager.videoSettings.numberOfCameras.rawValue >= 4 && videoSource4 !== QGroundControl.settingsManager.videoSettings.disabledVideoSource) && (QGroundControl.settingsManager.videoSettings.rtspUrl4.userVisible || QGroundControl.settingsManager.videoSettings.tcpUrl4.userVisible || QGroundControl.settingsManager.videoSettings.udpUrl4.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource4 === QGroundControl.settingsManager.videoSettings.rtspVideoSource) && QGroundControl.settingsManager.videoSettings.rtspUrl4.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.rtspUrl4
                objectName: "settingsTextField_rtspUrl4"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtspUrl4.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource4 === QGroundControl.settingsManager.videoSettings.tcpVideoSource) && QGroundControl.settingsManager.videoSettings.tcpUrl4.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.tcpUrl4
                objectName: "settingsTextField_tcpUrl4"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.tcpUrl4.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (videoSource4 === QGroundControl.settingsManager.videoSettings.udp264VideoSource || videoSource4 === QGroundControl.settingsManager.videoSettings.udp265VideoSource || videoSource4 === QGroundControl.settingsManager.videoSettings.mpegtsVideoSource) && QGroundControl.settingsManager.videoSettings.udpUrl4.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.udpUrl4
                objectName: "settingsTextField_udpUrl4"
                textFieldPreferredWidth: _stringFieldWidth
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.udpUrl4.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_Settings"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Settings")
        visible: (sectionFilter === -1 || sectionFilter === 9) && (anySourceEnabled) && (QGroundControl.settingsManager.videoSettings.aspectRatio.userVisible || QGroundControl.settingsManager.videoSettings.disableWhenDisarmed.userVisible || QGroundControl.settingsManager.videoSettings.lowLatencyMode.userVisible || QGroundControl.settingsManager.videoSettings.rtpJitterLatencyMs.userVisible || QGroundControl.settingsManager.videoSettings.rtspAutoReconnect.userVisible || QGroundControl.settingsManager.videoSettings.forceCpuVideoPath.userVisible || QGroundControl.settingsManager.videoSettings.forceVideoDecoder.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (!autoStreamConfig && streamSettingsVisible) && QGroundControl.settingsManager.videoSettings.aspectRatio.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.aspectRatio
                objectName: "settingsTextField_aspectRatio"
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.aspectRatio.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (streamSettingsVisible) && QGroundControl.settingsManager.videoSettings.disableWhenDisarmed.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_disableWhenDisarmed"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.disableWhenDisarmed
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.disableWhenDisarmed.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (streamSettingsVisible) && QGroundControl.settingsManager.videoSettings.lowLatencyMode.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_lowLatencyMode"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.lowLatencyMode
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.lowLatencyMode.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (streamSettingsVisible && rtpLatencyVisible) && QGroundControl.settingsManager.videoSettings.rtpJitterLatencyMs.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.rtpJitterLatencyMs
                objectName: "settingsTextField_rtpJitterLatencyMs"
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtpJitterLatencyMs.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: (streamSettingsVisible) && QGroundControl.settingsManager.videoSettings.rtspAutoReconnect.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_rtspAutoReconnect"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.rtspAutoReconnect
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.rtspAutoReconnect.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.forceCpuVideoPath.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_forceCpuVideoPath"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.forceCpuVideoPath
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.forceCpuVideoPath.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.forceVideoDecoder.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.forceVideoDecoder
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.forceVideoDecoder.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsGroupLayout {
        objectName: "settingsGroup_LocalVideoStorage"
        Layout.fillWidth: true
        heading: qsTranslate("Video.SettingsUI.json", "Local Video Storage")
        visible: (sectionFilter === -1 || sectionFilter === 10) && (anySourceEnabled) && (QGroundControl.settingsManager.videoSettings.recordingFormat.userVisible || QGroundControl.settingsManager.videoSettings.enableStorageLimit.userVisible || QGroundControl.settingsManager.videoSettings.maxVideoSize.userVisible)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.recordingFormat.userVisible

            LabelledFactComboBox {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.recordingFormat
                indexModel: false
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.recordingFormat.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.enableStorageLimit.userVisible

            FactCheckBoxSlider {
                objectName: "settingsCheckBox_enableStorageLimit"
                Layout.fillWidth: true
                text: fact.label
                fact: QGroundControl.settingsManager.videoSettings.enableStorageLimit
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.enableStorageLimit.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelHeight / 4
            visible: QGroundControl.settingsManager.videoSettings.maxVideoSize.userVisible

            LabelledFactTextField {
                label: fact.label
                Layout.fillWidth: true
                fact: QGroundControl.settingsManager.videoSettings.maxVideoSize
                enabled: QGroundControl.settingsManager.videoSettings.enableStorageLimit.rawValue
                objectName: "settingsTextField_maxVideoSize"
            }

            QGCLabel {
                Layout.fillWidth: true
                text: QGroundControl.settingsManager.videoSettings.maxVideoSize.shortDescription
                visible: text !== ""
                font.pointSize: ScreenTools.smallFontPointSize
                wrapMode: Text.WordWrap
            }
        }
    }
}
