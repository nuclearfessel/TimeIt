"""Sync HTML width/height attrs to current screenshot PNG sizes."""
from __future__ import annotations

import re
import struct
from pathlib import Path

PAGES = [Path("docs/index.html"), Path("docs/guide.html")]
SHOTS = Path("docs/assets/timeit/Screenshots")


def png_size(path: Path) -> tuple[int, int]:
    data = path.read_bytes()
    return struct.unpack(">II", data[16:24])


def main() -> None:
    sizes = {png.stem: png_size(png) for png in SHOTS.glob("*.png")}
    for page in PAGES:
        text = page.read_text(encoding="utf-8")
        updated = text
        for stem, (w, h) in sizes.items():
            updated = re.sub(
                rf'(src="assets/timeit/Screenshots/{re.escape(stem)}\.svg"\s+alt="[^"]*"\s+)width="\d+"\s+height="\d+"',
                rf'\1width="{w}" height="{h}"',
                updated,
            )
        page.write_text(updated, encoding="utf-8", newline="\n")
        print(f"{page}: synced")


if __name__ == "__main__":
    main()
