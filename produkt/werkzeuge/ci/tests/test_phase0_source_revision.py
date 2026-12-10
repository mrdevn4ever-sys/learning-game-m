"""Additive, synthetische S->C-Kerngegenproben. Keine Snapshot-/CI-Verdrahtung.

Die Klone bleiben im expliziten externen Runtimeverzeichnis als Belege erhalten.
Unter Windows muss dieses wirklich auf F: liegen. Keine Plattformmanipulation,
keine Netzabfragen, keine Aenderung an Bestandsdateien im Quellworktree.
"""
import copy
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from produkt.werkzeuge.ci import phase0_source_revision as core

SOURCE_BASE = "769fcbd10ad9b75808ec74929070425bf2b5dd37"
SOURCE_ROOT = Path(__file__).resolve().parents[4]
OWN_PATHS = (core.CI + "phase0_source_revision.py", core.CI + "tests/test_phase0_source_revision.py")


def git(root, *args, data=None):
    return core._git(root, "-c", "core.autocrlf=false", "-c", "commit.gpgsign=false",
                     "-c", "core.hooksPath=/dev/null", "-c", "user.name=Quellrevision-Kernprobe",
                     "-c", "user.email=synthetic@invalid.example", *args, data=data)


def commit(root, message):
    git(root, "add", "-A")
    git(root, "commit", "-m", message)
    return git(root, "rev-parse", "HEAD").decode().strip()


def json_bytes(value):
    return (json.dumps(value, ensure_ascii=True, sort_keys=True, indent=2) + "\n").encode("utf-8")


def source_row(row, source):
    return dict(sourceCommit=source, sourcePath=row["path"],
                **{k: row[k] for k in ("mode", "blob", "sha256", "bytes")})


def identities(root, files):
    # Independent fresh interpreter: no imported-module collision with preflight.
    code = '''import json,sys,unittest
from pathlib import Path
root=Path.cwd(); sys.path.insert(0,str(root))
def flat(s):
 for t in s:
  if isinstance(t,unittest.TestSuite): yield from flat(t)
  else: yield t.id()
result={}
for name in json.loads(sys.argv[1]):
 loader=unittest.TestLoader(); p=root/name
 suite=loader.discover(str(p.parent),pattern=p.name)
 if loader.errors: raise RuntimeError(loader.errors)
 result[name]=sorted(flat(suite))
print(json.dumps(result,sort_keys=True))
'''
    result = subprocess.run([sys.executable, "-B", "-c", code, json.dumps(files)], cwd=root,
                            capture_output=True, check=True)
    return json.loads(result.stdout)


class SourceRevisionCoreTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        runtime_value = os.environ.get("CHNOBEL_REVISION_RUNTIME")
        if not runtime_value:
            raise ValueError("CHNOBEL_REVISION_RUNTIME muss explizit extern gesetzt sein")
        runtime = Path(runtime_value).absolute()
        if runtime.is_relative_to(SOURCE_ROOT) or (os.name == "nt" and runtime.resolve().drive.upper() != "F:"):
            raise ValueError("Isolierte echte F:-Runtime erforderlich")
        runtime.mkdir(parents=True, exist_ok=True)
        cls.evidence = Path(tempfile.mkdtemp(prefix="source-revision-", dir=runtime))
        cls.root = cls.evidence / "checkout"
        git(SOURCE_ROOT, "clone", "--shared", "--no-checkout", str(SOURCE_ROOT), str(cls.root))
        git(cls.root, "checkout", "--detach", SOURCE_BASE)
        for path in OWN_PATHS:
            (cls.root / path).write_bytes((SOURCE_ROOT / path).read_bytes())
        cls.original = core._json(git(cls.root, "show", core.BASE + ":" + core.CONTRACT))
        cls.base = core._inventory(str(cls.root), core.BASE)
        registry = core._json(git(cls.root, "show", core.BASE + ":" + core.REGISTRY))
        static_files = [r["path"] for r in registry["suites"]["swift-static"]["files"]] + [core.STATIC_TEST]
        ci_files = [r["path"] for r in registry["suites"]["phase0-ci"]["files"]] + [OWN_PATHS[1]]
        discovered = identities(cls.root, static_files)
        discovered.update(identities(cls.root, ci_files))
        cls.additions = {}
        for lane, extra in (("swift-static", core.STATIC_TEST), ("phase0-ci", OWN_PATHS[1])):
            row = registry["suites"][lane]
            old_ids = sorted(i for f in row["files"] for i in discovered[f["path"]])
            if len(old_ids) != row["expected"] or core._id_digest(old_ids) != row["idsSha256"]:
                raise ValueError("Baseline-ID-Freeze verletzt")
            addition = dict(path=extra, sha256=core._hash((cls.root / extra).read_bytes()), ids=discovered[extra])
            cls.additions[lane] = dict(originalIds=old_ids, files=[addition])
            union = sorted(old_ids + addition["ids"])
            row.update(expected=len(union), idsSha256=core._id_digest(union),
                       files=sorted(row["files"] + [dict(path=extra, sha256=addition["sha256"])], key=lambda x: x["path"]))
        (cls.root / core.REGISTRY).write_bytes(json_bytes(registry))
        cls.payload = commit(cls.root, "Synthetischer Kernpayload ohne Manifest [skip ci]")
        cls.manifest = cls.make_manifest(cls.payload)
        (cls.root / core.MANIFEST).write_bytes(json_bytes(cls.manifest))
        cls.candidate = commit(cls.root, "Synthetische einzelne Manifestaddition [skip ci]")
        cls.original_manifest_bytes = (cls.root / core.MANIFEST).read_bytes()
        cls.record("fixture", sourceHead=git(SOURCE_ROOT, "rev-parse", "HEAD").decode().strip(),
                   payload=cls.payload, candidate=cls.candidate,
                   manifestSha256=core._hash(cls.original_manifest_bytes), synthetic=True,
                   ownedFiles={p: core._hash((cls.root / p).read_bytes()) for p in OWN_PATHS})

    @classmethod
    def make_manifest(cls, payload):
        files = core._inventory(str(cls.root), payload)
        _, trees = core._maps(str(cls.root), payload)
        changed = sorted(p for p in cls.base.keys() | files.keys() if cls.base.get(p) != files.get(p))
        deltas = []
        for path in changed:
            new = files.get(path)
            # Deletion fixtures deliberately have a null new endpoint.
            deltas.append(dict(path=path, operation="replace" if path in cls.base else "add",
                               old=source_row(cls.base[path], core.BASE) if path in cls.base else None,
                               new=source_row(new, core.REQUIRED.get(path, payload)) if new else None))
        return dict(schemaVersion=1, baseCommit=core.BASE,
                    originalContract=dict(path=core.CONTRACT, sourceCommit=core.BASE, sha256=core.CONTRACT_SHA256),
                    payloadCommit=payload,
                    currentTrees=[dict(path=p, sourceCommit=payload, tree=trees[p]) for p, _, _ in core.ORIGINS],
                    currentFileInventory=[files[p] for p in sorted(files)], deltaFiles=deltas,
                    testAdditions=copy.deepcopy(cls.additions), controlFiles=[dict(path=core.MANIFEST, mode="100644")])

    @classmethod
    def record(cls, event, **data):
        with (cls.evidence / "probes.jsonl").open("a", encoding="utf-8", newline="\n") as stream:
            stream.write(json.dumps(dict(event=event, **data), sort_keys=True) + "\n")

    def setUp(self):
        git(self.root, "reset", "--hard", self.candidate)
        git(self.root, "clean", "-fdx")

    def rejected(self, *, original=None, clean=False, message=None):
        try:
            core.verify_revision(self.original if original is None else original, self.root, require_clean=clean)
        except ValueError as error:
            if message:
                self.assertRegex(str(error), message)
            self.record("negative", id=self.id(), error=str(error), head=git(self.root, "rev-parse", "HEAD").decode().strip())
        else:
            self.fail("Ungueltige Quellrevision wurde angenommen")

    def manifest_mutation(self, transform):
        changed = copy.deepcopy(self.manifest)
        transform(changed)
        (self.root / core.MANIFEST).write_bytes(json_bytes(changed))
        git(self.root, "add", core.MANIFEST)
        git(self.root, "commit", "--amend", "--no-edit")
        self.rejected()

    def payload_mutation(self, path, transform):
        git(self.root, "reset", "--hard", self.payload)
        target = self.root / path
        old = target.read_bytes() if target.is_file() else b""
        new = transform(old)
        if new is None:
            target.unlink()
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(new)
        payload = commit(self.root, "Synthetische unzulaessige Payloadmutation [skip ci]")
        (self.root / core.MANIFEST).write_bytes(json_bytes(self.make_manifest(payload)))
        commit(self.root, "Synthetisches Mutationsmanifest [skip ci]")
        self.rejected()

    def test_positive_real_s_to_c_and_all_boundaries(self):
        result = core.verify_revision(self.original, self.root, require_clean=True)
        self.assertEqual(set(result), {"sources", "rawFilesScope", "revision"})
        self.assertEqual(result["rawFilesScope"], "HISTORICAL_ORIGINAL_BINDING_ROWS")
        revision = result["revision"]
        self.assertEqual(revision, dict(manifestSha256=core._hash(self.original_manifest_bytes), payloadCommit=self.payload,
            candidateCommit=self.candidate, legacyOriginalBindings=222, originalPathsUnchanged=220,
            originalPathsReplaced=2, originalPathsDeleted=0, newFilesInSixRoots=2, currentFilesInSixRoots=224,
            payloadTrackedFiles=705, controlFiles=1, currentTrackedFiles=706, native="NOT_RUN", authenticated=False))
        self.assertEqual(len(result["sources"]), 6)
        for row, (path, source, tree) in zip(result["sources"], core.ORIGINS):
            self.assertEqual(row["origin"], dict(path=path, source=source, tree=tree))
            self.assertEqual(row["source"], self.payload)
            self.assertEqual(row["tree"], git(self.root, "rev-parse", self.payload + ":" + path).decode().strip())
        self.assertEqual(git(self.root, "diff", "--name-status", self.payload, self.candidate).decode().strip(), "A\t" + core.MANIFEST)
        for path, source in core.REQUIRED.items():
            self.assertEqual((self.root / path).read_bytes(), git(self.root, "show", source + ":" + path))
        self.record("positive", id=self.id(), report=result)

    def test_missing_manifest_never_old_success(self):
        (self.root / core.MANIFEST).unlink()
        self.rejected()

    def test_empty_manifest(self):
        (self.root / core.MANIFEST).write_bytes(b"")
        self.rejected()

    def test_duplicate_manifest_key(self):
        (self.root / core.MANIFEST).write_bytes(b'{"schemaVersion":1,"schemaVersion":1}')
        self.rejected(message="Doppelter JSON")

    def test_duplicate_nested_manifest_key(self):
        raw = self.original_manifest_bytes.replace(b'"mode": "100644"', b'"mode":"100644","mode":"100644"', 1)
        (self.root / core.MANIFEST).write_bytes(raw)
        self.rejected(message="Doppelter JSON")

    def test_invalid_utf8(self):
        (self.root / core.MANIFEST).write_bytes(b"\xff")
        self.rejected()

    def test_nonfinite_manifest_number(self):
        (self.root / core.MANIFEST).write_bytes(b'{"schemaVersion":NaN}')
        self.rejected()

    def test_manifest_raw_drift_even_if_json_equal(self):
        (self.root / core.MANIFEST).write_bytes(self.original_manifest_bytes + b" ")
        self.rejected(message="Manifestdrift")

    def test_require_clean_precedes_full_inventory(self):
        (self.root / "untracked-probe.txt").write_bytes(b"synthetic")
        self.rejected(clean=True, message="sauberen Commit")

    def test_ignored_file_not_invisible(self):
        path = self.root / "__pycache__/probe.pyc"
        path.parent.mkdir()
        path.write_bytes(b"synthetic")
        self.rejected()

    def test_index_mode_drift(self):
        git(self.root, "update-index", "--chmod=+x", OWN_PATHS[0])
        self.rejected(message="Indexdrift")

    def test_outside_file_committed_after_c(self):
        (self.root / "unexplained.txt").write_bytes(b"synthetic")
        commit(self.root, "Synthetischer Fremdpfad [skip ci]")
        self.rejected()

    def test_forged_parent_with_same_tree(self):
        tree = git(self.root, "rev-parse", self.candidate + "^{tree}").decode().strip()
        sha = git(self.root, "commit-tree", tree, "-p", core.BASE, "-m", "Synthetischer Fremdelter").decode().strip()
        git(self.root, "reset", "--hard", sha)
        self.rejected(message="unmittelbares")

    def test_merge_parent_not_single_s(self):
        tree = git(self.root, "rev-parse", self.candidate + "^{tree}").decode().strip()
        sha = git(self.root, "commit-tree", tree, "-p", self.payload, "-p", core.BASE, "-m", "Synthetischer Merge").decode().strip()
        git(self.root, "reset", "--hard", sha)
        self.rejected(message="unmittelbares")

    def test_original_contract_argument_type_exact(self):
        changed = copy.deepcopy(self.original)
        changed["schemaVersion"] = True
        self.rejected(original=changed, message="Originalvertrag")

    def test_original_contract_argument_untrusted_even_when_file_correct(self):
        changed = copy.deepcopy(self.original)
        changed["rawFiles"][0]["bytes"] = True
        self.rejected(original=changed, message="Originalvertrag")

    def test_real_directory_redirection_rejected(self):
        link = self.root / "produkt/werkzeuge/referenz_phase0"
        target = self.evidence / "junction-target"
        if target.exists():
            shutil.rmtree(target)
        link.rename(target)
        try:
            if os.name == "nt":
                import _winapi
                _winapi.CreateJunction(str(target), str(link))
                self.assertTrue(link.lstat().st_file_attributes & 0x400)
            else:
                link.symlink_to(target, target_is_directory=True)
                self.assertTrue(link.is_symlink())
            self.rejected(message="Umgeleiteter")
            self.record("redirection", kind="junction/reparse" if os.name == "nt" else "symlink", exercised=True)
        finally:
            if link.is_symlink():
                link.unlink()
            elif link.exists():
                link.rmdir()
            target.rename(link)

    def test_real_file_symlink_capability_and_rejection(self):
        path = self.root / OWN_PATHS[0]
        target = self.evidence / "symlink-target.py"
        raw = path.read_bytes()
        target.write_bytes(raw)
        path.unlink()
        try:
            try:
                path.symlink_to(target)
            except OSError as error:
                if os.name != "nt" or getattr(error, "winerror", None) != 1314:
                    raise
                # Explicit capability evidence, not a silent unittest skip or a
                # fabricated symlink rejection. Real reparse coverage is above.
                self.record("capability", id=self.id(), fileSymlink="UNAVAILABLE_PRIVILEGE_1314", error=str(error))
                self.assertFalse(path.exists())
                self.rejected()
            else:
                self.assertTrue(path.is_symlink())
                self.rejected(message="Umgeleiteter")
                self.record("capability", id=self.id(), fileSymlink="EXERCISED")
        finally:
            if path.is_symlink():
                path.unlink()
            path.write_bytes(raw)

    def test_git_symlink_mode_rejected(self):
        blob = git(self.root, "hash-object", "-w", "--stdin", data=b"outside").decode().strip()
        git(self.root, "update-index", "--add", "--cacheinfo", "120000," + blob + ",unbound-link")
        git(self.root, "commit", "-m", "Synthetischer Linkmodus [skip ci]")
        self.rejected(message="Git-Modus")

    def test_hardlink_rejected(self):
        path = self.root / OWN_PATHS[0]
        target = self.evidence / "hardlink-target.py"
        raw = path.read_bytes()
        target.write_bytes(raw)
        path.unlink()
        try:
            os.link(target, path)
            self.rejected(message="Einzeldatei")
        finally:
            path.unlink()
            path.write_bytes(raw)

    def test_livebytes_are_never_cached(self):
        core.verify_revision(self.original, self.root)
        (self.root / OWN_PATHS[0]).write_bytes((self.root / OWN_PATHS[0]).read_bytes() + b"\n")
        self.rejected(message="Rohbytebindung")

    def test_swift_rollback_payload(self):
        old = git(self.root, "show", core.BASE + ":produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift")
        self.payload_mutation("produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift", lambda _: old)

    def test_outside_payload_file(self):
        self.payload_mutation("unexplained-payload.txt", lambda _: b"synthetic")

    def test_payload_contains_manifest(self):
        def mutate(m):
            m["payloadCommit"] = self.candidate
            for row in m["currentTrees"]:
                row["sourceCommit"] = self.candidate
            files = core._inventory(str(self.root), self.candidate)
            m["currentFileInventory"] = [files[p] for p in sorted(files)]
        self.manifest_mutation(mutate)


def add_manifest_test(name, mutate):
    def test(self):
        self.manifest_mutation(mutate)
    setattr(SourceRevisionCoreTests, "test_manifest_" + name, test)


for name, value in (("version_bool", True), ("version_float", 1.0), ("version_unknown", 2), ("version_string", "1")):
    add_manifest_test(name, lambda m, v=value: m.update(schemaVersion=v))
add_manifest_test("unknown_field", lambda m: m.update(candidateApproved=True))
add_manifest_test("missing_field", lambda m: m.pop("baseCommit"))
add_manifest_test("base_foreign", lambda m: m.update(baseCommit="0" * 40))
add_manifest_test("old_contract_hash", lambda m: m["originalContract"].update(sha256="0" * 64))
add_manifest_test("control_extra", lambda m: m["controlFiles"].append(dict(path="extra.json", mode="100644")))
add_manifest_test("control_missing", lambda m: m.update(controlFiles=[]))
add_manifest_test("control_unknown", lambda m: m["controlFiles"][0].update(sha256="0" * 64))
for name, value in (("short_sha", "abc"), ("upper_sha", "A" * 40), ("whitespace_sha", " " + core.BASE),
                    ("absent_sha", "0" * 40), ("bool_sha", True)):
    add_manifest_test(name, lambda m, v=value: m.update(payloadCommit=v))
add_manifest_test("tree_object_not_commit", lambda m: m.update(payloadCommit=m["currentTrees"][0]["tree"]))
for field in ("deltaFiles", "currentFileInventory", "currentTrees"):
    add_manifest_test(field + "_empty", lambda m, f=field: m.update({f: []}))
    add_manifest_test(field + "_missing", lambda m, f=field: m[f].pop())
    add_manifest_test(field + "_duplicate", lambda m, f=field: m[f].append(copy.deepcopy(m[f][0])))
    add_manifest_test(field + "_unknown", lambda m, f=field: m[f][0].update(unknown=0))
for name, value in (("absolute", "/outside"), ("traversal", "../outside"), ("dot", "produkt/./file"),
                    ("double_slash", "produkt//file"), ("backslash", "produkt\\file"), ("drive", "F:/file"),
                    ("trailing_space", "produkt/file "), ("device", "produkt/NUL"), ("git_metadata", ".git/config")):
    add_manifest_test("path_" + name, lambda m, v=value: m["currentFileInventory"][0].update(path=v))
for key, name, value in (("bytes", "boolean_bytes", True), ("bytes", "negative_bytes", -1), ("bytes", "float_bytes", 1.0),
                         ("sha256", "upper_hash", "A" * 64), ("sha256", "wrong_hash", "0" * 64),
                         ("blob", "short_blob", "a"), ("mode", "symlink_mode", "120000")):
    add_manifest_test(name, lambda m, k=key, v=value: m["currentFileInventory"][0].update({k: v}))
add_manifest_test("delta_wrong_source", lambda m: m["deltaFiles"][0]["new"].update(sourceCommit=core.BASE))
add_manifest_test("delta_missing_source", lambda m: m["deltaFiles"][0]["new"].pop("sourceCommit"))
add_manifest_test("delta_extra_source", lambda m: m["deltaFiles"][0]["new"].update(issuer="self"))
add_manifest_test("delta_wrong_source_path", lambda m: m["deltaFiles"][0]["new"].update(sourcePath="README.md"))
add_manifest_test("delta_wrong_old", lambda m: next(r for r in m["deltaFiles"] if r["old"] is not None).update(old=None))
add_manifest_test("delta_delete", lambda m: m["deltaFiles"][0].update(operation="delete"))
add_manifest_test("delta_extra", lambda m: m["deltaFiles"].append(dict(path="unbound", operation="add", old=None, new=None)))
add_manifest_test("test_old_id_removed", lambda m: m["testAdditions"]["phase0-ci"]["originalIds"].pop())
add_manifest_test("test_old_id_renamed", lambda m: m["testAdditions"]["phase0-ci"]["originalIds"].__setitem__(0, "test_fake.Fake.test_fake"))
add_manifest_test("test_new_id_duplicate", lambda m: m["testAdditions"]["phase0-ci"]["files"][0]["ids"].append(m["testAdditions"]["phase0-ci"]["files"][0]["ids"][0]))
add_manifest_test("test_new_id_old", lambda m: m["testAdditions"]["phase0-ci"]["files"][0]["ids"].__setitem__(0, m["testAdditions"]["phase0-ci"]["originalIds"][0]))
add_manifest_test("test_wrong_lane", lambda m: m["testAdditions"]["swift-static"].update(files=m["testAdditions"]["phase0-ci"]["files"]))
add_manifest_test("test_missing_file", lambda m: m["testAdditions"]["phase0-ci"].update(files=[]))
add_manifest_test("test_static_unapproved_id", lambda m: m["testAdditions"]["swift-static"]["files"][0]["ids"].__setitem__(0, "test_phase0_legacy_locations.LegacyLocationTests.test_forged"))


def add_live_test(name, path, operation):
    def test(self):
        target = self.root / path
        raw = target.read_bytes()
        if operation == "delete":
            target.unlink()
        elif operation == "crlf":
            self.assertIn(b"\n", raw)
            target.write_bytes(raw.replace(b"\n", b"\r\n"))
        elif operation == "rollback":
            target.write_bytes(git(self.root, "show", core.BASE + ":" + path))
        else:
            target.write_bytes(raw + b"\n")
        if operation == "committed":
            commit(self.root, "Synthetische committed Mutation [skip ci]")
        in_roots = any(path.startswith(p + "/") for p, _, _ in core.ORIGINS)
        self.rejected(message="Snapshot-Tree" if operation == "committed" and in_roots else None)
    setattr(SourceRevisionCoreTests, "test_live_" + name + "_" + operation, test)


for name, path in (("swift", "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift"),
                   ("readme", "produkt/vertraege/v0/README.original.md"), ("static_test", core.STATIC_TEST),
                   ("new_module", OWN_PATHS[0]), ("new_core_test", OWN_PATHS[1])):
    for operation in ("bytes", "delete", "crlf", "committed"):
        add_live_test(name, path, operation)
add_live_test("swift", "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift", "rollback")
for name, path in (("contract", core.CONTRACT), ("norm", "docs/adr/0008-technische-schliessung-minimalmanifest.md"),
                   ("helper", core.CI + "snapshot.py"), ("old_test", core.CI + "tests/test_phase0_binding.py")):
    add_live_test(name, path, "bytes")
    def test(self, p=path):
        self.payload_mutation(p, lambda raw: raw + b"\n")
    setattr(SourceRevisionCoreTests, "test_protected_payload_" + name, test)
for index, (prefix, _, _) in enumerate(core.ORIGINS):
    for committed in (False, True):
        def test(self, p=prefix, committed=committed):
            (self.root / p / "unbound-probe.txt").write_bytes(b"synthetic")
            if committed:
                commit(self.root, "Synthetischer Rootzusatz [skip ci]")
            self.rejected(message="Snapshot-Tree" if committed else "Ungebundene")
        setattr(SourceRevisionCoreTests, f"test_root_{index}_extra_{'committed' if committed else 'live'}", test)
for name, mutate in (
    ("wrong_union", lambda r: r["suites"]["phase0-ci"].update(idsSha256="0" * 64)),
    ("bool_count", lambda r: r["suites"]["phase0-ci"].update(expected=True)),
    ("wrong_lane", lambda r: r["suites"]["phase0-ci"].update(source=r["suites"]["historical-ci"]["source"])),
    ("old_hash", lambda r: r["suites"]["phase0-ci"]["files"][0].update(sha256="0" * 64)),
    ("missing_test", lambda r: r["suites"]["phase0-ci"]["files"].pop()),
    ("recovery_drift", lambda r: r["suites"]["recovery-context"].update(expected=1)),
    ("historical_drift", lambda r: r["suites"]["historical-ci"].update(source="candidate")),
    ("extra_field", lambda r: r.update(approved=True)),
):
    def test(self, mutate=mutate):
        def change(raw):
            value = core._json(raw)
            mutate(value)
            return json_bytes(value)
        self.payload_mutation(core.REGISTRY, change)
    setattr(SourceRevisionCoreTests, "test_registry_" + name, test)


if __name__ == "__main__":
    unittest.main()
