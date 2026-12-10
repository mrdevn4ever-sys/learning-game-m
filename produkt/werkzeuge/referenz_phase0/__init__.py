"""Öffentliche Phase0-03-Grenzen; Altverträge bleiben separat."""
from .codec import ContractError, NAMESPACE, VERSION, canonical, canonical_bytes, decode, digest, resolve_pointer
from .contracts import (CONTRACT_SHA256, Phase0Binding, Phase0Candidate, Phase0RestoreBinding,
                        Phase0RunBinding, Phase0Snapshot, prepare)
from .engine import Replay
from .evidence import validate_phase0_evidence


def evaluate_bytes(data: bytes, binding: Phase0Binding | None = None) -> dict:
    _, request, bound, prefix = prepare(data, binding)
    report = Replay(request, prefix).process()
    return {'namespace': NAMESPACE, 'schemaVersion': VERSION,
            'candidate': request['candidate'], 'inputSha256': bound['inputSha256'],
            'contractSha256': bound['contractSha256'], **report}


def restore_phase0_snapshot(data: bytes, binding: Phase0RestoreBinding | None = None) -> Phase0Snapshot:
    snapshot, request, _, prefix = prepare(data, binding, restore=True)
    Replay(request, prefix).process()
    return snapshot
