"""Reine AST-Kontextproben: keine Hostsimulation, kein Volume-Einstieg."""
import copy
import hashlib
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
        ($env:ImageOS -notmatch '^win[0-9]{2,4}$' -and $env:ImageOS -cnotmatch '\Awin25-vs2026\z') -or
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
    "image_suffix": ("ImageOS", "win25-vs2027"),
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


# Offene Entwicklungsregression aus dem vorab gebundenen Anhang A.
# Die alten zwoelf Diagnoseabweichungen bleiben historische Abweichungen;
# diese neuen Sollwerte sind weder ein umetikettierter Lauf noch eine Freigabe.
# Original-/aktuelle Orakel bleiben getrennt. Nur der aktuelle Helfer wird geprueft.
MATRIX_SOURCE_SHA256 = '6b1a7c0e4c100822b2cc45db6814f2ef5eb507261cd14add4592a37dfd757d20'
MATRIX_IDENTITY_SHA256 = 'f309bcc4165180c838dfe58488500f367ad26ddd57186f6e05b388f030550484'
MATRIX_CASE_IDS_SHA256 = '58edc4aa4f9dee7b7a9f5700d6f14e873c6b66c5e3fd1e5e48586960b479010e'
MATRIX_INPUT_RECORDS = json.loads(r"""[
["present","System.String","Win32NT"],
["present","System.Boolean",true],
["present","System.String","X64"],
["present","System.String","D:/runner-data"],
["present","System.String","true"],
["present","System.String","github-hosted"],
["present","System.String","Windows"],
["present","System.String","recovery-drill"],
["present","System.String","win25-vs2026"],
["present","System.String","87654321"],
["present","System.String","2"],
["present","System.String","win25"],
["present","System.String","win00"],
["present","System.String","win123"],
["present","System.String","win2025"],
["present","System.String","WIN25"],
["present","System.String","win25\n"],
["present","System.String","WIN25\n"],
["present","System.String","win25-vs2027"],
["present","System.String","win25-vs2025"],
["present","System.String","win25-vs20260"],
["present","System.String","win25-vs202"],
["present","System.String","win25-vs02026"],
["present","System.String","win2025-vs2026"],
["present","System.String","win25-vs2026-arm64"],
["present","System.String","win25-vs2026preview"],
["present","System.String","WIN25-vs2026"],
["present","System.String","Win25-vs2026"],
["present","System.String","win25-VS2026"],
["present","System.String","WIN25-VS2026"],
["present","System.String","ubuntu24"],
["present","System.String","windows-2025-vs2026"],
["present","System.String","win2"],
["present","System.String","win12345"],
["present","System.String","win25\r\n"],
["present","System.String","win25\n\n"],
["present","System.String","win25\u0000"],
["present","System.String","win\uff12\uff15"],
["present","System.String","win25\u2013vs2026"],
["present","System.String","win25-vs\u00002026"],
["present","null",null],
["present","System.String",""],
["present","System.String","win25-vs2026\n::warning::data"],
["present","System.String"," win25-vs2026"],
["present","System.String","win25-vs2026 "],
["present","System.String","\twin25-vs2026"],
["present","System.String","win25-vs2026\t"],
["present","System.String","\rwin25-vs2026"],
["present","System.String","win25-vs2026\r"],
["present","System.String","\nwin25-vs2026"],
["present","System.String","win25-vs2026\n"],
["present","System.String","\r\nwin25-vs2026"],
["present","System.String","win25-vs2026\r\n"],
["present","System.String","\u0000win25-vs2026"],
["present","System.String","win25-vs2026\u0000"],
["present","System.String","\u00a0win25-vs2026"],
["present","System.String","win25-vs2026\u00a0"],
["present","System.String","\u2028win25-vs2026"],
["present","System.String","win25-vs2026\u2028"],
["absent","absent",null],
["present","System.String","Unix"],
["present","System.Boolean",false],
["present","System.String","ARM64"],
["present","System.String","x64"],
["present","System.String","F:/runner-data"],
["present","System.String","f:/runner-data"],
["present","System.String","relative"],
["present","System.String","\\\\server\\share"],
["present","System.String","false"],
["present","System.String","True"],
["present","System.String","self-hosted"],
["present","System.String","GitHub-hosted"],
["present","System.String","Linux"],
["present","System.String","windows"],
["present","System.String","preflight"],
["present","System.String","Recovery-drill"],
["present","System.String","bad\n::warning::data"],
["present","System.String","0"],
["present","System.String","-1"],
["present","System.String","not-a-run"],
["present","System.String","not-an-attempt"],
["present","System.String","D:\\synthetic-runner-temp"],
["present","System.String","123456789"],
["present","System.String","1"],
["present","System.String","F:\\synthetic"],
["present","System.String","bad\n::warning::synthetic"]
]""")

MATRIX_ORACLES = json.loads(r"""[
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"ALLOW_HOST_PREDICATE_ONLY","rejected":false,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[],"exception":null,"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=False; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=False; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"null","value":null,"formatted":""},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=False; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=False; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=False; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=False; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=False; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":false,"formatted":"False"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=False; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=False; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":false,"formatted":"False"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=True; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=False"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=False; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=False; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"null","value":null,"formatted":""},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=False; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=False; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=False; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=False; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=False; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":false,"formatted":"False"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=False; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":true,"formatted":"True"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=False; GITHUB_RUN_ATTEMPT=True"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"Is64BitProcess","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":true,"formatted":"True"},{"field":"RUNNER_OS","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_JOB","type":"System.Boolean","value":true,"formatted":"True"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":true,"formatted":"True"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":false,"formatted":"False"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=True; Is64BitProcess=True; RUNNER_ARCH=True; RUNNER_TEMP=True; GITHUB_ACTIONS=True; RUNNER_ENVIRONMENT=True; RUNNER_OS=True; GITHUB_JOB=True; ImageOS=False; GITHUB_RUN_ID=True; GITHUB_RUN_ATTEMPT=False"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"Is64BitProcess","type":"null","value":null,"formatted":""},{"field":"RUNNER_ARCH","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_OS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_JOB","type":"System.Boolean","value":false,"formatted":"False"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":false,"formatted":"False"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=False; Is64BitProcess=; RUNNER_ARCH=False; RUNNER_TEMP=False; GITHUB_ACTIONS=False; RUNNER_ENVIRONMENT=False; RUNNER_OS=False; GITHUB_JOB=False; ImageOS=False; GITHUB_RUN_ID=False; GITHUB_RUN_ATTEMPT=False"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"},
{"decision":"REJECT","rejected":true,"diagnosticArguments":[{"field":"Win32NT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"Is64BitProcess","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ARCH","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_TEMP","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_ACTIONS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_ENVIRONMENT","type":"System.Boolean","value":false,"formatted":"False"},{"field":"RUNNER_OS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_JOB","type":"System.Boolean","value":false,"formatted":"False"},{"field":"ImageOS","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ID","type":"System.Boolean","value":false,"formatted":"False"},{"field":"GITHUB_RUN_ATTEMPT","type":"System.Boolean","value":false,"formatted":"False"}],"diagnosticArgumentsEvaluatedHere":false,"diagnosticsEmittedOnlyWhenRejected":true,"messages":[{"type":"System.String","value":"Recovery host predicates: Win32NT=False; Is64BitProcess=False; RUNNER_ARCH=False; RUNNER_TEMP=False; GITHUB_ACTIONS=False; RUNNER_ENVIRONMENT=False; RUNNER_OS=False; GITHUB_JOB=False; ImageOS=False; GITHUB_RUN_ID=False; GITHUB_RUN_ATTEMPT=False"}],"exception":{"type":"System.String","value":"Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt."},"administratorAndStorage":"OUTSIDE_THIS_DECISION_NOT_RUN","status":"SPECIFIED_NOT_RUN"}
]""")

MATRIX_CASES = json.loads(r"""[
{"id":"image:official","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,8,9,10],"original":0,"proposed":1,"currentProspectiveCase":true},
{"id":"image:legacy","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,11,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:two_digits","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,12,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:three_digits","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,13,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:four_digits","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,14,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:old_uppercase","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,15,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:old_trailing_lf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,16,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:old_uppercase_lf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,3,4,5,6,7,17,9,10],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"image:future_suffix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,18,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prior_suffix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,19,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:long_version","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,20,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:short_version","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,21,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:zero_version","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,22,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:long_windows","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,23,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:arm_suffix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,24,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:preview_suffix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,25,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:upper_prefix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,26,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:mixed_prefix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,27,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:upper_vs","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,28,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:full_uppercase","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,29,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:other_os","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,30,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:display_label","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,31,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:bare_one_digit","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,32,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:bare_five_digits","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,33,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:bare_crlf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,34,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:bare_double_lf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,35,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:bare_nul","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,36,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:unicode_digits","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,37,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:unicode_dash","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,38,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:embedded_nul","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,39,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,40,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,41,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:log_suffix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,42,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_space","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,43,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_space","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,44,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_tab","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,45,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_tab","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,46,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_cr","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,47,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_cr","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,48,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_lf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,49,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_lf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,50,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_crlf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,51,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_crlf","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,52,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_nul","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,53,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_nul","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,54,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_nbsp","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,55,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_nbsp","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,56,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:prefix_line_separator","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,57,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:suffix_line_separator","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,58,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"image:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,3,4,5,6,7,59,9,10],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"win25:Win32NT:unix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_platform","inputs":[60,1,2,3,4,5,6,7,11,9,10],"original":2,"proposed":2,"currentProspectiveCase":true},
{"id":"win25:Win32NT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[40,1,2,3,4,5,6,7,11,9,10],"original":2,"proposed":2,"currentProspectiveCase":true},
{"id":"win25:Win32NT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[59,1,2,3,4,5,6,7,11,9,10],"original":2,"proposed":2,"currentProspectiveCase":true},
{"id":"win25:Is64BitProcess:32bit","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_process32","inputs":[0,61,2,3,4,5,6,7,11,9,10],"original":3,"proposed":3,"currentProspectiveCase":true},
{"id":"win25:Is64BitProcess:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,40,2,3,4,5,6,7,11,9,10],"original":4,"proposed":4,"currentProspectiveCase":true},
{"id":"win25:Is64BitProcess:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,59,2,3,4,5,6,7,11,9,10],"original":4,"proposed":4,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ARCH:arm64","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_arm64","inputs":[0,1,62,3,4,5,6,7,11,9,10],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ARCH:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_case","inputs":[0,1,63,3,4,5,6,7,11,9,10],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ARCH:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,40,3,4,5,6,7,11,9,10],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ARCH:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,59,3,4,5,6,7,11,9,10],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ARCH:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,41,3,4,5,6,7,11,9,10],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:f","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,64,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:f_lower","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,65,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:relative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_relative","inputs":[0,1,2,66,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:unc","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_unc","inputs":[0,1,2,67,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,40,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,59,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:RUNNER_TEMP:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,41,4,5,6,7,11,9,10],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"win25:GITHUB_ACTIONS:false","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_false","inputs":[0,1,2,3,68,5,6,7,11,9,10],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"win25:GITHUB_ACTIONS:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_case","inputs":[0,1,2,3,69,5,6,7,11,9,10],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"win25:GITHUB_ACTIONS:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,40,5,6,7,11,9,10],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"win25:GITHUB_ACTIONS:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,59,5,6,7,11,9,10],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"win25:GITHUB_ACTIONS:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,41,5,6,7,11,9,10],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ENVIRONMENT:self_hosted","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_self_hosted","inputs":[0,1,2,3,4,70,6,7,11,9,10],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ENVIRONMENT:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_environment_case","inputs":[0,1,2,3,4,71,6,7,11,9,10],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ENVIRONMENT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,40,6,7,11,9,10],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ENVIRONMENT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,59,6,7,11,9,10],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"win25:RUNNER_ENVIRONMENT:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,41,6,7,11,9,10],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"win25:RUNNER_OS:linux","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_linux","inputs":[0,1,2,3,4,5,72,7,11,9,10],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"win25:RUNNER_OS:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_os_case","inputs":[0,1,2,3,4,5,73,7,11,9,10],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"win25:RUNNER_OS:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,40,7,11,9,10],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"win25:RUNNER_OS:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,59,7,11,9,10],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"win25:RUNNER_OS:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,41,7,11,9,10],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:other","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_other_job","inputs":[0,1,2,3,4,5,6,74,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_job_case","inputs":[0,1,2,3,4,5,6,75,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:log_injection","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_log_injection","inputs":[0,1,2,3,4,5,6,76,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,40,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,59,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_JOB:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,41,11,9,10],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:zero","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_zero","inputs":[0,1,2,3,4,5,6,7,11,77,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:negative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_negative","inputs":[0,1,2,3,4,5,6,7,11,78,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:text","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_non_numeric","inputs":[0,1,2,3,4,5,6,7,11,79,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,11,40,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,11,59,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ID:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,11,41,10],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:zero","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_zero","inputs":[0,1,2,3,4,5,6,7,11,9,77],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:negative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,3,4,5,6,7,11,9,78],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:text","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,3,4,5,6,7,11,9,80],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,11,9,40],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,11,9,59],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25:GITHUB_RUN_ATTEMPT:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,11,9,41],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:Win32NT:unix","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_platform","inputs":[60,1,2,3,4,5,6,7,8,9,10],"original":13,"proposed":2,"currentProspectiveCase":true},
{"id":"win25-vs2026:Win32NT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[40,1,2,3,4,5,6,7,8,9,10],"original":13,"proposed":2,"currentProspectiveCase":true},
{"id":"win25-vs2026:Win32NT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[59,1,2,3,4,5,6,7,8,9,10],"original":13,"proposed":2,"currentProspectiveCase":true},
{"id":"win25-vs2026:Is64BitProcess:32bit","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_process32","inputs":[0,61,2,3,4,5,6,7,8,9,10],"original":14,"proposed":3,"currentProspectiveCase":true},
{"id":"win25-vs2026:Is64BitProcess:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,40,2,3,4,5,6,7,8,9,10],"original":15,"proposed":4,"currentProspectiveCase":true},
{"id":"win25-vs2026:Is64BitProcess:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,59,2,3,4,5,6,7,8,9,10],"original":15,"proposed":4,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ARCH:arm64","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_arm64","inputs":[0,1,62,3,4,5,6,7,8,9,10],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ARCH:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_case","inputs":[0,1,63,3,4,5,6,7,8,9,10],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ARCH:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,40,3,4,5,6,7,8,9,10],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ARCH:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,59,3,4,5,6,7,8,9,10],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ARCH:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,41,3,4,5,6,7,8,9,10],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:f","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,64,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:f_lower","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,65,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:relative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_relative","inputs":[0,1,2,66,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:unc","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_unc","inputs":[0,1,2,67,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,40,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,59,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_TEMP:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,41,4,5,6,7,8,9,10],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_ACTIONS:false","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_false","inputs":[0,1,2,3,68,5,6,7,8,9,10],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_ACTIONS:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_case","inputs":[0,1,2,3,69,5,6,7,8,9,10],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_ACTIONS:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,40,5,6,7,8,9,10],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_ACTIONS:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,59,5,6,7,8,9,10],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_ACTIONS:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,3,41,5,6,7,8,9,10],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ENVIRONMENT:self_hosted","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_self_hosted","inputs":[0,1,2,3,4,70,6,7,8,9,10],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ENVIRONMENT:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_environment_case","inputs":[0,1,2,3,4,71,6,7,8,9,10],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ENVIRONMENT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,40,6,7,8,9,10],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ENVIRONMENT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,59,6,7,8,9,10],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_ENVIRONMENT:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,3,4,41,6,7,8,9,10],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_OS:linux","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_linux","inputs":[0,1,2,3,4,5,72,7,8,9,10],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_OS:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_os_case","inputs":[0,1,2,3,4,5,73,7,8,9,10],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_OS:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,40,7,8,9,10],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_OS:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,59,7,8,9,10],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"win25-vs2026:RUNNER_OS:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,3,4,5,41,7,8,9,10],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:other","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_other_job","inputs":[0,1,2,3,4,5,6,74,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:case","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_job_case","inputs":[0,1,2,3,4,5,6,75,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:log_injection","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_log_injection","inputs":[0,1,2,3,4,5,6,76,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,40,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,59,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_JOB:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,3,4,5,6,41,8,9,10],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:zero","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_zero","inputs":[0,1,2,3,4,5,6,7,8,77,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:negative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_negative","inputs":[0,1,2,3,4,5,6,7,8,78,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:text","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_non_numeric","inputs":[0,1,2,3,4,5,6,7,8,79,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,8,40,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,8,59,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ID:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,3,4,5,6,7,8,41,10],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:zero","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_zero","inputs":[0,1,2,3,4,5,6,7,8,9,77],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:negative","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,3,4,5,6,7,8,9,78],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:text","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,3,4,5,6,7,8,9,80],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,8,9,40],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,8,9,59],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"win25-vs2026:GITHUB_RUN_ATTEMPT:empty","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,3,4,5,6,7,8,9,41],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"all_null","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_all_missing_reports_every_false_and_still_throws","inputs":[40,40,40,40,40,40,40,40,40,40,40],"original":24,"proposed":24,"currentProspectiveCase":true},
{"id":"all_absent","model":"SOURCE_PROPERTY_PRESERVING","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_all_missing_reports_every_false_and_still_throws","inputs":[59,59,59,59,59,59,59,59,59,59,59],"original":24,"proposed":24,"currentProspectiveCase":true},
{"id":"legacy/positive","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,81,4,5,6,7,11,82,83],"original":1,"proposed":1,"currentProspectiveCase":true},
{"id":"legacy/platform","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_platform","inputs":[60,1,2,81,4,5,6,7,11,82,83],"original":2,"proposed":2,"currentProspectiveCase":true},
{"id":"current-profile/platform","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_platform","inputs":[60,1,2,81,4,5,6,7,8,82,83],"original":13,"proposed":2,"currentProspectiveCase":true},
{"id":"legacy/process32","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_process32","inputs":[0,61,2,81,4,5,6,7,11,82,83],"original":3,"proposed":3,"currentProspectiveCase":true},
{"id":"current-profile/process32","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_process32","inputs":[0,61,2,81,4,5,6,7,8,82,83],"original":14,"proposed":3,"currentProspectiveCase":true},
{"id":"legacy/arch_arm64","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_arm64","inputs":[0,1,62,81,4,5,6,7,11,82,83],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"current-profile/arch_arm64","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_arm64","inputs":[0,1,62,81,4,5,6,7,8,82,83],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"legacy/arch_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_case","inputs":[0,1,63,81,4,5,6,7,11,82,83],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"current-profile/arch_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_case","inputs":[0,1,63,81,4,5,6,7,8,82,83],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"legacy/temp_f","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,84,4,5,6,7,11,82,83],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"current-profile/temp_f","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","inputs":[0,1,2,84,4,5,6,7,8,82,83],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"legacy/temp_relative","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_relative","inputs":[0,1,2,66,4,5,6,7,11,82,83],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"current-profile/temp_relative","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_relative","inputs":[0,1,2,66,4,5,6,7,8,82,83],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"legacy/temp_unc","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_unc","inputs":[0,1,2,67,4,5,6,7,11,82,83],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"current-profile/temp_unc","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_unc","inputs":[0,1,2,67,4,5,6,7,8,82,83],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"legacy/actions_false","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_false","inputs":[0,1,2,81,68,5,6,7,11,82,83],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"current-profile/actions_false","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_false","inputs":[0,1,2,81,68,5,6,7,8,82,83],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"legacy/actions_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_case","inputs":[0,1,2,81,69,5,6,7,11,82,83],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"current-profile/actions_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_case","inputs":[0,1,2,81,69,5,6,7,8,82,83],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"legacy/self_hosted","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_self_hosted","inputs":[0,1,2,81,4,70,6,7,11,82,83],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"current-profile/self_hosted","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_self_hosted","inputs":[0,1,2,81,4,70,6,7,8,82,83],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"legacy/environment_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_environment_case","inputs":[0,1,2,81,4,71,6,7,11,82,83],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"current-profile/environment_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_environment_case","inputs":[0,1,2,81,4,71,6,7,8,82,83],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"legacy/linux","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_linux","inputs":[0,1,2,81,4,5,72,7,11,82,83],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"current-profile/linux","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_linux","inputs":[0,1,2,81,4,5,72,7,8,82,83],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"legacy/os_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_os_case","inputs":[0,1,2,81,4,5,73,7,11,82,83],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"current-profile/os_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_os_case","inputs":[0,1,2,81,4,5,73,7,8,82,83],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"legacy/other_job","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_other_job","inputs":[0,1,2,81,4,5,6,74,11,82,83],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"current-profile/other_job","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_other_job","inputs":[0,1,2,81,4,5,6,74,8,82,83],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"legacy/job_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_job_case","inputs":[0,1,2,81,4,5,6,75,11,82,83],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"current-profile/job_case","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_job_case","inputs":[0,1,2,81,4,5,6,75,8,82,83],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"legacy/image_suffix","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,81,4,5,6,7,8,82,83],"original":0,"proposed":1,"currentProspectiveCase":false},
{"id":"legacy/image_other","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_other","inputs":[0,1,2,81,4,5,6,7,30,82,83],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"legacy/run_zero","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_zero","inputs":[0,1,2,81,4,5,6,7,11,77,83],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"current-profile/run_zero","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_zero","inputs":[0,1,2,81,4,5,6,7,8,77,83],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"legacy/run_negative","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_negative","inputs":[0,1,2,81,4,5,6,7,11,78,83],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"current-profile/run_negative","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_negative","inputs":[0,1,2,81,4,5,6,7,8,78,83],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"legacy/run_non_numeric","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_non_numeric","inputs":[0,1,2,81,4,5,6,7,11,79,83],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"current-profile/run_non_numeric","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_run_non_numeric","inputs":[0,1,2,81,4,5,6,7,8,79,83],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"legacy/attempt_zero","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_zero","inputs":[0,1,2,81,4,5,6,7,11,82,77],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"current-profile/attempt_zero","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_zero","inputs":[0,1,2,81,4,5,6,7,8,82,77],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"legacy/attempt_non_numeric","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,81,4,5,6,7,11,82,80],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"current-profile/attempt_non_numeric","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","inputs":[0,1,2,81,4,5,6,7,8,82,80],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"legacy/log_injection","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_log_injection","inputs":[0,1,2,81,4,5,6,85,11,82,83],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"current-profile/log_injection","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_log_injection","inputs":[0,1,2,81,4,5,6,85,8,82,83],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"legacy/missing_Win32NT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[40,1,2,81,4,5,6,7,11,82,83],"original":2,"proposed":2,"currentProspectiveCase":true},
{"id":"current-profile/missing_Win32NT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","inputs":[40,1,2,81,4,5,6,7,8,82,83],"original":13,"proposed":2,"currentProspectiveCase":true},
{"id":"legacy/missing_Is64BitProcess","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,40,2,81,4,5,6,7,11,82,83],"original":3,"proposed":3,"currentProspectiveCase":true},
{"id":"current-profile/missing_Is64BitProcess","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","inputs":[0,40,2,81,4,5,6,7,8,82,83],"original":14,"proposed":3,"currentProspectiveCase":true},
{"id":"legacy/missing_RUNNER_ARCH","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,40,81,4,5,6,7,11,82,83],"original":5,"proposed":5,"currentProspectiveCase":true},
{"id":"current-profile/missing_RUNNER_ARCH","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","inputs":[0,1,40,81,4,5,6,7,8,82,83],"original":16,"proposed":5,"currentProspectiveCase":true},
{"id":"legacy/missing_RUNNER_TEMP","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,40,4,5,6,7,11,82,83],"original":6,"proposed":6,"currentProspectiveCase":true},
{"id":"current-profile/missing_RUNNER_TEMP","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","inputs":[0,1,2,40,4,5,6,7,8,82,83],"original":17,"proposed":6,"currentProspectiveCase":true},
{"id":"legacy/missing_GITHUB_ACTIONS","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,81,40,5,6,7,11,82,83],"original":7,"proposed":7,"currentProspectiveCase":true},
{"id":"current-profile/missing_GITHUB_ACTIONS","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","inputs":[0,1,2,81,40,5,6,7,8,82,83],"original":18,"proposed":7,"currentProspectiveCase":true},
{"id":"legacy/missing_RUNNER_ENVIRONMENT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,81,4,40,6,7,11,82,83],"original":8,"proposed":8,"currentProspectiveCase":true},
{"id":"current-profile/missing_RUNNER_ENVIRONMENT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","inputs":[0,1,2,81,4,40,6,7,8,82,83],"original":19,"proposed":8,"currentProspectiveCase":true},
{"id":"legacy/missing_RUNNER_OS","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,81,4,5,40,7,11,82,83],"original":9,"proposed":9,"currentProspectiveCase":true},
{"id":"current-profile/missing_RUNNER_OS","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","inputs":[0,1,2,81,4,5,40,7,8,82,83],"original":20,"proposed":9,"currentProspectiveCase":true},
{"id":"legacy/missing_GITHUB_JOB","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,81,4,5,6,40,11,82,83],"original":10,"proposed":10,"currentProspectiveCase":true},
{"id":"current-profile/missing_GITHUB_JOB","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","inputs":[0,1,2,81,4,5,6,40,8,82,83],"original":21,"proposed":10,"currentProspectiveCase":true},
{"id":"legacy/missing_ImageOS","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_ImageOS","inputs":[0,1,2,81,4,5,6,7,40,82,83],"original":0,"proposed":0,"currentProspectiveCase":true},
{"id":"legacy/missing_GITHUB_RUN_ID","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,81,4,5,6,7,11,40,83],"original":11,"proposed":11,"currentProspectiveCase":true},
{"id":"current-profile/missing_GITHUB_RUN_ID","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","inputs":[0,1,2,81,4,5,6,7,8,40,83],"original":22,"proposed":11,"currentProspectiveCase":true},
{"id":"legacy/missing_GITHUB_RUN_ATTEMPT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,81,4,5,6,7,11,82,40],"original":12,"proposed":12,"currentProspectiveCase":true},
{"id":"current-profile/missing_GITHUB_RUN_ATTEMPT","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","inputs":[0,1,2,81,4,5,6,7,8,82,40],"original":23,"proposed":12,"currentProspectiveCase":true},
{"id":"legacy/all_missing","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_all_missing_reports_every_false_and_still_throws","inputs":[40,40,40,40,40,40,40,40,40,40,40],"original":25,"proposed":25,"currentProspectiveCase":true},
{"id":"current/official_positive","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","inputs":[0,1,2,81,4,5,6,7,8,82,83],"original":0,"proposed":1,"currentProspectiveCase":true},
{"id":"current/image_suffix","model":"LEGACY_CONTEXT_BOOL_CAST","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","inputs":[0,1,2,81,4,5,6,7,18,82,83],"original":0,"proposed":0,"currentProspectiveCase":true}
]""")

MATRIX_IDENTITIES = json.loads(r"""[
{"id":"test_recovery_runner_context.RunnerContextTests.test_all_missing_reports_every_false_and_still_throws","guardCaseIds":["all_null","all_absent","legacy/all_missing"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_original_condition_and_administrator_guard_preserved","guardCaseIds":[],"structuralCaseIds":["structure/condition","structure/administrator","structure/entry-native","structure/entry-prepare"],"originalTestIdentityUnchanged":true,"expectationRevision":true},
{"id":"test_recovery_runner_context.RunnerContextTests.test_positive_pure_context_has_no_rejection_or_output","guardCaseIds":["image:official","image:legacy","image:two_digits","image:three_digits","image:four_digits","image:old_uppercase","image:old_trailing_lf","image:old_uppercase_lf","legacy/positive","current/official_positive"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_case","guardCaseIds":["win25:GITHUB_ACTIONS:case","win25-vs2026:GITHUB_ACTIONS:case","legacy/actions_case","current-profile/actions_case"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_actions_false","guardCaseIds":["win25:GITHUB_ACTIONS:false","win25-vs2026:GITHUB_ACTIONS:false","legacy/actions_false","current-profile/actions_false"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_arm64","guardCaseIds":["win25:RUNNER_ARCH:arm64","win25-vs2026:RUNNER_ARCH:arm64","legacy/arch_arm64","current-profile/arch_arm64"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_arch_case","guardCaseIds":["win25:RUNNER_ARCH:case","win25-vs2026:RUNNER_ARCH:case","legacy/arch_case","current-profile/arch_case"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_non_numeric","guardCaseIds":["win25:GITHUB_RUN_ATTEMPT:negative","win25:GITHUB_RUN_ATTEMPT:text","win25-vs2026:GITHUB_RUN_ATTEMPT:negative","win25-vs2026:GITHUB_RUN_ATTEMPT:text","legacy/attempt_non_numeric","current-profile/attempt_non_numeric"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_attempt_zero","guardCaseIds":["win25:GITHUB_RUN_ATTEMPT:zero","win25-vs2026:GITHUB_RUN_ATTEMPT:zero","legacy/attempt_zero","current-profile/attempt_zero"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_environment_case","guardCaseIds":["win25:RUNNER_ENVIRONMENT:case","win25-vs2026:RUNNER_ENVIRONMENT:case","legacy/environment_case","current-profile/environment_case"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_image_other","guardCaseIds":["legacy/image_other"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_image_suffix","guardCaseIds":["image:future_suffix","image:prior_suffix","image:long_version","image:short_version","image:zero_version","image:long_windows","image:arm_suffix","image:preview_suffix","image:upper_prefix","image:mixed_prefix","image:upper_vs","image:full_uppercase","image:other_os","image:display_label","image:bare_one_digit","image:bare_five_digits","image:bare_crlf","image:bare_double_lf","image:bare_nul","image:unicode_digits","image:unicode_dash","image:embedded_nul","image:null","image:empty","image:log_suffix","image:prefix_space","image:suffix_space","image:prefix_tab","image:suffix_tab","image:prefix_cr","image:suffix_cr","image:prefix_lf","image:suffix_lf","image:prefix_crlf","image:suffix_crlf","image:prefix_nul","image:suffix_nul","image:prefix_nbsp","image:suffix_nbsp","image:prefix_line_separator","image:suffix_line_separator","image:absent","legacy/image_suffix","current/image_suffix"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":true},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_job_case","guardCaseIds":["win25:GITHUB_JOB:case","win25-vs2026:GITHUB_JOB:case","legacy/job_case","current-profile/job_case"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_linux","guardCaseIds":["win25:RUNNER_OS:linux","win25-vs2026:RUNNER_OS:linux","legacy/linux","current-profile/linux"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_log_injection","guardCaseIds":["win25:GITHUB_JOB:log_injection","win25-vs2026:GITHUB_JOB:log_injection","legacy/log_injection","current-profile/log_injection"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_ACTIONS","guardCaseIds":["win25:GITHUB_ACTIONS:null","win25:GITHUB_ACTIONS:absent","win25:GITHUB_ACTIONS:empty","win25-vs2026:GITHUB_ACTIONS:null","win25-vs2026:GITHUB_ACTIONS:absent","win25-vs2026:GITHUB_ACTIONS:empty","legacy/missing_GITHUB_ACTIONS","current-profile/missing_GITHUB_ACTIONS"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_JOB","guardCaseIds":["win25:GITHUB_JOB:null","win25:GITHUB_JOB:absent","win25:GITHUB_JOB:empty","win25-vs2026:GITHUB_JOB:null","win25-vs2026:GITHUB_JOB:absent","win25-vs2026:GITHUB_JOB:empty","legacy/missing_GITHUB_JOB","current-profile/missing_GITHUB_JOB"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ATTEMPT","guardCaseIds":["win25:GITHUB_RUN_ATTEMPT:null","win25:GITHUB_RUN_ATTEMPT:absent","win25:GITHUB_RUN_ATTEMPT:empty","win25-vs2026:GITHUB_RUN_ATTEMPT:null","win25-vs2026:GITHUB_RUN_ATTEMPT:absent","win25-vs2026:GITHUB_RUN_ATTEMPT:empty","legacy/missing_GITHUB_RUN_ATTEMPT","current-profile/missing_GITHUB_RUN_ATTEMPT"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_GITHUB_RUN_ID","guardCaseIds":["win25:GITHUB_RUN_ID:null","win25:GITHUB_RUN_ID:absent","win25:GITHUB_RUN_ID:empty","win25-vs2026:GITHUB_RUN_ID:null","win25-vs2026:GITHUB_RUN_ID:absent","win25-vs2026:GITHUB_RUN_ID:empty","legacy/missing_GITHUB_RUN_ID","current-profile/missing_GITHUB_RUN_ID"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_ImageOS","guardCaseIds":["legacy/missing_ImageOS"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Is64BitProcess","guardCaseIds":["win25:Is64BitProcess:null","win25:Is64BitProcess:absent","win25-vs2026:Is64BitProcess:null","win25-vs2026:Is64BitProcess:absent","legacy/missing_Is64BitProcess","current-profile/missing_Is64BitProcess"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ARCH","guardCaseIds":["win25:RUNNER_ARCH:null","win25:RUNNER_ARCH:absent","win25:RUNNER_ARCH:empty","win25-vs2026:RUNNER_ARCH:null","win25-vs2026:RUNNER_ARCH:absent","win25-vs2026:RUNNER_ARCH:empty","legacy/missing_RUNNER_ARCH","current-profile/missing_RUNNER_ARCH"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_ENVIRONMENT","guardCaseIds":["win25:RUNNER_ENVIRONMENT:null","win25:RUNNER_ENVIRONMENT:absent","win25:RUNNER_ENVIRONMENT:empty","win25-vs2026:RUNNER_ENVIRONMENT:null","win25-vs2026:RUNNER_ENVIRONMENT:absent","win25-vs2026:RUNNER_ENVIRONMENT:empty","legacy/missing_RUNNER_ENVIRONMENT","current-profile/missing_RUNNER_ENVIRONMENT"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_OS","guardCaseIds":["win25:RUNNER_OS:null","win25:RUNNER_OS:absent","win25:RUNNER_OS:empty","win25-vs2026:RUNNER_OS:null","win25-vs2026:RUNNER_OS:absent","win25-vs2026:RUNNER_OS:empty","legacy/missing_RUNNER_OS","current-profile/missing_RUNNER_OS"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_RUNNER_TEMP","guardCaseIds":["win25:RUNNER_TEMP:null","win25:RUNNER_TEMP:absent","win25:RUNNER_TEMP:empty","win25-vs2026:RUNNER_TEMP:null","win25-vs2026:RUNNER_TEMP:absent","win25-vs2026:RUNNER_TEMP:empty","legacy/missing_RUNNER_TEMP","current-profile/missing_RUNNER_TEMP"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_missing_Win32NT","guardCaseIds":["win25:Win32NT:null","win25:Win32NT:absent","win25-vs2026:Win32NT:null","win25-vs2026:Win32NT:absent","legacy/missing_Win32NT","current-profile/missing_Win32NT"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_os_case","guardCaseIds":["win25:RUNNER_OS:case","win25-vs2026:RUNNER_OS:case","legacy/os_case","current-profile/os_case"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_other_job","guardCaseIds":["win25:GITHUB_JOB:other","win25-vs2026:GITHUB_JOB:other","legacy/other_job","current-profile/other_job"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_platform","guardCaseIds":["win25:Win32NT:unix","win25-vs2026:Win32NT:unix","legacy/platform","current-profile/platform"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_process32","guardCaseIds":["win25:Is64BitProcess:32bit","win25-vs2026:Is64BitProcess:32bit","legacy/process32","current-profile/process32"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_run_negative","guardCaseIds":["win25:GITHUB_RUN_ID:negative","win25-vs2026:GITHUB_RUN_ID:negative","legacy/run_negative","current-profile/run_negative"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_run_non_numeric","guardCaseIds":["win25:GITHUB_RUN_ID:text","win25-vs2026:GITHUB_RUN_ID:text","legacy/run_non_numeric","current-profile/run_non_numeric"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_run_zero","guardCaseIds":["win25:GITHUB_RUN_ID:zero","win25-vs2026:GITHUB_RUN_ID:zero","legacy/run_zero","current-profile/run_zero"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_self_hosted","guardCaseIds":["win25:RUNNER_ENVIRONMENT:self_hosted","win25-vs2026:RUNNER_ENVIRONMENT:self_hosted","legacy/self_hosted","current-profile/self_hosted"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_f","guardCaseIds":["win25:RUNNER_TEMP:f","win25:RUNNER_TEMP:f_lower","win25-vs2026:RUNNER_TEMP:f","win25-vs2026:RUNNER_TEMP:f_lower","legacy/temp_f","current-profile/temp_f"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_relative","guardCaseIds":["win25:RUNNER_TEMP:relative","win25-vs2026:RUNNER_TEMP:relative","legacy/temp_relative","current-profile/temp_relative"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_reject_temp_unc","guardCaseIds":["win25:RUNNER_TEMP:unc","win25-vs2026:RUNNER_TEMP:unc","legacy/temp_unc","current-profile/temp_unc"],"structuralCaseIds":[],"originalTestIdentityUnchanged":true,"expectationRevision":false},
{"id":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","guardCaseIds":[],"structuralCaseIds":["workflow/baseline","workflow/mutation/01","workflow/mutation/02","workflow/mutation/03","workflow/mutation/04","workflow/mutation/05"],"originalTestIdentityUnchanged":true,"expectationRevision":false}
]""")

MATRIX_STRUCTURES = json.loads(r"""[
{"id":"structure/condition","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_original_condition_and_administrator_guard_preserved","expected":{"original":{"type":"System.String","value":"[Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or\n        -not [Environment]::Is64BitProcess -or\n        $env:RUNNER_ARCH -cne 'X64' -or\n        $env:RUNNER_TEMP -notmatch '^[A-EG-Za-eg-z]:[\\\\/]' -or\n        $env:GITHUB_ACTIONS -cne 'true' -or $env:RUNNER_ENVIRONMENT -cne 'github-hosted' -or\n        $env:RUNNER_OS -cne 'Windows' -or $env:GITHUB_JOB -cne 'recovery-drill' -or\n        $env:ImageOS -notmatch '^win[0-9]{2,4}$' -or\n        $env:GITHUB_RUN_ID -notmatch '^[1-9][0-9]*$' -or\n        $env:GITHUB_RUN_ATTEMPT -notmatch '^[1-9][0-9]*$'"},"proposed":{"type":"System.String","value":"[Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or\n        -not [Environment]::Is64BitProcess -or\n        $env:RUNNER_ARCH -cne 'X64' -or\n        $env:RUNNER_TEMP -notmatch '^[A-EG-Za-eg-z]:[\\\\/]' -or\n        $env:GITHUB_ACTIONS -cne 'true' -or $env:RUNNER_ENVIRONMENT -cne 'github-hosted' -or\n        $env:RUNNER_OS -cne 'Windows' -or $env:GITHUB_JOB -cne 'recovery-drill' -or\n        ($env:ImageOS -notmatch '^win[0-9]{2,4}$' -and $env:ImageOS -cnotmatch '\\Awin25-vs2026\\z') -or\n        $env:GITHUB_RUN_ID -notmatch '^[1-9][0-9]*$' -or\n        $env:GITHUB_RUN_ATTEMPT -notmatch '^[1-9][0-9]*$'"}},"assertion":"exact_first_if_condition","input":{"type":"BoundUTF8Source","sha256":"9e36e061ec068de8f594fc81a6a9865fc0b295c0ad57d15c182945e412db28d0","bytes":18969}},
{"id":"structure/administrator","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_original_condition_and_administrator_guard_preserved","expected":{"original":{"type":"System.String","value":"    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())\n    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {\n        throw 'Runner hat keine administrativen Rechte; keine Einrichtung.'\n    }\n"},"proposed":{"type":"System.String","value":"    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())\n    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {\n        throw 'Runner hat keine administrativen Rechte; keine Einrichtung.'\n    }\n"}},"assertion":"exact_contains","input":{"type":"BoundUTF8Source","sha256":"9e36e061ec068de8f594fc81a6a9865fc0b295c0ad57d15c182945e412db28d0","bytes":18969}},
{"id":"structure/entry-native","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_original_condition_and_administrator_guard_preserved","expected":{"original":{"type":"System.String","value":"Assert-HostedRunner < Initialize-NativeSupport"},"proposed":{"type":"System.String","value":"Assert-HostedRunner < Initialize-NativeSupport"}},"assertion":"entry_order","input":{"type":"BoundUTF8Source","sha256":"9e36e061ec068de8f594fc81a6a9865fc0b295c0ad57d15c182945e412db28d0","bytes":18969}},
{"id":"structure/entry-prepare","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_original_condition_and_administrator_guard_preserved","expected":{"original":{"type":"System.String","value":"Assert-HostedRunner < Prepare-RecoveryVolume"},"proposed":{"type":"System.String","value":"Assert-HostedRunner < Prepare-RecoveryVolume"}},"assertion":"entry_order","input":{"type":"BoundUTF8Source","sha256":"9e36e061ec068de8f594fc81a6a9865fc0b295c0ad57d15c182945e412db28d0","bytes":18969}},
{"id":"workflow/baseline","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"ACCEPT_EXACT_BOUND_WORKFLOW","proposed":"ACCEPT_EXACT_BOUND_WORKFLOW"},"input":{"type":"RawBytes","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}},
{"id":"workflow/mutation/01","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"RAISE_ValueError","proposed":"RAISE_ValueError"},"input":{"type":"BoundRawBytesReplacement","oldHex":"72756e732d6f6e3a2077696e646f77732d6c6174657374","newHex":"72756e732d6f6e3a2073656c662d686f73746564","occurrences":"all","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}},
{"id":"workflow/mutation/02","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"RAISE_ValueError","proposed":"RAISE_ValueError"},"input":{"type":"BoundRawBytesReplacement","oldHex":"6e616d653a207265636f766572792d6472696c6c","newHex":"6e616d653a20616e6f746865722d6a6f62","occurrences":"all","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}},
{"id":"workflow/mutation/03","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"RAISE_ValueError","proposed":"RAISE_ValueError"},"input":{"type":"BoundRawBytesReplacement","oldHex":"7368656c6c3a20706f7765727368656c6c","newHex":"7368656c6c3a2070777368","occurrences":"all","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}},
{"id":"workflow/mutation/04","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"RAISE_ValueError","proposed":"RAISE_ValueError"},"input":{"type":"BoundRawBytesReplacement","oldHex":"202020202020505954484f4e494f454e434f44494e473a207574662d38","newHex":"20202020202052554e4e45525f454e5649524f4e4d454e543a206769746875622d686f737465640a202020202020505954484f4e494f454e434f44494e473a207574662d38","occurrences":"all","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}},
{"id":"workflow/mutation/05","testIdentity":"test_recovery_runner_context.RunnerContextTests.test_workflow_exact_binding_remains_required","expected":{"original":"RAISE_ValueError","proposed":"RAISE_ValueError"},"input":{"type":"BoundRawBytesReplacement","oldHex":"202020202020202069643a207265636f766572792d72756e74696d65","newHex":"202020202020202069643a207265636f766572792d72756e74696d650a2020202020202020656e763a0a2020202020202020202052554e4e45525f454e5649524f4e4d454e543a206769746875622d686f73746564","occurrences":"all","sha256":"0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97","bytes":8294}}
]""")

CURRENT_NEGATIVE_CASE_IDS = json.loads(r"""[
"image:future_suffix",
"image:prior_suffix",
"image:long_version",
"image:short_version",
"image:zero_version",
"image:long_windows",
"image:arm_suffix",
"image:preview_suffix",
"image:upper_prefix",
"image:mixed_prefix",
"image:upper_vs",
"image:full_uppercase",
"image:other_os",
"image:display_label",
"image:bare_one_digit",
"image:bare_five_digits",
"image:bare_crlf",
"image:bare_double_lf",
"image:bare_nul",
"image:unicode_digits",
"image:unicode_dash",
"image:embedded_nul",
"image:null",
"image:empty",
"image:log_suffix",
"image:prefix_space",
"image:suffix_space",
"image:prefix_tab",
"image:suffix_tab",
"image:prefix_cr",
"image:suffix_cr",
"image:prefix_lf",
"image:suffix_lf",
"image:prefix_crlf",
"image:suffix_crlf",
"image:prefix_nul",
"image:suffix_nul",
"image:prefix_nbsp",
"image:suffix_nbsp",
"image:prefix_line_separator",
"image:suffix_line_separator",
"image:absent",
"win25:Win32NT:unix",
"win25:Win32NT:null",
"win25:Win32NT:absent",
"win25:Is64BitProcess:32bit",
"win25:Is64BitProcess:null",
"win25:Is64BitProcess:absent",
"win25:RUNNER_ARCH:arm64",
"win25:RUNNER_ARCH:case",
"win25:RUNNER_ARCH:null",
"win25:RUNNER_ARCH:absent",
"win25:RUNNER_ARCH:empty",
"win25:RUNNER_TEMP:f",
"win25:RUNNER_TEMP:f_lower",
"win25:RUNNER_TEMP:relative",
"win25:RUNNER_TEMP:unc",
"win25:RUNNER_TEMP:null",
"win25:RUNNER_TEMP:absent",
"win25:RUNNER_TEMP:empty",
"win25:GITHUB_ACTIONS:false",
"win25:GITHUB_ACTIONS:case",
"win25:GITHUB_ACTIONS:null",
"win25:GITHUB_ACTIONS:absent",
"win25:GITHUB_ACTIONS:empty",
"win25:RUNNER_ENVIRONMENT:self_hosted",
"win25:RUNNER_ENVIRONMENT:case",
"win25:RUNNER_ENVIRONMENT:null",
"win25:RUNNER_ENVIRONMENT:absent",
"win25:RUNNER_ENVIRONMENT:empty",
"win25:RUNNER_OS:linux",
"win25:RUNNER_OS:case",
"win25:RUNNER_OS:null",
"win25:RUNNER_OS:absent",
"win25:RUNNER_OS:empty",
"win25:GITHUB_JOB:other",
"win25:GITHUB_JOB:case",
"win25:GITHUB_JOB:log_injection",
"win25:GITHUB_JOB:null",
"win25:GITHUB_JOB:absent",
"win25:GITHUB_JOB:empty",
"win25:GITHUB_RUN_ID:zero",
"win25:GITHUB_RUN_ID:negative",
"win25:GITHUB_RUN_ID:text",
"win25:GITHUB_RUN_ID:null",
"win25:GITHUB_RUN_ID:absent",
"win25:GITHUB_RUN_ID:empty",
"win25:GITHUB_RUN_ATTEMPT:zero",
"win25:GITHUB_RUN_ATTEMPT:negative",
"win25:GITHUB_RUN_ATTEMPT:text",
"win25:GITHUB_RUN_ATTEMPT:null",
"win25:GITHUB_RUN_ATTEMPT:absent",
"win25:GITHUB_RUN_ATTEMPT:empty",
"win25-vs2026:Win32NT:unix",
"win25-vs2026:Win32NT:null",
"win25-vs2026:Win32NT:absent",
"win25-vs2026:Is64BitProcess:32bit",
"win25-vs2026:Is64BitProcess:null",
"win25-vs2026:Is64BitProcess:absent",
"win25-vs2026:RUNNER_ARCH:arm64",
"win25-vs2026:RUNNER_ARCH:case",
"win25-vs2026:RUNNER_ARCH:null",
"win25-vs2026:RUNNER_ARCH:absent",
"win25-vs2026:RUNNER_ARCH:empty",
"win25-vs2026:RUNNER_TEMP:f",
"win25-vs2026:RUNNER_TEMP:f_lower",
"win25-vs2026:RUNNER_TEMP:relative",
"win25-vs2026:RUNNER_TEMP:unc",
"win25-vs2026:RUNNER_TEMP:null",
"win25-vs2026:RUNNER_TEMP:absent",
"win25-vs2026:RUNNER_TEMP:empty",
"win25-vs2026:GITHUB_ACTIONS:false",
"win25-vs2026:GITHUB_ACTIONS:case",
"win25-vs2026:GITHUB_ACTIONS:null",
"win25-vs2026:GITHUB_ACTIONS:absent",
"win25-vs2026:GITHUB_ACTIONS:empty",
"win25-vs2026:RUNNER_ENVIRONMENT:self_hosted",
"win25-vs2026:RUNNER_ENVIRONMENT:case",
"win25-vs2026:RUNNER_ENVIRONMENT:null",
"win25-vs2026:RUNNER_ENVIRONMENT:absent",
"win25-vs2026:RUNNER_ENVIRONMENT:empty",
"win25-vs2026:RUNNER_OS:linux",
"win25-vs2026:RUNNER_OS:case",
"win25-vs2026:RUNNER_OS:null",
"win25-vs2026:RUNNER_OS:absent",
"win25-vs2026:RUNNER_OS:empty",
"win25-vs2026:GITHUB_JOB:other",
"win25-vs2026:GITHUB_JOB:case",
"win25-vs2026:GITHUB_JOB:log_injection",
"win25-vs2026:GITHUB_JOB:null",
"win25-vs2026:GITHUB_JOB:absent",
"win25-vs2026:GITHUB_JOB:empty",
"win25-vs2026:GITHUB_RUN_ID:zero",
"win25-vs2026:GITHUB_RUN_ID:negative",
"win25-vs2026:GITHUB_RUN_ID:text",
"win25-vs2026:GITHUB_RUN_ID:null",
"win25-vs2026:GITHUB_RUN_ID:absent",
"win25-vs2026:GITHUB_RUN_ID:empty",
"win25-vs2026:GITHUB_RUN_ATTEMPT:zero",
"win25-vs2026:GITHUB_RUN_ATTEMPT:negative",
"win25-vs2026:GITHUB_RUN_ATTEMPT:text",
"win25-vs2026:GITHUB_RUN_ATTEMPT:null",
"win25-vs2026:GITHUB_RUN_ATTEMPT:absent",
"win25-vs2026:GITHUB_RUN_ATTEMPT:empty",
"all_null",
"all_absent",
"legacy/platform",
"current-profile/platform",
"legacy/process32",
"current-profile/process32",
"legacy/arch_arm64",
"current-profile/arch_arm64",
"legacy/arch_case",
"current-profile/arch_case",
"legacy/temp_f",
"current-profile/temp_f",
"legacy/temp_relative",
"current-profile/temp_relative",
"legacy/temp_unc",
"current-profile/temp_unc",
"legacy/actions_false",
"current-profile/actions_false",
"legacy/actions_case",
"current-profile/actions_case",
"legacy/self_hosted",
"current-profile/self_hosted",
"legacy/environment_case",
"current-profile/environment_case",
"legacy/linux",
"current-profile/linux",
"legacy/os_case",
"current-profile/os_case",
"legacy/other_job",
"current-profile/other_job",
"legacy/job_case",
"current-profile/job_case",
"legacy/image_other",
"legacy/run_zero",
"current-profile/run_zero",
"legacy/run_negative",
"current-profile/run_negative",
"legacy/run_non_numeric",
"current-profile/run_non_numeric",
"legacy/attempt_zero",
"current-profile/attempt_zero",
"legacy/attempt_non_numeric",
"current-profile/attempt_non_numeric",
"legacy/log_injection",
"current-profile/log_injection",
"legacy/missing_Win32NT",
"current-profile/missing_Win32NT",
"legacy/missing_Is64BitProcess",
"current-profile/missing_Is64BitProcess",
"legacy/missing_RUNNER_ARCH",
"current-profile/missing_RUNNER_ARCH",
"legacy/missing_RUNNER_TEMP",
"current-profile/missing_RUNNER_TEMP",
"legacy/missing_GITHUB_ACTIONS",
"current-profile/missing_GITHUB_ACTIONS",
"legacy/missing_RUNNER_ENVIRONMENT",
"current-profile/missing_RUNNER_ENVIRONMENT",
"legacy/missing_RUNNER_OS",
"current-profile/missing_RUNNER_OS",
"legacy/missing_GITHUB_JOB",
"current-profile/missing_GITHUB_JOB",
"legacy/missing_ImageOS",
"legacy/missing_GITHUB_RUN_ID",
"current-profile/missing_GITHUB_RUN_ID",
"legacy/missing_GITHUB_RUN_ATTEMPT",
"current-profile/missing_GITHUB_RUN_ATTEMPT",
"legacy/all_missing",
"current/image_suffix"
]""")



# Derselbe AST-Sicherheitsfilter wie bei den erhaltenen alten Kontextproben.
# Danach zwei ausdruecklich getrennte Datenmodelle; niemals Prozess-env-Writes.
MATRIX_PS_PROBE = PS_PROBE.split("foreach ($name in $envNames) {", 1)[0] + r"""
$formats = @($first.FindAll({ param($n)
    $n -is [Management.Automation.Language.BinaryExpressionAst] -and $n.Operator -eq 'Format'
}, $true))
if ($formats.Count -ne 1 -or
    $formats[0].Right -isnot [Management.Automation.Language.ArrayLiteralAst] -or
    $formats[0].Right.Elements.Count -ne 11) { throw 'Diagnoseargumente fehlen/mehrdeutig' }
$fields = @('Win32NT', 'Is64BitProcess') + $envNames
$programs = @{}
foreach ($model in @('SOURCE_PROPERTY_PRESERVING', 'LEGACY_CONTEXT_BOOL_CAST')) {
    $texts = @($first.Extent.Text) + @($formats[0].Right.Elements | ForEach-Object { $_.Extent.Text })
    $blocks = @()
    foreach ($text in $texts) {
        foreach ($name in $envNames) {
            $text = $text.Replace(('$env:' + $name), ('$Context[''' + $name + ''']'))
        }
        $text = $text.Replace('[Environment]::OSVersion.Platform', '$Context[''Win32NT'']')
        if ($model -ceq 'SOURCE_PROPERTY_PRESERVING') {
            $text = $text.Replace('[Environment]::Is64BitProcess', '$Context[''Is64BitProcess'']')
        } else {
            $text = $text.Replace('[Environment]::Is64BitProcess', '[bool]$Context[''Is64BitProcess'']')
        }
        if ($text.Contains('$env:') -or $text.Contains('[Environment]')) { throw 'Hostzugriff im Datenmodell' }
        $blocks += [scriptblock]::Create('param($Context)' + "`n" + $text)
    }
    $programs[$model] = $blocks
}
$rows = @()
foreach ($case in $payload.cases) {
    if (-not $programs.ContainsKey([string]$case.model)) { throw 'Unbekanntes Datenmodell' }
    $context = @{}
    $inputShape = @()
    foreach ($field in $fields) {
        $property = $case.inputs.PSObject.Properties[$field]
        if ($null -eq $property) { throw 'Typisierter Eingang fehlt' }
        $record = $property.Value
        if ($record.presence -ceq 'present') {
            $context[$field] = $record.value
            $actualType = 'null'
            if ($null -ne $context[$field]) { $actualType = $context[$field].GetType().FullName }
        } elseif ($record.presence -ceq 'absent' -and $record.type -ceq 'absent' -and $null -eq $record.value) {
            $actualType = 'absent'
        } else { throw 'Ungueltige Praesenz' }
        if ($actualType -cne $record.type) { throw 'Eingangstyp veraendert' }
        $inputShape += [pscustomobject]@{ field = $field; presence = $record.presence; type = $actualType }
    }
    $blocks = $programs[[string]$case.model]
    $messages = New-Object 'System.Collections.Generic.List[string]'
    $thrown = $false; $failure = ''
    try { & $blocks[0] $context | ForEach-Object { $messages.Add([string]$_) } }
    catch { $thrown = $true; $failure = $_.Exception.Message }
    # Separater reiner Argumentprobeweg, auch wenn der Guard nichts emittiert.
    # Null bleibt null und wird nicht als Boolean False ausgegeben.
    $arguments = @()
    for ($i = 0; $i -lt $fields.Count; $i++) {
        $value = & $blocks[($i + 1)] $context
        $typeName = 'null'
        if ($null -ne $value) { $typeName = $value.GetType().FullName }
        $arguments += [pscustomobject]@{
            field = $fields[$i]; type = $typeName; value = $value; formatted = [string]$value
        }
    }
    $decision = 'ALLOW_HOST_PREDICATE_ONLY'
    if ($thrown) { $decision = 'REJECT' }
    $rows += [pscustomobject]@{
        id = $case.id; model = $case.model; decision = $decision; thrown = $thrown
        failure = $failure; messages = @($messages); diagnosticArguments = @($arguments)
        inputShape = @($inputShape)
    }
}
[pscustomobject]@{
    scope = 'PURE_AST_TYPED_CURRENT_ONLY'; condition = $first.Clauses[0].Item1.Extent.Text
    rows = @($rows); entryPointInvoked = $false; environmentWritten = $false
    argumentProbeSeparateFromEmission = $true
} | ConvertTo-Json -Depth 12 -Compress
"""


def _bound_matrix_inputs(case):
    return {field: dict(zip(('presence', 'type', 'value'), MATRIX_INPUT_RECORDS[index]))
            for field, index in zip(FIELDS, case['inputs'])}


def _load_bound_matrix(executable):
    # Feste Population und feste Zuordnung, nicht aus erfolgreichen Rows gewonnen.
    ids = [case['id'] for case in MATRIX_CASES]
    if len(ids) != 223 or len(set(ids)) != 223:
        raise AssertionError('Gebundene Guardpopulation fehlt/mehrdeutig')
    if hashlib.sha256('\n'.join(sorted(ids)).encode()).hexdigest() != MATRIX_CASE_IDS_SHA256:
        raise AssertionError('Guardidentitaeten abweichend')
    if len(MATRIX_IDENTITIES) != 38 or len(MATRIX_STRUCTURES) != 10:
        raise AssertionError('Identitaets-/Strukturpopulation abweichend')
    if hashlib.sha256('\n'.join(sorted(row['id'] for row in MATRIX_IDENTITIES)).encode()).hexdigest() != MATRIX_IDENTITY_SHA256:
        raise AssertionError('Testidentitaeten abweichend')
    guard_assignments = [(row['id'], case_id) for row in MATRIX_IDENTITIES for case_id in row['guardCaseIds']]
    structure_assignments = [(row['id'], case_id) for row in MATRIX_IDENTITIES for case_id in row['structuralCaseIds']]
    if sorted(guard_assignments) != sorted((case['testIdentity'], case['id']) for case in MATRIX_CASES):
        raise AssertionError('Guardzuordnung abweichend')
    if sorted(structure_assignments) != sorted((case['testIdentity'], case['id']) for case in MATRIX_STRUCTURES):
        raise AssertionError('Strukturzuordnung abweichend')
    if len({case['id'] for case in MATRIX_STRUCTURES}) != 10:
        raise AssertionError('Doppelte Strukturkontrolle')
    cases_by_id = {case['id']: case for case in MATRIX_CASES}
    if len(CURRENT_NEGATIVE_CASE_IDS) != 212 or len(set(CURRENT_NEGATIVE_CASE_IDS)) != 212:
        raise AssertionError('Aktuelle Negativpopulation abweichend')
    for case_id in CURRENT_NEGATIVE_CASE_IDS:
        if MATRIX_ORACLES[cases_by_id[case_id]['proposed']]['rejected'] is not True:
            raise AssertionError('Aktuelle Gegenprobe nicht negativ')
    cases = []
    for case in MATRIX_CASES:
        if len(case['inputs']) != len(FIELDS):
            raise AssertionError('Teilweise materialisierter Eingang')
        inputs = _bound_matrix_inputs(case)
        for record in inputs.values():
            value = record['value']
            actual_type = 'null' if value is None else 'System.Boolean' if type(value) is bool else 'System.String' if type(value) is str else None
            if record['presence'] == 'absent':
                if record != {'presence': 'absent', 'type': 'absent', 'value': None}:
                    raise AssertionError('Ungueltiger fehlender Eingang')
            elif record['presence'] != 'present' or actual_type != record['type']:
                raise AssertionError('Eingangstyp abweichend')
        cases.append({'id': case['id'], 'model': case['model'], 'inputs': inputs})
    before = dict(os.environ)
    result = subprocess.run(
        [executable, '-NoLogo', '-NoProfile', '-NonInteractive', '-Command', MATRIX_PS_PROBE],
        input=json.dumps({'source': str(HELPER), 'cases': cases}),
        capture_output=True, text=True, encoding='utf-8', timeout=60,
    )
    if result.returncode:
        raise AssertionError(result.stdout + result.stderr)
    if dict(os.environ) != before:
        raise AssertionError('Matrixprobe hat die Prozessumgebung veraendert')
    report = json.loads(result.stdout.strip())
    if [row['id'] for row in report['rows']] != ids:
        raise AssertionError('Leere, doppelte, fremde oder fehlende Matrixprobe')
    return report


def _assert_bound_matrix(self):
    report = self.matrix_report
    self.assertEqual(report['scope'], 'PURE_AST_TYPED_CURRENT_ONLY')
    self.assertIs(report['entryPointInvoked'], False)
    self.assertIs(report['environmentWritten'], False)
    self.assertIs(report['argumentProbeSeparateFromEmission'], True)
    # Die Originalorakel werden erhalten, nicht als aktuelle Erfolge gewertet.
    # Alle aktuellen Negativfaelle laufen ausschliesslich gegen HELPER.
    identity = 'test_recovery_runner_context.RunnerContextTests.' + self._testMethodName
    mapping = next(row for row in MATRIX_IDENTITIES if row['id'] == identity)
    rows = {row['id']: row for row in report['rows']}
    cases = {case['id']: case for case in MATRIX_CASES}
    for case_id in mapping['guardCaseIds']:
        case = cases[case_id]
        with self.subTest(guardCaseId=case_id, model=case['model']):
            expected = MATRIX_ORACLES[case['proposed']]
            actual = rows[case_id]
            self.assertEqual(actual['model'], case['model'])
            self.assertEqual(actual['decision'], expected['decision'])
            self.assertIs(actual['thrown'], expected['rejected'])
            self.assertEqual(actual['failure'], expected['exception']['value'] if expected['exception'] else '')
            self.assertEqual(actual['messages'], [message['value'] for message in expected['messages']])
            self.assertEqual(actual['inputShape'], [dict(field=field, presence=record['presence'], type=record['type'])
                                                   for field, record in _bound_matrix_inputs(case).items()])
            self.assertEqual(actual['diagnosticArguments'], expected['diagnosticArguments'])
            self.assertEqual([argument['field'] for argument in actual['diagnosticArguments']], list(FIELDS))
            for argument in actual['diagnosticArguments']:
                self.assertIn(argument['type'], ('System.Boolean', 'null'))
                self.assertIs(type(argument['value']), bool if argument['type'] == 'System.Boolean' else type(None))
            self.assertNotIn('::warning::', ''.join(actual['messages']))
    structures = {case['id']: case for case in MATRIX_STRUCTURES}
    for case_id in mapping['structuralCaseIds']:
        case = structures[case_id]
        with self.subTest(structuralCaseId=case_id):
            expected = case['expected']['proposed']
            if case_id == 'structure/condition':
                self.assertEqual(report['condition'].replace('\r\n', '\n'), expected['value'])
            elif case_id == 'structure/administrator':
                self.assertIn(expected['value'], HELPER.read_text(encoding='utf-8-sig'))
            elif case_id.startswith('structure/entry-'):
                entry = HELPER.read_text(encoding='utf-8-sig').split('# Kein dot-source-', 1)[1]
                first, second = expected['value'].split(' < ')
                self.assertLess(entry.index(first), entry.index(second))
            elif case_id == 'workflow/baseline':
                raw = (ROOT / '.github/workflows/development.yml').read_bytes()
                self.assertEqual(hashlib.sha256(raw).hexdigest(), case['input']['sha256'])
                self.assertEqual(len(raw), case['input']['bytes'])
                self.assertEqual(workflow.validate_workflow(raw)['workflowSha256'], workflow.WORKFLOW_SHA256)
            elif case_id.startswith('workflow/mutation/'):
                raw = (ROOT / '.github/workflows/development.yml').read_bytes()
                old, new = bytes.fromhex(case['input']['oldHex']), bytes.fromhex(case['input']['newHex'])
                self.assertIn(old, raw)
                with self.assertRaises(ValueError):
                    workflow.validate_workflow(raw.replace(old, new))
            else:
                self.fail('Nicht zugeordnete Strukturkontrolle: ' + case_id)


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
        cls.matrix_report = _load_bound_matrix(executable)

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
        _assert_bound_matrix(self)

    def test_all_missing_reports_every_false_and_still_throws(self):
        row = self.rows["all_missing"]
        self.assertTrue(row["thrown"])
        self.assertEqual(row["failure"], HOST_ERROR)
        self.assertEqual(self.predicates(row), dict.fromkeys(FIELDS, False))
        _assert_bound_matrix(self)

    def test_original_condition_and_administrator_guard_preserved(self):
        self.assertEqual(self.report["condition"].replace("\r\n", "\n"), CONDITION)
        source = HELPER.read_text(encoding="utf-8-sig")
        self.assertIn(ADMIN_GUARD, source)
        entry = source.split("# Kein dot-source-", 1)[1]
        self.assertLess(entry.index("Assert-HostedRunner"), entry.index("Initialize-NativeSupport"))
        self.assertLess(entry.index("Assert-HostedRunner"), entry.index("Prepare-RecoveryVolume"))
        _assert_bound_matrix(self)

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
        _assert_bound_matrix(self)


def add_negative(name, field):
    def test(self):
        row = self.rows[name]
        self.assertTrue(row["thrown"])
        self.assertEqual(row["failure"], HOST_ERROR)
        expected = dict.fromkeys(FIELDS, True)
        expected[field] = False
        self.assertEqual(self.predicates(row), expected)
        self.assertNotIn("::warning::", "".join(row["messages"]))
        _assert_bound_matrix(self)
    setattr(RunnerContextTests, "test_reject_" + name, test)


for _name, (_field, _value) in NEGATIVE.items():
    add_negative(_name, _field)


if __name__ == "__main__":
    unittest.main()
