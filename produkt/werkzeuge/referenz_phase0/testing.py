"""Quellgebundener offener Testrunner, strikt ausserhalb des Produktpfads.

`invoke` erhält nur Eingabe und externen Aufruf. Sollwerte fliessen erst in
`expected_result`/Vergleich ein, nie an Evaluate/Restore/Evidence.
"""
import json
from pathlib import Path
import struct

from . import (ContractError, NAMESPACE, VERSION, canonical, canonical_bytes,
               evaluate_bytes, restore_phase0_snapshot, validate_phase0_evidence,
               resolve_pointer, digest)

FIXTURES = Path(__file__).parent / 'tests/fixtures'


def load(name):
    return json.loads((FIXTURES / name).read_bytes())


def invoke(api, value, binding=None, data_hex=None):
    if api == 'validate_phase0_evidence':
        return validate_phase0_evidence(value.get('record'), value.get('expectedBinding')), None
    data = bytes.fromhex(data_hex) if data_hex is not None else canonical(value)
    try:
        if api == 'restore_phase0_snapshot':
            snapshot = restore_phase0_snapshot(data, binding)
            projection = {k: binding[k] for k in ('candidate', 'contractSha256', 'inputSha256')}
            report = evaluate_bytes(canonical(snapshot['request']), projection)
            return report, snapshot
        return evaluate_bytes(data, binding), None
    except ContractError as exc:
        return exc.as_dict(), None


def expected_result(expected, value, binding, api):
    if expected.get('error'):
        base = {'releaseAuthorized': False} if api == 'validate_phase0_evidence' else {'namespace': NAMESPACE, 'schemaVersion': VERSION}
        return {**base, 'error': expected['error']}
    if api == 'validate_phase0_evidence':
        return expected
    request = value['request'] if api == 'restore_phase0_snapshot' else value
    return {'namespace': NAMESPACE, 'schemaVersion': VERSION, 'candidate': request['candidate'],
            'contractSha256': binding['contractSha256'], 'inputSha256': binding['inputSha256'], **expected}


def run_case(case, invocation):
    result, snapshot = invoke(invocation['api'], case['input'], invocation.get('binding'))
    expected = expected_result(case['expected'], case['input'], invocation.get('binding'), invocation['api'])
    return result, snapshot, expected


def run_vector(group, vector):
    if group == 'binding':
        result, snapshot = invoke(vector['api'], vector['data'], vector.get('binding'), vector.get('dataHex'))
        exp = vector['expected']
        if exp.get('fullExpectedRef'):
            exp = resolve_pointer(load('cases.json'), exp['fullExpectedRef'].split('#', 1)[1])
        return result, snapshot, expected_result(exp, vector['data'], vector.get('binding'), vector['api'])
    if group == 'pointers':
        try:
            result = {'value': resolve_pointer(vector['document'], vector['pointer'])}
        except ValueError as exc:
            result = {'error': str(exc)}
        return result, None, vector['expected']
    try:
        if vector['inputKind'] == 'binary64Bits':
            value = struct.unpack('>d', bytes.fromhex(vector['inputHex']))[0]
            encoded = canonical(value)
        else:
            encoded = canonical_bytes(bytes.fromhex(vector['inputHex']))
        result = {'canonicalHex': encoded.hex()}
    except ContractError as exc:
        result = {'error': exc.code, 'digest': None, 'stage': exc.stage, 'pointer': exc.pointer}
    return result, None, vector['expected']


def differences(actual, expected, path=''):
    if isinstance(actual, dict) and isinstance(expected, dict):
        return [d for key in sorted(set(actual) | set(expected))
                for d in (differences(actual[key], expected[key], path + '/' + key) if key in actual and key in expected
                          else [{'pointer': path + '/' + key, 'actual': actual.get(key), 'expected': expected.get(key)}])]
    if actual != expected:
        return [{'pointer': path, 'actual': actual, 'expected': expected}]
    return []
