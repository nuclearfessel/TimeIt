"""Wrap docs screenshot <img> tags in <div class="shot-frame">."""
from __future__ import annotations

import re
from pathlib import Path

PAGES = [
    Path("docs/index.html"),
    Path("docs/guide.html"),
]

IMG_RE = re.compile(
    r"^([ \t]*)(<img src=\"assets/timeit/Screenshots/[^\"]+\"[^>]*>)\s*$",
    re.MULTILINE,
)


def wrap_file(path: Path) -> int:
    text = path.read_text(encoding="utf-8")
    count = 0

    def repl(match: re.Match[str]) -> str:
        nonlocal count
        indent, img = match.group(1), match.group(2)
        # Skip if already wrapped on the previous line.
        start = match.start()
        ahead = text[max(0, start - 60) : start]
        if "shot-frame" in ahead:
            return match.group(0)
        count += 1
        return (
            f'{indent}<div class="shot-frame">\n'
            f"{indent}  {img}\n"
            f"{indent}</div>"
        )

    updated = IMG_RE.sub(repl, text)
    path.write_text(updated, encoding="utf-8", newline="\n")
    return count


def main() -> None:
    for path in PAGES:
        n = wrap_file(path)
        print(f"{path}: wrapped {n} screenshot(s)")


if __name__ == "__main__":
    main()
