"""Crop solid black/white letterbox bands from docs/branding screenshot PNGs."""
from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOTS = [
    Path("docs/assets/timeit/Screenshots"),
    Path("branding/Screenshots"),
]


def _channels(px: tuple[int, ...] | int) -> tuple[int, int, int]:
    if isinstance(px, int):
        return px, px, px
    return px[0], px[1], px[2]


def mostly_band_row(im: Image.Image, y: int, *, mode: str) -> bool:
    step = max(1, im.width // 80)
    vals = [_channels(im.getpixel((x, y))) for x in range(0, im.width, step)]
    if mode == "black":
        return sum(max(c) for c in vals) / len(vals) < 10
    # white / near-cream page fill
    return sum(min(c) for c in vals) / len(vals) > 245


def mostly_band_col(im: Image.Image, x: int, *, mode: str) -> bool:
    step = max(1, im.height // 80)
    vals = [_channels(im.getpixel((x, y))) for y in range(0, im.height, step)]
    if mode == "black":
        return sum(max(c) for c in vals) / len(vals) < 10
    return sum(min(c) for c in vals) / len(vals) > 245


def crop_letterbox(path: Path) -> tuple[tuple[int, int], tuple[int, int]]:
    im = Image.open(path).convert("RGB")
    before = im.size
    w, h = im.size

    def trim(mode: str) -> Image.Image:
        nonlocal im
        top = 0
        while top < h - 1 and mostly_band_row(im, top, mode=mode):
            top += 1
        bottom = h - 1
        while bottom > top and mostly_band_row(im, bottom, mode=mode):
            bottom -= 1
        left = 0
        while left < w - 1 and mostly_band_col(im, left, mode=mode):
            left += 1
        right = w - 1
        while right > left and mostly_band_col(im, right, mode=mode):
            right -= 1
        # Require a real crop (avoid 1px noise).
        if top == 0 and left == 0 and bottom == h - 1 and right == w - 1:
            return im
        if (right - left) < w * 0.5 or (bottom - top) < h * 0.5:
            return im
        return im.crop((left, top, right + 1, bottom + 1))

    for mode in ("black", "white"):
        im = trim(mode)
        w, h = im.size

    im.save(path, format="PNG", optimize=True)
    return before, im.size


def main() -> None:
    for root in ROOTS:
        if not root.is_dir():
            continue
        for path in sorted(root.glob("*.png")):
            before, after = crop_letterbox(path)
            note = "" if before == after else " (cropped)"
            print(f"{root.as_posix()}/{path.name}: {before[0]}x{before[1]} -> {after[0]}x{after[1]}{note}")


if __name__ == "__main__":
    main()
