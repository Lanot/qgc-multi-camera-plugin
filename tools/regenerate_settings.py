#!/usr/bin/env python3
"""Regenerate the plugin's settings QML using a compatible QGC checkout."""

import argparse
import shutil
import sys
import tempfile
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qgc-source", type=Path, required=True)
    args = parser.parse_args()
    source = args.qgc_source.resolve()
    plugin = Path(__file__).resolve().parents[1]
    sys.path.insert(0, str(source))
    from tools.generators.settings_qml.page_generator import (
        generate_page_qml,
        generate_pages_model_qml,
        load_page_def,
    )

    with tempfile.TemporaryDirectory() as directory:
        staging = Path(directory)
        pages = staging / "pages"
        metadata = staging / "metadata"
        shutil.copytree(source / "src/AppSettings/pages", pages)
        shutil.copytree(source / "src/Settings", metadata)
        for name in ["SettingsPages.json", "Video.SettingsUI.json"]:
            shutil.copyfile(plugin / "res/json" / name, pages / name)
        shutil.copyfile(
            plugin / "res/json/MultiCameraVideo.SettingsGroup.json",
            metadata / "Video.SettingsGroup.json",
        )
        qml = generate_page_qml(
            load_page_def(pages / "Video.SettingsUI.json"),
            metadata,
            json_context="Video.SettingsUI.json",
            page_name="Video",
        )
        qml = qml.replace(
            "import QGroundControl\n",
            "import QGroundControl\nimport QGroundControl.AppSettings\n",
        )
        output = plugin / "res/qml/QGroundControl/AppSettings"
        (output / "VideoSettings.qml").write_text(qml, encoding="utf-8")
        (output / "SettingsPagesModel.qml").write_text(
            generate_pages_model_qml(pages / "SettingsPages.json"), encoding="utf-8"
        )


if __name__ == "__main__":
    main()
