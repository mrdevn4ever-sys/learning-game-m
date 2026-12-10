"""Additive Ortsgegenproben; keine native Abnahme und keine neuen Originalpins."""
import copy
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from verify_phase0_static import (
    BINDINGS, LEGACY_LOCATIONS, LEGACY_SOURCE_REVISION, ROOT,
    audit, check_legacy_locations, digest,
)
from verify_static import AuditError


class LegacyLocationTests(unittest.TestCase):
    def setUp(self):
        self.bindings = json.loads(BINDINGS.read_bytes())
        self.temp = tempfile.TemporaryDirectory(prefix="legacy-orte-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.locations = dict(LEGACY_LOCATIONS)
        for original, target in LEGACY_LOCATIONS:
            path = self.root / target
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes((ROOT / target).read_bytes())
        self.readme = self.root / "produkt/vertraege/v0/README.original.md"

    def reject(self, bindings=None, locations=LEGACY_LOCATIONS, message=None):
        with self.assertRaisesRegex(AuditError, message or ".+"):
            check_legacy_locations(self.bindings if bindings is None else bindings,
                                   self.root, locations)

    def test_all_23_original_digests_and_explicit_paths_pass(self):
        rows = check_legacy_locations(self.bindings, self.root)
        self.assertEqual(len(rows), 23)
        self.assertEqual(len({row["originalPath"] for row in rows}), 23)
        self.assertEqual(len({row["checkedPath"] for row in rows}), 23)
        bound = {item["path"]: item for item in self.bindings["legacyFiles"]}
        for row in rows:
            self.assertEqual(row["sourceRevision"], "c1ad063851f568eb3e376fdb7ca7802a59cb0d1b")
            self.assertEqual(row["originalSha256"], bound[row["originalPath"]]["worktreeSha256"])
            self.assertEqual(row["checkedRawSha256"], bound[row["originalPath"]]["gitSha256"])
        moved = {row["originalPath"]: row["checkedPath"] for row in rows
                 if row["originalPath"] != row["checkedPath"]}
        self.assertEqual(moved, {
            "produkt/vertraege/README.md": "produkt/vertraege/v0/README.original.md",
            "produkt/vertraege/beispiele/spur-korrigierte-fehllesung.json": "produkt/vertraege/v0/beispiele/spur-korrigierte-fehllesung.json",
            "produkt/vertraege/beispiele/sum15.result.json": "produkt/vertraege/v0/beispiele/sum15.result.json",
            "produkt/vertraege/beispiele/sum15.ten.json": "produkt/vertraege/v0/beispiele/sum15.ten.json",
            "produkt/vertraege/belegstatus.schema.json": "produkt/vertraege/v0/belegstatus.schema.json",
            "produkt/vertraege/beweisregel.schema.json": "produkt/vertraege/v0/beweisregel.schema.json",
            "produkt/vertraege/ereignis.schema.json": "produkt/vertraege/v0/ereignis.schema.json",
        })

    def test_current_root_and_archive_indices_are_not_originals(self):
        rows = check_legacy_locations(self.bindings)
        row = next(row for row in rows if row["originalPath"] == "produkt/vertraege/README.md")
        for path in (ROOT / "produkt/vertraege/README.md", ROOT / "produkt/vertraege/v0/README.md"):
            self.assertNotEqual(digest(path.read_bytes()), row["originalSha256"])
        self.assertEqual(row["checkedPath"], "produkt/vertraege/v0/README.original.md")

    def test_every_original_byte_mutation_is_rejected(self):
        for original, target in LEGACY_LOCATIONS:
            with self.subTest(original=original):
                path = self.root / target
                data = path.read_bytes()
                try:
                    path.write_bytes(data + b" ")
                    self.reject(message="Altregression geaendert")
                finally:
                    path.write_bytes(data)

    def test_every_missing_original_is_rejected(self):
        for original, target in LEGACY_LOCATIONS:
            with self.subTest(original=original):
                path = self.root / target
                data = path.read_bytes()
                try:
                    path.unlink()
                    self.reject(message="Originalort nicht lesbar")
                finally:
                    path.write_bytes(data)

    def test_missing_archive_does_not_fall_back_to_correct_root(self):
        data = self.readme.read_bytes()
        (self.root / "produkt/vertraege/README.md").write_bytes(data)
        self.readme.unlink()
        self.reject(message="Originalort nicht lesbar")

    def test_missing_archive_does_not_search_other_directory(self):
        self.readme.rename(self.root / "another-original.md")
        self.reject(message="Originalort nicht lesbar")

    def test_readme_index_substitution_is_rejected(self):
        self.readme.write_bytes((ROOT / "produkt/vertraege/v0/README.md").read_bytes())
        self.reject(message="Altregression geaendert")

    def test_crlf_conversion_is_rejected_without_normalisation(self):
        data = self.readme.read_bytes()
        self.assertIn(b"\n", data)
        self.assertNotIn(b"\r\n", data)
        self.readme.write_bytes(data.replace(b"\n", b"\r\n"))
        self.reject(message="Altregression geaendert")

    def test_wrong_source_revision_is_rejected_even_with_exact_bytes(self):
        self.bindings["base"] = "5b031056a7e86f2755df508d4688ab82dd5abd51"
        self.reject(message="Falsche historische Quellrevision")

    def test_short_source_revision_is_not_resolved(self):
        self.bindings["base"] = LEGACY_SOURCE_REVISION[:7]
        self.reject(message="Falsche historische Quellrevision")

    def test_missing_source_revision_is_rejected(self):
        del self.bindings["base"]
        self.reject(message="Falsche historische Quellrevision")

    def test_empty_location_map_is_rejected(self):
        self.reject(locations=(), message="Unvollstaendige historische Ortszuordnung")

    def test_incomplete_location_map_is_rejected(self):
        self.reject(locations=LEGACY_LOCATIONS[:-1], message="Unvollstaendige historische Ortszuordnung")

    def test_extra_location_map_entry_is_rejected(self):
        self.reject(locations=LEGACY_LOCATIONS + (("fremd", "fremd"),),
                    message="Unvollstaendige historische Ortszuordnung")

    def test_foreign_map_source_is_rejected(self):
        pairs = list(LEGACY_LOCATIONS)
        pairs[0] = ("fremde/quelle.swift", pairs[0][1])
        self.reject(locations=pairs, message="Fremde historische Ortszuordnung")

    def test_same_bytes_at_unapproved_map_target_are_rejected(self):
        pairs = list(LEGACY_LOCATIONS)
        source, target = pairs[0]
        shutil.copyfile(self.root / target, self.root / "fremd.swift")
        pairs[0] = (source, "fremd.swift")
        self.reject(locations=pairs, message="Fremde historische Ortszuordnung")

    def test_duplicate_map_source_is_rejected(self):
        pairs = list(LEGACY_LOCATIONS)
        pairs[1] = (pairs[0][0], pairs[1][1])
        self.reject(locations=pairs, message="Doppelte historische Ortszuordnung")

    def test_duplicate_map_target_is_rejected(self):
        pairs = list(LEGACY_LOCATIONS)
        pairs[1] = (pairs[1][0], pairs[0][1])
        self.reject(locations=pairs, message="Doppelte historische Ortszuordnung")

    def test_absolute_traversal_and_noncanonical_targets_are_rejected(self):
        for target in (str(self.readme), "../README.original.md",
                       "produkt/vertraege/v0/../v0/README.original.md",
                       "produkt\\vertraege\\v0\\README.original.md"):
            with self.subTest(target=target):
                pairs = [(a, target if a == "produkt/vertraege/README.md" else b)
                         for a, b in LEGACY_LOCATIONS]
                self.reject(locations=pairs, message="Fremde historische Ortszuordnung")

    def test_malformed_location_entry_is_rejected(self):
        pairs = list(LEGACY_LOCATIONS)
        pairs[0] = (pairs[0][0], None)
        self.reject(locations=pairs, message="Ungueltige historische Ortszuordnung")

    def test_missing_binding_is_rejected(self):
        self.bindings["legacyFiles"].pop()
        self.reject(message="Unvollstaendige Originalbindungen")

    def test_extra_binding_is_rejected(self):
        self.bindings["legacyFiles"].append(copy.deepcopy(self.bindings["legacyFiles"][0]))
        self.reject(message="Unvollstaendige Originalbindungen")

    def test_duplicate_binding_path_is_rejected(self):
        self.bindings["legacyFiles"][1] = copy.deepcopy(self.bindings["legacyFiles"][0])
        self.reject(message="Fehlende, fremde oder doppelte Originalpfade")

    def test_foreign_binding_path_is_rejected(self):
        self.bindings["legacyFiles"][0]["path"] = "fremd.swift"
        self.reject(message="Fehlende, fremde oder doppelte Originalpfade")

    def test_alternate_digest_list_is_rejected(self):
        self.bindings["legacyFiles"][0]["worktreeSha256"] = [self.bindings["legacyFiles"][0]["worktreeSha256"]]
        self.reject(message="Ungueltige Originalbindung")

    def test_changed_original_digest_is_rejected(self):
        self.bindings["legacyFiles"][0]["worktreeSha256"] = "0" * 64
        self.reject(message="Abweichende historische Originaldigests")

    def test_changed_git_digest_is_rejected(self):
        self.bindings["legacyFiles"][0]["gitSha256"] = "0" * 64
        self.reject(message="Abweichende historische Originaldigests")

    def test_two_matching_wrong_digests_do_not_replace_original_bytes(self):
        self.bindings["legacyFiles"][0].update(worktreeSha256="0" * 64, gitSha256="0" * 64)
        self.reject(message="Altregression geaendert")

    def test_directory_instead_of_file_is_rejected(self):
        self.readme.unlink()
        self.readme.mkdir()
        self.reject(message="Kein regulaerer Originalort")

    def test_real_hardlink_with_original_bytes_is_rejected(self):
        outside = self.root / "hardlink-original.md"
        self.readme.rename(outside)
        self.readme.hardlink_to(outside)
        self.assertGreater(self.readme.stat().st_nlink, 1)
        self.reject(message="Mehrfach verlinkter Originalort")

    def test_real_directory_redirection_with_original_bytes_is_rejected(self):
        archive = self.readme.parent
        outside = self.root / "umgeleitet"
        archive.rename(outside)
        try:
            if os.name == "nt":
                result = subprocess.run(["cmd.exe", "/d", "/c", "mklink", "/J", str(archive), str(outside)],
                                        capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr.decode(errors="replace"))
                self.assertTrue(archive.is_junction())
            else:
                archive.symlink_to(outside, target_is_directory=True)
                self.assertTrue(archive.is_symlink())
            self.assertEqual(self.readme.read_bytes(), (outside / self.readme.name).read_bytes())
            self.reject(message="Umgeleiteter Originalort")
        finally:
            if archive.is_symlink():
                archive.unlink()
            elif archive.exists():
                archive.rmdir()
            outside.rename(archive)

    def test_symlink_metadata_is_rejected_before_reading(self):
        # Deterministische Metadatenprobe ohne Windows-Symlinkprivileg.
        real_lstat = Path.lstat
        def lstat(path):
            if path == self.readme:
                return SimpleNamespace(st_mode=stat.S_IFLNK, st_file_attributes=0)
            return real_lstat(path)
        with patch.object(Path, "lstat", lstat):
            self.reject(message="Umgeleiteter Originalort")

    def test_reparse_metadata_on_root_is_rejected(self):
        real_lstat = Path.lstat
        def lstat(path):
            if path == self.root:
                return SimpleNamespace(st_mode=stat.S_IFDIR,
                                       st_file_attributes=stat.FILE_ATTRIBUTE_REPARSE_POINT)
            return real_lstat(path)
        with patch.object(Path, "lstat", lstat):
            self.reject(message="Umgeleiteter Originalort")

    def test_full_audit_cannot_bypass_legacy_location_check(self):
        with patch("verify_phase0_static.check_legacy_locations",
                   side_effect=AuditError("Ortspruefung gesperrt")) as gate:
            with self.assertRaisesRegex(AuditError, "Ortspruefung gesperrt"):
                audit()
            gate.assert_called_once()


if __name__ == "__main__":
    unittest.main()
