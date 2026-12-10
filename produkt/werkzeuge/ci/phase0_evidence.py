"""Strict structural reporter checks; synthetic checks are not native evidence.

Accepted identities: a full module.suite.method, or a method/local test ID
with an explicit, consistent module-qualified classname/bundle context.
Unknown reporter formats fail closed; never infer a module from a unique leaf.
The caller must supply the pre-run verified snapshot, not observed results.
"""
from __future__ import annotations
from collections import Counter
import math
from pathlib import Path
import re
import xml.etree.ElementTree as ET


_IDENTIFIER = r"[A-Za-z_][A-Za-z_0-9]*"


def normalise(value: str) -> str:
    if not isinstance(value, str):
        raise ValueError("Reporteridentitaet ist kein Text")
    value = value.removesuffix("()").replace("/", ".")
    if not re.fullmatch(_IDENTIFIER + r"(?:\." + _IDENTIFIER + r")*", value):
        raise ValueError("Ungueltige Reporteridentitaet: " + value)
    return value


def expected_rows(group: dict) -> list[dict]:
    rows = group.get("definitions")
    count = group.get("expected")
    if type(count) is not int or count <= 0 or not isinstance(rows, list) or len(rows) != count:
        raise ValueError("Leerer oder unvollstaendiger Pflichtnenner")
    for row in rows:
        if not isinstance(row, dict) or any(not isinstance(row.get(k), str)
                for k in ("id", "testId", "module", "suite", "name", "framework")):
            raise ValueError("Unvollstaendige Sollidentitaet")
        local = ".".join(filter(None, (row["suite"], row["name"])))
        if (not re.fullmatch(_IDENTIFIER, row["module"])
                or not re.fullmatch(_IDENTIFIER, row["name"])
                or row["testId"] != local or row["id"] != row["module"] + "." + local
                or normalise(row["id"]) != row["id"]
                or row["framework"] not in {"xctest", "swift-testing"}):
            raise ValueError("Widerspruechliche Sollidentitaet")
    if len({r["id"] for r in rows}) != len(rows):
        raise ValueError("Doppelte Sollidentitaet")
    return rows


def resolve_identity(name: str, context: list[str], rows: list[dict]) -> str:
    name = normalise(name)
    prefixes = [normalise(c) for c in context]
    matches = []
    for row in rows:
        identity, parent = row["id"], row["id"].rsplit(".", 1)[0]
        # Every supplied context must agree, even for an already qualified ID.
        if any(not identity.startswith(p + ".") for p in prefixes):
            continue
        if (name == identity
                or (prefixes and name == row["testId"])
                or (parent in prefixes and name == row["name"])):
            matches.append(identity)
    if len(matches) != 1:
        raise ValueError("Fehlende/mehrdeutige qualifizierte Reporteridentitaet: " + name)
    return matches[0]


def check_emitter_shape(root, framework: str | None) -> None:
    """Recognise only the bare-root Swift 6.3 release emitter structures.

    SwiftPM XUnitGenerator.generate emits no aggregate counters and no skipped
    counter. Swift Testing Event.JUnitXMLRecorder emits a skipped suite counter.
    This is a format-specific field contract, never a missing-counter default.
    The existing fully counted format remains separate and equally strict.
    """
    if framework not in {"xctest", "swift-testing"} or len(root) != 1:
        raise ValueError("Unbekanntes xUnit-Aggregatformat")
    suite = root[0]
    fields = {"name", "errors", "tests", "failures", "time"}
    if framework == "swift-testing":
        fields.add("skipped")
    if suite.tag != "testsuite" or set(suite.attrib) != fields or suite.get("name") != "TestResults":
        raise ValueError("Unbekanntes Swift-Emitterformat")

    def duration(node):
        value = node.get("time", "")
        if (not re.fullmatch(r"[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?", value)
                or not math.isfinite(float(value))):
            raise ValueError("Fehlende/ungueltige Emitterdauer")

    duration(suite)
    for case in suite:
        if case.tag != "testcase" or set(case.attrib) != {"classname", "name", "time"}:
            raise ValueError("Unbekannte Swift-Emitterfallstruktur")
        # Swift Testing omits time for skipped or unfinished cases. Neither is
        # a completed success, even if a contradictory suite claims zero skips.
        duration(case)


def xml_cases(path: Path, framework: str | None = None) -> list:
    root = ET.parse(path).getroot()
    if root.tag not in {"testsuites", "testsuite"}:
        raise ValueError("Unbekanntes xUnit-Format")
    if any(list(root.iter(tag)) for tag in ("error", "failure", "skipped")):
        raise ValueError("Suite/Test fehlgeschlagen oder uebersprungen")
    emitter = root.tag == "testsuites" and not root.attrib
    if emitter:
        check_emitter_shape(root, framework)
    suites = [s for s in root.iter() if s.tag in {"testsuite", "testsuites"}]
    if not any(s.tag == "testsuite" for s in suites):
        raise ValueError("xUnit-Suite fehlt")
    for suite in suites:
        if emitter and suite is root:
            # The validated emitter has exactly one suite; no aggregate totals
            # are claimed. Its explicit suite count must still match the cases.
            continue
        required = ("errors", "failures") if emitter and framework == "xctest" else ("errors", "failures", "skipped")
        for key in required:
            if suite.get(key) != "0":
                raise ValueError("xUnit-Fehlerzaehler fehlt/ungleich null: " + key)
        if "disabled" in suite.attrib and suite.get("disabled") != "0":
            raise ValueError("xUnit-Suite deaktiviert")
        count = suite.get("tests", "")
        if not re.fullmatch(r"0|[1-9][0-9]*", count) or int(count) != len(suite.findall(".//testcase")):
            raise ValueError("xUnit-Nenner fehlt/widerspruechlich")
        for key in ("status", "result"):
            if key in suite.attrib and suite.get(key) not in {"run", "passed", "Passed"}:
                raise ValueError("xUnit-Suite nicht bestanden")
    rows = []

    def walk(node):
        if node.tag == "testcase":
            for key in ("errors", "failures", "skipped", "disabled"):
                if key in node.attrib and node.get(key) != "0":
                    raise ValueError("xUnit-Fallfehler trotz positiver Suite")
            if node.get("status", "run") not in {"run", "passed"}:
                raise ValueError("Test nicht ausgefuehrt")
            if "result" in node.attrib and node.get("result") not in {"passed", "Passed"}:
                raise ValueError("Test nicht bestanden")
            if list(node):
                # No hidden nested cases or unknown outcome encodings.
                raise ValueError("Nicht unterstuetzter xUnit-Fallinhalt")
            classname = node.get("classname")
            rows.append((node.get("name", ""), [] if classname is None else [classname]))
        elif node.tag in {"testsuites", "testsuite"}:
            for child in node:
                if child.tag in {"properties", "system-out", "system-err"}:
                    if any(n.tag in {"testcase", "testsuite", "testsuites"} for n in child.iter()):
                        raise ValueError("Verdeckte xUnit-Struktur")
                    continue
                if child.tag not in {"testsuite", "testcase"}:
                    raise ValueError("Nicht unterstuetzte xUnit-Struktur")
                if child.tag == "testcase" and node.tag != "testsuite":
                    raise ValueError("xUnit-Fall ausserhalb einer Suite")
                walk(child)
    walk(root)
    return rows


def validate_swiftpm(xctest: Path, swift_testing: Path, group: dict) -> dict:
    expected = expected_rows(group)
    by_framework = {k: [r for r in expected if r["framework"] == k] for k in ("xctest", "swift-testing")}
    executed = []
    counts = {}
    for framework, path in (("xctest", xctest), ("swift-testing", swift_testing)):
        # Both reporters required. The XCTest reporter may contain zero cases
        # only when the *frozen source* declares zero XCTest package tests.
        rows = xml_cases(path, framework)
        population = by_framework[framework]
        ids = [resolve_identity(n, c, population) for n, c in rows]
        if Counter(ids) != Counter(r["id"] for r in population):
            raise ValueError("SwiftPM-Reporterpopulation abweichend: " + framework)
        counts[framework] = len(ids)
        executed.extend(ids)
    if Counter(executed) != Counter(r["id"] for r in expected):
        raise ValueError("SwiftPM-Gesamtnenner abweichend")
    return {"expected": group["expected"], "executed": len(executed),
            "frameworks": counts, "executedTestIds": sorted(executed), "passed": True}


def validate_ipad(summary: dict, tree: dict, groups: dict) -> dict:
    populations = {lane: expected_rows(groups[lane]) for lane in ("swiftdata", "ui")}
    rows = [r for population in populations.values() for r in population]
    if len({r["id"] for r in rows}) != len(rows):
        raise ValueError("Ueberlappende iPad-Sollpopulationen")
    count = len(rows)
    for key, expected in (("totalTestCount", count), ("passedTests", count),
                          ("failedTests", 0), ("skippedTests", 0), ("expectedFailures", 0)):
        if type(summary.get(key)) is not int or summary[key] != expected:
            raise ValueError("iPad-Summary unvollstaendig: " + key)
    if summary.get("result") != "Passed" or summary.get("testFailures") != []:
        raise ValueError("iPad-Suitefehler/fehlender Status")
    for key in ("errors", "failures", "disabledTests"):
        if key in summary and (type(summary[key]) is not int or summary[key] != 0):
            raise ValueError("iPad-Summaryfehler trotz positiver Fallzahlen")
    nodes = tree.get("testNodes")
    if not isinstance(nodes, list) or not nodes:
        raise ValueError("iPad-Testbaum fehlt")
    prefixes = {r["id"].rsplit(".", 1)[0] for r in rows} | {r["module"] for r in rows}
    executed = []

    def walk(node, context):
        if not isinstance(node, dict) or node.get("result") != "Passed":
            raise ValueError("iPad-Suite oder Fall nicht bestanden")
        for key in ("errors", "failures", "failedTests", "skippedTests", "expectedFailures"):
            if key in node and (type(node[key]) is not int or node[key] != 0):
                raise ValueError("iPad-Suitefehler trotz Passed")
        if node.get("testFailures", []) != []:
            raise ValueError("iPad-Suitefehlerdetails")
        kind = node.get("nodeType")
        children = node.get("children", [])
        if not isinstance(children, list):
            raise ValueError("Ungueltige iPad-Kinderliste")
        if kind == "Test Case":
            if children:
                raise ValueError("Verschachtelte iPad-Testfaelle")
            identity = resolve_identity(node.get("name", ""), context, rows)
            if "nodeIdentifier" in node and resolve_identity(node["nodeIdentifier"], context, rows) != identity:
                raise ValueError("Widerspruechliche xcresult-Identitaet")
            executed.append(identity)
            return
        if kind not in {"Test Plan", "Test Bundle", "Unit test bundle", "UI test bundle", "Test Suite"}:
            raise ValueError("Nicht unterstuetzter iPad-Knotentyp")
        if not children:
            raise ValueError("Leere iPad-Suite")
        if kind != "Test Plan":
            name = normalise(node.get("name", "").removesuffix(".xctest"))
            candidates = {name, context[-1] + "." + name} if context else {name}
            candidates &= prefixes
            candidates = {p for p in candidates if all(p.startswith(c + ".") for c in context)}
            if len(candidates) != 1:
                raise ValueError("Fremder/mehrdeutiger iPad-Suitekontext")
            prefix = candidates.pop()
            if "nodeIdentifier" in node:
                explicit = normalise(node["nodeIdentifier"])
                allowed = {prefix, prefix.split(".", 1)[-1]}
                if explicit not in allowed:
                    raise ValueError("Widerspruechliche iPad-Suiteidentitaet")
            context = [*context, prefix]
        for child in children:
            walk(child, context)

    for node in nodes:
        walk(node, [])
    if Counter(executed) != Counter(r["id"] for r in rows):
        raise ValueError("iPad-Fallidentitaeten fehlen/fremd/doppelt")
    return {lane: {"expected": groups[lane]["expected"],
                   "executed": sum(i in {r["id"] for r in population} for i in executed),
                   "executedTestIds": sorted(i for i in executed if i in {r["id"] for r in population}),
                   "passed": True} for lane, population in populations.items()}
