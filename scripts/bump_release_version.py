"""Bump the TimeIt release version (single source: version.properties).

Same scheme as Shopped:
  Patch runs 0..9, then minor goes up and patch returns to 0.
  Minor runs 0..9, then major goes up and minor/patch return to 0.
  9.9.9 becomes 10.0.0. The build number (versionCode) increases by one every release.

Android reads version.properties directly (android/app/build.gradle.kts). iOS gets the same
numbers from ios/TimeItApp/project.yml, which this script rewrites too, and the release
workflow passes them to Fastlane explicitly.

Run from the repo root:
  python scripts/bump_release_version.py           # print next version
  python scripts/bump_release_version.py --write   # rewrite version.properties + project.yml
"""
from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path

NAME_RE = re.compile(r"^(versionName=)(\d+)\.(\d+)\.(\d+)\s*$", re.MULTILINE)
CODE_RE = re.compile(r"^(versionCode=)(\d+)\s*$", re.MULTILINE)
YML_NAME_RE = re.compile(r'^(\s*MARKETING_VERSION:\s*)"[^"]*"', re.MULTILINE)
YML_CODE_RE = re.compile(r'^(\s*CURRENT_PROJECT_VERSION:\s*)"[^"]*"', re.MULTILINE)


def bump_semver(major: int, minor: int, patch: int) -> tuple[int, int, int]:
    patch += 1
    if patch > 9:
        patch = 0
        minor += 1
        if minor > 9:
            minor = 0
            major += 1
    return major, minor, patch


def bump_properties_text(text: str) -> tuple[str, str, int]:
    name_match = NAME_RE.search(text)
    code_match = CODE_RE.search(text)
    if name_match is None or code_match is None:
        raise ValueError("version.properties needs versionName=x.y.z and versionCode=n lines")
    major, minor, patch = bump_semver(
        int(name_match.group(2)), int(name_match.group(3)), int(name_match.group(4))
    )
    name = f"{major}.{minor}.{patch}"
    code = int(code_match.group(2)) + 1
    text = NAME_RE.sub(lambda m: f"{m.group(1)}{name}", text, count=1)
    text = CODE_RE.sub(lambda m: f"{m.group(1)}{code}", text, count=1)
    return text, name, code


def sync_project_yml(text: str, name: str, code: int) -> str:
    text = YML_NAME_RE.sub(lambda m: f'{m.group(1)}"{name}"', text, count=1)
    return YML_CODE_RE.sub(lambda m: f'{m.group(1)}"{code}"', text, count=1)


def bump_files(root: Path, *, write: bool) -> tuple[str, int]:
    props = root / "version.properties"
    yml = root / "ios" / "TimeItApp" / "project.yml"
    updated, name, code = bump_properties_text(props.read_text(encoding="utf-8"))
    if write:
        props.write_text(updated, encoding="utf-8", newline="\n")
        if yml.is_file():
            yml.write_text(
                sync_project_yml(yml.read_text(encoding="utf-8"), name, code),
                encoding="utf-8",
                newline="\n",
            )
    return name, code


def write_github_output(name: str, code: int) -> None:
    output = os.environ.get("GITHUB_OUTPUT")
    if not output:
        return
    with open(output, "a", encoding="utf-8") as handle:
        handle.write(f"name={name}\n")
        handle.write(f"code={code}\n")
        handle.write(f"tag=v{name}\n")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parents[1],
        help="repository root (contains version.properties)",
    )
    parser.add_argument(
        "--write",
        action="store_true",
        help="rewrite version.properties and ios/TimeItApp/project.yml with the bumped version",
    )
    args = parser.parse_args(argv)
    if not (args.root / "version.properties").is_file():
        raise FileNotFoundError(f"missing {args.root / 'version.properties'}")
    name, code = bump_files(args.root, write=args.write)
    write_github_output(name, code)
    print(f"{name}+{code}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:  # noqa: BLE001 - CLI boundary
        print(f"bump_release_version: {error}", file=sys.stderr)
        raise SystemExit(1) from error