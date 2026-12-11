"""Tests for Shopped-matching TimeIt version bumps."""
from __future__ import annotations

import unittest

from bump_release_version import bump_properties_text, bump_semver, sync_project_yml


class BumpSemverTests(unittest.TestCase):
    def test_patch_sequence(self) -> None:
        self.assertEqual(bump_semver(1, 0, 0), (1, 0, 1))
        self.assertEqual(bump_semver(1, 0, 8), (1, 0, 9))
        self.assertEqual(bump_semver(1, 0, 9), (1, 1, 0))

    def test_minor_roll(self) -> None:
        self.assertEqual(bump_semver(1, 1, 9), (1, 2, 0))
        self.assertEqual(bump_semver(1, 9, 9), (2, 0, 0))

    def test_major_after_999(self) -> None:
        self.assertEqual(bump_semver(9, 9, 9), (10, 0, 0))

    def test_high_patch_snaps_onto_scheme(self) -> None:
        # Current TimeIt 1.0.20 -> next valid Shopped-style is 1.1.0
        self.assertEqual(bump_semver(1, 0, 20), (1, 1, 0))


class BumpPropertiesTests(unittest.TestCase):
    def test_rewrites_name_and_code(self) -> None:
        text = "# note\nversionName=1.2.3\nversionCode=40\n"
        updated, name, code = bump_properties_text(text)
        self.assertEqual((name, code), ("1.2.4", 41))
        self.assertIn("versionName=1.2.4", updated)
        self.assertIn("versionCode=41", updated)
        self.assertIn("# note", updated)

    def test_minor_roll_keeps_counting_build(self) -> None:
        _, name, code = bump_properties_text("versionName=1.2.9\nversionCode=50\n")
        self.assertEqual((name, code), ("1.3.0", 51))

    def test_project_yml_is_synced(self) -> None:
        yml = '  settings:\n    MARKETING_VERSION: "1.2.3"\n    CURRENT_PROJECT_VERSION: "40"\n'
        out = sync_project_yml(yml, "1.2.4", 41)
        self.assertIn('MARKETING_VERSION: "1.2.4"', out)
        self.assertIn('CURRENT_PROJECT_VERSION: "41"', out)


if __name__ == "__main__":
    unittest.main()