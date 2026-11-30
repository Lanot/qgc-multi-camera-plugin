#!/usr/bin/env python3
"""Attach this plugin to a QGC source checkout without patching tracked files."""

import argparse
import subprocess
from pathlib import Path


def attach(source: Path, plugin: Path) -> Path:
    if not (source / "src/API/QGCCorePlugin.h").is_file():
        raise ValueError(f"Not a QGroundControl source directory: {source}")
    link = source / "custom-multi-camera"
    if link.is_symlink():
        if link.resolve() != plugin:
            raise ValueError(f"Refusing to replace existing link: {link}")
    elif link.exists():
        raise ValueError(f"Refusing to replace existing directory: {link}")
    else:
        link.symlink_to(plugin, target_is_directory=True)
    return link


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qgc-source", type=Path, required=True)
    parser.add_argument("--build-dir", type=Path)
    parser.add_argument("--qt-root", type=Path)
    parser.add_argument("--build-type", choices=["Debug", "Release"], default="Debug")
    parser.add_argument("--tests", action="store_true")
    parser.add_argument("--cmake-arg", action="append", default=[])
    args = parser.parse_args()
    plugin = Path(__file__).resolve().parents[1]
    source = args.qgc_source.resolve()
    try:
        link = attach(source, plugin)
        print(f"Attached {link} -> {plugin}", flush=True)
        if args.build_dir:
            command = [
                "cmake",
                "-S",
                str(source),
                "-B",
                str(args.build_dir.resolve()),
                "-G",
                "Ninja",
                "-DQGC_CUSTOM_DIR=custom-multi-camera",
                f"-DCMAKE_BUILD_TYPE={args.build_type}",
                f"-DQGC_BUILD_TESTING={'ON' if args.tests else 'OFF'}",
            ]
            if args.qt_root:
                command.append(f"-DCMAKE_PREFIX_PATH={args.qt_root.resolve()}")
            subprocess.run([*command, *args.cmake_arg], check=True)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"{error}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
