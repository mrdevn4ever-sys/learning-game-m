"""Nur synthetische Daten und lokale Prozesse, keine externen Wirkungen."""
from dataclasses import replace
import hashlib
import multiprocessing
import os
from pathlib import Path
import sqlite3
import tempfile
import unittest

from upload_guard import Blocked, Intent, Journal, Observation, Recovery, Status


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def absent(app, build):
    return Observation(app, build, Status.ABSENT)


def race(args, start):
    start.wait(timeout=15)
    try:
        args[0].reserve(*args[1:], absent)
    except Blocked:
        raise SystemExit(11)


def crash(args, signal):
    args[0].reserve(*args[1:], absent)
    if signal:
        signal.write_bytes(b"synthetic effect")
    os._exit(17)


class LocalUploadTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.archive = self.root / "synthetic.archive"
        self.ipa = self.root / "synthetic.ipa"
        self.archive.write_bytes(b"archive fixture")
        self.ipa.write_bytes(b"export fixture")
        self.intent = Intent("42", "7", "FAKETEAM00", "invalid.example", "0.1",
                             "a" * 40, digest(self.archive), digest(self.ipa), 3)
        self.db = Journal.create(self.root / "local.sqlite")
        self.args = self.intent, self.archive, self.ipa

    def processes(self, target, arg, count):
        context = multiprocessing.get_context("spawn")
        workers = [context.Process(target=target, args=((self.db, *self.args), arg))
                   for _ in range(count)]
        try:
            for worker in workers:
                worker.start()
            for worker in workers:
                worker.join(timeout=20)
                self.assertFalse(worker.is_alive())
            return sorted(w.exitcode for w in workers)
        finally:
            for worker in workers:
                if worker.is_alive():
                    worker.kill()
                    worker.join()

    def test_competing_processes_only_one_commits(self):
        start = multiprocessing.get_context("spawn").Barrier(4)
        self.assertEqual(self.processes(race, start, 4), [0, 11, 11, 11])

    def test_crash_after_simulated_effect_read_only_recovery(self):
        signal = self.root / "effect"
        self.assertEqual(self.processes(crash, signal, 1), [17])
        self.assertEqual(signal.read_bytes(), b"synthetic effect")
        fresh = Journal(self.db.path, self.db.identity)
        before = (digest(fresh.path), fresh.path.stat().st_mtime_ns, set(self.root.iterdir()))
        for state in (Status.UNKNOWN, Status.ABSENT, Status.FOUND):
            def lookup(app, build):
                return Observation(app, build, state)
            expected = Recovery.FOUND_UNVERIFIED if state is Status.FOUND else Recovery.PENDING
            self.assertIs(fresh.reconcile(*self.args, lookup), expected)
            self.assertEqual((digest(fresh.path), fresh.path.stat().st_mtime_ns,
                              set(self.root.iterdir())), before)
            with self.assertRaises(Blocked):
                fresh.reserve(*self.args, absent)

    def test_crash_before_simulated_effect_also_stays_locked(self):
        self.assertEqual(self.processes(crash, None, 1), [17])
        self.assertIs(self.db.reconcile(*self.args, absent), Recovery.PENDING)
        with self.assertRaises(Blocked):
            self.db.reserve(*self.args, absent)

    def test_neither_new_ipa_nor_archive_nor_lease_reopens_same_number(self):
        self.db.reserve(*self.args, absent)
        self.archive.write_bytes(b"different archive")
        self.ipa.write_bytes(b"different export")
        other = replace(self.intent, archive_sha256=digest(self.archive),
                        ipa_sha256=digest(self.ipa), version="0.2", commit="b" * 40, fence=4)
        for operation in (self.db.reserve, self.db.reconcile):
            with self.assertRaises(Blocked):
                operation(other, self.archive, self.ipa, absent)
        self.db.reserve(replace(other, build="8"), self.archive, self.ipa, absent)

    def test_lookup_must_be_complete_and_bound(self):
        for observation in (None, False, Observation("42", "7", "absent"),
                            Observation("43", "7", Status.ABSENT), Observation("42", "8", Status.ABSENT),
                            Observation("42", "7", Status.UNKNOWN), Observation("42", "7", Status.FOUND)):
            with self.subTest(observation=observation), self.assertRaises(Blocked):
                self.db.reserve(*self.args, lambda *_: observation)
        with self.assertRaises(Blocked):
            self.db.reconcile(*self.args, absent)

    def test_query_error_aborts(self):
        def unavailable(*_):
            raise TimeoutError
        with self.assertRaises(TimeoutError):
            self.db.reserve(*self.args, unavailable)
        with self.assertRaises(Blocked):
            self.db.reconcile(*self.args, absent)

    def test_aliases_and_bad_identifiers(self):
        for field, value in (("app_id", "042"), ("build", "07"), ("build", "7.0"),
                             ("build", "７"), ("build", "7\n"), ("fence", True),
                             ("archive_sha256", "a" * 63), ("commit", "HEAD")):
            with self.subTest(field=field, value=value), self.assertRaises(Blocked):
                self.db.reserve(replace(self.intent, **{field: value}), self.archive, self.ipa, absent)

    def test_changed_artifacts_block_both_operations(self):
        self.db.reserve(*self.args, absent)
        for artifact in (self.archive, self.ipa):
            initial = artifact.read_bytes()
            artifact.write_bytes(b"changed")
            with self.assertRaises(Blocked):
                self.db.reconcile(*self.args, absent)
            with self.assertRaises(Blocked):
                self.db.reserve(replace(self.intent, build="8"), self.archive, self.ipa, absent)
            artifact.write_bytes(initial)

    def test_mutation_during_lookup(self):
        def mutate(*args):
            self.ipa.write_bytes(b"late replacement")
            return absent(*args)
        with self.assertRaises(Blocked):
            self.db.reserve(*self.args, mutate)

    def test_missing_or_replaced_journal_never_reinitializes(self):
        self.db.reserve(*self.args, absent)
        with self.assertRaises(FileExistsError):
            Journal.create(self.db.path)
        self.db.path.rename(self.root / "old.sqlite")
        for operation in (self.db.reconcile, self.db.reserve):
            with self.assertRaises(FileNotFoundError):
                operation(*self.args, absent)
        self.assertFalse(self.db.path.exists())
        Journal.create(self.db.path)
        with self.assertRaises(Blocked):
            self.db.reserve(*self.args, absent)

    def test_different_commit_fence_or_foreign_lookup_cannot_identify_original(self):
        self.db.reserve(*self.args, absent)
        for other in (replace(self.intent, fence=4), replace(self.intent, commit="c" * 40)):
            with self.assertRaises(Blocked):
                self.db.reconcile(other, self.archive, self.ipa, absent)
        with self.assertRaises(Blocked):
            self.db.reconcile(*self.args, lambda *_: Observation("43", "7", Status.FOUND))

    def test_symlink_to_identical_bytes_rejected(self):
        alias = self.root / "alias"
        alias.symlink_to(self.archive)
        with self.assertRaises(Blocked):
            self.db.reserve(self.intent, alias, self.ipa, absent)

    def test_inconsistent_index_is_not_an_empty_slot(self):
        self.db.reserve(*self.args, absent)
        with sqlite3.connect(self.db.path) as db:
            db.execute("UPDATE intent SET build='9'")
        db.close()
        with self.assertRaises(Blocked):
            self.db.reserve(*self.args, absent)


if __name__ == "__main__":
    unittest.main()
