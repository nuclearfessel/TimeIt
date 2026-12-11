"""Side-by-side parity sheet: Flutter app vs native Android app, same seeded data.

Input layout (written by the capture script):
  <root>/<theme>/flutter/<name>.png
  <root>/<theme>/native/<name>.png
Output: <root>/sheet-<theme>-<name>.png (flutter | native | diff) and a summary table.
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

STATUS_BAR = 110  # px cropped from the top (clock, battery differ between captures)
THRESHOLD = 28  # per-channel difference that counts as "different"


def main(root: Path) -> None:
    rows = []
    for theme in ("dark", "light"):
        flutter_dir, native_dir = root / theme / "flutter", root / theme / "native"
        for f in sorted(flutter_dir.glob("*.png")):
            n = native_dir / f.name
            if not n.exists():
                continue
            a = Image.open(f).convert("RGB")
            b = Image.open(n).convert("RGB")
            a = a.crop((0, STATUS_BAR, a.width, a.height))
            b = b.crop((0, STATUS_BAR, b.width, b.height))
            diff = ImageChops.difference(a, b)
            px = diff.load()
            w, h = diff.size
            bad = sum(
                1
                for y in range(0, h, 2)
                for x in range(0, w, 2)
                if max(px[x, y]) > THRESHOLD
            )
            pct = 100.0 * bad / ((w // 2 + 1) * (h // 2 + 1))
            amp = diff.point(lambda v: min(255, v * 4))
            gap = 24
            sheet = Image.new("RGB", (w * 3 + gap * 2, h + 60), (40, 40, 40))
            sheet.paste(a, (0, 60))
            sheet.paste(b, (w + gap, 60))
            sheet.paste(amp, (2 * (w + gap), 60))
            d = ImageDraw.Draw(sheet)
            d.text((10, 20), f"FLUTTER  {theme} {f.stem}", fill=(255, 255, 255))
            d.text((w + gap + 10, 20), "NATIVE ANDROID", fill=(255, 255, 255))
            d.text((2 * (w + gap) + 10, 20), f"DIFF x4  ({pct:.1f}% pixels differ)", fill=(255, 255, 255))
            sheet.thumbnail((2400, 1400))
            out = root / f"sheet-{theme}-{f.stem}.png"
            sheet.save(out)
            rows.append((theme, f.stem, pct))
    print("theme  screen                   % pixels differing")
    for theme, name, pct in rows:
        print(f"{theme:5}  {name:24} {pct:5.1f}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
