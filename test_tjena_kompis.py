"""Tests for the Tjena Kompis repository reminder."""

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import tjena_kompis


class MarkerTests(unittest.TestCase):
    def test_finds_comment_markers(self):
        todo = "TO" + "DO"
        fixme = "FIX" + "ME"
        lines = [
            f"# {todo}: add a test",
            f"// {fixme} broken",
            f"  -- {todo} migrate this",
            f"/* {todo} */",
        ]
        for line in lines:
            with self.subTest(line=line):
                self.assertTrue(tjena_kompis.is_marker_line(line))

    def test_ignores_todo_identifiers_and_filenames(self):
        lines = [
            "todo.csv -Recurse",
            "function Get-ToDo {",
            "Remove-Item \"$env:USERPROFILE\\todo.csv\"",
            "'ToDo' = $Topic",
        ]
        for line in lines:
            with self.subTest(line=line):
                self.assertFalse(tjena_kompis.is_marker_line(line))

    def test_inline_comment_marker_is_found(self):
        fixme = "FIX" + "ME"
        self.assertTrue(tjena_kompis.is_marker_line(f"value = 1  # {fixme}: validate"))

    def test_plain_marker_is_found(self):
        todo = "TO" + "DO"
        self.assertTrue(tjena_kompis.is_marker_line(f"{todo}: write documentation"))


class MarkerCollectionTests(unittest.TestCase):
    def test_collect_markers_does_not_count_false_positives(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            root = Path(temporary_directory)
            (root / "profile.ps1").write_text(
                "todo.csv -Recurse\n"
                "function Get-ToDo {}\n"
                "# TO" + "DO: update this function\n",
                encoding="utf-8",
            )
            with patch.object(tjena_kompis.Path, "cwd", return_value=root):
                count, findings = tjena_kompis.collect_markers()

        self.assertEqual(count, 1)
        self.assertEqual(len(findings), 1)
        self.assertIn("profile.ps1:3", findings[0])


if __name__ == "__main__":
    unittest.main()
