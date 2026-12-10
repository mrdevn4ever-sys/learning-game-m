"""Reine AST-Kontextproben: keine Hostsimulation, kein Volume-Einstieg."""
import copy
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import unittest

from produkt.werkzeuge.ci import phase0_workflow_security as workflow

ROOT = Path(__file__).resolve().parents[4]
HELPER = ROOT / "produkt/werkzeuge/ci/recovery_volume.ps1"
FIELDS = (
    "Win32NT", "Is64BitProcess", "RUNNER_ARCH", "RUNNER_TEMP", "GITHUB_ACTIONS",
    "RUNNER_ENVIRONMENT", "RUNNER_OS", "GITHUB_JOB", "ImageOS", "GITHUB_RUN_ID",
    "GITHUB_RUN_ATTEMPT",
)
VALID = dict(zip(FIELDS, (
    "Win32NT", True, "X64", "D:\\synthetic-runner-temp", "true", "github-hosted",
    "Windows", "recovery-drill", "win25", "123456789", "1",
)))
CONDITION = r"""[Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or
        -not [Environment]::Is64BitProcess -or
        $env:RUNNER_ARCH -cne 'X64' -or
        $env:RUNNER_TEMP -notmatch '^[A-EG-Za-eg-z]:[\\/]' -or
        $env:GITHUB_ACTIONS -cne 'true' -or $env:RUNNER_ENVIRONMENT -cne 'github-hosted' -or
        $env:RUNNER_OS -cne 'Windows' -or $env:GITHUB_JOB -cne 'recovery-drill' -or
        $env:ImageOS -notmatch '^win[0-9]{2,4}$' -or
        $env:GITHUB_RUN_ID -notmatch '^[1-9][0-9]*$' -or
        $env:GITHUB_RUN_ATTEMPT -notmatch '^[1-9][0-9]*$'"""
ADMIN_GUARD = """    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Runner hat keine administrativen Rechte; keine Einrichtung.'
    }
"""
HOST_ERROR = "Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."

# ParseFile liest nur. Ausschliesslich die erste If-AST wird in eine reine
# Funktion mit explizitem Datenargument gebunden. Kein env:-Write, kein Zugriff
# auf echte Plattform-/Principalwerte und keine andere Produktfunktion wird
# geladen. Die Produkt-Entry-Points bleiben unerreichbar.
PS_PROBE = r"""
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$tokens = $null; $errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile($payload.source, [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw 'Produkt-Parserfehler' }
$defs = @($ast.FindAll({ param($n)
    $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Assert-HostedRunner'
}, $true))
if ($defs.Count -ne 1) { throw 'Hostguard fehlt/mehrdeutig' }
$first = $defs[0].Body.EndBlock.Statements[0]
if ($first -isnot [Management.Automation.Language.IfStatementAst] -or $first.Clauses.Count -ne 1 -or $first.ElseClause) {
    throw 'Hostguard-Struktur abweichend'
}
foreach ($cmd in $first.FindAll({ param($n) $n -is [Management.Automation.Language.CommandAst] }, $true)) {
    if ($cmd.GetCommandName() -cne 'Write-Output') { throw 'Kein reiner Diagnosebefehl' }
}
if (@($first.FindAll({ param($n)
    $n -is [Management.Automation.Language.InvokeMemberExpressionAst] -or
    $n -is [Management.Automation.Language.AssignmentStatementAst]
}, $true)).Count) { throw 'Methodenaufruf/Mutation im reinen Guard verboten' }
$envNames = @('RUNNER_ARCH', 'RUNNER_TEMP', 'GITHUB_ACTIONS', 'RUNNER_ENVIRONMENT',
    'RUNNER_OS', 'GITHUB_JOB', 'ImageOS', 'GITHUB_RUN_ID', 'GITHUB_RUN_ATTEMPT')
$code = $first.Extent.Text
$seen = @()
foreach ($variable in $first.FindAll({ param($n) $n -is [Management.Automation.Language.VariableExpressionAst] }, $true)) {
    $name = $variable.VariablePath.UserPath
    if (-not $name.StartsWith('env:') -or $name.Substring(4) -cnotin $envNames) {
        throw 'Nicht freigegebene Variable im reinen Guard'
    }
    $seen += $name.Substring(4)
}
if (@($seen | Sort-Object -Unique).Count -ne $envNames.Count) { throw 'Teilbedingung fehlt' }
foreach ($type in $first.FindAll({ param($n) $n -is [Management.Automation.Language.TypeExpressionAst] }, $true)) {
    if ($type.TypeName.FullName -cnotin @('Environment', 'PlatformID')) { throw 'Nicht reiner Typzugriff' }
}
foreach ($name in $envNames) {
    $code = $code.Replace(('$env:' + $name), ('$Context.' + $name))
}
$code = $code.Replace('[Environment]::OSVersion.Platform', '$Context.Win32NT')
$code = $code.Replace('[Environment]::Is64BitProcess', '[bool]$Context.Is64BitProcess')
if ($code.Contains('$env:') -or $code.Contains('[Environment]')) { throw 'Hostzugriff im reinen Guard' }
$pure = [scriptblock]::Create('param($Context)' + "`n" + $code)
$rows = @()
foreach ($case in $payload.cases) {
    $messages = New-Object 'System.Collections.Generic.List[string]'
    $thrown = $false; $failure = ''
    try { & $pure $case.context | ForEach-Object { $messages.Add([string]$_) } }
    catch { $thrown = $true; $failure = $_.Exception.Message }
    $rows += [pscustomobject]@{ id = $case.id; thrown = $thrown; failure = $failure; messages = @($messages) }
}
[pscustomobject]@{
    scope = 'PURE_AST_CONTEXT_ONLY'; condition = $first.Clauses[0].Item1.Extent.Text
    rows = @($rows); entryPointInvoked = $false; environmentWritten = $false
} | ConvertTo-Json -Depth 8 -Compress
"""

NEGATIVE = {
    "platform": ("Win32NT", "Unix"),
    "process32": ("Is64BitProcess", False),
    "arch_arm64": ("RUNNER_ARCH", "ARM64"),
    "arch_case": ("RUNNER_ARCH", "x64"),
    "temp_f": ("RUNNER_TEMP", "F:\\synthetic"),
    "temp_relative": ("RUNNER_TEMP", "relative"),
    "temp_unc": ("RUNNER_TEMP", "\\\\server\\share"),
    "actions_false": ("GITHUB_ACTIONS", "false"),
    "actions_case": ("GITHUB_ACTIONS", "True"),
    "self_hosted": ("RUNNER_ENVIRONMENT", "self-hosted"),
    "environment_case": ("RUNNER_ENVIRONMENT", "GitHub-hosted"),
    "linux": ("RUNNER_OS", "Linux"),
    "os_case": ("RUNNER_OS", "windows"),
    "other_job": ("GITHUB_JOB", "preflight"),
    "job_case": ("GITHUB_JOB", "Recovery-drill"),
    "image_suffix": ("ImageOS", "win25-vs2026"),
    "image_other": ("ImageOS", "ubuntu24"),
    "run_zero": ("GITHUB_RUN_ID", "0"),
    "run_negative": ("GITHUB_RUN_ID", "-1"),
    "run_non_numeric": ("GITHUB_RUN_ID", "not-a-run"),
    "attempt_zero": ("GITHUB_RUN_ATTEMPT", "0"),
    "attempt_non_numeric": ("GITHUB_RUN_ATTEMPT", "not-an-attempt"),
    "log_injection": ("GITHUB_JOB", "bad\n::warning::synthetic"),
}
for field in FIELDS:
    NEGATIVE["missing_" + field] = (field, None)


class RunnerContextTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        executable = shutil.which("powershell.exe")
        if executable is None:
            raise AssertionError("Windows PowerShell erforderlich; kein Skip")
        for name in ("TEMP", "TMP", "TMPDIR"):
            path = Path(os.environ[name])
            if not path.is_dir() or path.resolve().drive.lower() != "f:":
                raise AssertionError("Explizite vorhandene F:-Runtime erforderlich")
        cases = [{"id": "positive", "context": copy.deepcopy(VALID)}]
        for name, (field, value) in NEGATIVE.items():
            context = copy.deepcopy(VALID)
            context[field] = value
            cases.append({"id": name, "context": context})
        cases.append({"id": "all_missing", "context": dict.fromkeys(FIELDS)})
        before = dict(os.environ)
        result = subprocess.run(
            [executable, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", PS_PROBE],
            input=json.dumps({"source": str(HELPER), "cases": cases}),
            capture_output=True, text=True, encoding="utf-8", timeout=30,
        )
        if result.returncode:
            raise AssertionError(result.stdout + result.stderr)
        if dict(os.environ) != before:
            raise AssertionError("Test hat die Prozessumgebung veraendert")
        cls.report = json.loads(result.stdout.strip())
        rows = cls.report["rows"]
        if [row["id"] for row in rows] != [case["id"] for case in cases]:
            raise AssertionError("Leere, doppelte oder fehlende Kontextprobe")
        cls.rows = {row["id"]: row for row in rows}

    def predicates(self, row):
        self.assertEqual(len(row["messages"]), 1)
        message = row["messages"][0]
        self.assertTrue(message.startswith("Recovery host predicates: "))
        pairs = message.removeprefix("Recovery host predicates: ").split("; ")
        values = dict(pair.split("=", 1) for pair in pairs)
        self.assertEqual(list(values), list(FIELDS))
        self.assertEqual(len(pairs), len(FIELDS))
        self.assertTrue(set(values.values()) <= {"True", "False"})
        return {key: value == "True" for key, value in values.items()}

    def test_positive_pure_context_has_no_rejection_or_output(self):
        row = self.rows["positive"]
        self.assertFalse(row["thrown"])
        self.assertEqual(row["failure"], "")
        self.assertEqual(row["messages"], [])
        self.assertEqual(self.report["scope"], "PURE_AST_CONTEXT_ONLY")
        self.assertIs(self.report["entryPointInvoked"], False)
        self.assertIs(self.report["environmentWritten"], False)

    def test_all_missing_reports_every_false_and_still_throws(self):
        row = self.rows["all_missing"]
        self.assertTrue(row["thrown"])
        self.assertEqual(row["failure"], HOST_ERROR)
        self.assertEqual(self.predicates(row), dict.fromkeys(FIELDS, False))

    def test_original_condition_and_administrator_guard_preserved(self):
        self.assertEqual(self.report["condition"].replace("\r\n", "\n"), CONDITION)
        source = HELPER.read_text(encoding="utf-8-sig")
        self.assertIn(ADMIN_GUARD, source)
        entry = source.split("# Kein dot-source-", 1)[1]
        self.assertLess(entry.index("Assert-HostedRunner"), entry.index("Initialize-NativeSupport"))
        self.assertLess(entry.index("Assert-HostedRunner"), entry.index("Prepare-RecoveryVolume"))

    def test_workflow_exact_binding_remains_required(self):
        raw = (ROOT / ".github/workflows/development.yml").read_bytes()
        self.assertEqual(workflow.validate_workflow(raw)["workflowSha256"], workflow.WORKFLOW_SHA256)
        for old, new in (
            (b"runs-on: windows-latest", b"runs-on: self-hosted"),
            (b"name: recovery-drill", b"name: another-job"),
            (b"shell: powershell", b"shell: pwsh"),
            (b"      PYTHONIOENCODING: utf-8", b"      RUNNER_ENVIRONMENT: github-hosted\n      PYTHONIOENCODING: utf-8"),
            (b"        id: recovery-runtime", b"        id: recovery-runtime\n        env:\n          RUNNER_ENVIRONMENT: github-hosted"),
        ):
            self.assertIn(old, raw)
            with self.subTest(mutation=new), self.assertRaises(ValueError):
                workflow.validate_workflow(raw.replace(old, new))


def add_negative(name, field):
    def test(self):
        row = self.rows[name]
        self.assertTrue(row["thrown"])
        self.assertEqual(row["failure"], HOST_ERROR)
        expected = dict.fromkeys(FIELDS, True)
        expected[field] = False
        self.assertEqual(self.predicates(row), expected)
        self.assertNotIn("::warning::", "".join(row["messages"]))
    setattr(RunnerContextTests, "test_reject_" + name, test)


for _name, (_field, _value) in NEGATIVE.items():
    add_negative(_name, _field)


if __name__ == "__main__":
    unittest.main()
