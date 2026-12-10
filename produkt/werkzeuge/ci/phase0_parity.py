"""Offener Swift/Python-Paritaetstreiber; keine native Testbescheinigung.

run(product, standards, output, binding) verlangt einen VORHER vom Aufrufer
verifizierten Vertrag und frisch aus dem gebundenen Quellstand gebaute native
macOS-Executables. Ein Mach-O-Header allein belegt weder Swift noch Herkunft;
diese Build-/Kandidatenbindung bleibt Pflicht des aufrufenden CI-Runners.
Keine Snapshotmodul-Abhaengigkeit, kein Mock-/Python-Fallback, kein Releasegate.
Lokale Tests dieses Moduls sind ausschliesslich Harness-Selbsttests.
"""
from __future__ import annotations

from collections import Counter
from copy import deepcopy
import hashlib
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys

from produkt.werkzeuge.referenz_phase0 import canonical, digest
from produkt.werkzeuge.referenz_phase0.testing import (
    load, run_case, run_vector, invoke, differences,
)

ROOT = Path(__file__).resolve().parents[3]
POPULATIONS = {"cases": ("caseIds", 110), "vectors": ("vectorIds", 239),
               "deferred": ("deferredTests", 16)}
MODES = {"evaluate_bytes": "evaluate", "restore_phase0_snapshot": "restore",
         "validate_phase0_evidence": "evidence"}
HEX = re.compile(r"(?:[0-9a-f]{2})*")
IDENTITY = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]*")


def strict_json(raw: bytes):
    """Transport-JSON: keine Duplikate, BOM, Nichtzahlen oder Surrogates."""
    def pairs(entries):
        result = {}
        for key, value in entries:
            if key in result:
                raise ValueError("Doppelter JSON-Schluessel")
            result[key] = value
        return result

    def constant(_):
        raise ValueError("Nicht-JSON-Zahl")

    def validate(value):
        if isinstance(value, str):
            value.encode("utf-8", errors="strict")
        elif type(value) in (float, int):
            if not math.isfinite(float(value)):
                raise ValueError("Nichtendliche JSON-Zahl")
        elif isinstance(value, list):
            for item in value:
                validate(item)
        elif isinstance(value, dict):
            for key, item in value.items():
                validate(key)
                validate(item)
    try:
        value = json.loads(raw.decode("utf-8", errors="strict"),
                           object_pairs_hook=pairs, parse_constant=constant)
        validate(value)
        return value
    except (UnicodeError, OverflowError, RecursionError) as exc:
        raise ValueError("Ungueltiges Transport-JSON") from exc


def unique_ids(values, count, label):
    if (not isinstance(values, list) or len(values) != count or
            any(not isinstance(v, str) or not IDENTITY.fullmatch(v) for v in values) or
            len(set(values)) != count):
        raise ValueError("Fehlende/doppelte/ungueltige Identitaeten: " + label)
    return set(values)


def hex_bytes(value):
    if not isinstance(value, str) or not HEX.fullmatch(value):
        raise ValueError("Ungueltiger Hextransport")
    return bytes.fromhex(value)


def plan() -> list[dict]:
    """Fuehrt nur die echte Python-Referenz aus; noch keine Swift-Evidenz."""
    manifest, corpus, vectors = load("manifest.json"), load("cases.json"), load("technical-vectors.json")
    unique_ids([c["id"] for c in corpus["cases"]], 110, "Quellfaelle")
    unique_ids([v["id"] for g in ("jcs", "pointers", "binding") for v in vectors[g]], 239, "Quellvektoren")
    if set(manifest["invocations"]) != {c["id"] for c in corpus["cases"]}:
        raise ValueError("Aufrufpopulation abweichend")
    cores = {c["primaryTraceId"]: c["id"] for c in manifest["coreCases"]}
    rows = []

    def operation(identity, population, api, data, binding, actual, snapshot, expected, data_hex=None, **metadata):
        mode = MODES[api]  # unbekannte API darf nie implizit evaluate werden
        if mode == "evidence":
            data, binding = data.get("record"), data.get("expectedBinding")
        rows.append({"id": identity, "population": population, "mode": mode,
                     "inputHex": data_hex if data_hex is not None else canonical(data).hex(),
                     "bindingHex": canonical(binding).hex() if binding is not None else None,
                     "reference": actual, "snapshot": snapshot, "expected": expected,
                     **metadata})

    by_id = {c["id"]: c for c in corpus["cases"]}
    for case in corpus["cases"]:
        invocation = manifest["invocations"][case["id"]]
        actual, snapshot, expected = run_case(case, invocation)
        operation(case["id"], "cases", invocation["api"], case["input"], invocation.get("binding"),
                  actual, snapshot, expected, coreId=cores.get(case["id"]))
    for group in ("jcs", "pointers", "binding"):
        for vector in vectors[group]:
            actual, snapshot, expected = run_vector(group, vector)
            if group == "binding":
                operation(vector["id"], "vectors", vector["api"], vector["data"], vector.get("binding"),
                          actual, snapshot, expected, vector.get("dataHex"), vectorGroup=group)
            else:
                if group == "pointers":
                    mode = "pointer"
                elif vector["inputKind"] == "binary64Bits":
                    mode = "binary64"
                elif vector["inputKind"] == "rawUtf8":
                    mode = "jcs"
                else:
                    raise ValueError("Unbekannte JCS-Eingabeart")
                rows.append({"id": vector["id"], "population": "vectors", "mode": mode,
                             "inputHex": vector.get("inputHex"), "document": vector.get("document"),
                             "pointer": vector.get("pointer"), "bindingHex": None,
                             "reference": actual, "snapshot": snapshot, "expected": expected,
                             "vectorGroup": group})
    for boundary, cid in manifest["deferredCaseMap"].items():
        value = deepcopy(by_id[cid]["input"])
        binding = deepcopy(manifest["invocations"][cid]["binding"])
        if boundary == "P1-COVERAGE-MULTISOURCE":
            # Bereits bestehende prospektive Enthaltungskontrolle; altes D08 bleibt.
            value["surfaceEvidence"][1]["throughSeq"] = 3
            binding["inputSha256"] = digest(value)
        actual, snapshot = invoke("evaluate_bytes", value, binding)
        operation(boundary, "deferred", "evaluate_bytes", value, binding, actual, snapshot,
                  None, sourceCaseId=cid)
    return rows


def check_plan(rows: list[dict], binding: dict) -> None:
    """Vollstaendige Population, Zuordnungen und Transportformen, fail-closed."""
    cov = binding["coverage"]
    if not isinstance(rows, list) or len(rows) != sum(n for _, n in POPULATIONS.values()):
        raise ValueError("Paritaetsnenner abweichend")
    unique_ids([r["id"] for r in rows], len(rows), "Plan")
    for group, (key, count) in POPULATIONS.items():
        identities = cov[key]
        if group == "deferred":
            # Vertrag: Boundary-ID -> qualifizierte native Testdefinition.
            # Die Definition wird hier NICHT als nativ ausgefuehrt gewertet.
            if not isinstance(identities, dict):
                raise ValueError("Enthaltungsdefinitionskarte fehlt")
            unique_ids(list(identities.values()), count, "Enthaltungsdefinitionen")
            identities = list(identities)
        wanted = unique_ids(identities, count, group)
        got = [r["id"] for r in rows if r["population"] == group]
        if len(got) != count or set(got) != wanted:
            raise ValueError("Paritaetsnenner abweichend: " + group)
    core = cov["coreCases"]
    unique_ids([c["id"] for c in core], 9, "Kernfaelle")
    core_traces = unique_ids([c["primaryTraceId"] for c in core], 9, "Kernspuren")
    if not core_traces <= set(cov["caseIds"]):
        raise ValueError("Kernspur fehlt")
    if {r["id"]: r["coreId"] for r in rows if r.get("coreId") is not None} != {
            c["primaryTraceId"]: c["id"] for c in core}:
        raise ValueError("Kernfallzuordnung abweichend")
    deferred = cov["deferredCaseMap"]
    if (set(deferred) != set(cov["deferredTests"]) or
            not set(deferred.values()) <= set(cov["caseIds"]) or
            {r["id"]: r["sourceCaseId"] for r in rows if r["population"] == "deferred"} != deferred):
        raise ValueError("Enthaltungszuordnung abweichend")
    if Counter(r.get("vectorGroup") for r in rows if r["population"] == "vectors") != {
            "jcs": 68, "pointers": 21, "binding": 150}:
        raise ValueError("Technische Teilpopulation abweichend")
    for row in rows:
        mode = row["mode"]
        if mode not in {*MODES.values(), "jcs", "pointer", "binary64"}:
            raise ValueError("Unbekannter Modus")
        for key in ("reference", "snapshot", "expected"):
            if key not in row:
                raise ValueError("Fehlender Vergleich")
        if not isinstance(row["reference"], dict) or (row["population"] != "deferred" and not isinstance(row["expected"], dict)):
            raise ValueError("Fehlender Bericht/Sollwert")
        group = row.get("vectorGroup")
        if row["population"] == "vectors" and mode not in {
                "jcs": {"jcs", "binary64"}, "pointers": {"pointer"}, "binding": set(MODES.values())}[group]:
            raise ValueError("Vektor-Modus abweichend")
        if row["population"] != "vectors" and mode not in MODES.values():
            raise ValueError("Fall-Modus abweichend")
        if mode == "pointer":
            if not isinstance(row["pointer"], str) or "document" not in row:
                raise ValueError("Pointertransport unvollstaendig")
        elif mode == "binary64":
            if len(hex_bytes(row["inputHex"])) != 8:
                raise ValueError("Binary64 muss genau acht Bytes haben")
        else:
            hex_bytes(row["inputHex"])
        if row["bindingHex"] is not None:
            strict_json(hex_bytes(row["bindingHex"]))
    policy = cov["policyPrecedence"]
    if (policy["historicalCaseId"] != "P0-D08" or
            policy["historicalExpectedStatus"] != "PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE"):
        raise ValueError("Historisches D08 umgefaerbt")


def check_deferred(identity: str, value: dict) -> None:
    if "error" in value or identity not in value.get("deferred", []):
        raise ValueError("Enthaltung nicht erreicht: " + identity)
    decisions = value["decisions"]
    if decisions["attempt.result.correct"] != "must_claim":
        raise ValueError("Engeres richtiges Ergebnis verloren: " + identity)
    if identity in {"P1-M-FIELD-EXTENDED", "P1-M-REPORT-EXTENDED", "P1-HISTORY-QUALIFICATION"}:
        if not value["unsupportedClaims"] or any(c["decision"] != "undecidable" for c in value["unsupportedClaims"]):
            raise ValueError("Unbelegte Zusatzbehauptung")
    elif identity.startswith("P1-COVERAGE") or identity == "P1-M-HELP-EXTENDED":
        if decisions["attempt.ten"] != "undecidable":
            raise ValueError("Coverage unberechtigt positiv/negativ")
    elif any(decisions[k] not in {"undecidable", "must_not_claim"} for k in ("attempt.ten", "attempt.ten.guided")):
        raise ValueError("Rueckstellung unberechtigt positiv")


def check_d08(value: dict) -> None:
    # Prospektive Policykontrolle aus ADR0007/Phase0PolicyTests, nie altes Soll.
    true_facts = {"observation.valid", "attempt.submitted", "observation.complete",
                  "proof.result.valid", "proof.ten.valid", "proof.path.valid", "proof.history.valid",
                  "answer.value.15", "answer.activity", "board.ten.child", "board.path.child", "history.ten.child"}
    false_facts = {"answer.deviation", "board.ten.app", "support.ten.before", "support.general", "support.ten.received"}
    facts = {**dict.fromkeys(true_facts, "wahr"), **dict.fromkeys(false_facts, "falsch")}
    claims = ["attempt.result.correct", "attempt.ten", "attempt.path.displayed", "history.ten.displayed"]
    decisions = {**dict.fromkeys(claims, "must_claim"),
                 **dict.fromkeys(["attempt.result.deviation", "attempt.ten.guided"], "must_not_claim")}
    if (value.get("facts") != facts or value.get("decisions") != decisions or
            [c["claimId"] for c in value["claims"]] != claims or
            value.get("deferred") != [] or value.get("unsupportedClaims") != []):
        raise ValueError("ADR0007-Policy nicht erfuellt")


def error_envelope(data, gate=False):
    head = {"releaseAuthorized": False} if gate else {
        "namespace": "chnobel.phase0.minimal", "schemaVersion": "p0-1.2.0"}
    if set(data) != {*head, "error"} or any(type(data[k]) is not type(v) or data[k] != v for k, v in head.items()):
        raise ValueError("Fehlerenvelope abweichend")
    error = data["error"]
    if (not isinstance(error, dict) or set(error) != {"code", "stage", "document", "pointer"} or
            type(error["stage"]) is not int or error["stage"] < 1 or
            any(not isinstance(error[k], str) for k in ("code", "document", "pointer")) or
            not error["code"] or not error["document"]):
        raise ValueError("Fehlerdiagnose unvollstaendig")
    return error


def decode_cli(row: dict, code: int, stdout: bytes, stderr: bytes) -> tuple[dict, dict | None]:
    if (type(code) is not int or code not in (0, 2) or
            (code == 0 and stderr) or (code == 2 and stdout)):
        raise ValueError("Exportprozess/Outputkanal ungueltig")
    data = strict_json(stdout if code == 0 else stderr)
    if not isinstance(data, dict):
        raise ValueError("Export muss ein Objekt sein")
    if code == 2 or "error" in data:
        error = error_envelope(data, gate=row["mode"] == "evidence")
        if code == 0 and row["mode"] != "evidence":
            raise ValueError("Fehler mit Erfolgscode")
    if row["mode"] == "jcs":
        if code == 0:
            if (set(data) != {"canonicalHex", "sha256"} or
                    hashlib.sha256(hex_bytes(data["canonicalHex"])).hexdigest() != data["sha256"]):
                raise ValueError("JCS-Exportdigest abweichend")
            return {"canonicalHex": data["canonicalHex"]}, None
        if error["document"] != "data":
            raise ValueError("JCS-Fehler zeigt auf falsches Dokument")
        return {"error": error["code"], "digest": None, "stage": error["stage"], "pointer": error["pointer"]}, None
    if row["mode"] == "restore" and code == 0:
        if set(data) != {"snapshot", "report"} or not all(isinstance(data[k], dict) for k in data):
            raise ValueError("Restore-Export unvollstaendig")
        return data["report"], data["snapshot"]
    return data, None


def decode_standard(row, code, stdout, stderr):
    if type(code) is not int or code != 0 or stderr:
        raise ValueError("Standardadapterprozess fehlgeschlagen")
    value = strict_json(stdout)
    if not isinstance(value, dict):
        raise ValueError("Standardadapter muss ein Objekt liefern")
    if row["mode"] == "pointer":
        if set(value) not in ({"value"}, {"error"}) or ("error" in value and not isinstance(value["error"], str)):
            raise ValueError("Pointerantwort ungueltig")
    elif "canonicalHex" in value:
        if set(value) != {"canonicalHex"}:
            raise ValueError("Binary64-Antwort ungueltig")
        hex_bytes(value["canonicalHex"])
    elif (set(value) != {"error", "digest", "stage", "pointer"} or value["digest"] is not None or
          type(value["stage"]) is not int or not isinstance(value["error"], str) or not isinstance(value["pointer"], str)):
        raise ValueError("Binary64-Fehler ungueltig")
    return value, None


def validate_pair(row: dict, actual: dict, snapshot) -> dict:
    if canonical(actual) != canonical(row["reference"]) or canonical(snapshot) != canonical(row["snapshot"]):
        raise ValueError("Swift/Python-Paritaet abweichend: " + row["id"])
    historical = row["id"] == "P0-D08"
    if historical:
        check_d08(actual)
        if canonical(actual) == canonical(row["expected"]):
            raise ValueError("Historische D08-Abweichung fehlt")
        status = "PRESERVED_NOT_ADOPTED"
    elif row["population"] == "deferred":
        check_deferred(row["id"], actual)
        status = "PROSPECTIVE_ABSTENTION_PASS"
    else:
        if canonical(actual) != canonical(row["expected"]):
            raise ValueError("Normativer Vergleich abweichend: " + row["id"])
        status = "PASS"
    return {"id": row["id"], "population": row["population"], "parity": "PASS",
            "coreId": row.get("coreId"), "oracleComparison": status,
            "prospectiveADR0007": "PASS" if historical else None,
            "historicalOraclePass": False if historical else None,
            "outputSha256": digest(actual), "snapshotSha256": digest(snapshot),
            "historicalDifferences": differences(actual, row["expected"]) if historical else []}


def native_binaries(product, standards):
    if sys.platform != "darwin":
        raise ValueError("Native macOS-Paritaet NOT_RUN: macOS erforderlich")
    paths = [Path(p).resolve(strict=True) for p in (product, standards)]
    if paths[0].samefile(paths[1]):
        raise ValueError("Produkt und Standardadapter muessen getrennte Binaries sein")
    result = []
    for path in paths:
        if not path.is_file() or not os.access(path, os.X_OK):
            raise ValueError("Native ausfuehrbare Datei fehlt")
        raw = path.read_bytes()
        if raw[:4] not in {b"\xcf\xfa\xed\xfe", b"\xfe\xed\xfa\xcf", b"\xca\xfe\xba\xbe", b"\xca\xfe\xba\xbf"}:
            raise ValueError("Kein natives Mach-O; Skript/Python ist kein Swift")
        result.append({"path": str(path), "sha256": hashlib.sha256(raw).hexdigest()})
    return result


def run(product: Path, standards: Path, output: Path, binding: dict) -> dict:
    """Nur nach externer Vertrags-/Buildverifikation aufrufen; keine CLI-Abkuerzung."""
    binaries = native_binaries(product, standards)
    rows = plan()
    check_plan(rows, binding)
    output = Path(output).resolve()
    if output == ROOT or ROOT in output.parents:
        raise ValueError("Rohevidenz muss ausserhalb des Produktrepository liegen")
    output.mkdir(parents=True, exist_ok=False)
    (output / "plan.json").write_bytes(canonical(rows))
    results, failed, started = [], [], 0
    for row in rows:
        directory = output / row["id"]
        directory.mkdir()
        payload = None
        if row["mode"] in {"pointer", "binary64"}:
            args = [binaries[1]["path"]]
            keys = ("mode", "document", "pointer") if row["mode"] == "pointer" else ("mode", "inputHex")
            payload = canonical({k: row[k] for k in keys})
            (directory / "stdin.json").write_bytes(payload)
        else:
            inp = directory / "input.json"
            inp.write_bytes(hex_bytes(row["inputHex"]))
            args = [binaries[0]["path"], "--mode", row["mode"], "--input", str(inp)]
            if row["bindingHex"] is not None:
                ext = directory / "binding.json"
                ext.write_bytes(hex_bytes(row["bindingHex"]))
                args += ["--binding", str(ext)]
        process_record = {"command": args, "exitCode": None, "status": "NOT_STARTED"}
        try:
            process = subprocess.run(args, input=payload, capture_output=True, timeout=30, cwd=ROOT)
            started += 1
            process_record.update(exitCode=process.returncode, status="EXITED")
            (directory / "stdout").write_bytes(process.stdout)
            (directory / "stderr").write_bytes(process.stderr)
            decoder = decode_standard if row["mode"] in {"pointer", "binary64"} else decode_cli
            actual, snapshot = decoder(row, process.returncode, process.stdout, process.stderr)
            results.append(validate_pair(row, actual, snapshot))
        except (ValueError, KeyError, TypeError, OSError, subprocess.SubprocessError, RecursionError) as exc:
            if isinstance(exc, subprocess.TimeoutExpired):
                started += 1
                process_record["status"] = "TIMEOUT"
                (directory / "stdout").write_bytes(exc.stdout or b"")
                (directory / "stderr").write_bytes(exc.stderr or b"")
            process_record["diagnosis"] = str(exc)
            failed.append({"id": row["id"], "errorType": type(exc).__name__, "diagnosis": str(exc)})
        finally:
            (directory / "process.json").write_bytes(canonical(process_record))
    try:
        if native_binaries(product, standards) != binaries:
            raise ValueError("Executable waehrend des Laufs geaendert")
    except (OSError, ValueError) as exc:
        failed.append({"id": "binary-binding", "diagnosis": str(exc)})
    result = {"status": "FAIL" if failed else "PASS_PARITY_POLICY_NOT_HISTORICAL_D08",
              "scope": "OPEN_SYNTHETIC_EXPORT_PARITY_NOT_NATIVE_TEST_SUITE",
              "planned": len(rows), "attempted": len(rows), "processesStarted": started,
              "compared": len(results), "results": results, "failures": failed,
              "expected": {k: n for k, (_, n) in POPULATIONS.items()},
              "coreCases": [c["id"] for c in binding["coverage"]["coreCases"]],
              "binaries": binaries, "bindingSha256": digest(binding),
              "historicalD08": "PRESERVED_NOT_ADOPTED",
              "mergeAuthorized": False, "releaseAuthorized": False}
    (output / "result.json").write_bytes(canonical(result))
    if failed:
        raise ValueError("Paritaetsvergleich fehlgeschlagen; Rohdetails nur Runtime")
    return {k: v for k, v in result.items() if k not in {"results", "failures"}}


if __name__ == "__main__":
    raise SystemExit("Kein Standalone-Gate: run(product, standards, output, binding) verlangt einen zuvor verifizierten Vertrag.")
