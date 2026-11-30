"""Protect a user's existing custom build when attaching the camera plugin."""

import hashlib
import importlib.util
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

MODULE = Path(__file__).resolve().parents[1] / "tools/inject.py"
SPEC = importlib.util.spec_from_file_location("inject", MODULE)
if SPEC is None or SPEC.loader is None:
    raise ImportError(str(MODULE))
inject = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(inject)


class InjectionTest(unittest.TestCase):
    @unittest.skipUnless(shutil.which("cmake"), "CMake is required for compatibility checks")
    def test_compatibility_rejects_unreviewed_source_changes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "source"
            plugin = root / "plugin"
            source.mkdir()
            plugin.mkdir()
            upstream = b"upstream\n"
            fork = b"fork\n"
            (plugin / "compatibility.json").write_text(
                json.dumps(
                    {
                        "files": {
                            "native.cc": {
                                "upstream_sha256": hashlib.sha256(upstream).hexdigest(),
                                "fork_sha256": hashlib.sha256(fork).hexdigest(),
                            }
                        }
                    }
                )
            )
            cmake_module = MODULE.parents[1] / "cmake/Inject.cmake"
            (source / "CMakeLists.txt").write_text(
                "cmake_minimum_required(VERSION 3.25)\nproject(Compatibility NONE)\n"
                f'set(_multi_camera_root "{plugin.as_posix()}")\n'
                f'include("{cmake_module.as_posix()}")\n'
                "multi_camera_check_compatibility()\n"
            )
            for contents in [upstream, fork, b"unreviewed local changes\n"]:
                (source / "native.cc").write_bytes(contents)
                result = subprocess.run(
                    ["cmake", "-S", str(source), "-B", str(root / "build")],
                    text=True,
                    capture_output=True,
                    check=False,
                )
                if contents in [upstream, fork]:
                    self.assertEqual(result.returncode, 0, result.stderr)
                else:
                    self.assertNotEqual(result.returncode, 0)
                    self.assertIn("unsupported or locally modified native.cc", result.stderr)
                self.assertEqual((source / "native.cc").read_bytes(), contents)

    def test_attach_is_idempotent_and_preserves_existing_custom_build(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "qgc"
            (source / "src/API").mkdir(parents=True)
            (source / "src/API/QGCCorePlugin.h").touch()
            plugin = Path(directory) / "plugin"
            plugin.mkdir()
            link = inject.attach(source, plugin)
            self.assertEqual(link.resolve(), plugin)
            self.assertEqual(inject.attach(source, plugin), link)
            other = Path(directory) / "other"
            other.mkdir()
            with self.assertRaises(ValueError):
                inject.attach(source, other)
            self.assertEqual(link.resolve(), plugin)
            link.unlink()
            link.mkdir()
            sentinel = link / "existing.txt"
            sentinel.write_text("existing custom build")
            with self.assertRaises(ValueError):
                inject.attach(source, plugin)
            self.assertEqual(sentinel.read_text(), "existing custom build")


if __name__ == "__main__":
    unittest.main()
