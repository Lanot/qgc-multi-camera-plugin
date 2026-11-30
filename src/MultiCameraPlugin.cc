#include "MultiCameraPlugin.h"

#include <QtCore/QApplicationStatic>
#include <QtCore/QFile>
#include <QtQml/QQmlApplicationEngine>

Q_APPLICATION_STATIC(MultiCameraPlugin, multiCameraPluginInstance)

MultiCameraPlugin::MultiCameraPlugin(QObject* parent) : QGCCorePlugin(parent) {}

MultiCameraPlugin::~MultiCameraPlugin()
{
    for (auto it = _interceptors.cbegin(); it != _interceptors.cend(); ++it) {
        it.key()->removeUrlInterceptor(it.value());
        delete it.value();
    }
}

QGCCorePlugin* MultiCameraPlugin::instance()
{
    return multiCameraPluginInstance();
}

QQmlApplicationEngine* MultiCameraPlugin::createQmlApplicationEngine(QObject* parent)
{
    auto* engine = QGCCorePlugin::createQmlApplicationEngine(parent);
    if (!engine) {
        return nullptr;
    }
    auto* interceptor = new UrlInterceptor;
    engine->addUrlInterceptor(interceptor);
    _interceptors.insert(engine, interceptor);
    // Also handle engines destroyed directly by a test or an external owner.
    connect(engine, &QObject::destroyed, this, [this, engine]() { delete _interceptors.take(engine); });
    return engine;
}

void MultiCameraPlugin::destroyQmlApplicationEngine(QQmlApplicationEngine* engine)
{
    if (engine) {
        auto* interceptor = _interceptors.take(engine);
        if (interceptor) {
            engine->removeUrlInterceptor(interceptor);
            delete interceptor;
        }
    }
    QGCCorePlugin::destroyQmlApplicationEngine(engine);
}

QUrl MultiCameraPlugin::UrlInterceptor::intercept(const QUrl& url, DataType type)
{
    if ((type != QmlFile && type != UrlString) || url.scheme() != QStringLiteral("qrc")) {
        return url;
    }

    const QString overridePath = QStringLiteral("/MultiCamera") + url.path();
    if (!QFile::exists(QLatin1Char(':') + overridePath)) {
        return url;
    }

    QUrl result = url;
    result.setPath(overridePath);
    return result;
}
