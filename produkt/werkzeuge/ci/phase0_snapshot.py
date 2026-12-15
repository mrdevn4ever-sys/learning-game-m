"""Prospektive Phase0-03-Bindung. Historischer Vertrag bleibt unveraendert."""
from __future__ import annotations
import argparse
from copy import deepcopy
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))
from produkt.werkzeuge.ci.snapshot import git
from produkt.werkzeuge.ci import phase0_source_revision
from produkt.werkzeuge.ci.review_gate import archived_verdicts
from produkt.werkzeuge.ci.snapshot import contract as historical_contract

CONTRACT = Path(__file__).with_name("phase0-contract.json")
FIXTURES = "produkt/Packages/Tests/EvidenceKitTests/Phase0Fixtures"
ASSEMBLY = "e7950e725f6187a019598a705a3b64635e595919"
SOURCE_BINDINGS = (
    ("produkt/App", "34fe0d7757404758365ce25ab7bcc76ce1bffd49", "e3bc8a9c490926e187da9806f6ad7e0a7b451b8e"),
    ("produkt/Packages", "34fe0d7757404758365ce25ab7bcc76ce1bffd49", "34d944e9938ee092d466c086e475ec78925e3d91"),
    ("produkt/vertraege", "02ffab7769d622ffd40ccea049f5860f94ab3844", "8bd21e1de451e897bc1f75d5c995efaa47f98d9c"),
    ("produkt/werkzeuge/referenz", "02ffab7769d622ffd40ccea049f5860f94ab3844", "ea3cc768b6b5e80a2f6e5019020b89f16e9c2e9c"),
    ("produkt/werkzeuge/referenz_phase0", "02ffab7769d622ffd40ccea049f5860f94ab3844", "bccac813df4f13e936ad6af18d74ced1ce13f82a"),
    ("produkt/werkzeuge/steuerung", "e4a8f442272b75cfa0e1f7fd46c2d793b1fbd2ca", "15d6592b2918fcaf26a0334f1510285228b81d82"),
)
EXPECTED_COUNTS = {"packages": 435, "swiftdata": 32, "ui": 21}
NORMATIVE_PATHS = {
    FIXTURES + "/" + name for name in
    ("minimalmanifest.md", "manifest.json", "cases.json", "sources.json", "technical-vectors.json")
} | {
    "produkt/werkzeuge/referenz_phase0/tests/fixtures/" + name for name in
    ("manifest.json", "cases.json", "sources.json", "technical-vectors.json")
} | {
    "produkt/App/ChnobelTests/Phase0Fixtures/manifest.json",
    "produkt/App/ChnobelTests/Phase0Fixtures/cases.json",
    "MASTERPROMPT.md",
    "docs/adr/0006-verfahrensverschlankung.md",
    "docs/adr/0007-minimalmanifest-abschluss.md",
    "docs/adr/0008-technische-schliessung-minimalmanifest.md",
    "docs/adr/0009-windows-recovery-runner.md",
}


def sha256(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def _unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Doppelter Vertragsschluessel: " + key)
        result[key] = value
    return result


def _original_contract() -> dict:
    raw = CONTRACT.read_bytes()
    original = json.loads(raw, object_pairs_hook=_unique_object)
    if sha256(raw) != phase0_source_revision.CONTRACT_SHA256:
        raise ValueError("Originalvertrag nicht unveraendert")
    return original


def contract() -> dict:
    """Prospective expectations for all consumers, including the native driver."""
    original = _original_contract()
    return original | {"tests": _store_test_inventory(original["tests"])}


def _bound_paths(rows: list, expected: set[str]) -> None:
    if not isinstance(rows, list) or len(rows) != len(expected):
        raise ValueError("Unvollstaendige Dateibindung")
    paths = [row["path"] for row in rows]
    if len(set(paths)) != len(paths) or set(paths) != expected:
        raise ValueError("Fremde/doppelte/fehlende Dateibindung")


def _regular_file(root: Path, relative: str) -> Path:
    path = root / relative
    for part in (path, *path.parents):
        if part == root.parent:
            break
        if part.is_symlink() or getattr(part, "is_junction", lambda: False)():
            raise ValueError("Umgeleiteter Snapshot-Pfad: " + relative)
    if not path.is_file():
        raise ValueError("Snapshot-Datei fehlt: " + relative)
    return path


def inventory(root: Path = ROOT) -> dict:
    """Grammar discovery, not native discovery; retain file, module and suite."""
    from tree_sitter import Language, Parser
    import tree_sitter_swift
    parser = Parser(Language(tree_sitter_swift.language()))
    groups = {k: [] for k in ("packages", "swiftdata", "ui")}
    for lane, directory in (("packages", "produkt/Packages/Tests"),
                            ("swiftdata", "produkt/App/ChnobelTests"),
                            ("ui", "produkt/App/ChnobelUITests")):
        for path in sorted((root / directory).rglob("*.swift")):
            raw = path.read_bytes()
            tree = parser.parse(raw)
            if tree.root_node.has_error:
                raise ValueError("Swift-Testgrammatik ungueltig: " + path.name)
            module = path.relative_to(root / directory).parts[0] if lane == "packages" else Path(directory).name
            def walk(node, suites=(), xctest=False):
                if node.type == "class_declaration":
                    name = node.child_by_field_name("name")
                    if name is not None:
                        suites = (*suites, name.text.decode())
                        xctest = b"XCTestCase" in node.text.split(b"{", 1)[0]
                if node.type == "function_declaration":
                    name = node.child_by_field_name("name").text.decode()
                    modifiers = b" ".join(n.text for n in node.named_children if n.type == "modifiers").decode()
                    framework = "swift-testing" if re.search(r"@Test\b", modifiers) else None
                    if xctest and (name.startswith("test") or "@objc" in modifiers):
                        framework = "xctest"
                    if framework:
                        if xctest and not name.startswith("test") and ("#selector(" + name + ")").encode() not in raw:
                            raise ValueError("Unregistrierter XCTest-Selector")
                        local_id = ".".join((*suites, name))
                        groups[lane].append({"id": module + "." + local_id,
                            "testId": local_id, "module": module, "suite": ".".join(suites), "name": name,
                            "file": path.relative_to(root).as_posix(), "framework": framework,
                            "definitionSha256": sha256(node.text)})
                    return
                for child in node.named_children:
                    walk(child, suites, xctest)
            walk(tree.root_node)
    result = {}
    for lane, rows in groups.items():
        ids = [r["id"] for r in rows]
        if not ids or len(set(ids)) != len(ids):
            raise ValueError("Leeres/doppeltes qualifiziertes Inventar")
        result[lane] = {"expected": len(rows), "definitions": sorted(rows, key=lambda r: r["id"])}
    return result


def _store_test_inventory(historical: dict) -> dict:
    """Bind only the two extended test bodies for the bed8676 app tree."""
    pins = {
        "ChnobelTests.Phase0StoreTests.checkpointFailurePreservesPriorPageAndBlocksContinuation": (
            "7aeee2779a758a4108c37ff427a7744f37acc5b6ab7d0656613ebc52ef9fad7e",
            "f33a2d478fde3bd9004c796ad0d443fa128db1340f892658ed576c6d0615e7bf"),
        "ChnobelTests.Phase0StoreTests.failureBeforeCommitRollsBackDraftAndDatabase": (
            "80659101c52fd2c040006a79b90d1faf394779aa221ac1907a6f587268db5787",
            "fd5793790a50fc630468607fcdfcdfb28b034dfc32ab7d3afca4acedcd24a0b3"),
    }
    expected = deepcopy(historical)
    definitions = expected["swiftdata"]["definitions"]
    for identity, (old, new) in pins.items():
        rows = [row for row in definitions if row["id"] == identity]
        if (len(rows) != 1 or rows[0]["file"] != "produkt/App/ChnobelTests/Phase0StoreTests.swift"
                or rows[0]["definitionSha256"] != old):
            raise ValueError("Historische Speicherprobe abweichend: " + identity)
        rows[0]["definitionSha256"] = new
    return expected


def coverage(root: Path, tests: dict) -> dict:
    manifest = json.loads((root / FIXTURES / "manifest.json").read_bytes())
    vectors = json.loads((root / FIXTURES / "technical-vectors.json").read_bytes())
    cases = json.loads((root / FIXTURES / "cases.json").read_bytes())
    # A local suite name is not globally unique across targets.
    def lookup(lane, test_id):
        matches = [r for r in tests[lane]["definitions"] if r["testId"] == test_id]
        if len(matches) != 1:
            raise ValueError("Fehlende/mehrdeutige normative Testzuordnung")
        return matches[0]
    by_file = {}
    for g in tests.values():
        for row in g["definitions"]:
            by_file.setdefault(row["file"], set()).add(row["name"])
    # Preserve the complete old source denominator, including repairs.
    for group in manifest["legacyRequiredTests"]["tests"].values():
        for path, names in group["files"].items():
            if not set(names) <= by_file.get(path, set()):
                raise ValueError("Alte Pflichtidentitaeten fehlen")
    case_map = {}
    for lane in ("packages", "swiftData", "ui"):
        for entry in manifest["nativeRequiredTests"][lane]:
            row = lookup("swiftdata" if lane == "swiftData" else lane, entry["testId"])
            if "caseId" in entry:
                case_map[entry["caseId"]] = row["id"]
    for identity in manifest["runContracts"]["gateChecker.swift"]["definition"]["caseIds"]:
        case_map[identity] = lookup("packages", "Phase0GateTests." + identity.replace("-", "_"))["id"]
    vector_map = {e["vectorId"]: lookup("packages", e["testId"])["id"] for e in manifest["technicalRequiredTests"]}
    deferred = {key: lookup("packages", "Phase0DeferredTests." + key.replace("-", "_"))["id"] for key in manifest["deferredCaseMap"]}
    policies = [r["id"] for g in tests.values() for r in g["definitions"] if r["suite"] == "Phase0PolicyTests"]
    case_ids = [c["id"] for c in cases["cases"]]
    vector_ids = [v["id"] for group in ("jcs", "pointers", "binding") for v in vectors[group]]
    if (len(case_ids) != 110 or len(set(case_ids)) != 110 or set(case_ids) != set(case_map)
            or len(vector_ids) != 239 or len(set(vector_ids)) != 239 or set(vector_ids) != set(vector_map)
            or len(deferred) != 16 or len(policies) != 3):
        raise ValueError("Normativer Nenner unvollstaendig")
    return {"caseIds": case_ids, "vectorIds": vector_ids, "caseTests": case_map,
            "vectorTests": vector_map, "deferredTests": deferred, "policyTests": sorted(policies),
            "coreCases": manifest["coreCases"], "deferredCaseMap": manifest["deferredCaseMap"],
            "runContracts": manifest["runContracts"], "policyPrecedence": manifest["policyPrecedence"]}


def _transport_directory(token: str, root: Path) -> Path:
    """Require a canonical local directory before the first filesystem lookup."""
    if not token or any(ord(c) < 32 or 127 <= ord(c) <= 159 or 0xD800 <= ord(c) <= 0xDFFF
                        for c in token):
        raise ValueError("Ungueltiger Revisionspfad")
    if os.name == "nt":
        if (not re.match(r"^[a-zA-Z]:\\", token) or "/" in token or "~" in token
                or any(os.path.isreserved(part) for part in token[3:].split("\\"))):
            raise ValueError("Lokaler Windows-Pfad erforderlich")
        parts = token[3:].split("\\")
    elif os.name == "posix" and token.startswith("/") and "\\" not in token:
        parts = token[1:].split("/")
    else:
        raise ValueError("Absoluter lokaler Revisionspfad erforderlich")
    if any(part in ("", ".", "..") for part in parts):
        raise ValueError("Leere oder relative Pfadkomponente")
    folder = Path(token)
    roots = tuple(phase0_source_revision._stat(source) for source in (ROOT, root))
    for parent in reversed((folder, *folder.parents)):
        info = phase0_source_revision._stat(parent)
        if not stat.S_ISDIR(info.st_mode) or not info.st_ino:
            raise ValueError("Revisionspfad ist kein Verzeichnis")
        if any(os.path.samestat(info, source) for source in roots):
            raise ValueError("Revisionsdaten im Checkout")
    if any(folder.resolve(strict=True).is_relative_to(source.resolve(strict=True))
           for source in (ROOT, root)):
        raise ValueError("Revisionsdaten im Checkout")
    return folder


def _revision_inputs(root: Path) -> dict:
    """Transport only. Both pins must originate outside candidate write authority."""
    core = phase0_source_revision
    try:
        sources = core._hex(os.environ["CHNOBEL_REVISION_SOURCES_SHA256"], 64)
        receipt = core._hex(os.environ["CHNOBEL_REVISION_RECEIPT_SHA256"], 64)
        folder = _transport_directory(os.environ["CHNOBEL_REVISION_DIRECTORY"], root)
        return dict(replacement_authority=core._read(folder / "sources.json"),
                    replacement_authority_sha256=sources,
                    preservation=core._read(folder / "preservation.json"),
                    candidate_receipt=core._read(folder / "receipt.json"),
                    candidate_receipt_sha256=receipt)
    except (KeyError, OSError) as error:
        raise ValueError("Externe Revisionsdaten fehlen oder sind nicht lesbar") from error


def verify(binding: dict | None = None, root: Path = ROOT, *, require_clean: bool = False,
           revision_inputs: dict | None = None) -> dict:
    frozen = contract()
    binding = frozen if binding is None else binding
    original = _original_contract()
    expected = original | {"tests": _store_test_inventory(original["tests"])}
    if not phase0_source_revision._same(binding, expected) or not phase0_source_revision._same(frozen, expected):
        raise ValueError("Abweichung vom vorab eingefrorenen Vertrag")
    if (type(binding.get("schemaVersion")) is not int or binding["schemaVersion"] != 1
            or binding.get("assemblyCommit") != ASSEMBLY
            or binding.get("scope") != "SOURCE_PREPARATION_NOT_NATIVE_EVIDENCE"
            or binding.get("native") != "NOT_RUN"
            or any(binding.get(k) is not False for k in
                   ("candidateApproved", "mergeAuthorized", "releaseAuthorized"))):
        raise ValueError("Ungueltige Snapshot-Grenzen")
    sources = [{"path": p, "source": s, "tree": t} for p, s, t in SOURCE_BINDINGS]
    if binding.get("sources") != sources:
        raise ValueError("Die exakten sechs Quellbaeume sind Pflicht")
    paths = set()
    for source in sources:
        for revision in (source["source"], ASSEMBLY):
            if git("rev-parse", revision + ":" + source["path"], root=root).decode().strip() != source["tree"]:
                raise ValueError("Quellprovenienz abweichend: " + source["path"])
        paths.update(git("ls-tree", "-rz", "--name-only", ASSEMBLY, "--", source["path"], root=root)
                     .decode().strip("\0").split("\0"))
    _bound_paths(binding["rawFiles"], paths)
    _bound_paths(binding["normativeFiles"], NORMATIVE_PATHS)
    preserved = set(git("ls-tree", "-rz", "--name-only", ASSEMBLY, "--",
                        "produkt/werkzeuge/ci", root=root).decode().strip("\0").split("\0"))
    _bound_paths(binding["preservedFiles"], preserved)
    # Originalpins bleiben historisch bindend; nur der strikte Kern autorisiert
    # die aktuelle vollstaendige S->C-Quelle. Kein optionaler Altpfad.
    if revision_inputs is None:
        revision_inputs = _revision_inputs(root)
    elif (root.samefile(ROOT) or type(revision_inputs) is not dict
          or set(revision_inputs) != {"replacement_authority", "replacement_authority_sha256",
                                     "preservation", "candidate_receipt", "candidate_receipt_sha256"}
          or any(value is None for value in revision_inputs.values())):
        raise ValueError("Explizite Eingaben nur vollstaendig fuer separate Pruefkopien")
    source_report = phase0_source_revision.verify_revision(original, root, require_clean=require_clean,
                                                           **revision_inputs)
    if [row["tree"] for row in source_report["sources"] if row["path"] == "produkt/App"] != [
            "298a44464680b02f5b0e101dd1a31eaa522ccf50"]:
        raise ValueError("Fremder App-Quellbaum fuer Speicherrevision")
    for row in binding["preservedFiles"] + binding["normativeFiles"]:
        if sha256(_regular_file(root, row["path"]).read_bytes()) != row["sha256"]:
            raise ValueError("Historische/Normquelle veraendert: " + row["path"])
    for row in binding["preservedFiles"]:
        if sha256(git("show", ASSEMBLY + ":" + row["path"], root=root)) != row["sha256"]:
            raise ValueError("Historischer Helfer neu gebunden: " + row["path"])
    tests = inventory(root)
    if {k: v["expected"] for k, v in tests.items()} != EXPECTED_COUNTS:
        raise ValueError("Native Definitionsnenner abweichend")
    if tests != binding["tests"] or coverage(root, tests) != binding["coverage"]:
        raise ValueError("Vorab gebundene Test-/Policyinventur abweichend")
    reviews = archived_verdicts(historical_contract(), root)
    dirty = bool(git("status", "--porcelain", root=root).strip())
    if require_clean and dirty:
        raise ValueError("Ausfuehrungsbeleg verlangt sauberen Commit")
    head = git("rev-parse", "HEAD", root=root).decode().strip()
    return {"checkoutSha": head, "dirty": dirty, "contractSha256": sha256(CONTRACT.read_bytes()),
            "expected": {k: v["expected"] for k, v in tests.items()},
            "sourceTrees": source_report["sources"],
            "rawFiles": len(binding["rawFiles"]),  # Historischer Kompatibilitaetszaehler, nicht aktueller Umfang.
            "rawFilesScope": source_report["rawFilesScope"], "revision": source_report["revision"],
            "historicalFailures": reviews, "native": "NOT_RUN", "integrationBlocked": True,
            "mergeAuthorized": False, "releaseAuthorized": False}


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--require-clean", action="store_true")
    args = p.parse_args()
    print(json.dumps(verify(require_clean=args.require_clean), sort_keys=True))
