"""RFC8785/JCS und RFC6901, ohne Dateizugriff oder Ersatzdigests."""
from __future__ import annotations

import hashlib
import json
import math
import re
from typing import Any

import rfc8785

NAMESPACE = 'chnobel.phase0.minimal'
VERSION = 'p0-1.2.0'


class ContractError(ValueError):
    """Geschlossener Fehler; kein fachlicher Teilbericht."""

    def __init__(self, stage: int, code: str, document: str = 'data', pointer: str = '', *, gate=False):
        self.stage, self.code, self.document, self.pointer = stage, code, document, pointer
        self.gate = gate
        super().__init__(f'{stage}:{code}:{document}:{pointer}')

    def as_dict(self):
        head = {'releaseAuthorized': False} if self.gate else {'namespace': NAMESPACE, 'schemaVersion': VERSION}
        return {**head, 'error': {'stage': self.stage, 'code': self.code,
                                'document': self.document, 'pointer': self.pointer}}


def escape(token):
    return str(token).replace('~', '~0').replace('/', '~1')


def pointer(tokens):
    return ''.join('/' + escape(x) for x in tokens)


def resolve_pointer(value, address):
    if not isinstance(address, str) or (address and not address.startswith('/')):
        raise ValueError('pointer_syntax')
    if address == '':
        return value
    for raw in address[1:].split('/'):
        if re.search(r'~(?![01])', raw):
            raise ValueError('pointer_syntax')
    for raw in address[1:].split('/'):
        token = raw.replace('~1', '/').replace('~0', '~')
        if isinstance(value, dict) and token in value:
            value = value[token]
        elif isinstance(value, list) and re.fullmatch(r'0|[1-9][0-9]*', token) and int(token) < len(value):
            value = value[int(token)]
        else:
            raise ValueError('pointer_unresolvable')
    return value


def json_value(value: Any, document='data', *, raw_numbers=False):
    """Prüft das ganze Objekt vor Kanonisierung, in normierter Reihenfolge.

    Objektadapter akzeptieren JSON-Typen, nicht beliebige Mapping-/Decimal-
    Objekte. Numerische JSON-Werte werden wie beim Byteparser Binary64.
    """
    issues = set()
    active = set()

    def visit(x):
        if x is None or type(x) is bool:
            return x
        if type(x) is str:
            if any(0xD800 <= ord(c) <= 0xDFFF for c in x):
                issues.add('jcs_unicode')
            return x
        if type(x) in (int, float):
            try:
                number = float(x)
            except OverflowError:
                number = math.inf
            if not math.isfinite(number):
                issues.add('jcs_number_range' if raw_numbers else 'jcs_nonfinite')
            return number
        if type(x) not in (list, dict):
            issues.add('jcs_type')
            return None
        if id(x) in active:
            issues.add('jcs_type')
            return None
        active.add(id(x))
        if type(x) is list:
            result = [visit(y) for y in x]
        else:
            result = {}
            for key, val in x.items():
                if type(key) is not str:
                    issues.add('jcs_type')
                else:
                    visit(key)
                    result[key] = visit(val)
        active.remove(id(x))
        return result

    result = visit(value)
    for code in ['jcs_unicode', 'jcs_number_range', 'jcs_nonfinite', 'jcs_type']:
        if code in issues:
            raise ContractError(1, code, document)
    return result


def decode(data: bytes, document='data'):
    if not isinstance(data, bytes):
        raise ContractError(1, 'jcs_type', document)
    try:
        text = data.decode('utf-8', errors='strict')
    except UnicodeDecodeError as exc:
        raise ContractError(1, 'jcs_utf8', document) from exc
    duplicates = []

    def pairs(entries):
        result = {}
        for key, value in entries:
            if key in result:
                duplicates.append(key)
            result[key] = value
        return result

    def constant(_):
        raise ValueError('JSON-Grammatik')

    try:
        value = json.loads(text, object_pairs_hook=pairs, parse_int=float,
                           parse_float=float, parse_constant=constant)
    except (ValueError, RecursionError) as exc:
        raise ContractError(1, 'jcs_syntax', document) from exc
    if duplicates:
        raise ContractError(1, 'jcs_duplicate_key', document)
    return json_value(value, document, raw_numbers=True)


def canonical(value, document='data') -> bytes:
    # rfc8785 serialisiert Float nach ECMAScript, Schlüssel nach UTF-16.
    return rfc8785.dumps(json_value(value, document))


def canonical_bytes(data: bytes, document='data') -> bytes:
    return canonical(decode(data, document), document)


def digest(value, document='data') -> str:
    return hashlib.sha256(canonical(value, document)).hexdigest()


def argument(value, document):
    return decode(value, document) if isinstance(value, bytes) else json_value(value, document)
