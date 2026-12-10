"""Alle eingefrorenen Identitäten, ohne Skip oder neue historische Sollwerte."""
import hashlib
import unittest

from produkt.werkzeuge.referenz_phase0 import canonical, digest
from produkt.werkzeuge.referenz_phase0.contracts import CONTRACTS, CONTRACT_SHA256
from produkt.werkzeuge.referenz_phase0.contracts import structure_errors
from produkt.werkzeuge.referenz_phase0.testing import (FIXTURES, load, run_case, run_vector)

CASES = load('cases.json')
MANIFEST = load('manifest.json')
VECTORS = load('technical-vectors.json')


class CorpusTests(unittest.TestCase):
    def test_exact_population(self):
        ids = [c['id'] for c in CASES['cases']]
        self.assertEqual(ids, MANIFEST['caseIds'])
        self.assertEqual(len(ids), 110)
        self.assertEqual(len(set(ids)), 110)
        self.assertEqual({k: len(VECTORS[k]) for k in ('jcs', 'pointers', 'binding')},
                         {'jcs': 68, 'pointers': 21, 'binding': 150})
        for lane in MANIFEST['runContracts'].values():
            self.assertEqual(digest(lane['definition']), lane['sha256'])

    def test_byte_provenance(self):
        for name, expected in load('provenance.json')['sources'].items():
            file = (CONTRACTS if name == 'minimalmanifest.md' else FIXTURES) / name
            self.assertEqual(hashlib.sha256(file.read_bytes()).hexdigest(), expected, name)
        text = (CONTRACTS / 'minimalmanifest.md').read_bytes().decode('utf-8')
        self.assertEqual(digest(text), CONTRACT_SHA256)

    def test_jcs_relations(self):
        results = {v['id']: run_vector('jcs', v)[0] for v in VECTORS['jcs']}
        for relation in VECTORS['jcsRelations']:
            equal = results[relation['a']] == results[relation['b']]
            self.assertEqual(equal, relation['relation'] == 'equal')

    def test_all_outputs_obey_public_schema(self):
        for case in CASES['cases']:
            with self.subTest(case=case['id']):
                result, snapshot, _ = run_case(case, MANIFEST['invocations'][case['id']])
                name = 'gate-result' if case['kind'] == 'gate' else 'error' if 'error' in result else 'report'
                self.assertEqual(structure_errors(result, name), [])
                if snapshot is not None:
                    self.assertEqual(structure_errors(snapshot, 'snapshot'), [])


def case_test(case):
    def test(self):
        result, snapshot, expected = run_case(case, MANIFEST['invocations'][case['id']])
        if case['id'] == 'P0-D08':
            # Ausführung bleibt im Nenner. Das historische Fachoracle ist
            # NICHT angenommen: hier ausschliesslich technische Bindung.
            self.assertNotIn('error', result)
            for key in ('namespace', 'schemaVersion', 'candidate', 'inputSha256', 'contractSha256'):
                self.assertEqual(result[key], expected[key])
            self.assertEqual(CASES['policyPrecedence']['historicalExpectedStatus'],
                             'PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE')
        else:
            self.assertEqual(result, expected)
        if snapshot is not None:
            self.assertEqual(canonical(snapshot), canonical(case['input']))
    return test


def vector_test(group, vector):
    def test(self):
        actual, snapshot, expected = run_vector(group, vector)
        self.assertEqual(actual, expected)
        if snapshot is not None:
            self.assertEqual(canonical(snapshot), canonical(vector['data']))
    return test


for case in CASES['cases']:
    name = 'test_' + case['id'].replace('-', '_')
    if case['id'] == 'P0-D08':
        name += '_TECHNICAL_ONLY_PRESERVED_NOT_ADOPTED'
    setattr(CorpusTests, name, case_test(case))
for group in ('jcs', 'pointers', 'binding'):
    for vector in VECTORS[group]:
        setattr(CorpusTests, 'test_' + vector['id'].replace('-', '_'), vector_test(group, vector))
