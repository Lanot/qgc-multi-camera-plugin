#pragma once

#include <QtCore/QHash>
#include <QtCore/QString>
#include <QtQml/QQmlAbstractUrlInterceptor>

#include "QGCCorePlugin.h"

class QQmlApplicationEngine;

/// Build-time entry point for the multi-camera video and settings overlays.
class MultiCameraPlugin : public QGCCorePlugin
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Created by QGroundControl")

public:
    explicit MultiCameraPlugin(QObject* parent = nullptr);
    ~MultiCameraPlugin() override;

    static QGCCorePlugin* instance();

    QQmlApplicationEngine* createQmlApplicationEngine(QObject* parent) override;
    void destroyQmlApplicationEngine(QQmlApplicationEngine* engine) override;

private:
    class UrlInterceptor final : public QQmlAbstractUrlInterceptor
    {
    public:
        QUrl intercept(const QUrl& url, DataType type) override;
    };

    // QQmlEngine does not own interceptors. Keep each one alive until its engine is destroyed.
    QHash<QQmlApplicationEngine*, UrlInterceptor*> _interceptors;
};
