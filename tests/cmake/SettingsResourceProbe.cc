#include <QtCore/QCoreApplication>
#include <QtCore/QFile>

int main(int argc, char* argv[])
{
    QCoreApplication app(argc, argv);
    QFile video(QStringLiteral(":/MultiCamera/qml/QGroundControl/AppSettings/VideoSettings.qml"));
    QFile model(QStringLiteral(":/MultiCamera/qml/QGroundControl/AppSettings/SettingsPagesModel.qml"));
    if (!video.open(QIODevice::ReadOnly) || !model.open(QIODevice::ReadOnly)) {
        return 1;
    }
    const QByteArray qml = video.readAll();
    return qml.contains("import QGroundControl.AppSettings\n") && qml.contains("videoSource4") ? 0 : 2;
}
