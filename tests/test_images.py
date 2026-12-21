"""Run directly with python3 tests/test_images.py or through pytest."""

import os
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_images():
    images = ROOT / "app/images"
    links = re.findall(r'(?:src|srcset)="([^"]+)"', (ROOT / "README.md").read_text(encoding="utf-8"))
    assert any(link.startswith("app/images/") for link in links)
    for path in links:
        if path.startswith("https://"):
            continue
        assert path.startswith("app/images/"), path
        assert (ROOT / path).is_file(), path

    icon = ET.parse(images / "mascot/favicon.svg").getroot()
    assert icon.find("{http://www.w3.org/2000/svg}title").text == "ClickIQ"
    assert icon.get("viewBox") == "0 0 32 32"

    extensions = ".png .jpg .jpeg .svg .gif .webp .avif .bmp .ico .icns .heic .tiff .tif .cur".split()
    for folder, dirs, files in os.walk(ROOT):
        dirs[:] = [
            d
            for d in dirs
            if d not in {".cache", ".tmp", ".venv", ".build", "build", "target", "dist", ".git", "testing"}
        ]
        for name in files:
            path = Path(folder) / name
            if path.suffix.lower() in extensions:
                assert path.is_relative_to(images), f"Move {path} into app/images"
    for swift in (ROOT / "app/Sources").rglob("*.swift"):
        assert not re.search(r'system(?:Name|Image):[^)\n]*"', swift.read_text(encoding="utf-8")), swift

    for file, pattern in [
        ("clients/core/src/fakes.rs", r'include_bytes!\("([^"]+\.jpg)"\)'),
        ("clients/linux/packaging/build-appimage.sh", r'"\$ROOT/([^"]+\.svg)"'),
    ]:
        src = ROOT / file
        path = re.search(pattern, src.read_text(encoding="utf-8"))[1]
        assert ((src.parent if file.endswith(".rs") else ROOT) / path).is_file(), path


if __name__ == "__main__":
    test_images()
