"""Einmaliger, quellgebundener Export offener Verträge und Testdaten.

Kein Teil des Evaluators. Überschreibt keine vorhandenen Exportdateien.
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[3]
TARGET = ROOT / 'produkt/vertraege/phase0'
FIXTURES = Path(__file__).parent / 'tests/fixtures'
PINS = {
    'minimalmanifest.md': '62f9a28a839dde1f35e99a370f3680ff42e8047446407c6dbae554619eb05d16',
    'manifest.json': '75cfb9295c9122ab329f15081be3c1cdad699370f3852459dc5f24753b871101',
    'cases.json': 'eee21ffe8750d1ed320141fcdb890e0bb720f03e203813ce55d7c7480c72e72f',
    'sources.json': '5bda37e5669fc41b290c9efc1d24cd4e4dece390fc7b04f020e7df9910f5b9eb',
    'technical-vectors.json': '12b000e19e78ec0a49a243cf7479d30bd44133e7a78c6e889a67fbda91751c39',
}
VERSION = 'p0-1.2.0'
TEXT = {'type': 'string', 'minLength': 1}
DIGEST = {'type': 'string', 'pattern': '^[0-9a-f]{64}$'}
INTEGER = {'type': 'integer', 'minimum': 0, 'maximum': 9007199254740991}
IDS = {'type': 'array', 'items': TEXT, 'uniqueItems': True}
CHANNELS = ['material', 'highlight', 'snap', 'colourForm', 'text', 'audio', 'voiceover', 'haptik']


def obj(props, required=None):
    return {'type': 'object', 'additionalProperties': False,
            'required': list(props) if required is None else required, 'properties': props}


def emit(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        assert path.read_bytes() == data, f'Bestehender Export weicht ab: {path}'
        return
    with path.open('xb') as f:
        f.write(data)


def schema(name, value):
    def exact_patterns(node):
        if isinstance(node, dict):
            for key, item in node.items():
                if key == 'pattern' and item.startswith('^') and item.endswith('$'):
                    # $ allein akzeptiert in verbreiteten Regex-Engines ein
                    # finales LF. JSON-Datenfelder verlangen das echte Ende.
                    node[key] = item + r'(?![\s\S])'
                else:
                    exact_patterns(item)
        elif isinstance(node, list):
            for item in node:
                exact_patterns(item)
    exact_patterns(value)
    value = {'$schema': 'https://json-schema.org/draft/2020-12/schema',
             '$id': f'https://chnobel.local/vertraege/phase0/{name}.schema.json', **value}
    emit(TARGET / f'{name}.schema.json',
         (json.dumps(value, ensure_ascii=False, indent=2) + '\n').encode('utf-8'))


def main(source):
    files = {}
    for name, pin in PINS.items():
        raw = (source / name).read_bytes()
        assert hashlib.sha256(raw).hexdigest() == pin, name
        files[name] = raw
    manifest = json.loads(files['manifest.json'])
    catalogue = json.loads(files['cases.json'])
    for name, raw in files.items():
        emit((TARGET if name == 'minimalmanifest.md' else FIXTURES) / name, raw)
    emit(FIXTURES / 'provenance.json', (json.dumps({'kind': 'RAW_FILE_PROVENANCE',
         'sources': PINS, 'legacyBase': '107f524a0529e84fb5dad78af7a7204edb6f649e',
         'historicalD08': 'PRESERVED_NOT_ADOPTED'}, indent=2) + '\n').encode())
    for name, value in [('rules', manifest['rules']), ('catalogue', {
            'facts': catalogue['factOrder'], 'claimOrder': catalogue['claimOrder'],
            'content': manifest['contentPackage'], 'recognition': manifest['recognitionDescriptor']})]:
        emit(TARGET / f'{name}.json', (json.dumps(value, ensure_ascii=False, indent=2) + '\n').encode('utf-8'))
    candidate = obj({k: TEXT for k in ['build', 'content', 'rules', 'model']})
    schema('candidate', candidate)
    event = json.loads((ROOT / 'produkt/vertraege/v1/ereignis.schema.json').read_bytes())
    event.pop('$id'); event['title'] = 'Phase0-03 Ereignis'
    event['properties']['schemaVersion'] = {'const': VERSION}
    event['properties']['candidate'] = candidate
    event['properties']['seq'] = INTEGER
    event['properties']['monotonic']['properties']['ns'] = INTEGER
    for branch in event['allOf']:
        typ = branch['if']['properties']['type']['const']
        payload = branch['then'].get('properties', {}).get('payload')
        if payload is None:
            continue
        if typ == 'input.captured':
            payload['required'].append('text')
            payload['properties']['text'] = {'type': ['string', 'null']}
            payload['allOf'] = [{'if': {'properties': {'mode': {'enum': ['handschrift_finger', 'handschrift_stift']}}},
                'then': {'properties': {'text': {'type': 'null'}}},
                'else': {'properties': {'text': {'type': 'string', 'pattern': '^[0-9]{1,3}$'}}}}]
        if typ == 'answer.committed':
            payload['properties']['value'] = {'type': 'integer', 'minimum': 0, 'maximum': 999}
        if typ == 'support.presented':
            for k in ['textKey', 'displayedText']:
                payload['required'].append(k); payload['properties'][k] = TEXT
    schema('ereignis', event)
    uuid = event['properties']['eventId']
    surface = obj({'sourceId': TEXT, 'derivedFrom': {'type': ['string', 'null'], 'minLength': 1},
        'fromSeq': INTEGER, 'throughSeq': INTEGER,
        'channels': {'type': 'array', 'items': {'enum': CHANNELS}, 'uniqueItems': True},
        'complete': {'type': 'boolean'}, 'signals': {'type': 'array', 'items': obj({
            'eventId': uuid, 'target': {'enum': ['ten.step', 'doubles.step', 'result', 'navigation', 'unknown']},
            'order': {'enum': ['seq', 'unknown']}})}})
    request = obj({'namespace': {'const': 'chnobel.phase0.minimal'}, 'schemaVersion': {'const': VERSION},
        'candidate': candidate, 'events': {'type': 'array', 'minItems': 1, 'items': event},
        'surfaceEvidence': {'type': 'array', 'items': surface}, 'requestedClaims': IDS})
    schema('request', request)
    schema('snapshot', obj({'localFormat': {'const': 'p0-3'}, 'request': request,
        'draft': {'type': 'string', 'pattern': '^[0-9]{0,3}$'}, 'commitState': {'const': 'committed'}}))
    binding = {'candidate': candidate, 'contractSha256': DIGEST, 'inputSha256': DIGEST}
    schema('binding', obj(binding))
    schema('restore-binding', obj({**binding, 'transportSha256': DIGEST}))
    definition = obj({'id': TEXT, 'runKind': TEXT, 'implementation': TEXT, 'caseIds': IDS,
        'nativeTestIds': IDS, 'transportCaseIds': IDS, 'primaryPopulation': {'enum': ['caseIds', 'nativeTestIds']},
        'vectorGroup': {'enum': ['jcs', 'pointers', 'binding']}, 'vectorsSha256': DIGEST},
        ['id', 'runKind', 'implementation', 'caseIds', 'nativeTestIds', 'transportCaseIds', 'primaryPopulation'])
    definition['dependentRequired'] = {'vectorGroup': ['vectorsSha256'], 'vectorsSha256': ['vectorGroup']}
    schema('run-contract', definition)
    common = {'sourceCommit': {'type': 'string', 'pattern': '^[0-9a-f]{40}$'},
              'artifactSha256': DIGEST, 'contractSha256': DIGEST, 'casesSha256': DIGEST,
              'candidate': candidate, 'issuer': TEXT, 'reportSha256': DIGEST, 'runContractSha256': DIGEST}
    schema('run-binding', obj({**common, 'runContract': definition}))
    record = {**common, 'runId': TEXT, 'toolchain': TEXT, 'platform': TEXT,
              'status': {'enum': ['passed', 'failed', 'skipped']}, 'runKind': TEXT,
              'implementation': TEXT, 'runContractId': TEXT}
    record.update({a+b: IDS for a in ['expected', 'executed', 'skipped', 'failed']
                   for b in ['CaseIds', 'TestIds', 'TransportIds']})
    schema('evidence', obj(record))
    error = obj({'stage': {'type': 'integer', 'minimum': 1, 'maximum': 5},
                 'code': TEXT, 'document': {'enum': ['data', 'binding']},
                 'pointer': {'type': 'string', 'pattern': r'^(?:/(?:[^~]|~[01])*)*$'}})
    schema('error', obj({'namespace': {'const': 'chnobel.phase0.minimal'},
                        'schemaVersion': {'const': VERSION}, 'error': error}))
    gate_error = obj({'stage': {'type': 'integer', 'minimum': 1, 'maximum': 11},
                     'code': TEXT, 'document': {'enum': ['record', 'expectedBinding']},
                     'pointer': {'type': 'string', 'pattern': r'^(?:/(?:[^~]|~[01])*)*$'}})
    schema('gate-result', {'oneOf': [
        obj({'structureValid': {'const': True}, 'releaseAuthorized': {'const': False}}),
        obj({'releaseAuthorized': {'const': False}, 'error': gate_error})]})
    report = obj({'namespace': {'const': 'chnobel.phase0.minimal'}, 'schemaVersion': {'const': VERSION},
        'candidate': candidate, 'inputSha256': DIGEST, 'contractSha256': DIGEST,
        'facts': obj({f: {'enum': ['wahr', 'falsch', 'unbekannt']} for f in catalogue['factOrder']}),
        'decisions': obj({c: {'enum': ['must_claim', 'must_not_claim', 'undecidable']} for c in catalogue['claimOrder']}),
        'claims': {'type': 'array', 'uniqueItems': True, 'items': {'oneOf': [obj({
            'claimId': {'const': r['claimId']}, 'ruleId': {'const': r['id']},
            'ruleVersion': {'const': r['version']}, 'text': {'const': r['wording']}}) for r in manifest['rules']]}},
        'witnesses': obj({**{k: {'anyOf': [uuid, {'type': 'null'}]} for k in
            ['answerEventId', 'inputEventId', 'recognitionEventId', 'currentAnchorEventId']},
            **{k: {'type': 'array', 'items': uuid, 'uniqueItems': True} for k in
               ['historicalAnchorEventIds', 'supportEventIds']}}),
        'integrity': obj({'uniqueEvents': {'type': 'integer', 'minimum': 1},
                          'deduplicated': INTEGER,
                          'gapStarts': {'type': 'array', 'items': INTEGER, 'uniqueItems': True}}),
        'deferred': {'type': 'array', 'uniqueItems': True, 'items': {'enum': list(manifest['deferredCaseMap'])}},
        'unsupportedClaims': {'type': 'array', 'uniqueItems': True, 'items': obj({
            'claimId': TEXT, 'decision': {'const': 'undecidable'}})},
        'curriculumSourceStatus': {'const': 'offen'}})
    schema('report', report)
    print(json.dumps({'exportedNormativeFiles': len(files), 'caseIds': len(catalogue['cases']),
                      'pinsVerified': True}))


if __name__ == '__main__':
    main(Path(sys.argv[1]))
