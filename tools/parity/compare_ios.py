"""Three-up parity sheet: Flutter | native Android | native iOS (CI simulator).

Layouts are compared by eye (OS fonts and aspect ratios differ, so pixel diffs are not meaningful
across platforms). Inputs:
  <android_root>/<theme>/flutter|native/NN-name.png   (from compare_android.py captures)
  <ios_dir>/<name>-<theme>.png                         (CI artifact ios-simulator-screenshots)
Output: <out>/ios-sheet-<theme>-<name>.png
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

PAIRS = {  # android file stem -> ios file stem
    "01-home": "home",
    "02-home-menu": "home-menu",
    "03-editor-advanced": "editor-advanced",
    "04-editor-simple": "editor-simple",
    "05-settings": "settings",
    "06-run": "run",
}
H = 1500
TOP = 0.045  # fraction cropped off the top (status bar differs per device)


def prep(path: Path) -> Image.Image:
    im = Image.open(path).convert("RGB")
    im = im.crop((0, int(im.height * TOP), im.width, im.height))
    return im.resize((int(im.width * H / im.height), H), Image.LANCZOS)


def main(android_root: Path, ios_dir: Path, out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    for theme in ("dark", "light"):
        for a_stem, i_stem in PAIRS.items():
            fl = android_root / theme / "flutter" / f"{a_stem}.png"
            na = android_root / theme / "native" / f"{a_stem}.png"
            io = ios_dir / f"{i_stem}-{theme}.png"
            if not (fl.exists() and na.exists() and io.exists()):
                # run screen is theme independent
                io2 = ios_dir / f"{i_stem}-dark.png"
                if not (fl.exists() and na.exists() and io2.exists()):
                    print("skip", theme, a_stem)
                    continue
                io = io2
            imgs = [prep(fl), prep(na), prep(io)]
            gap = 24
            w = sum(i.width for i in imgs) + gap * 2
            sheet = Image.new("RGB", (w, H + 50), (40, 40, 40))
            x = 0
            d = ImageDraw.Draw(sheet)
            for label, im in zip(("FLUTTER (Android)", "NATIVE ANDROID", "NATIVE iOS"), imgs):
                sheet.paste(im, (x, 50))
                d.text((x + 10, 18), f"{label}  {theme} {i_stem}", fill=(255, 255, 255))
                x += im.width + gap
            sheet.thumbnail((2400, 1400))
            sheet.save(out / f"ios-sheet-{theme}-{i_stem}.png")
            print("ok", theme, i_stem)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]))