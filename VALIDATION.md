# Validation — 2026-11-30

Built with the plugin injected into a clean source snapshot of upstream commit
`3a67d31f0` (the revision before the fork's three multi-camera commits). This
checks that the package supplies the feature independently of the existing fork.

Environment: Ubuntu, GCC 14.2, Qt 6.11.1, GStreamer 1.24.2, Debug build with
`QGC_BUILD_TESTING=ON` and warnings treated as errors. Existing local dependency
sources and offline Python dependency wheels were reused; no dependency updates
were required. The normal `build-release` and `build-test` configurations were
preserved.

| Check | Result |
| --- | --- |
| `just build` with the isolated build directory | Passed, including final incremental rebuild |
| `ctest --output-on-failure -R 'MultiCamera\|VideoManager\|GstVideo\|VideoSettings'` | 4/4 suites passed |
| `ctest --output-on-failure -L Unit --parallel 8` | 192/198 suites passed; 6 socket-related failures |
| Python helper and compatibility tests | 2/2 passed |
| clang-format 22.1.5 check | Passed |
| Ruff 0.15.20 lint and formatting | Passed |
| QGC vehicle null-check analyzer | Passed |
| QGC QML analyzer using Qt 6.11.1 | Passed under repository configuration; existing unqualified-access warnings remain |
| `just lint` | Could not run: `pre-commit` is not installed |
| Original contents of all 25 guarded upstream inputs | Unchanged |

The focused suites are `MultiCameraSettingsTest`, `MultiCameraViewsTest`,
`VideoManagerTest`, and `VideoManagerInitTest`. The new tests verify settings
metadata/persistence, per-engine URL overrides, settings navigation and section
visibility, discoverable receiver outputs, camera layout, resizing, docking,
safe repeated attachment, and rejection of unknown source changes.

The six full-unit failures are `LocalHttpTestServerTest`, `ADSBTest`,
`RTCMUdpInputTest`, `NTRIPHttpTransportTest`, `NTRIPSourceTableControllerTest`,
and `UdpForwarderTest`. Their local socket listen/bind operations fail in this
network-restricted sandbox. All six also fail in the existing `build-test`
binary without this plugin enabled. No camera-specific failure was observed.

Tests used isolated, writable XDG configuration/data/cache directories. Real
camera decoding and graphics-context transitions with live video were not
exercised by the offscreen UI tests.

The implementation is staged in `artifacts/multi-camera-plugin` because this
session cannot write the requested sibling directory
`$HOME/Development/Applications/qgroundcontrol/qgroundcontrol/multi-camera`. The package is
relocatable. After placing it there, follow `README.md` to attach it to the
desired QGC checkout and configure a separate build directory.
