"""Gebundene offene Phase0-Nativdiagnose, keine Produkt- oder Releasefreigabe.

Nur echte Darwin-Ausfuehrung. Unbekannte Reporterformate sperren; dieser
Treiber repariert weder Reporter noch Sollwerte. Rohdaten bleiben lokal.
"""
from __future__ import annotations

from contextlib import contextmanager
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))
from produkt.werkzeuge.ci import phase0_snapshot as snapshot
from produkt.werkzeuge.ci import phase0_evidence as evidence
from produkt.werkzeuge.ci.native_evidence import select_ipad

STAGES = ("binding", "toolchain", "packages", "ipad", "release", "parity_build",
          "parity", "source_recheck")
TOOLS = ("phase0_run.py", "phase0_native.sh", "phase0_snapshot.py",
         "phase0_evidence.py", "phase0_parity.py", "Phase0Standards.swift")


def sha256(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def write_json(path: Path, value) -> None:
    path.write_text(json.dumps(value, ensure_ascii=True, sort_keys=True, indent=2) + "\n",
                    encoding="utf-8")


def strict_json(raw: bytes):
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise ValueError("Doppelter Reporter-Schluessel")
            result[key] = value
        return result

    def constant(_):
        raise ValueError("Nicht-JSON-Zahl im Reporter")

    return json.loads(raw.decode("utf-8", errors="strict"), object_pairs_hook=pairs,
                      parse_constant=constant)


def source_sha(value: str | None) -> str:
    if not isinstance(value, str) or not re.fullmatch(r"[0-9a-f]{40}", value):
        raise ValueError("EXPECTED_SOURCE_SHA verlangt einen vollen kleingeschriebenen Hex-SHA")
    return value


def verify_source(expected: str, binding: dict) -> dict:
    result = snapshot.verify(binding, root=ROOT, require_clean=True)
    if result["checkoutSha"] != expected or result["dirty"] is not False:
        raise ValueError("Checkout ist nicht der exakte saubere EXPECTED_SOURCE_SHA")
    return result


def tool_hashes() -> dict:
    return {name: sha256(Path(__file__).with_name(name).read_bytes()) for name in TOOLS}


def prepare_work(env: dict) -> Path:
    base = Path(env["RUNNER_TEMP"])
    if not base.is_absolute():
        raise ValueError("RUNNER_TEMP muss absolut sein")
    base = base.resolve(strict=True)
    if base == ROOT or ROOT in base.parents or not base.is_dir():
        raise ValueError("Runtime muss ausserhalb des Produktrepository liegen")
    parts = [env.get("GITHUB_RUN_ID", "local"), env.get("GITHUB_RUN_ATTEMPT", "1"),
             env.get("GITHUB_JOB", "phase0-native")]
    if any(not re.fullmatch(r"[A-Za-z0-9_-]+", part) for part in parts):
        raise ValueError("Ungueltige Laufidentitaet")
    work = base / ("chnobel-phase0-" + "-".join(parts))
    work.mkdir(exist_ok=False)  # Nie alte Reporter oder fehlgeschlagene Laeufe wiederverwenden.
    return work


@contextmanager
def runtime_environment(work: Path):
    temp, cache = work / "tmp", work / "cache"
    temp.mkdir()
    cache.mkdir()
    values = {"TMP": str(temp), "TEMP": str(temp), "TMPDIR": str(temp),
              "XDG_CACHE_HOME": str(cache), "PYTHONDONTWRITEBYTECODE": "1",
              "CLANG_MODULE_CACHE_PATH": str(cache / "clang"),
              "SWIFTPM_MODULECACHE_OVERRIDE": str(cache / "swift")}
    previous = {k: os.environ.get(k) for k in values}
    os.environ.update(values)
    try:
        yield
    finally:
        for key, value in previous.items():
            if value is None:
                os.environ.pop(key, None)
            else:
                os.environ[key] = value


class Commands:
    """Jeder gestartete Prozess behaelt getrennte Ausgabekanaele und Exitcode."""

    def __init__(self, work: Path, report: dict):
        self.work, self.report = work, report

    def run(self, name: str, args: list[str], *, check=True, timeout=3600):
        record = {"name": name, "command": args, "exitCode": None, "status": "NOT_STARTED"}
        self.report["commands"].append(record)
        stdout, stderr = b"", b""
        print("COMMAND " + json.dumps(args), flush=True)
        try:
            process = subprocess.run(args, cwd=ROOT, capture_output=True, timeout=timeout)
            stdout, stderr = process.stdout, process.stderr
            record.update(exitCode=process.returncode, status="EXITED")
            if check and process.returncode:
                raise subprocess.CalledProcessError(process.returncode, args)
            return process.returncode, stdout
        except subprocess.TimeoutExpired as exc:
            stdout, stderr = exc.stdout or b"", exc.stderr or b""
            record["status"] = "TIMEOUT"
            raise
        except OSError as exc:
            record["diagnosis"] = str(exc)
            raise
        finally:
            for channel, raw, stream in (("stdout", stdout, sys.stdout), ("stderr", stderr, sys.stderr)):
                path = self.work / (name + "." + channel)
                path.write_bytes(raw)
                record[channel] = {"file": path.name, "sha256": sha256(raw), "bytes": len(raw)}
                if raw:
                    print(raw.decode("utf-8", errors="replace"), end="", file=stream, flush=True)
            write_json(self.work / (name + ".process.json"), record)
            print("PROCESS " + json.dumps(record, sort_keys=True), flush=True)


def checked_ipad(document: dict, sdk: str) -> str:
    """Der Name allein koennte ein umbenanntes iPhone sein."""
    devices = {}
    for runtime, rows in document["devices"].items():
        if re.fullmatch(r"com\.apple\.CoreSimulator\.SimRuntime\.iOS-\d+-\d+(?:-\d+)?", runtime):
            devices[runtime] = [row for row in rows if isinstance(row, dict) and
                str(row.get("deviceTypeIdentifier", "")).startswith("com.apple.CoreSimulator.SimDeviceType.iPad-")]
    udid = select_ipad({"devices": devices}, sdk)
    if sum(row.get("udid") == udid for rows in document["devices"].values() for row in rows) != 1:
        raise ValueError("Mehrdeutige Simulatoridentitaet")
    return udid


def check_toolchain(commands: Commands) -> tuple[dict, str]:
    if sys.platform != "darwin" or platform.system() != "Darwin":
        raise ValueError("Native Ausfuehrung NOT_RUN: echtes Darwin erforderlich")
    developer = Path(os.environ["DEVELOPER_DIR"])
    if not developer.is_absolute() or not developer.is_dir():
        raise ValueError("DEVELOPER_DIR fehlt oder ist kein echtes Xcode-Verzeichnis")
    _, raw = commands.run("xcode-version", ["xcodebuild", "-version"], timeout=60)
    xcode = raw.decode("utf-8", errors="strict").strip()
    if not re.fullmatch(r"Xcode 27(?:\.\d+){1,2}\nBuild version [A-Za-z0-9]+", xcode):
        raise ValueError("Stabiles Xcode 27 erforderlich")
    _, raw = commands.run("simulator-sdk", ["xcrun", "--sdk", "iphonesimulator", "--show-sdk-version"], timeout=60)
    sdk = raw.decode("utf-8", errors="strict").strip()
    if not re.fullmatch(r"27\.\d+(?:\.\d+)?", sdk):
        raise ValueError("Simulator-SDK 27 erforderlich")
    _, raw = commands.run("swift-version", ["xcrun", "swift", "--version"], timeout=60)
    swift = raw.decode("utf-8", errors="strict").strip()
    if not re.search(r"Apple Swift version \d+\.\d+", swift):
        raise ValueError("Apple-Swift-Toolchain fehlt")
    return {"xcode": xcode, "sdk": sdk, "swift": swift, "developerDir": str(developer)}, sdk


def swift_command(action: str, package: Path, scratch: Path, work: Path) -> list[str]:
    return ["xcrun", "swift", action, "--package-path", str(package),
            "--scratch-path", str(scratch), "--cache-path", str(work / "cache" / "swiftpm"),
            "--config-path", str(work / "cache" / "config"),
            "--security-path", str(work / "cache" / "security")]


def make_adapter(work: Path) -> Path:
    package = work / "StandardsAdapter"
    source = package / "Sources" / "Phase0Standards"
    source.mkdir(parents=True, exist_ok=False)
    # @main darf nicht in main.swift stehen. Keine Aenderung in produkt/Packages.
    (source / "Phase0Standards.swift").write_bytes(Path(__file__).with_name("Phase0Standards.swift").read_bytes())
    dependency = json.dumps(str(ROOT / "produkt" / "Packages"), ensure_ascii=True)
    (package / "Package.swift").write_text(
        '// swift-tools-version: 6.0\nimport PackageDescription\n'
        'let package = Package(name: "Phase0StandardsAdapter", platforms: [.macOS(.v15)],\n'
        '    products: [.executable(name: "phase0-standards", targets: ["Phase0Standards"])],\n'
        '    dependencies: [.package(name: "ChnobelDevelopment", path: ' + dependency + ')],\n'
        '    targets: [.executableTarget(name: "Phase0Standards", dependencies: [\n'
        '        .product(name: "EvidenceKit", package: "ChnobelDevelopment")])],\n'
        '    swiftLanguageModes: [.v6])\n', encoding="utf-8")
    return package


def build_executable(commands: Commands, package: Path, scratch: Path, product: str) -> Path:
    args = swift_command("build", package, scratch, commands.work) + ["--configuration", "release"]
    commands.run(product + "-build", args + ["--product", product])
    _, output = commands.run(product + "-bin-path", args + ["--show-bin-path"], timeout=60)
    path = Path(output.decode("utf-8", errors="strict").strip())
    if not path.is_absolute() or scratch.resolve() not in path.resolve().parents:
        raise ValueError("SwiftPM-Binarypfad ausserhalb des eigenen Builds")
    binary = (path / product).resolve(strict=True)
    if scratch.resolve() not in binary.parents or not binary.is_file() or not os.access(binary, os.X_OK):
        raise ValueError("Frisch gebautes Executable fehlt")
    return binary


def record_counts(report: dict, work: Path, lane: str, validated: dict) -> None:
    path = work / (lane + "-identities.json")
    write_json(path, validated)
    report["nativeCounts"][lane] = validated["executed"]
    report["identities"][lane] = {"file": path.name, "sha256": sha256(path.read_bytes())}


def observe(work: Path) -> dict:
    """Ungepruefte Fehlversuchdiagnose ist niemals nativeCounts oder PASS."""
    result = {}
    for name in ("swift.xml", "swift-swift-testing.xml", "xcresult-summary.stdout", "xcresult-tests.stdout"):
        path = work / name
        if not path.is_file():
            result[name] = {"status": "MISSING"}
            continue
        raw = path.read_bytes()
        row = {"sha256": sha256(raw), "bytes": len(raw), "validated": False}
        try:
            if name.endswith(".xml"):
                tree = ET.fromstring(raw)
                row["observedCases"] = len(list(tree.iter("testcase")))
                row["declared"] = dict(tree.attrib)
            elif name == "xcresult-summary.stdout":
                value = strict_json(raw)
                row["declared"] = {key: value[key] for key in ("totalTestCount", "passedTests",
                    "failedTests", "skippedTests", "expectedFailures", "result") if key in value}
        except Exception as exc:
            row["unreadable"] = type(exc).__name__
        result[name] = row
    return result


def main() -> int:
    report = {"scope": "OPEN_SYNTHETIC_NATIVE_DIAGNOSIS_NOT_ACCEPTANCE", "status": "FAIL",
              "expectedSourceSha": os.environ.get("EXPECTED_SOURCE_SHA"), "checkoutSha": None,
              "runId": os.environ.get("GITHUB_RUN_ID"), "attempt": os.environ.get("GITHUB_RUN_ATTEMPT"),
              "job": os.environ.get("GITHUB_JOB"), "platform": sys.platform,
              "stages": dict.fromkeys(STAGES, "NOT_RUN"), "commands": [], "identities": {},
              "nativeCounts": dict.fromkeys(("packages", "swiftdata", "ui")),
              "historicalD08": "PRESERVED_NOT_ADOPTED", "historicalD08SemanticPass": False,
              "integrationBlocked": True, "candidateApproved": False,
              "mergeAuthorized": False, "releaseAuthorized": False}
    phase, work = "binding", None
    try:
        work = prepare_work(os.environ)
        report["runtime"] = str(work)
        expected = source_sha(os.environ.get("EXPECTED_SOURCE_SHA"))
        binding = snapshot.contract()
        bound = verify_source(expected, binding)
        report.update(checkoutSha=bound["checkoutSha"], sourceBinding=bound,
                      expected=bound["expected"], toolSha256=tool_hashes())
        write_json(work / "pre-run-binding.json", binding)
        report["stages"][phase] = "PASS"
        with runtime_environment(work):
            commands = Commands(work, report)
            phase = "toolchain"
            report["toolchain"], sdk = check_toolchain(commands)
            report["stages"][phase] = "PASS"

            phase = "packages"
            commands.run("swift-test", swift_command("test", ROOT / "produkt/Packages", work / "PackageBuild", work)
                         # SwiftPM emits XCTest xUnit only through its parallel runner,
                         # including an empty report when the bound XCTest population is zero.
                         + ["--parallel", "--num-workers", "1", "--xunit-output", str(work / "swift.xml")])
            counts = evidence.validate_swiftpm(work / "swift.xml", work / "swift-swift-testing.xml",
                                              binding["tests"]["packages"])
            record_counts(report, work, "packages", counts)
            report["stages"][phase] = "PASS"

            phase = "ipad"
            _, raw = commands.run("simulators", ["xcrun", "simctl", "list", "devices", "available", "-j"], timeout=60)
            udid = checked_ipad(strict_json(raw), sdk)
            report["simulatorUdid"] = udid
            common = ["xcodebuild", "-project", str(ROOT / "produkt/App/Chnobel.xcodeproj"), "-scheme", "Chnobel"]
            bundle = work / "iPad.xcresult"
            test_code, _ = commands.run("ipad-test", common + ["-destination", "platform=iOS Simulator,id=" + udid,
                "-derivedDataPath", str(work / "DerivedData"), "-resultBundlePath", str(bundle),
                "CODE_SIGNING_ALLOWED=NO", "-parallel-testing-enabled", "NO", "test"], check=False)
            extracts = {}
            if bundle.is_dir():
                for kind in ("summary", "tests"):
                    extracts[kind] = commands.run("xcresult-" + kind,
                        ["xcrun", "xcresulttool", "get", "test-results", kind, "--path", str(bundle)],
                        check=False, timeout=120)
            if test_code:
                raise subprocess.CalledProcessError(test_code, "xcodebuild test")
            if set(extracts) != {"summary", "tests"} or any(code != 0 for code, _ in extracts.values()):
                raise ValueError("xcresult-Summary/Testidentitaeten fehlen")
            counts = evidence.validate_ipad(strict_json(extracts["summary"][1]),
                                             strict_json(extracts["tests"][1]), binding["tests"])
            for lane, validated in counts.items():
                record_counts(report, work, lane, validated)
            report["stages"][phase] = "PASS"

            phase = "release"
            commands.run("release-build", common + ["-configuration", "Release",
                "-destination", "generic/platform=iOS Simulator", "-derivedDataPath", str(work / "ReleaseDerivedData"),
                "CODE_SIGNING_ALLOWED=NO", "build"])
            report["stages"][phase] = "PASS"

            phase = "parity_build"
            adapter = make_adapter(work)
            report["adapter"] = {"sourceSha256": sha256((adapter / "Sources/Phase0Standards/Phase0Standards.swift").read_bytes()),
                                 "packageSha256": sha256((adapter / "Package.swift").read_bytes())}
            product = build_executable(commands, ROOT / "produkt/Packages", work / "PackageBuild", "phase0-export")
            standards = build_executable(commands, adapter, work / "StandardsBuild", "phase0-standards")
            report["stages"][phase] = "PASS"

            phase = "parity"
            from produkt.werkzeuge.ci import phase0_parity
            report["parity"] = phase0_parity.run(product, standards, work / "parity", binding)
            report["stages"][phase] = "PASS"

            phase = "source_recheck"
            if verify_source(expected, binding) != bound or tool_hashes() != report["toolSha256"]:
                raise ValueError("Quell-/Werkzeugbindung waehrend Ausfuehrung geaendert")
            report["stages"][phase] = "PASS"
        report["status"] = "PASS_NATIVE_DIAGNOSIS_NOT_ACCEPTANCE"
    except Exception as exc:
        report["stages"][phase] = "FAIL"
        report["failure"] = {"stage": phase, "type": type(exc).__name__, "message": str(exc)}
        print("PHASE0_FAILURE " + json.dumps(report["failure"], sort_keys=True), file=sys.stderr, flush=True)
    finally:
        report["exitCode"] = 0 if report["status"] == "PASS_NATIVE_DIAGNOSIS_NOT_ACCEPTANCE" else 1
        if work is not None:
            report["observedReporters"] = observe(work)
            parity_result = work / "parity/result.json"
            if parity_result.is_file():
                report["parityResult"] = {"file": "parity/result.json", "sha256": sha256(parity_result.read_bytes())}
            write_json(work / "diagnosis.json", report)
        print("PHASE0_NATIVE_DIAGNOSIS " + json.dumps(report, sort_keys=True), flush=True)
    return report["exitCode"]


if __name__ == "__main__":
    raise SystemExit(main())
