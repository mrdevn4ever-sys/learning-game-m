"""Additive Phase0-03-Quellgates. Keine Swift-Semantik, kein nativer Testlauf."""
from __future__ import annotations
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess

from generate_project import APP, project
from verify_static import ROOT, PACKAGES, AuditError, require, check_project, syntax_checks

FIXTURES = PACKAGES / "Tests/EvidenceKitTests/Phase0Fixtures"
BINDINGS = Path(__file__).with_name("phase0-source-bindings.json")

# Vollstaendige feste Erhaltungsorte der Originale, keine Such-/Fallbackliste.
# Die sieben Vertragsoriginale sind NICHT die heutigen Root-/Indexdateien.
# Ihre unveraenderten Originaldigests stehen weiterhin nur in BINDINGS.
LEGACY_SOURCE_REVISION = "c1ad063851f568eb3e376fdb7ca7802a59cb0d1b"
LEGACY_LOCATIONS = (
    ("produkt/App/ChnobelTests/NotebookStoreTests.swift", "produkt/App/ChnobelTests/NotebookStoreTests.swift"),
    ("produkt/App/ChnobelTests/RepairSessionTests.swift", "produkt/App/ChnobelTests/RepairSessionTests.swift"),
    ("produkt/App/ChnobelUITests/NotebookUITests.swift", "produkt/App/ChnobelUITests/NotebookUITests.swift"),
    ("produkt/App/ChnobelUITests/RepairNotebookUITests.swift", "produkt/App/ChnobelUITests/RepairNotebookUITests.swift"),
    ("produkt/App/Tools/test_repair_static.py", "produkt/App/Tools/test_repair_static.py"),
    ("produkt/App/Tools/test_static.py", "produkt/App/Tools/test_static.py"),
    ("produkt/Packages/Tests/CoreDomainTests/TruthTests.swift", "produkt/Packages/Tests/CoreDomainTests/TruthTests.swift"),
    ("produkt/Packages/Tests/EvidenceKitTests/EvidenceTests.swift", "produkt/Packages/Tests/EvidenceKitTests/EvidenceTests.swift"),
    ("produkt/Packages/Tests/InputKitTests/InputTests.swift", "produkt/Packages/Tests/InputKitTests/InputTests.swift"),
    ("produkt/Packages/Tests/LearningEngineTests/ActorAnchorTests.swift", "produkt/Packages/Tests/LearningEngineTests/ActorAnchorTests.swift"),
    ("produkt/Packages/Tests/LearningEngineTests/AnswerCurrencyTests.swift", "produkt/Packages/Tests/LearningEngineTests/AnswerCurrencyTests.swift"),
    ("produkt/Packages/Tests/LearningEngineTests/LearningTests.swift", "produkt/Packages/Tests/LearningEngineTests/LearningTests.swift"),
    ("produkt/Packages/Tests/ObservationLogTests/LedgerTests.swift", "produkt/Packages/Tests/ObservationLogTests/LedgerTests.swift"),
    ("produkt/Packages/Tests/RecognitionKitTests/RecognitionTests.swift", "produkt/Packages/Tests/RecognitionKitTests/RecognitionTests.swift"),
    ("produkt/Packages/Tests/TaskEngineTests/RepairContractTests.swift", "produkt/Packages/Tests/TaskEngineTests/RepairContractTests.swift"),
    ("produkt/Packages/Tests/TaskEngineTests/TaskTests.swift", "produkt/Packages/Tests/TaskEngineTests/TaskTests.swift"),
    ("produkt/vertraege/README.md", "produkt/vertraege/v0/README.original.md"),
    ("produkt/vertraege/beispiele/spur-korrigierte-fehllesung.json", "produkt/vertraege/v0/beispiele/spur-korrigierte-fehllesung.json"),
    ("produkt/vertraege/beispiele/sum15.result.json", "produkt/vertraege/v0/beispiele/sum15.result.json"),
    ("produkt/vertraege/beispiele/sum15.ten.json", "produkt/vertraege/v0/beispiele/sum15.ten.json"),
    ("produkt/vertraege/belegstatus.schema.json", "produkt/vertraege/v0/belegstatus.schema.json"),
    ("produkt/vertraege/beweisregel.schema.json", "produkt/vertraege/v0/beweisregel.schema.json"),
    ("produkt/vertraege/ereignis.schema.json", "produkt/vertraege/v0/ereignis.schema.json"),
)


def legacy_raw_bytes(root, relative):
    """Nur regulaere Dateien ohne Umleitung in irgendeiner Pfadkomponente."""
    path = Path(root).absolute() / relative
    try:
        for component in reversed((path, *path.parents)):
            info = component.lstat()
            require(not stat.S_ISLNK(info.st_mode) and
                    not getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT,
                    "Umgeleiteter Originalort: " + str(component))
            require(stat.S_ISREG(info.st_mode) if component == path else stat.S_ISDIR(info.st_mode),
                    "Kein regulaerer Originalort: " + str(component))
        require(info.st_nlink == 1, "Mehrfach verlinkter Originalort: " + relative)
        require(path.resolve(strict=True) == path, "Aufgeloester Originalort weicht ab: " + relative)
        return path.read_bytes()
    except OSError as error:
        raise AuditError("Originalort nicht lesbar: " + relative) from error


def check_legacy_locations(bindings, root=ROOT, locations=LEGACY_LOCATIONS):
    """Prueft alle Originalpins an festen Orten, nicht die heutigen Rootfassungen."""
    require(bindings.get("base") == LEGACY_SOURCE_REVISION, "Falsche historische Quellrevision")
    require(isinstance(locations, (tuple, list)) and len(locations) == 23,
            "Unvollstaendige historische Ortszuordnung")
    require(all(isinstance(row, (tuple, list)) and len(row) == 2 and
                all(isinstance(value, str) for value in row) for row in locations),
            "Ungueltige historische Ortszuordnung")
    pairs = tuple(tuple(row) for row in locations)
    require(len({row[0] for row in pairs}) == 23 and len({row[1] for row in pairs}) == 23,
            "Doppelte historische Ortszuordnung")
    require(set(pairs) == set(LEGACY_LOCATIONS), "Fremde historische Ortszuordnung")
    items = bindings.get("legacyFiles")
    require(isinstance(items, list) and len(items) == 23, "Unvollstaendige Originalbindungen")
    require(all(isinstance(item, dict) and set(item) == {"path", "worktreeSha256", "gitSha256"}
                and all(isinstance(value, str) for value in item.values()) for item in items),
            "Ungueltige Originalbindung")
    require(len({item["path"] for item in items}) == 23 and
            {item["path"] for item in items} == {row[0] for row in LEGACY_LOCATIONS},
            "Fehlende, fremde oder doppelte Originalpfade")
    locations_by_path = dict(pairs)
    rows = []
    for item in items:
        original = item["path"]
        checked = locations_by_path[original]
        expected = item["worktreeSha256"]
        require(re.fullmatch(r"[0-9a-f]{64}", expected) is not None and
                item["gitSha256"] == expected, "Abweichende historische Originaldigests: " + original)
        actual = digest(legacy_raw_bytes(root, checked))
        require(actual == expected, "Altregression geaendert: " + original + " -> " + checked)
        rows.append({"originalPath": original, "checkedPath": checked,
                     "sourceRevision": LEGACY_SOURCE_REVISION,
                     "originalSha256": expected, "checkedRawSha256": actual})
    return rows


def digest(data):
    return hashlib.sha256(data).hexdigest()


def sources():
    return {p.relative_to(ROOT).as_posix(): p.read_text(encoding="utf-8")
            for p in sorted([*APP.rglob("*.swift"), *PACKAGES.rglob("*.swift")])}


def declarations(texts):
    from tree_sitter import Language, Parser
    import tree_sitter_swift
    parser = Parser(Language(tree_sitter_swift.language()))
    result = []
    for path, text in texts.items():
        if "/Tests/" not in path and "ChnobelTests/" not in path and "ChnobelUITests/" not in path:
            continue
        tree = parser.parse(text.encode())
        require(not tree.root_node.has_error, "Syntaxfehler in Testdefinition: " + path)
        def walk(node, suite="", xctest=False):
            if node.type == "class_declaration":
                name = node.child_by_field_name("name")
                if name is not None:
                    suite = name.text.decode()
                    header = node.text.split(b"{", 1)[0]
                    xctest = b"XCTestCase" in header
            if node.type == "function_declaration":
                name = node.child_by_field_name("name").text.decode()
                modifiers = b" ".join(n.text for n in node.named_children if n.type == "modifiers").decode()
                kind = "Swift Testing" if re.search(r"@Test\b", modifiers) else None
                if xctest and (name.startswith("test") or "@objc" in modifiers):
                    kind = "XCTest"
                if kind:
                    result.append({"id": (suite + "." if suite else "") + name, "name": name, "suite": suite,
                                   "path": path, "line": node.start_point.row + 1,
                                   "framework": kind, "definitionSha256": digest(node.text),
                                   "body": node.text.decode(), "execution": "NOT_RUN"})
                return
            for child in node.named_children:
                walk(child, suite, xctest)
        walk(tree.root_node)
    ids = [r["id"] for r in result]
    require(len(ids) == len(set(ids)), "Doppelte qualifizierte Testidentitaet")
    return result


def check_test_inventory(manifest, texts):
    rows = declarations(texts)
    by_id = {r["id"]: r for r in rows}
    required = {}
    case_map = {}
    for lane in ("packages", "swiftData", "ui"):
        expected = manifest["nativeRequiredTests"][lane]
        for entry in expected:
            require(entry["testId"] in by_id, "Pflichttest fehlt: " + entry["testId"])
            body = by_id[entry["testId"]]["body"]
            if "caseId" in entry:
                require('"' + entry["caseId"] + '"' in body, "Falsche Fallverdrahtung: " + entry["testId"])
                case_map[entry["caseId"]] = {"lane": lane, "testId": entry["testId"], "execution": "NOT_RUN"}
            required[lane] = [e["testId"] for e in expected]
    for entry in manifest["technicalRequiredTests"]:
        require(entry["testId"] in by_id, "Technischer Test fehlt: " + entry["testId"])
        require('"' + entry["vectorId"] + '"' in by_id[entry["testId"]]["body"], "Falscher technischer Vektor")
        required.setdefault(entry["lane"], []).append(entry["testId"])
    for case in manifest["runContracts"]["gateChecker.swift"]["definition"]["caseIds"]:
        test_id = "Phase0GateTests." + case.replace("-", "_")
        require(test_id in by_id and '"' + case + '"' in by_id[test_id]["body"], "Gatefall fehlt")
        case_map[case] = {"lane": "gateChecker.swift", "testId": test_id, "execution": "NOT_RUN"}
    require(set(case_map) == set(manifest["caseIds"]) and len(case_map) == 110, "110-Fallinventar unvollstaendig")
    deferred = []
    for key in manifest["deferredCaseMap"]:
        test_id = "Phase0DeferredTests." + key.replace("-", "_")
        require(test_id in by_id and '"' + key + '"' in by_id[test_id]["body"], "Enthaltungsprobe fehlt: " + key)
        deferred.append(test_id)
    ui = texts["produkt/App/ChnobelUITests/Phase0UITests.swift"]
    selectors = re.findall(r"#selector\((\w+)\)", ui)
    require(selectors == [e["name"] for e in manifest["nativeRequiredTests"]["ui"]], "UI-Selectorregistrierung stimmt nicht")
    require("override class var defaultTestSuite" in ui and "suite.addTest" in ui, "UI-Suite nicht registriert")
    for group in manifest["legacyRequiredTests"]["tests"].values():
        for path, names in group["files"].items():
            actual = {r["name"] for r in rows if r["path"] == path}
            require(set(names) <= actual, "Historische native Identitaeten fehlen: " + path)
    runner = texts["produkt/Packages/Tests/EvidenceKitTests/Phase0FixtureRunner.swift"]
    require('if id == "P0-D08"' in runner and 'try policyCopy(' in runner and
            'PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE' in runner, "Historische D08-Ausnahme fehlt")
    for name in ["ADR0007RedundantCopyPreservesCompleteRoot", "ADR0007NeverUnionsIncompleteRoots", "ADR0007UnprovenAliasAbstains"]:
        require("Phase0PolicyTests." + name in by_id, "Prospektive Policyprobe fehlt")
    case_map["P0-D08"]["oracleStatus"] = "PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE"
    case_map["P0-D08"]["prospectivePolicyTest"] = "Phase0PolicyTests.ADR0007RedundantCopyPreservesCompleteRoot"
    clean = [{k: v for k, v in r.items() if k != "body"} for r in rows]
    return {"definitions": clean, "required": required, "cases": case_map, "deferred": deferred,
            "counts": dict(collections.Counter("package" if "/Packages/" in r["path"] else "ui" if "UITests/" in r["path"] else "swiftData" for r in rows))}


def check_wiring(texts):
    prefix = "produkt/Packages/Sources/EvidenceKit/"
    required = {
        prefix + "Phase0Contract.swift": ["bindingData.map", "try structure.finish()", "try external.finish()", "contract_binding", "transport_binding", "input_binding", 'for (i,event) in request["events"]', 'path:prefix + "/events/"', 'restore ? "/request"', "utf8.elementsEqual", "Phase0EventSchema.text"],
        prefix + "Phase0Evaluator.swift": ["Phase0Validated.read", "restore:true", "var replay = Phase0Replay", "try identify()", 'case "action.undone": undo(e)', "P1-UNDO-MULTIGAP", "P1-COVERAGE-MULTISOURCE", "derivedFrom", "dependencies.isDisjoint", "currentDefinitive", 'let decision = values.contains(.no)'],
        prefix + "Phase0JSON.swift": ["jcs_utf8", "jcs_duplicate_key", "jcs_unicode", "jcs_number_range", "utf16.lexicographicallyPrecedes", "utf8.elementsEqual", "pointer_unresolvable"],
        prefix + "Phase0Evidence.swift": ["releaseAuthorized\":.bool(false)", "expectedBinding", "run_contract_binding", "compareCandidate", "skipped_required", "failed_required", "executed"],
        "produkt/App/Chnobel/ChnobelApp.swift": ["Phase0RootView()", "LegacyNotebookRootView()", 'contains("--phase0")'],
        "produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift": ["SecItemCopyMatching", "SecItemUpdate", "kSecAttrSynchronizable", "ThisDeviceOnly", "Phase0Store.restore", '"profileId"', '"streamId"', '"revision"', "context.autosaveEnabled=false", "context.rollback()", "uncertainNewerCommit", "unboundArchive"],
        "produkt/App/Chnobel/Phase0Session.swift": ["store.load()", "store.save(request:", "snapshot=saved", "report:Phase0Report", "requiresNewContext", '"interruption"', '"input.captured"', '"answer.committed"', '"response.retracted"', '"material.moved"', '"action.undone"', '"support.presented"', '"attempt.closed"', "syntheticCorrection", "#if DEBUG"],
        "produkt/App/Chnobel/Views/Phase0NotebookView.swift": ["session.report.claims", 'claim["text"].text', "session.help()", "session.undo()", "session.submit()", "session.finish()", "phase0-unlogged-hint", "Handschrifterkennung ist ausgeschaltet", "#if DEBUG"],
        "produkt/Packages/Package.swift": ['.executable(name: "phase0-export"', '.executableTarget(name: "Phase0Export"', '.copy("Phase0Fixtures")'],
        "produkt/Packages/Sources/Phase0Export/Phase0Export.swift": ["Phase0Evaluator.evaluate", "Phase0Store.restore", "Phase0Evidence.validate", "standardOutput", "standardError", "exit(2)"],
    }
    for path, tokens in required.items():
        require(path in texts, "Phase0-Quelle fehlt: " + path)
        for token in tokens:
            require(token in texts[path], "Quellverdrahtung fehlt: " + path + " / " + token)
    store = texts["produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift"]
    require(store.index("try context.save()") < store.index("try checkpoints.publish"), "Checkpoint vor DB-Commit")
    session = texts["produkt/App/Chnobel/Phase0Session.swift"]
    require(session.index("let saved=try store.save") < session.index("snapshot=saved"), "UI vor Save publiziert")
    forbidden = r'Bundle\.module|Phase0Fixtures|cases\.json|technical-vectors\.json|fullExpectedRef|"P0-[CDPRIBG][0-9]+"|\b(?:URLSession|URLRequest|NWConnection)\b'
    for path, text in texts.items():
        if "/Sources/" in path or "/Chnobel/" in path:
            require(not re.search(forbidden, text), "Oracle-/Netzzugriff im Produkt: " + path)
    return "PASS_SOURCE_ONLY"


def check_resources(model):
    check_project(model)
    objects = model["objects"]
    test = next(o for o in objects.values() if o.get("name") == "ChnobelTests" and o["isa"] == "PBXNativeTarget")
    products = {objects[key]["productName"] for key in test["packageProductDependencies"]}
    require("EvidenceKit" in products, "Restoretests erreichen neuen Kern nicht")
    resources = next(objects[key] for key in test["buildPhases"] if objects[key]["isa"] == "PBXResourcesBuildPhase")
    paths = [objects[objects[key]["fileRef"]]["path"] for key in resources["files"]]
    require(paths == ["ChnobelTests/Phase0Fixtures/cases.json", "ChnobelTests/Phase0Fixtures/manifest.json"], "Restore-Testressourcen fehlen")
    from openstep_parser import OpenStepDecoder
    with (APP / "Chnobel.xcodeproj/project.pbxproj").open(encoding="utf-8") as handle:
        parsed = OpenStepDecoder.ParseFromFile(handle)
    require(parsed == model, "Unabhaengiger OpenStep-Readback weicht ab")


def audit():
    bindings = json.loads(BINDINGS.read_text(encoding="utf-8"))
    for name, expected in bindings["normativeRawSha256"].items():
        require(digest((FIXTURES / name).read_bytes()) == expected, "Geaenderte Normbytes: " + name)
    for name in ("cases.json", "manifest.json"):
        require((APP / "ChnobelTests/Phase0Fixtures" / name).read_bytes() == (FIXTURES / name).read_bytes(), "Fremde Restorefixture")
    legacy = check_legacy_locations(bindings)
    schema = PACKAGES / "Sources/EvidenceKit/Phase0EventSchema.swift"
    schema_raw_digest = digest(schema.read_bytes())
    # Zwei explizit gebundene Rohdarstellungen der NEU generierten Swift-Datei:
    # Autoren-CRLF auf Windows und Git-LF gemaess bestehendem eol=lf. Keine
    # Normalisierung der eingefrorenen Normfixtures oder alten Testdateien.
    require(schema_raw_digest in {bindings["eventSchemaAdaptationGitLfSha256"], bindings["eventSchemaAdaptationAuthoredCrlfSha256"]}, "Ereignisnormalform geaendert")
    texts = sources()
    manifest = json.loads((FIXTURES / "manifest.json").read_text(encoding="utf-8"))
    cases = json.loads((FIXTURES / "cases.json").read_text(encoding="utf-8"))
    vectors = json.loads((FIXTURES / "technical-vectors.json").read_text(encoding="utf-8"))
    require(len(cases["cases"]) == 110 and len(set(c["id"] for c in cases["cases"])) == 110, "Falscher Fallnenner")
    require({k: len(vectors[k]) for k in ("jcs", "pointers", "binding")} == {"jcs": 68, "pointers": 21, "binding": 150}, "Falscher technischer Nenner")
    check_wiring(texts)
    inventory = check_test_inventory(manifest, texts)
    check_resources(project())
    parsed = syntax_checks([ROOT / path for path in texts])
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    dirty = subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT, text=True)
    return {"status": "PASS_STATIC_ONLY", "sourceCommit": head, "dirty": bool(dirty),
            "sourceDigests": {p: digest((ROOT / p).read_bytes()) for p in texts},
            "legacyByteEqual": len(legacy), "legacyLocations": legacy,
            "normativeByteEqual": len(bindings["normativeRawSha256"]),
            "grammarOnlyFiles": parsed, "openStepReadback": "PASS", "native": "NOT_RUN",
            "eventSchemaCheckoutRawSha256": schema_raw_digest,
            "eventSchemaGitLfSha256": bindings["eventSchemaAdaptationGitLfSha256"],
            "candidateApproved": False, "releaseAuthorized": False, "inventory": inventory}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args()
    require(not args.report.resolve().is_relative_to(ROOT.resolve()), "Bericht muss ausserhalb des Repositories liegen")
    result = audit()
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k not in ("inventory", "sourceDigests")}, ensure_ascii=False))
    print(json.dumps({"preparedNotExecuted": result["inventory"]["counts"], "requiredCases": len(result["inventory"]["cases"]), "deferred": len(result["inventory"]["deferred"])}, ensure_ascii=False))

if __name__ == "__main__":
    main()
