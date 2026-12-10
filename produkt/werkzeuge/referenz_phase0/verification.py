"""Ausführbare lokale Nachweise und vollständige Paritätsausgaben.

Rohlogs und Records gehören ausschliesslich ins explizite Runtimeverzeichnis.
Dieser Runner authentisiert weder Aussteller noch externen Elternfreeze.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path

import subprocess
import sys
import tempfile
import unittest
import uuid

from . import CONTRACT_SHA256, NAMESPACE, VERSION, canonical, digest, validate_phase0_evidence
from .contracts import CONTRACTS
from .testing import FIXTURES, differences, load, run_case, run_vector

ROOT = Path(__file__).resolve().parents[3]
OWNED = ['produkt/werkzeuge/referenz_phase0', 'produkt/vertraege/phase0']


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT).decode('utf-8').strip()


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    raw = canonical(value)
    with path.open('xb') as handle:
        handle.write(raw)
    return digest(value)


def source_snapshot():
    if git('status', '--porcelain'):
        raise RuntimeError('Nachweis verlangt einen sauberen Quellcommit.')
    files = git('ls-files', '--', *OWNED, 'produkt/werkzeuge/referenz', 'produkt/vertraege/v0',
                'produkt/vertraege/v1').splitlines()
    entries = [{'path': name, 'bytes': len((ROOT / name).read_bytes()),
                'rawSha256': hashlib.sha256((ROOT / name).read_bytes()).hexdigest()} for name in files]
    return {'kind': 'JSON_SOURCE_INVENTORY_WITH_RAW_FILE_PROVENANCE', 'sourceCommit': git('rev-parse', 'HEAD'),
            'files': entries}


class RecordingResult(unittest.TextTestResult):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.executed_ids = []

    def startTest(self, test):
        self.executed_ids.append(test.id())
        super().startTest(test)


def flatten(suite):
    for item in suite:
        if isinstance(item, unittest.TestSuite):
            yield from flatten(item)
        else:
            yield item.id()


def run_tests(output, lane, inventory):
    directory = ROOT / 'produkt/werkzeuge' / ('referenz' if lane == 'legacy' else 'referenz_phase0') / 'tests'
    suite = unittest.defaultTestLoader.discover(str(directory))
    expected_ids = list(flatten(suite))
    if not expected_ids or len(expected_ids) != len(set(expected_ids)):
        raise RuntimeError('Leere/doppelte Testinventur.')
    with (output / 'unittest.log').open('x', encoding='utf-8') as handle:
        result = unittest.TextTestRunner(stream=handle, verbosity=2, resultclass=RecordingResult).run(suite)
    data = {'suite': lane, 'sourceCommit': inventory['sourceCommit'], 'artifactSha256': digest(inventory),
            'toolchain': sys.version, 'platform': sys.platform, 'runId': str(uuid.uuid4()),
            'runtimeEnvironment': {k: os.environ[k] for k in
                ('TEMP', 'TMP', 'TMPDIR', 'PYTHONDONTWRITEBYTECODE', 'UV_CACHE_DIR')},
            'tempDirectory': tempfile.gettempdir(),
            'expectedTestIds': expected_ids, 'executedTestIds': result.executed_ids,
            'skipped': [{'id': t.id(), 'reason': reason} for t, reason in result.skipped],
            'failed': [{'id': t.id(), 'traceback': text} for t, text in result.failures],
            'errors': [{'id': t.id(), 'traceback': text} for t, text in result.errors],
            'expectedFailures': [t.id() for t, _ in result.expectedFailures],
            'unexpectedSuccesses': [t.id() for t in result.unexpectedSuccesses],
            'testsRun': result.testsRun,
            'status': 'passed' if (result.wasSuccessful() and not result.skipped and not result.expectedFailures
                                   and result.executed_ids == expected_ids) else 'failed',
            'releaseAuthorized': False}
    write(output / 'tests.json', data)
    return data


def export_lanes(output, inventory):
    manifest, corpus, vectors = load('manifest.json'), load('cases.json'), load('technical-vectors.json')
    pins = load('provenance.json')['sources']
    for name, expected in pins.items():
        path = (CONTRACTS if name == 'minimalmanifest.md' else FIXTURES) / name
        if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
            raise RuntimeError(f'Normquelle verändert: {name}')
    for key, value in [('casesSha256', corpus), ('vectorsSha256', vectors)]:
        if digest(value) != manifest['productDigests'][key]:
            raise RuntimeError('Produktdigest stimmt nicht: ' + key)
    by_id = {c['id']: c for c in corpus['cases']}
    if list(by_id) != manifest['caseIds']:
        raise RuntimeError('Fallinventur stimmt nicht.')
    mapping = []
    native = {r['caseId']: r['testId'] for group in ('packages', 'swiftData')
              for r in manifest['nativeRequiredTests'].get(group, [])}
    native.update({r['vectorId']: r['testId'] for r in manifest['technicalRequiredTests']})
    summaries = []
    for lane in ('reference', 'gateChecker.reference', 'standardJcs.reference',
                 'standardPointer.reference', 'technicalBinding.reference'):
        frozen = manifest['runContracts'][lane]
        contract = frozen['definition']
        if digest(contract) != frozen['sha256']:
            raise RuntimeError('Laufvertrag stimmt nicht: ' + lane)
        ids = contract['caseIds']
        if not ids or len(ids) != len(set(ids)):
            raise RuntimeError('Leerer/doppelter Pflichtnenner: ' + lane)
        rows, failed, historical = [], [], []
        group = contract.get('vectorGroup')
        population = {v['id']: v for v in vectors[group]} if group else by_id
        for identity in ids:
            entry = population[identity]
            if group:
                actual, snapshot, expected = run_vector(group, entry)
                invocation = {'api': entry.get('api', group), 'binding': entry.get('binding')}
                input_hash = digest(entry)
            else:
                invocation = manifest['invocations'][identity]
                actual, snapshot, expected = run_case(entry, invocation)
                input_hash = manifest['inputBindings'][identity]['inputSha256']
            diff = differences(actual, expected)
            preserved = identity == 'P0-D08'
            if preserved:
                historical.append(identity)
            if diff or preserved:
                failed.append(identity)
            row = {'id': identity, 'inputSha256': input_hash, 'invocation': invocation,
                   'output': actual, 'outputSha256': digest(actual), 'snapshot': snapshot,
                   'comparisonStatus': 'PRESERVED_NOT_ADOPTED' if preserved else 'failed' if diff else 'passed',
                   'differences': diff}
            rows.append(row)
            mapping.append({'id': identity, 'referenceLane': lane,
                'swiftLane': ('standardJcs.swift' if group == 'jcs' else 'standardPointer.swift' if group == 'pointers'
                              else 'technicalBinding.swift' if group == 'binding' else
                              'gateChecker.swift' if lane.startswith('gateChecker') else
                              'swiftDataRestore' if identity in contract['transportCaseIds'] else 'swiftPackage'),
                'nativeTestId': native.get(identity), 'resultFile': lane + '.json',
                'resultPointer': f'/results/{len(rows)-1}/output'})
        report = {'namespace': NAMESPACE, 'schemaVersion': VERSION, 'sourceCommit': inventory['sourceCommit'],
                  'candidate': manifest['reportBinding']['candidate'], 'contractSha256': CONTRACT_SHA256,
                  'casesSha256': digest(corpus), 'runContractId': lane, 'runContractSha256': frozen['sha256'],
                  'expectedCaseIds': ids, 'executedCaseIds': [row['id'] for row in rows],
                  'transportCaseIds': contract['transportCaseIds'], 'results': rows,
                  'historicalNotAdoptedCaseIds': historical, 'failedComparisonCaseIds': failed,
                  'status': 'failed' if failed else 'passed', 'releaseAuthorized': False}
        report_hash = write(output / (lane + '.json'), report)
        record = {'sourceCommit': inventory['sourceCommit'], 'artifactSha256': digest(inventory),
                  'contractSha256': CONTRACT_SHA256, 'casesSha256': digest(corpus),
                  'candidate': manifest['reportBinding']['candidate'], 'runId': str(uuid.uuid4()),
                  'issuer': 'local-open-reference-runner', 'toolchain': sys.version, 'platform': sys.platform,
                  'reportSha256': report_hash, 'status': report['status'], 'runKind': contract['runKind'],
                  'implementation': contract['implementation'], 'runContractId': lane,
                  'runContractSha256': frozen['sha256']}
        for suffix, field in [('CaseIds', 'caseIds'), ('TestIds', 'nativeTestIds'), ('TransportIds', 'transportCaseIds')]:
            record['expected' + suffix] = contract[field]
            record['executed' + suffix] = contract[field]
            record['skipped' + suffix] = []
            record['failed' + suffix] = [x for x in contract[field] if x in failed]
        expected_binding = {key: record[key] for key in ('sourceCommit', 'artifactSha256', 'contractSha256',
                            'casesSha256', 'candidate', 'issuer', 'reportSha256', 'runContractSha256')}
        expected_binding['runContract'] = contract
        check = validate_phase0_evidence(record, expected_binding)
        write(output / (lane + '.record.json'), record)
        write(output / (lane + '.binding.json'), expected_binding)
        write(output / (lane + '.record-check.json'), check)
        summaries.append({'lane': lane, 'executed': len(rows), 'reportSha256': report_hash,
                          'status': report['status'], 'historicalNotAdoptedCaseIds': historical,
                          'failedComparisonCaseIds': failed, 'recordCheck': check})
    write(output / 'case-mapping.json', {'sourceCommit': inventory['sourceCommit'],
        'cases': mapping, 'deferredCaseMap': manifest['deferredCaseMap'],
        'technicalNativeTests': manifest['technicalRequiredTests'],
        'swiftReferenceComparison': 'NOT_RUN', 'nativeExecution': 'NOT_RUN'})
    summary = {'sourceCommit': inventory['sourceCommit'], 'lanes': summaries,
        'd08HistoricalOracle': 'PRESERVED_NOT_ADOPTED',
        'd08PolicyRegression': 'Separate PolicyTests in tests.json; keine Umdeutung des historischen Oracles.',
        'releaseAuthorized': False, 'swiftReferenceComparison': 'NOT_RUN'}
    write(output / 'export-summary.json', summary)
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--suite', choices=['legacy', 'phase0', 'export'], required=True)
    parser.add_argument('--output-dir', type=Path, required=True)
    args = parser.parse_args()
    output = args.output_dir.resolve()
    if ROOT in output.parents or output == ROOT:
        raise RuntimeError('Nachweise dürfen nicht ins Produktrepository.')
    output.mkdir(parents=True, exist_ok=True)
    # Isolierte Kindprozesse statt gemeinsam geerbter Terminalexporte. Auch
    # parallele Worker dürfen sich weder Temp noch Bytecodepfade abnehmen.
    (output / 'tmp').mkdir(exist_ok=True)
    os.environ.update({k: str(output / 'tmp') for k in ('TEMP', 'TMP', 'TMPDIR')})
    os.environ.update(PYTHONDONTWRITEBYTECODE='1', PYTHONUTF8='1',
                      UV_CACHE_DIR=str(output / 'uv-cache'))
    sys.dont_write_bytecode = True
    tempfile.tempdir = None
    inventory = source_snapshot()
    write(output / 'artifact.json', inventory)
    result = export_lanes(output, inventory) if args.suite == 'export' else run_tests(output, args.suite, inventory)
    if source_snapshot() != inventory:
        raise RuntimeError('Quellen während Ausführung verändert.')
    print(json.dumps({'suite': args.suite, 'sourceCommit': inventory['sourceCommit'],
                      'status': result.get('status', 'EXPORTED_WITH_EXPLICIT_HISTORICAL_D08_BLOCK'),
                      'testsRun': result.get('testsRun'), 'output': str(output)}, ensure_ascii=False))
    return 1 if result.get('status') == 'failed' else 0


if __name__ == '__main__':
    raise SystemExit(main())
