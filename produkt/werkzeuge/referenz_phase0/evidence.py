"""Reine Laufbelegprüfung. Struktur ist niemals Freigabe/Authentisierung."""
from .codec import ContractError, argument, digest
from .contracts import Phase0RunBinding, compare_candidate, select, structure_errors


def validate_phase0_evidence(record=None, expected_binding: Phase0RunBinding | None = None) -> dict:
    try:
        return _validate(record, expected_binding)
    except ContractError as exc:
        exc.gate = True
        return exc.as_dict()


def _validate(record, expected_binding):
    record = argument(record, 'record')
    expected = argument(expected_binding, 'expectedBinding')
    if not isinstance(expected, dict):
        raise ContractError(2, 'binding_missing', 'expectedBinding')
    select(structure_errors(record, 'evidence', 'record'))
    select(structure_errors(expected, 'run-binding', 'expectedBinding'))
    contract = expected['runContract']

    def require(ok, stage, code, field, document='record'):
        if not ok:
            raise ContractError(stage, code, document, '/' + field)

    require(digest(contract) == expected['runContractSha256'], 3, 'run_contract_binding',
            'runContractSha256', 'expectedBinding')
    require(bool(contract[contract['primaryPopulation']]), 3, 'run_contract_binding',
            'runContract', 'expectedBinding')
    for field, actual in [('runContractId', contract['id']), ('runKind', contract['runKind']),
                          ('implementation', contract['implementation']),
                          ('runContractSha256', expected['runContractSha256'])]:
        require(record[field] == actual, 4, 'run_contract_binding', field)
    compare_candidate(record['candidate'], expected['candidate'], document='record', stage=5)
    for field in ['sourceCommit', 'issuer']:
        require(record[field] == expected[field], 6, 'source_binding', field)
    for field in ['artifactSha256', 'contractSha256', 'casesSha256', 'reportSha256']:
        require(record[field] == expected[field], 7, 'digest_binding', field)
    lists = [('CaseIds', 'caseIds'), ('TestIds', 'nativeTestIds'), ('TransportIds', 'transportCaseIds')]
    for suffix, source in lists:
        require(record['expected' + suffix] == contract[source], 8, 'count_binding', 'expected' + suffix)
    for status, stage in [('skipped', 9), ('failed', 10)]:
        for suffix, _ in lists:
            require(not record[status + suffix], stage, status + '_required', status + suffix)
        primary = 'TestIds' if contract['primaryPopulation'] == 'nativeTestIds' else 'CaseIds'
        require(record['status'] != status, stage, status + '_required', status + primary)
    for suffix, source in lists:
        require(record['executed' + suffix] == contract[source], 11, 'count_binding', 'executed' + suffix)
    return {'structureValid': True, 'releaseAuthorized': False}
