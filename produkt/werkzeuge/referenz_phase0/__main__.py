"""CLI: ein JSON-Wert; Fehler nur auf stderr, Exit 2; kein Netz."""
import argparse
from pathlib import Path
import sys

from . import (ContractError, canonical, evaluate_bytes, restore_phase0_snapshot,
               validate_phase0_evidence)


class Parser(argparse.ArgumentParser):
    def error(self, message):
        raise ContractError(2, 'schema', 'binding', '')


def read(path, document):
    if path is None:
        return None
    try:
        return Path(path).read_bytes()
    except OSError as exc:
        if document == 'binding':
            # Fehlende externe Beschaffung bleibt fehlend. prepare prüft
            # zuerst das Originaldaten-Dokument, dann dieses Binding.
            return None
        raise ContractError(2, 'data_unavailable', document) from exc


def main(argv=None):
    try:
        parser = Parser(description=__doc__)
        parser.add_argument('--input', required=True)
        parser.add_argument('--binding')
        parser.add_argument('--restore', action='store_true')
        args = parser.parse_args(argv)
        data = read(args.input, 'data')
        # Lesefehler des Bindings darf keinen Parsefehler in data verdecken.
        from .codec import decode
        decode(data, 'data')
        binding = read(args.binding, 'binding')
        result = (restore_phase0_snapshot if args.restore else evaluate_bytes)(data, binding)
    except ContractError as exc:
        sys.stderr.buffer.write(canonical(exc.as_dict()) + b'\n')
        return 2
    sys.stdout.buffer.write(canonical(result) + b'\n')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
