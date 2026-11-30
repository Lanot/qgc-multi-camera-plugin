# QGroundControl multi-camera plugin

Tested with QGC 5.1.5

External **build-time custom plugin** extracted from the multi-camera QGC fork.
It supports one to four cameras, independent UDP H.264/H.265, MPEG-TS, TCP,
RTSP and USB inputs, grid/row layouts, a primary video with resizable previews,
resizable video PiP, transparent backgrounds, and individual desktop video windows.
Camera #1 retains QGC's MAVLink camera discovery, thermal video, and gimbal controls.
Existing `Video` settings keys are retained, so the fork's camera configuration carries over.

## Integration boundary

This is not a `.so`/`.dll` that can be dropped into a released QGC binary. This
QGC revision instantiates its core plugin at compile time and has no runtime
loader for it. QGC still needs to be compiled once with this package enabled.
No QGC fork or tracked source edits are required.

The package contains a `QGCCorePlugin` subclass, QML URL overrides, and four
native source replacements (`VideoSettings.{h,cc}`, `VideoManager.{h,cc}`). QGC's
video manager is not a virtual plugin interface, so these replacements preserve
the existing multi-camera behavior. CMake substitutes them in the application
target and compiles a build-directory copy of `SettingsManager.cc` to resolve its
local header include correctly. It never patches files in the QGC source tree.
Metadata uses a distinct resource name to avoid duplicate Qt resource paths.

The supported upstream base is `3a67d31f0` and the original feature revision is
`1310a797c`. CMake checks hashes of the native files and overridden QML/settings inputs and
rejects unknown revisions/local edits instead of silently dropping changes. Other QGC
versions need a reviewed port. This plugin occupies QGC's single custom core
plugin slot; combining it with another custom build requires merging those
entry points. It preserves upstream branding and both firmware plugins.

## Configure and build

Install the QGC/Qt/GStreamer build dependencies as for an ordinary QGC build.
Keep this directory outside the QGC checkout, for example at
`$HOME/Development/Applications/qgroundcontrol/qgroundcontrol-plugins/multi-camera`.

```bash
PLUGIN="$HOME/Development/Applications/qgroundcontrol-plugins/multi-camera"
QGC="$HOME/Development/Applications/qgroundcontrol"
BUILD="$QGC/build-multi-camera"

# Clone QGC
git clone https://github.com/mavlink/qgroundcontrol.git $QGC 

# Swtich to a necessary git TAG/Release version
cd $QGC

git fetch --tags
git switch --detach 5.1.5

# Cleanup previous build if had been built before
rm -rf $BUILD

# Run custom inject script to add multi-camera plugin on top of the QGC main code
python3 "$PLUGIN/tools/inject.py" \
    --qgc-source "$QGC" \
    --build-dir "$BUILD" \
    --qt-root "$HOME/Qt/6.11.1/gcc_64" \
    --build-type Release

# Rebuild
cmake --build "$BUILD" --parallel 8

"$BUILD/Release/QGroundControl"
```

Custom re-build

```
cd $QGC

cmake -S . -B build-multi-camera \
-DCMAKE_BUILD_TYPE=Release \
-DQGC_BUILD_TESTING=OFF

cmake --build build-multi-camera --parallel 8

#Run:
./build-multi-camera/Release/QGroundControl
```

The helper only creates an idempotent `build-multi-camera` symlink in the QGC
checkout and runs CMake. It refuses to overwrite an existing file, directory,
or a link belonging to a different plugin. Existing `custom/` content is preserved.
Extra configure options can be passed as `--cmake-arg=-DNAME=VALUE`.
For a release build omit `--tests` and pass `--build-type Release`.

Alternatively, create that symlink yourself and configure QGC with
`-DQGC_CUSTOM_DIR=build-multi-camera`. To disable the feature, configure a
separate build with `-DQGC_CUSTOM_DIR=custom-disabled` and remove only the
`build-multi-camera` symlink. The QGC source checkout remains usable without
the plugin. Do not delete an unrelated `custom/` directory.

## Use and validation

Open **Application Settings → Video**, choose the camera count, and configure
each source and connection. The default UDP ports are 5600–5603. Select grid
or horizontal row for the PiP layout; the main video view shows Camera #1 above
the previews. Desktop camera buttons detach and dock individual views.

The extracted tests cover Fact metadata, independent persisted connections,
settings navigation and visibility, receiver output discovery, resizing, and
detachable camera windows. The Python helper test runs without Qt:

```bash
python3 -m unittest discover -s tests -p 'test_*.py'
```

Live streams and graphics-context transfers still require desktop testing with
your actual cameras; offscreen UI tests do not exercise the hardware decoder.
The original fork's camera/decoder behavior is retained. Branding, PX4 parameter
metadata, and unrelated schema edits are excluded.

## Maintenance and licensing

`src/` and the QML overrides carry the extracted feature implementation. Editable
settings definitions are in `res/json`; their generated pages are committed under
`res/qml`. Regenerate them after changing those definitions:

```bash
python3 tools/regenerate_settings.py --qgc-source /path/to/qgroundcontrol
```

`compatibility.json` records the upstream and fork provenance and accepted native
file hashes. Port upstream changes before accepting a newer hash.

Derived from QGroundControl. Its Apache 2.0/GPLv3 license texts are included as
`LICENSE-APACHE` and `LICENSE-GPL`; retain upstream attribution when distributing.
