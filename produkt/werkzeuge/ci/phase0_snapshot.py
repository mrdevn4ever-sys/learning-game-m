"""Prospektive Phase0-03-Bindung. Historischer Vertrag bleibt unveraendert."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
import re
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


def contract() -> dict:
    return json.loads(CONTRACT.read_bytes(), object_pairs_hook=_unique_object)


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


def verify(binding: dict | None = None, root: Path = ROOT, *, require_clean: bool = False) -> dict:
    frozen = contract()
    binding = frozen if binding is None else binding
    if binding != frozen:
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
    source_report = phase0_source_revision.verify_revision(binding, root, require_clean=require_clean)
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
