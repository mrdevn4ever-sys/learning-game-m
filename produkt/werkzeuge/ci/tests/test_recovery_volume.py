"""Static and isolated mock tests only; never invoke the volume entry point."""
from pathlib import Path
import ast
import json
import os
import re
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[4]
HELPER = ROOT / "produkt/werkzeuge/ci/recovery_volume.ps1"
WORKFLOW = ROOT / ".github/workflows/development.yml"
EXPECTED_MOCK_IDS = (
    ["parser", "csharp-layout", "storage-command-metadata", "hosted-guard-rejects", "mock-prepare-cleanup", "mock-existing-f", "dos-alias-rejected"]
    + [f"image-{key}-rejected" for key in ("Id", "Size", "Subtype")]
    + ["reparse-rejected"]
    + [f"disk-{key}-rejected" for key in ("DevicePath", "ImagePath", "Attached", "BusType", "Size", "IsBoot", "IsSystem", "IsOffline", "IsReadOnly", "Guid", "diskCopies")]
    + [f"partial-{key}" for key in ("create", "mount", "initialize", "partition", "format", "assign")]
    + ["cleanup-foreign-f", "cleanup-dismount-failure", "cleanup-invalid-identity", "partition-guid-rejected", "partition-type-rejected"]
)


class RecoveryVolumeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = HELPER.read_text(encoding="utf-8-sig")
        cls.workflow = WORKFLOW.read_text(encoding="utf-8-sig")
        cls.job = cls.workflow.split("  recovery-drill:\n", 1)[1].split("  integration-review-block:\n", 1)[0]

    def test_guard_precedes_native_entrypoint(self):
        entry = self.source.split("# Kein dot-source-", 1)[1]
        self.assertLess(entry.index("Assert-HostedRunner"), entry.index("Initialize-NativeSupport"))
        guard = self.source.split("function Assert-HostedRunner", 1)[1].split("function Initialize-NativeSupport", 1)[0]
        for item in ("Is64BitProcess", "Win32NT", "GITHUB_ACTIONS", "RUNNER_ENVIRONMENT", "github-hosted", "RUNNER_ARCH", "X64", "recovery-drill", "Administrator", "RUNNER_TEMP"):
            self.assertIn(item, guard)
        self.assertNotRegex(self.source, r"(?i)\[switch\]\$(force|test|skip|dryrun)")

    def test_native_constants_and_abi(self):
        for item in ('DeviceId = 2', 'ec984aec-a0f9-47e9-901f-71415a66345b', 'MaximumSize = 512UL * 1024 * 1024',
                     'SectorSize = 512', 'ParentPath = IntPtr.Zero, SourcePath = IntPtr.Zero',
                     'ReadInfo(handle, buffer, 2, 24)', 'ReadInfo(handle, buffer, 1, 32)', 'ReadInfo(handle, buffer, 7, 12)',
                     'Subtype -ne 3', 'used < minimumUsed', 'ValidateLayout()'):
            self.assertIn(item, self.source)
        self.assertNotRegex(self.source, r'(?im)^\s*(diskpart|subst|New-VHD|Mount-VHD)\b')

    def test_only_image_bound_mutations(self):
        for expected in ('Initialize-Disk -InputObject $disk', 'New-Partition -InputObject $disk',
                         'Format-Volume -Partition $part', 'Set-Partition -InputObject $part',
                         'Dismount-DiskImage -ImagePath $context.Image', 'Remove-Item -LiteralPath $context.Image'):
            self.assertIn(expected, self.source)
        commands = '\n'.join(line for line in self.source.splitlines() if not line.lstrip().startswith('#'))
        self.assertNotRegex(commands, r'(?:Initialize-Disk|New-Partition|Format-Volume|Set-Partition)\s+-(?:Number|DiskNumber|DriveLetter)\b')
        self.assertNotIn('Select-Object -First', self.source)
        self.assertNotIn('Remove-Partition', self.source)
        self.assertNotIn('Clear-Disk', self.source)

    def test_rechecks_before_destructive_calls(self):
        pairs = (
            ('Initialize-Disk', 'Get-OwnedDisk'), ('New-Partition', 'Get-OwnedDisk'),
            ('Format-Volume -Partition', 'Get-OwnedPartition'), ('Set-Partition -InputObject', 'Get-OwnedPartition'),
            ('Dismount-DiskImage -ImagePath', 'Get-OwnedDisk'), ('Remove-Item -LiteralPath', 'Assert-OwnedImage'),
        )
        for call, check in pairs:
            lines = self.source.splitlines()
            index = next(i for i, line in enumerate(lines) if re.search(rf"^(?:\$\w+\s*=\s*)?{re.escape(call)}(?:\s|$)", line.strip()))
            self.assertIn(check, '\n'.join(lines[max(0, index - 8):index]), call)

    def test_partial_failure_and_cleanup_fail_closed(self):
        body = self.source.split('function Prepare-RecoveryVolume', 1)[1].split('function Clear-RecoveryVolume', 1)[0]
        self.assertLess(body.index('owner='), body.index('New-RecoveryImage'))
        self.assertIn('Clear-RecoveryVolume $context.Token $id', body)
        self.assertIn('throw $prepareError', body)
        cleanup = self.source.split('function Clear-RecoveryVolume', 1)[1]
        self.assertIn('Assert-RecoveryLetterOwner $disk', cleanup)
        self.assertIn('$images[0].Attached -or', cleanup)
        self.assertNotIn('-Recurse', cleanup)

    def test_workflow_contract_and_cleanup(self):
        self.assertIn('runs-on: windows-latest', self.job)
        self.assertIn('shell: powershell', self.job)
        self.assertIn('persist-credentials: false', self.job)
        self.assertLess(self.job.index('EXPECTED_SOURCE_SHA'), self.job.index('-Mode Prepare'))
        self.assertIn('always() && steps.recovery-runtime.outputs.owner', self.job)
        self.assertIn('-Mode Cleanup -OwnerToken $env:RECOVERY_VOLUME_OWNER -DiskId $env:RECOVERY_DISK_ID', self.job)
        self.assertIn('run_suite.py produkt/werkzeuge/steuerung/tests', self.job)
        self.assertIn('-p test_recovery_volume.py', self.job)
        self.assertNotIn('continue-on-error', self.job)
        self.assertIn('python produkt/werkzeuge/ci/review_gate.py', self.workflow)
        for key in ('TEMP', 'TMP', 'TMPDIR', 'PYTHONPYCACHEPREFIX', 'PIP_CACHE_DIR'):
            self.assertIn(key, self.job)
        self.assertIn('PYTHONUTF8:', self.workflow)
        self.assertIn('PYTHONIOENCODING: utf-8', self.job)

    def test_workflow_python_probe_syntax(self):
        probe = self.job.split("          @'\n", 1)[1].split("          '@ | python -", 1)[0]
        probe = '\n'.join(line[10:] for line in probe.splitlines())
        ast.parse(probe)
        for contract in ("os.name != 'nt'", "sys.platform != 'win32'", "path.resolve().drive.lower() != 'f:'", "runtime_path(paths['runtime']"):
            self.assertIn(contract, probe)

    def test_powershell_parser_layout_and_isolated_mocks(self):
        # Fail, do not skip, when the required Windows PowerShell is unavailable.
        executable = shutil.which('powershell.exe')
        self.assertIsNotNone(executable, 'Windows PowerShell is required for these safety tests')
        for key in ('TEMP', 'TMP', 'TMPDIR'):
            self.assertTrue(Path(os.environ[key]).is_dir(), f'{key} must be explicit and exist')
            self.assertEqual(Path(os.environ[key]).resolve().drive.lower(), 'f:')
        harness = Path(__file__).with_name('recovery_volume_safety.ps1')
        result = subprocess.run([executable, '-NoLogo', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass',
                                 '-File', str(harness), '-Source', str(HELPER)],
                                capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=90)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        report = json.loads(result.stdout.strip().splitlines()[-1])
        self.assertEqual(report['scope'], 'PARSER_CSHARP_AND_MOCKS_ONLY')
        self.assertEqual(report['ids'], EXPECTED_MOCK_IDS)
        self.assertEqual(report['executed'], len(EXPECTED_MOCK_IDS))
        self.assertEqual(len(set(report['ids'])), report['executed'])
        print(json.dumps(report, sort_keys=True), flush=True)


if __name__ == '__main__':
    unittest.main()
