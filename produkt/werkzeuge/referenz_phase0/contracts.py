"""Geschlossene öffentliche Strukturen, Fehlerwahl und externe Bindung."""
from __future__ import annotations

import json
from functools import lru_cache
from pathlib import Path
from typing import TypedDict

from jsonschema import Draft202012Validator, FormatChecker
from referencing import Registry
from referencing.exceptions import NoSuchResource

from .codec import ContractError, NAMESPACE, VERSION, argument, decode, digest, escape, pointer

CONTRACTS = Path(__file__).resolve().parents[2] / 'vertraege/phase0'
CONTRACT_SHA256 = 'dffe93316a825629f5c80e55c02770111f376ae14f6c122d9573fab41563e5e6'
CANDIDATE_FIELDS = ('build', 'content', 'rules', 'model')
DIGEST_CODES = {'contractSha256': 'contract_sha256', 'inputSha256': 'input_sha256',
                'transportSha256': 'transport_sha256'}


class Phase0Candidate(TypedDict):
    build: str
    content: str
    rules: str
    model: str


class Phase0Binding(TypedDict):
    candidate: Phase0Candidate
    contractSha256: str
    inputSha256: str


class Phase0RestoreBinding(Phase0Binding):
    transportSha256: str


class Phase0Snapshot(TypedDict):
    localFormat: str
    request: dict
    draft: str
    commitState: str


class Phase0RunBinding(TypedDict):
    sourceCommit: str
    artifactSha256: str
    contractSha256: str
    casesSha256: str
    candidate: Phase0Candidate
    issuer: str
    reportSha256: str
    runContract: dict
    runContractSha256: str


def offline(uri):
    raise NoSuchResource(ref=uri)


@lru_cache(maxsize=16)
def schema(name):
    return json.loads((CONTRACTS / f'{name}.schema.json').read_bytes())


def select(errors):
    if errors:
        # Kandidaten-Lücken teilen denselben existierenden Elternpointer.
        def key(e):
            tie = next((i for i, f in enumerate(CANDIDATE_FIELDS)
                        if e.code == f'candidate_{f}_missing'), 4)
            return e.pointer, tie, e.code
        raise min(errors, key=key)


def structure_errors(value, name, document='data', prefix=''):
    checker = FormatChecker()
    if not {'uuid', 'date-time'} <= set(checker.checkers):
        return [ContractError(2, 'format_dependency_missing', 'data', '')]
    validator = Draft202012Validator(schema(name), format_checker=checker,
                                     registry=Registry(retrieve=offline))
    result = []
    for e in validator.iter_errors(value):
        path = list(e.absolute_path)
        where = prefix + pointer(path)
        code = 'schema'
        candidate_at = next((i for i, t in enumerate(path) if t == 'candidate'), None)
        if e.validator == 'required':
            missing = [k for k in e.validator_value if k not in e.instance]
            for field in missing:
                specific = 'schema'
                if candidate_at is not None and len(path) == candidate_at + 1:
                    specific = f'candidate_{field}_missing'
                elif field == 'candidate':
                    specific = 'candidate_missing'
                elif document == 'binding' and field in DIGEST_CODES:
                    specific = DIGEST_CODES[field] + '_missing'
                result.append(ContractError(2, specific, document, where))
            continue
        if e.validator == 'additionalProperties' and isinstance(e.instance, dict):
            for field in e.instance.keys() - e.schema.get('properties', {}).keys():
                specific = 'candidate_unknown_field' if candidate_at is not None else 'schema'
                result.append(ContractError(2, specific, document, where + '/' + escape(field)))
            continue
        if candidate_at is not None:
            code = ('candidate_shape' if len(path) == candidate_at + 1 else
                    f'candidate_{path[candidate_at + 1]}_shape')
        elif document == 'binding' and path and path[-1] in DIGEST_CODES:
            code = DIGEST_CODES[path[-1]] + '_shape'
        elif path and path[-1] == 'schemaVersion':
            code = 'unsupported_version'
        elif path == ['localFormat']:
            code = 'unsupported_restore'
        result.append(ContractError(2, code, document, where))
    return result


def compare_candidate(actual, expected, *, document='data', prefix='/candidate', stage=3):
    for field in CANDIDATE_FIELDS:
        if actual[field] != expected[field]:
            raise ContractError(stage, f'candidate_{field}_mismatch', document, prefix + '/' + field)


def prepare(data, binding, *, restore=False):
    # Beide vollständigen Dokumente durch Stufe1, bevor Stufe2 beginnt.
    value = decode(data, 'data')
    bound = argument(binding, 'binding')
    if restore:
        # Hülle vor Unterbaum, auch wenn /request lexikalisch früher wäre.
        outer = [e for e in structure_errors(value, 'snapshot')
                 if not e.pointer.startswith('/request/')]
        select(outer)
        request = value['request']
        prefix = '/request'
    else:
        request, prefix = value, ''
    select(structure_errors(request, 'request', prefix=prefix))
    if not isinstance(bound, dict):
        raise ContractError(2, 'binding_missing', 'binding')
    select(structure_errors(bound, 'restore-binding' if restore else 'binding', 'binding'))
    if bound['contractSha256'] != CONTRACT_SHA256:
        raise ContractError(3, 'contract_binding', 'binding', '/contractSha256')
    if restore and digest(value) != bound['transportSha256']:
        raise ContractError(3, 'transport_binding', 'binding', '/transportSha256')
    if digest(request) != bound['inputSha256']:
        raise ContractError(3, 'input_binding', 'binding', '/inputSha256')
    compare_candidate(request['candidate'], bound['candidate'], prefix=prefix + '/candidate')
    for i, event in enumerate(request['events']):
        compare_candidate(event['candidate'], bound['candidate'], prefix=f'{prefix}/events/{i}/candidate')
    return value, request, bound, prefix
