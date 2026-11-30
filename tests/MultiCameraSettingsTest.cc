#include "MultiCameraSettingsTest.h"

#include <QtCore/QScopeGuard>
#include <QtCore/QSettings>
#include <QtQml/QQmlApplicationEngine>

#include "MultiCameraPlugin.h"
#include "VideoSettings.h"

UT_REGISTER_TEST(MultiCameraSettingsTest, TestLabel::Unit)

void MultiCameraSettingsTest::_engineOverridesAreIsolated()
{
    auto* plugin = qobject_cast<MultiCameraPlugin*>(QGCCorePlugin::instance());
    QVERIFY(plugin);
    auto* first = plugin->createQmlApplicationEngine(nullptr);
    auto* second = plugin->createQmlApplicationEngine(nullptr);
    const auto cleanup = qScopeGuard([&] {
        plugin->destroyQmlApplicationEngine(first);
        plugin->destroyQmlApplicationEngine(second);
    });
    QVERIFY(first);
    QVERIFY(second);
    QCOMPARE(first->urlInterceptors().size(), 1);
    QCOMPARE(second->urlInterceptors().size(), 1);
    QVERIFY(first->urlInterceptors().first() != second->urlInterceptors().first());
    auto* interceptor = second->urlInterceptors().first();
    const QUrl video(QStringLiteral("qrc:/qml/QGroundControl/FlyView/FlightDisplayViewVideo.qml"));
    const QUrl expected(QStringLiteral("qrc:/MultiCamera/qml/QGroundControl/FlyView/FlightDisplayViewVideo.qml"));
    QCOMPARE(interceptor->intercept(video, QQmlAbstractUrlInterceptor::QmlFile), expected);
    QCOMPARE(interceptor->intercept(expected, QQmlAbstractUrlInterceptor::QmlFile), expected);
    QCOMPARE(interceptor->intercept(video, QQmlAbstractUrlInterceptor::JavaScriptFile), video);
    const QUrl original(QStringLiteral("qrc:/qml/QGroundControl/MainWindow.qml"));
    QCOMPARE(interceptor->intercept(original, QQmlAbstractUrlInterceptor::QmlFile), original);
    plugin->destroyQmlApplicationEngine(first);
    first = nullptr;
    // Destroying one engine must not invalidate another engine's interceptor.
    QCOMPARE(interceptor->intercept(video, QQmlAbstractUrlInterceptor::QmlFile), expected);
}

void MultiCameraSettingsTest::_cameraMetadata()
{
    VideoSettings settings;
    QCOMPARE(settings.transparentVideoBackground()->rawDefaultValue().toBool(), false);
    QCOMPARE(settings.cameraDisplayMode()->rawDefaultValue().toUInt(), 0U);
    QCOMPARE(settings.cameraDisplayMode()->enumValues(), QVariantList({0U, 1U}));
    QCOMPARE(settings.numberOfCameras()->rawMin().toUInt(), 1U);
    QCOMPARE(settings.numberOfCameras()->rawMax().toUInt(), 4U);
    QCOMPARE(settings.cameraFact(QStringLiteral("videoSource"), 1), settings.videoSource());
    QVERIFY(!settings.cameraFact(QStringLiteral("videoSource"), 0));
    QVERIFY(!settings.cameraFact(QStringLiteral("videoSource"), 5));
    QVERIFY(!settings.cameraFact(QStringLiteral("unknown"), 1));
    for (int camera = 2; camera <= 4; ++camera) {
        Fact* source = settings.cameraFact(QStringLiteral("videoSource"), camera);
        QVERIFY(source);
        QCOMPARE(source->enumValues(), settings.videoSource()->enumValues());
        QCOMPARE(source->rawDefaultValue().toString(), QString(VideoSettings::videoDisabled));
        QCOMPARE(settings.cameraFact(QStringLiteral("udpUrl"), camera)->rawDefaultValue().toString(),
                 QStringLiteral("0.0.0.0:%1").arg(5599 + camera));
    }
}

void MultiCameraSettingsTest::_independentConnectionsPersist()
{
    VideoSettings settings;
    Fact* first = settings.cameraFact(QStringLiteral("rtspUrl"), 1);
    Fact* second = settings.cameraFact(QStringLiteral("rtspUrl"), 2);
    const QVariant savedFirst = first->rawValue();
    const QVariant savedSecond = second->rawValue();
    const auto restore = qScopeGuard([&]() {
        first->setRawValue(savedFirst);
        second->setRawValue(savedSecond);
    });
    first->setRawValue(QStringLiteral("rtsp://192.0.2.1/first"));
    second->setRawValue(QStringLiteral("rtsp://192.0.2.2/second"));
    QCOMPARE(first->rawValue().toString(), QStringLiteral("rtsp://192.0.2.1/first"));
    QCOMPARE(second->rawValue().toString(), QStringLiteral("rtsp://192.0.2.2/second"));

    // SettingsFacts intentionally ignore saved values during unit tests; inspect their persisted keys directly.
    QSettings persisted;
    persisted.beginGroup(VideoSettings::settingsGroup);
    QCOMPARE(persisted.value(VideoSettings::rtspUrlName).toString(), QStringLiteral("rtsp://192.0.2.1/first"));
    QCOMPARE(persisted.value(VideoSettings::rtspUrl2Name).toString(), QStringLiteral("rtsp://192.0.2.2/second"));
}
