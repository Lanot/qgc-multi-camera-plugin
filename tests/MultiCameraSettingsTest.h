#pragma once

#include "UnitTest.h"

class MultiCameraSettingsTest : public UnitTest
{
    Q_OBJECT

private slots:
    void _cameraMetadata();
    void _independentConnectionsPersist();
    void _engineOverridesAreIsolated();
};
