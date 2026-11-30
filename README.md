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

Install the ordinary QGC/Qt/GStreamer dependencies. QGC's upstream settings
code generator still requires Python and Jinja2; this plugin has no Python
wrapper scripts. Keep the plugin outside the QGC checkout.

For an existing QGC checkout, select the supported tag when needed:

```bash
PLUGIN="$HOME/Development/Applications/qgroundcontrol-plugins/multi-camera"
QGC="$HOME/Development/Applications/qgroundcontrol"
BUILD="$QGC/build-multi-camera"
QT="$HOME/Qt/6.11.1/gcc_64"

# Clone QGC if need
# git clone https://github.com/mavlink/qgroundcontrol.git $QGC 

# Swtich to a necessary git TAG/Release version
cd $QGC

git fetch --tags
git switch --detach 5.1.5

# Safely attach the plugin and configure QGC through CMake script mode.
cmake \
    -DMULTI_CAMERA_QGC_SOURCE_DIR="$QGC" \
    -DMULTI_CAMERA_BUILD_DIR="$BUILD" \
    -DMULTI_CAMERA_QT_ROOT="$QT" \
    -DCMAKE_BUILD_TYPE=Release \
    -DQGC_BUILD_TESTING=OFF \
    -P "$PLUGIN/CMakeLists.txt"

cmake --build "$BUILD" --parallel 8
"$BUILD/Release/QGroundControl"
```

The bootstrap creates an idempotent `custom-multi-camera` symlink. It refuses to
replace a conflicting link, file, or directory and preserves unrelated `custom/`
content. Omit `MULTI_CAMERA_BUILD_DIR` to attach without configuring. Release
and testing OFF are the bootstrap defaults. To build the application tests, use
a separate Debug build directory with `-DCMAKE_BUILD_TYPE=Debug` and
`-DQGC_BUILD_TESTING=ON`.

No generator is forced: an existing build keeps its cached generator. For a new
build, select one explicitly with `-DCMAKE_GENERATOR=Ninja` if desired. A build
directory already configured with Unix Makefiles cannot switch to Ninja; use a
new directory for that change. Additional QGC options can be passed as a CMake
list, for example `-DMULTI_CAMERA_CMAKE_ARGS="-DQGC_ENABLE_WERROR=ON;-DQGC_USE_CACHE=OFF"`.

Once attached, normal CMake configuration also works:

```bash
cmake -S "$QGC" -B "$BUILD" \
    -DQGC_CUSTOM_DIR=custom-multi-camera \
    -DCMAKE_PREFIX_PATH="$QT" \
    -DCMAKE_BUILD_TYPE=Release \
    -DQGC_BUILD_TESTING=OFF
cmake --build "$BUILD" --parallel 8
```

To disable the plugin, configure a separate build with
`-DQGC_CUSTOM_DIR=custom-disabled`. Remove only the `custom-multi-camera` symlink
if no longer needed; do not delete an unrelated `custom/` directory.

## Use and validation

Open **Application Settings → Video**, choose the camera count, and configure
each source and connection. The default UDP ports are 5600–5603. Select grid
or horizontal row for the PiP layout; the main video view shows Camera #1 above
the previews. Desktop camera buttons detach and dock individual views.

The extracted tests cover Fact metadata, independent persisted connections,
settings navigation and visibility, receiver output discovery, resizing, and
detachable camera windows. With a Debug/test build, run the plugin suites with:

```bash
ctest --test-dir "$BUILD" --output-on-failure -R '^MultiCamera'
```

The CMake bootstrap, compatibility, regeneration, and resource tests can also run
without compiling the full QGC application:

```bash
cmake -S "$PLUGIN/tests/cmake" -B "$PLUGIN/build-cmake-tests" \
    -DMULTI_CAMERA_QGC_SOURCE_DIR="$QGC" \
    -DCMAKE_PREFIX_PATH="$HOME/Qt/6.11.1/gcc_64"
ctest --test-dir "$PLUGIN/build-cmake-tests" --output-on-failure
```

Omit `MULTI_CAMERA_QGC_SOURCE_DIR` to run just the bootstrap and compatibility
checks without Qt or a QGC checkout.

Live streams and graphics-context transfers still require desktop testing with
your actual cameras; offscreen UI tests do not exercise the hardware decoder.
The original fork's camera/decoder behavior is retained. Branding, PX4 parameter
metadata, and unrelated schema edits are excluded.

## Maintenance and licensing

`src/` and the QML overrides carry the extracted feature implementation. Editable
settings definitions are in `res/json`. CMake generates their QML pages under the
build directory and embeds them at the existing resource URLs. Changes to JSON
inputs, upstream generators, or Jinja templates trigger regeneration during the
next build. Generated settings QML is not stored in the plugin source tree.

No manual regeneration step is needed:

```bash
cmake --build "$BUILD" --parallel 8
```

`compatibility.json` records the upstream and fork provenance and accepted native
file hashes. Port upstream changes before accepting a newer hash.

Derived from QGroundControl. Its Apache 2.0/GPLv3 license texts are included as
`LICENSE-APACHE` and `LICENSE-GPL`; retain upstream attribution when distributing.
