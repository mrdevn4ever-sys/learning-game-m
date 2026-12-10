"""Zusätzliche prospektive Policy-, Struktur- und Unabhängigkeitsregressionen."""
from copy import deepcopy
import json
from pathlib import Path
import random
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import uuid

from jsonschema import FormatChecker

from produkt.werkzeuge.referenz_phase0 import (CONTRACT_SHA256, ContractError, canonical,
    decode, digest, evaluate_bytes, restore_phase0_snapshot, validate_phase0_evidence)
from produkt.werkzeuge.referenz_phase0.contracts import CONTRACTS, schema, structure_errors
from produkt.werkzeuge.referenz_phase0.engine import HELP
from produkt.werkzeuge.referenz_phase0.testing import load, invoke

CASES = {c['id']: c for c in load('cases.json')['cases']}
MANIFEST = load('manifest.json')
ROOT = Path(__file__).resolve().parents[4]


def request(case='P0-C04'):
    return deepcopy(CASES[case]['input'])


def binding(value, restore=False):
    req = value['request'] if restore else value
    result = {'candidate': deepcopy(req['candidate']), 'contractSha256': CONTRACT_SHA256,
              'inputSha256': digest(req)}
    if restore:
        result['transportSha256'] = digest(value)
    return result


def evaluate(value):
    return evaluate_bytes(canonical(value), binding(value))


def new_event(value, kind, payload, actor='system'):
    e = deepcopy(value['events'][0])
    e.update(eventId=str(uuid.uuid4()), seq=max(x['seq'] for x in value['events']) + 1,
             type=kind, payload=payload, actor=actor)
    value['events'].append(e)
    for s in value['surfaceEvidence']:
        s['throughSeq'] = e['seq']
    return e


class PolicyTests(unittest.TestCase):
    def test_ADR0007_redundant_copy_preserves_full_root(self):
        value = request('P0-D08')
        result = evaluate(value)
        self.assertEqual(result['facts']['support.ten.before'], 'falsch')
        self.assertEqual(result['facts']['support.general'], 'falsch')
        self.assertEqual(result['facts']['support.ten.received'], 'falsch')
        self.assertEqual(result['decisions']['attempt.ten'], 'must_claim')
        self.assertEqual(result['deferred'], [])
        self.assertEqual(CASES['P0-D08']['expected']['decisions']['attempt.ten'], 'undecidable')
        # Separater neuer Policyvergleich; Originaloracle bleibt bytegebunden.
        no_copy = deepcopy(value)
        no_copy['surfaceEvidence'].pop()
        expected = evaluate(no_copy)
        for field in ('facts', 'decisions', 'claims', 'witnesses', 'deferred'):
            self.assertEqual(result[field], expected[field])

    def test_ADR0007_no_union_of_partial_sources(self):
        result = evaluate(request('P0-D07'))
        self.assertEqual(result['facts']['support.ten.before'], 'unbekannt')
        self.assertEqual(result['decisions']['attempt.ten'], 'undecidable')
        self.assertEqual(result['decisions']['attempt.path.displayed'], 'must_claim')

    def test_ADR0007_unclear_alias_is_unknown(self):
        value = request('P0-D08')
        value['surfaceEvidence'][1]['complete'] = False
        result = evaluate(value)
        self.assertIn('P1-COVERAGE-MULTISOURCE', result['deferred'])
        self.assertEqual(result['facts']['support.ten.before'], 'unbekannt')
        self.assertEqual(result['decisions']['attempt.ten'], 'undecidable')
        self.assertEqual(result['decisions']['attempt.path.displayed'], 'must_claim')

    def test_ADR0007_unlinked_copies_are_not_independent(self):
        value = request('P0-D08')
        value['surfaceEvidence'][1]['derivedFrom'] = None
        result = evaluate(value)
        self.assertIn('P1-COVERAGE-MULTISOURCE', result['deferred'])
        self.assertEqual(result['decisions']['attempt.ten'], 'undecidable')

    def test_ADR0007_copy_chain_does_not_amplify(self):
        value = request('P0-D08')
        clone = deepcopy(value['surfaceEvidence'][1])
        clone.update(sourceId='third', derivedFrom=clone['sourceId'])
        value['surfaceEvidence'].append(clone)
        self.assertEqual(evaluate(value)['decisions']['attempt.ten'], 'must_claim')

    def test_invalid_material_does_not_destroy_independent_answer(self):
        value = request('P0-C27')
        result = evaluate(value)
        self.assertEqual(result['decisions']['attempt.result.correct'], 'must_claim')
        self.assertEqual(result['facts']['proof.ten.valid'], 'falsch')

    def test_invalid_answer_does_not_reactivate_old_answer(self):
        value = request('P0-C23')
        close = value['events'].pop()
        new = new_event(value, 'answer.committed', {
            'answerId': str(uuid.uuid4()), 'inputId': value['events'][1]['payload']['inputId'],
            'value': 15, 'origin': 'direkt'}, 'child')
        close['seq'] = new['seq'] + 1; value['events'].append(close)
        new_event(value, 'observation.invalidated', {'eventIds': [new['eventId']], 'reason': 'Ungültige aktuelle Kette.'})
        result = evaluate(value)
        self.assertEqual(result['facts']['proof.result.valid'], 'falsch')
        self.assertEqual(result['witnesses']['answerEventId'], new['eventId'])

    def test_global_veto_dominates_even_empty_guards(self):
        value = request('P0-C10')
        new_event(value, 'content.withdrawn', {'content': value['candidate']['content'], 'reason': 'Rückzug.'})
        result = evaluate(value)
        for key in ('result', 'ten', 'path', 'history'):
            self.assertEqual(result['facts'][f'proof.{key}.valid'], 'falsch')
        self.assertEqual(result['claims'], [])

    def test_profile_erasure_is_veto_not_physical_deletion(self):
        value = request()
        new_event(value, 'profile.erasure_requested', {'profileId': value['events'][0]['payload']['profileId']})
        result = evaluate(value)
        self.assertEqual(result['claims'], [])
        self.assertEqual(result['facts']['observation.valid'], 'falsch')
        self.assertNotIn('deleted', result)

    def test_invalid_close_makes_submission_unknown(self):
        value = request()
        new_event(value, 'observation.invalidated', {'eventIds': [value['events'][-1]['eventId']], 'reason': 'Abschluss ungültig.'})
        result = evaluate(value)
        self.assertEqual(result['facts']['attempt.submitted'], 'unbekannt')
        self.assertEqual(result['facts']['observation.valid'], 'falsch')
        self.assertEqual(result['facts']['answer.value.15'], 'wahr')

    def test_new_answer_after_gap_recovers_only_result(self):
        result = evaluate(request('P0-C20'))
        self.assertEqual(result['decisions']['attempt.result.correct'], 'must_claim')
        self.assertEqual(result['facts']['board.ten.child'], 'unbekannt')

    def test_new_gap_after_fresh_answer_loses_currency(self):
        value = request('P0-C20'); close = value['events'].pop()
        new_event(value, 'condition.observed', {'kind': 'interruption', 'detail': 'Unterbruch.'})
        close['seq'] = value['events'][-1]['seq'] + 1; value['events'].append(close)
        value['surfaceEvidence'][0]['throughSeq'] = close['seq']
        self.assertEqual(evaluate(value)['facts']['answer.value.15'], 'unbekannt')

    def test_own_history_before_T05_gap_survives(self):
        result = evaluate(request('P0-D10'))
        self.assertEqual(result['decisions']['history.ten.displayed'], 'must_claim')
        self.assertEqual(result['facts']['proof.ten.valid'], 'unbekannt')
        self.assertIsNone(result['witnesses']['currentAnchorEventId'])

    def test_H510_synthetic_text_binding_only(self):
        value = request('P0-C17'); close = value['events'].pop()
        e = new_event(value, 'support.presented', {'supportId': str(uuid.uuid4()),
            'textKey': 'H510', 'displayedText': HELP['H510'][1], 'kind': 'teilschritt',
            'target': 'ten.step', 'effect': 'hinweis', 'channel': 'visuell'}, 'app')
        close['seq'] = e['seq'] + 1; value['events'].append(close)
        value['surfaceEvidence'][0]['throughSeq'] = close['seq']
        value['surfaceEvidence'][0]['signals'].append({'eventId': e['eventId'], 'target': 'ten.step', 'order': 'seq'})
        result = evaluate(value)
        self.assertEqual(result['decisions']['attempt.ten'], 'must_claim')
        self.assertEqual(result['facts']['support.ten.received'], 'wahr')

    def test_HU_synthetic_unknown_material_only(self):
        value = request('P0-C20'); close = value['events'].pop()
        e = new_event(value, 'support.presented', {'supportId': str(uuid.uuid4()),
            'textKey': 'HU', 'displayedText': HELP['HU'][1], 'kind': 'teilschritt',
            'target': 'ten.step', 'effect': 'hinweis', 'channel': 'visuell'}, 'app')
        close['seq'] = e['seq'] + 1; value['events'].append(close)
        value['surfaceEvidence'][0]['throughSeq'] = close['seq']
        value['surfaceEvidence'][0]['signals'].append({'eventId': e['eventId'], 'target': 'ten.step', 'order': 'seq'})
        result = evaluate(value)
        self.assertEqual(result['decisions']['attempt.result.correct'], 'must_claim')
        self.assertEqual(result['facts']['support.ten.received'], 'wahr')
        self.assertEqual(result['facts']['support.ten.before'], 'unbekannt')


class BoundaryTests(unittest.TestCase):
    pass


def boundary_test(boundary, cid):
    def test(self):
        value = request(cid)
        if boundary == 'P1-COVERAGE-MULTISOURCE':
            value['surfaceEvidence'][1]['complete'] = False
        result = evaluate(value)
        self.assertIn(boundary, result['deferred'])
        self.assertEqual(result['decisions']['attempt.result.correct'], 'must_claim')
        if boundary.startswith('P1-COVERAGE') or boundary == 'P1-M-HELP-EXTENDED':
            self.assertEqual(result['decisions']['attempt.ten'], 'undecidable')
        elif boundary in ('P1-M-FIELD-EXTENDED', 'P1-M-REPORT-EXTENDED', 'P1-HISTORY-QUALIFICATION'):
            self.assertTrue(result['unsupportedClaims'])
            self.assertTrue(all(c['decision'] == 'undecidable' for c in result['unsupportedClaims']))
        else:
            self.assertNotEqual(result['decisions']['attempt.ten'], 'must_claim')
            self.assertNotEqual(result['decisions']['attempt.ten.guided'], 'must_claim')
    return test


for boundary, cid in MANIFEST['deferredCaseMap'].items():
    setattr(BoundaryTests, 'test_' + boundary.replace('-', '_'), boundary_test(boundary, cid))


class IntegrityTests(unittest.TestCase):
    def error(self, value, code, stage=5):
        with self.assertRaises(ContractError) as caught:
            evaluate(value)
        self.assertEqual((caught.exception.stage, caught.exception.code), (stage, code))
        self.assertEqual(set(caught.exception.as_dict()), {'namespace', 'schemaVersion', 'error'})
        return caught.exception

    def test_missing_binding_is_contract_error(self):
        with self.assertRaises(ContractError) as caught:
            evaluate_bytes(canonical(request()))
        self.assertEqual(caught.exception.code, 'binding_missing')

    def test_restore_replays_before_readback(self):
        value = request('P0-R01')
        value['request']['events'][1]['payload']['fromZone'] = 'left'
        with self.assertRaises(ContractError) as caught:
            restore_phase0_snapshot(canonical(value), binding(value, True))
        self.assertEqual(caught.exception.code, 'wrong_source')
        self.assertEqual(caught.exception.pointer, '/request/events/1/payload/fromZone')

    def test_no_fixture_read_by_product(self):
        value = request()
        original = Path.read_bytes
        def guarded(path):
            self.assertNotIn('fixtures', str(path))
            return original(path)
        with patch.object(Path, 'read_bytes', guarded):
            self.assertEqual(evaluate(value)['decisions']['attempt.ten'], 'must_claim')

    def test_formatter_dependency_absent_fails_closed(self):
        value = request()
        checkers = {k: v for k, v in FormatChecker.checkers.items() if k != 'date-time'}
        with patch.object(FormatChecker, 'checkers', checkers):
            self.error(value, 'format_dependency_missing', 2)

    def test_foreign_profile_fails(self):
        value = request()
        new_event(value, 'profile.erasure_requested', {'profileId': str(uuid.uuid4())})
        self.error(value, 'foreign_profile')

    def test_second_close_fails(self):
        value = request(); new_event(value, 'attempt.closed', {'reason': 'submitted'})
        self.error(value, 'event_after_close')

    def test_ineffective_mode_fails(self):
        value = request('P0-C26')
        new_event(value, 'mode.changed', {'from': 'ziffernblock', 'to': 'ziffernblock'}, 'child')
        self.error(value, 'ineffective_mode')

    def test_direct_handwriting_never_becomes_deviation(self):
        value = request('P0-C03')
        value['events'][3]['payload'].pop('fromRecognitionId')
        value['events'][3]['payload']['origin'] = 'direkt'
        self.error(value, 'direct_handwriting')

    def test_unknown_material_fails(self):
        value = request(); value['events'][1]['payload']['items'][0] = str(uuid.uuid4())
        self.error(value, 'unknown_material')

    def test_duplicate_item_identity_fails(self):
        value = request()
        value['events'][0]['payload']['initialMaterial'][-1]['itemId'] = value['events'][0]['payload']['initialMaterial'][0]['itemId']
        self.error(value, 'duplicate_material')

    def test_outer_undo_retires_conditional_descendants(self):
        value = request('P0-D04')
        close = value['events'].pop()
        dependent = value['events'][3]['payload']['moveId']
        new_event(value, 'action.undone', {'moveId': dependent}, 'child')
        close['seq'] = value['events'][-1]['seq'] + 1; value['events'].append(close)
        value['surfaceEvidence'][0]['throughSeq'] = close['seq']
        self.error(value, 'inactive_move')

    def test_inner_then_outer_undo_after_gaps_remains_valid(self):
        value = request('P0-D04')
        outer = value['events'][5]
        inner = deepcopy(outer)
        inner['eventId'] = str(uuid.uuid4())
        inner['payload']['moveId'] = value['events'][3]['payload']['moveId']
        value['events'].insert(5, inner)
        for i, event in enumerate(value['events']):
            event['seq'] = i
        value['surfaceEvidence'][0]['throughSeq'] = value['events'][-1]['seq']
        result = evaluate(value)
        self.assertEqual(result['decisions']['attempt.result.correct'], 'must_claim')
        self.assertEqual(result['facts']['board.ten.child'], 'unbekannt')

    def test_disjoint_old_undos_do_not_retire_each_other(self):
        value = request('P0-D04')
        first_item = value['events'][0]['payload']['initialMaterial'][0]['itemId']
        value['events'][3]['payload']['items'] = [first_item]
        close = value['events'].pop()
        new_event(value, 'action.undone', {'moveId': value['events'][3]['payload']['moveId']}, 'child')
        close['seq'] = value['events'][-1]['seq'] + 1
        value['events'].append(close)
        value['surfaceEvidence'][0]['throughSeq'] = close['seq']
        self.assertEqual(evaluate(value)['decisions']['attempt.result.correct'], 'must_claim')

    def test_invalid_calendar_and_missing_timezone_fail(self):
        for date in ('2026-02-30T12:00:00Z', '2026-12-01T12:00:00', 'not-a-date'):
            with self.subTest(date=date):
                value = request(); value['events'][0]['occurredAt'] = date
                self.error(value, 'schema', 2)

    def test_all_frozen_run_contracts_have_valid_structural_control(self):
        template = request('P0-G06')
        for lane, frozen in MANIFEST['runContracts'].items():
            with self.subTest(lane=lane):
                record, expected = deepcopy(template['record']), deepcopy(template['expectedBinding'])
                contract = deepcopy(frozen['definition'])
                expected.update(runContract=contract, runContractSha256=frozen['sha256'])
                record.update(runContractId=lane, runContractSha256=frozen['sha256'],
                              runKind=contract['runKind'], implementation=contract['implementation'])
                for suffix, field in [('CaseIds', 'caseIds'), ('TestIds', 'nativeTestIds'), ('TransportIds', 'transportCaseIds')]:
                    for prefix in ('expected', 'executed'):
                        record[prefix + suffix] = contract[field]
                    for prefix in ('skipped', 'failed'):
                        record[prefix + suffix] = []
                self.assertEqual(validate_phase0_evidence(record, expected),
                                 {'structureValid': True, 'releaseAuthorized': False})

    def test_source_signal_cannot_hide_help(self):
        value = request('P0-C05'); value['surfaceEvidence'][0]['signals'] = []
        self.error(value, 'source_binding')

    def test_source_signal_duplicate_fails(self):
        value = request('P0-C05'); value['surfaceEvidence'][0]['signals'] *= 2
        self.error(value, 'source_binding')

    def test_wrong_help_state_fails(self):
        value = request('P0-C05')
        p = value['events'][1]['payload']; p['textKey'] = 'H105'; p['displayedText'] = HELP['H105'][1]
        self.error(value, 'source_binding')

    def test_invalidated_only_hint_does_not_prove_absence(self):
        result = evaluate(request('P0-C29'))
        self.assertEqual(result['facts']['support.ten.before'], 'unbekannt')

    def test_schema_errors_precede_digest_mismatch(self):
        value = request(); bound = binding(value); value['events'][1]['seq'] = True
        with self.assertRaises(ContractError) as caught:
            evaluate_bytes(canonical(value), bound)
        self.assertEqual(caught.exception.stage, 2)

    def test_pointer_lexical_selection_not_numeric_sort(self):
        value = request('P0-C26')
        while len(value['events']) < 12:
            new_event(value, 'condition.observed', {'kind': 'clock_unreliable', 'detail': 'Uhr ungesichert.'})
        value['events'][2]['payload']['x/y'] = 0
        value['events'][10]['payload']['x~y'] = 0
        e = self.error(value, 'schema', 2)
        self.assertEqual(e.pointer, '/events/10/payload/x~0y')

    def test_number_range_on_unprojected_binding_field(self):
        value = request()
        bound = canonical(binding(value))[:-1] + b',"extra":1e400}'
        with self.assertRaises(ContractError) as caught:
            evaluate_bytes(canonical(value), bound)
        self.assertEqual((caught.exception.stage, caught.exception.code, caught.exception.document),
                         (1, 'jcs_number_range', 'binding'))

    def test_syntax_precedes_duplicate_and_unicode(self):
        with self.assertRaises(ContractError) as caught:
            decode(b'{"x":1,"x":"\\ud800",')
        self.assertEqual(caught.exception.code, 'jcs_syntax')

    def test_nonjson_objects_cannot_get_digest(self):
        for value in (set(), object(), {1: 'x'}, float('nan'), float('inf')):
            with self.subTest(type=type(value).__name__):
                with self.assertRaises(ContractError):
                    digest(value)

    def test_trailing_newline_digest_is_not_64_hex(self):
        value = request(); bound = binding(value); bound['inputSha256'] += '\n'
        with self.assertRaises(ContractError) as caught:
            evaluate_bytes(canonical(value), bound)
        self.assertEqual(caught.exception.code, 'input_sha256_shape')

    def test_trailing_newline_input_is_not_ascii_digit_sequence(self):
        value = request('P0-C01'); value['events'][1]['payload']['text'] += '\n'
        self.error(value, 'schema', 2)

    def test_empty_and_extra_binding_are_rejected(self):
        value = request()
        for bound in ({}, {**binding(value), 'x/y': 1}):
            with self.subTest(bound=bound):
                with self.assertRaises(ContractError) as caught:
                    evaluate_bytes(canonical(value), bound)
                self.assertEqual(caught.exception.stage, 2)

    def test_gate_failed_status_and_nonempty_failure_are_errors(self):
        value = request('P0-G06')
        for status in ('failed', 'passed'):
            record = deepcopy(value['record']); record['status'] = status
            record['failedCaseIds'] = [record['expectedCaseIds'][0]]
            result = validate_phase0_evidence(record, value['expectedBinding'])
            self.assertEqual(result['error']['stage'], 10)
            self.assertFalse(result['releaseAuthorized'])

    def test_gate_digest_of_definition_is_verified(self):
        value = request('P0-G06'); value['expectedBinding']['runContract']['caseIds'].pop()
        result = validate_phase0_evidence(value['record'], value['expectedBinding'])
        self.assertEqual(result['error']['stage'], 3)
        self.assertEqual(result['error']['document'], 'expectedBinding')

    def test_gate_missing_binding_is_not_typeerror(self):
        result = validate_phase0_evidence(request('P0-G06')['record'])
        self.assertEqual(result['error']['code'], 'binding_missing')


class MetamorphicTests(unittest.TestCase):
    def test_unseen_identity_relabelling_preserves_facts(self):
        rng = random.Random(8703)
        value = request()
        identities = {}
        def relabel(x):
            if isinstance(x, list): return [relabel(y) for y in x]
            if isinstance(x, dict): return {k: relabel(y) for k, y in x.items()}
            if isinstance(x, str) and len(x) == 36:
                try:
                    uuid.UUID(x)
                    if x not in identities:
                        identities[x] = str(uuid.UUID(int=rng.getrandbits(128), version=4))
                    return identities[x]
                except ValueError: pass
            return x
        value = relabel(value)
        result = evaluate(value)
        for field in ('facts', 'decisions', 'claims', 'deferred', 'integrity'):
            self.assertEqual(result[field], CASES['P0-C04']['expected'][field])
        self.assertNotEqual(result['witnesses'], CASES['P0-C04']['expected']['witnesses'])

    def test_unseen_candidate_is_bound_not_oracle_lookup(self):
        value = request()
        for candidate in [value['candidate']] + [e['candidate'] for e in value['events']]:
            candidate.update(build='neuer-synthetischer-build', content='eigene-inhaltsidentitaet', rules='eigene-regelidentitaet', model='andere-deaktivierte-identitaet')
        result = evaluate(value)
        self.assertEqual(result['facts'], CASES['P0-C04']['expected']['facts'])

    def test_whitespace_escapes_and_negative_zero(self):
        value = request('P0-C01')
        raw = json.dumps(value, ensure_ascii=True, indent=4).replace('"seq": 0,', '"seq": -0,').encode()
        result = evaluate_bytes(raw, binding(value))
        self.assertEqual(result['facts'], CASES['P0-C01']['expected']['facts'])

    def test_requested_subset_never_changes_rule_decisions(self):
        value = request(); value['requestedClaims'] = ['attempt.result.correct']
        result = evaluate(value)
        self.assertEqual(result['decisions'], CASES['P0-C04']['expected']['decisions'])
        self.assertEqual([x['claimId'] for x in result['claims']], ['attempt.result.correct'])

    def test_reordered_redelivery_canonical_identity(self):
        value = request(); duplicate = deepcopy(value['events'][1]); duplicate['seq'] = 1.0
        value['events'].append(duplicate)
        random.Random(87).shuffle(value['events'])
        result = evaluate(value)
        self.assertEqual(result['facts'], CASES['P0-C04']['expected']['facts'])
        self.assertEqual(result['integrity']['deduplicated'], 1)


class CLITests(unittest.TestCase):
    def run_cli(self, raw, bound=None, restore=False):
        with tempfile.TemporaryDirectory(prefix='phase0-cli-') as folder:
            data = Path(folder) / 'input.json'; data.write_bytes(raw)
            cmd = [sys.executable, '-m', 'produkt.werkzeuge.referenz_phase0', '--input', str(data)]
            if bound is not None:
                path = Path(folder) / 'binding.json'; path.write_bytes(bound); cmd += ['--binding', str(path)]
            if restore: cmd += ['--restore']
            return subprocess.run(cmd, cwd=ROOT, capture_output=True)

    def test_cli_valid_report(self):
        value = request(); result = self.run_cli(canonical(value), canonical(binding(value)))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, b'')
        self.assertEqual(json.loads(result.stdout)['facts'], CASES['P0-C04']['expected']['facts'])

    def test_cli_missing_binding_single_error(self):
        result = self.run_cli(canonical(request()))
        self.assertEqual(result.returncode, 2)
        self.assertEqual(result.stdout, b'')
        self.assertEqual(json.loads(result.stderr)['error']['code'], 'binding_missing')

    def test_cli_duplicate_binding_not_last_key_wins(self):
        value = request(); raw = canonical(binding(value)); raw = raw[:-1] + b',"candidate":null}'
        result = self.run_cli(canonical(value), raw)
        self.assertEqual(result.returncode, 2)
        self.assertEqual(result.stdout, b'')
        self.assertEqual(json.loads(result.stderr)['error']['code'], 'jcs_duplicate_key')

    def test_cli_bad_data_precedes_bad_binding(self):
        result = self.run_cli(b'\xff', b'{')
        self.assertEqual(result.returncode, 2)
        self.assertEqual(result.stdout, b'')
        self.assertEqual(json.loads(result.stderr)['error']['document'], 'data')

    def test_cli_restore_draft_is_not_answer(self):
        value = request('P0-R04')
        result = self.run_cli(canonical(value), canonical(binding(value, True)), True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout), value)
