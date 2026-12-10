"""Item-, Antwort- und Belegketten für den engen Phase0-Kern.

Keine Testdaten, Fallnamen oder Eingabehashes werden hier gelesen. IDs sind
nur Referenzen innerhalb der gelieferten Ereignisse. Unsicherheit und lokale
Invalidierung bleiben von Integritätsfehlern und gemeinsamem Veto getrennt.
"""
from __future__ import annotations

from collections import Counter
from dataclasses import dataclass
import json

from .codec import ContractError, canonical
from .contracts import CONTRACTS, select

T, F, U = 'wahr', 'falsch', 'unbekannt'
CHANNELS = {'material', 'highlight', 'snap', 'colourForm', 'text', 'audio', 'voiceover', 'haptik'}
LIFECYCLE = {'content.withdrawn', 'observation.invalidated', 'artifact.deleted', 'profile.erasure_requested'}
HELP = {
    'H87': ((8, 7, 0), 'Du kannst zuerst die Acht zur Zehn ergänzen. Lege dafür zwei Plättchen von B nach A.'),
    'H96': ((9, 6, 0), 'In A liegen neun Plättchen. Lege noch ein Plättchen von B nach A. Dann liegen dort zehn.'),
    'H105': ((10, 5, 0), 'In A liegen schon zehn Plättchen und in B fünf. Für diesen Zehnerschritt brauchst du kein weiteres Plättchen zu verschieben.'),
    'H510': ((5, 10, 0), 'In B liegen schon zehn Plättchen und in A fünf. Für diesen Zehnerschritt brauchst du kein weiteres Plättchen zu verschieben.'),
    'HU': (None, 'Die aktuelle Materialspur ist unvollständig. Für einen Zehnerweg brauchst du eine Gruppe mit zehn Plättchen. Ich gebe deshalb keinen bestimmten Zug vor.'),
}
MATERIAL_PRIORITY = ['P1-U07-APP', 'P1-U07-CHILD', 'P1-UNDO-MULTIGAP', 'P1-T05-RESTPROFILE',
    'P1-DETOUR-COMPOSITE', 'P1-DETOUR-INVERSE', 'P1-DETOUR-RESTORE',
    'P1-ALTERNATIVE-PATHS', 'P1-M-SEMANTIC-EXTENDED']


def truth(value):
    return T if value else F


def conjunction(*values):
    return F if F in values else U if U in values else T


@dataclass(frozen=True)
class Item:
    position: str | None
    maker: str | None
    dependencies: frozenset[str] = frozenset()


@dataclass
class Move:
    event: dict
    before: dict[str, Item]
    dependencies: set[str]
    activity: str = T
    detour: bool = False


def ordered(request, prefix):
    events = request['events']
    by_id, representatives, errors = {}, [], []
    for i, e in enumerate(events):
        eid = e['eventId']
        if eid in by_id:
            if canonical(e) != canonical(by_id[eid]):
                errors.append(ContractError(4, 'event_id_conflict', 'data', f'{prefix}/events/{i}/eventId'))
        else:
            by_id[eid] = e
            representatives.append((i, e))
    select(errors)
    by_seq = {}
    for i, e in representatives:
        if e['seq'] in by_seq:
            errors.append(ContractError(4, 'sequence_conflict', 'data', f'{prefix}/events/{i}/seq'))
        else:
            by_seq[e['seq']] = e
    select(errors)
    stream = min(representatives, key=lambda pair: pair[1]['seq'])[1]['streamId']
    for i, e in representatives:
        if e['streamId'] != stream:
            errors.append(ContractError(4, 'foreign_stream', 'data', f'{prefix}/events/{i}/streamId'))
    select(errors)
    return sorted(representatives, key=lambda pair: pair[1]['seq']), len(events) - len(representatives)


class Replay:
    def __init__(self, request, prefix=''):
        self.request, self.prefix = request, prefix
        self.events, self.duplicates = ordered(request, prefix)
        self.errors = []
        self.event_by_id = {e['eventId']: e for _, e in self.events}
        self.index = {e['eventId']: i for i, e in self.events}
        self.windows = []
        previous = -1
        clocks = {}
        for i, e in self.events:
            seq, p = e['seq'], e['payload']
            if seq > previous + 1:
                self.windows.append((previous + 1, seq - 1))
            previous = seq
            if 'monotonic' in e:
                clock = e['monotonic']
                if clock['ns'] < clocks.get(clock['bootId'], 0):
                    self.error(e, 'monotonic_reversal', '/monotonic/ns')
                clocks[clock['bootId']] = clock['ns']
            if e['type'] == 'condition.observed':
                if p['kind'] == 'gap':
                    if 0 < p['sinceSeq'] <= seq:
                        self.windows.append((p['sinceSeq'], seq))
                    else:
                        self.error(e, 'gap_range', '/payload/sinceSeq')
                elif p['kind'] == 'interruption':
                    self.windows.append((seq, seq))
        self.windows = sorted(set(self.windows))
        self.gap_starts = sorted({int(s) for s, _ in self.windows})
        first = self.events[0][1]
        if first['seq'] != 0 or first['type'] != 'attempt.opened':
            self.error(first, 'missing_open', '')
            select(self.errors)
        self.opened = first
        p = first['payload']
        for field, expected in {'taskContract': 'sum-8-7', 'taskVersion': 'p0-1.1.0',
                'family': 'addition-20', 'representation': 'counters', 'target': 'sum-8-7',
                'startingState': 'board-8-7-p0'}.items():
            if p[field] != expected:
                self.error(first, 'unsupported_task', '/payload/' + field)
        material = p['initialMaterial']
        self.items = {item['itemId']: Item(item['zone'], 'task') for item in material}
        if len(self.items) != len(material):
            self.error(first, 'duplicate_material', '/payload/initialMaterial')
        if len(material) != 15 or Counter(x['zone'] for x in material) != Counter(left=8, right=7):
            self.error(first, 'starting_material', '/payload/initialMaterial')
        select(self.errors)
        self.identities = set(self.items)
        self.inputs, self.recognitions, self.answers, self.moves, self.artifacts = {}, {}, {}, {}, {}
        self.answer_activity = {}
        self.answer = None
        self.activity = F
        self.mode = None
        self.closed = None
        self.invalid = set()
        self.global_veto = False
        self.anchor = None
        self.history = []
        self.support = []
        self.support_targets = {}
        self.deferred = set()
        self.material_classes = set()
        self.applied_gaps = set()
        self.seen = {first['eventId']}
        self.last_gap_end = -1
        self.material_since_gap = []

    def error(self, e, code, suffix):
        self.errors.append(ContractError(5, code, 'data', f'{self.prefix}/events/{self.index[e["eventId"]]}{suffix}'))

    def declare(self, e, field):
        identifier = e['payload'][field]
        if identifier in self.identities:
            self.error(e, 'duplicate_entity', '/payload/' + field)
            return False
        self.identities.add(identifier)
        return True

    def reference(self, e, field, collection):
        identifier = e['payload'][field]
        if identifier not in collection:
            self.error(e, 'dangling_reference', '/payload/' + field)
            return None
        return collection[identifier]

    def layout(self):
        if any(i.position is None for i in self.items.values()):
            return None
        c = Counter(i.position for i in self.items.values())
        return c['left'], c['right'], c['spare']

    def dependencies(self):
        return set().union(*(i.dependencies for i in self.items.values()))

    def uncertain(self, end):
        self.items = {key: Item(None, None, item.dependencies) for key, item in self.items.items()}
        self.mode, self.anchor, self.activity = None, None, U
        for key in self.answer_activity:
            if self.answer_activity[key] != F:
                self.answer_activity[key] = U
        for move in self.moves.values():
            if move.activity != F:
                move.activity = U
        self.last_gap_end = max(self.last_gap_end, end)
        self.material_since_gap = []

    def process(self):
        for _, e in self.events[1:]:
            seq, kind, p = e['seq'], e['type'], e['payload']
            # Ein retrospektives Fenster nimmt vorherige Gewissheit zurück;
            # am inklusiven Ende gehen auch Zwischenbeobachtungen verloren.
            for window in self.windows:
                if window[0] <= seq and window not in self.applied_gaps:
                    self.uncertain(window[1]); self.applied_gaps.add(window)
            if self.closed and kind not in LIFECYCLE:
                self.error(e, 'event_after_close', '')
                self.seen.add(e['eventId'])
                continue
            if kind == 'attempt.opened':
                self.error(e, 'second_open', '')
            elif kind == 'attempt.closed':
                self.closed = e
            elif kind == 'input.captured':
                if self.mode is not None and self.mode != p['mode']:
                    self.error(e, 'mode_mismatch', '/payload/mode')
                else:
                    self.mode = p['mode']
                if self.declare(e, 'inputId'):
                    self.inputs[p['inputId']] = e
            elif kind == 'mode.changed':
                if p['from'] == p['to']:
                    self.error(e, 'ineffective_mode', '/payload/to')
                if self.mode is not None and self.mode != p['from']:
                    self.error(e, 'mode_mismatch', '/payload/from')
                self.mode = p['to']
            elif kind == 'recognition.proposed':
                inp = self.reference(e, 'inputId', self.inputs)
                if inp and not inp['payload']['mode'].startswith('handschrift'):
                    self.error(e, 'recognition_mode', '/payload/inputId')
                if self.declare(e, 'recognitionId') and inp:
                    self.recognitions[p['recognitionId']] = e
            elif kind == 'answer.committed':
                self.commit_answer(e)
            elif kind == 'response.retracted':
                answer = self.reference(e, 'answerId', self.answers)
                if answer:
                    if self.answer_activity[p['answerId']] == F:
                        self.error(e, 'inactive_answer', '/payload/answerId')
                    else:
                        known = self.answer_activity[p['answerId']] == T
                        self.answer_activity[p['answerId']] = F
                        if self.answer is answer:
                            self.answer = None
                        self.activity = F if known else U
            elif kind == 'material.moved':
                self.move(e)
            elif kind == 'action.undone':
                self.undo(e)
            elif kind == 'support.presented':
                self.declare(e, 'supportId')
                self.observe_support(e)
            elif kind == 'artifact.saved':
                if self.declare(e, 'artifactId'):
                    self.artifacts[p['artifactId']] = e
                if p['origin'] == 'importiert' or p['mediaType'] != 'text':
                    self.deferred.add('P1-M-FIELD-EXTENDED')
            elif kind == 'self_report.recorded':
                self.declare(e, 'reportId')
                if any(word in p['target'] for word in ('execution', 'performance', 'ausfuehrung')):
                    self.deferred.add('P1-M-FIELD-EXTENDED')
            elif kind == 'artifact.deleted':
                if self.reference(e, 'artifactId', self.artifacts):
                    del self.artifacts[p['artifactId']]
            elif kind == 'observation.invalidated':
                for j, eid in enumerate(p['eventIds']):
                    if eid not in self.seen:
                        self.error(e, 'dangling_reference', f'/payload/eventIds/{j}')
                    else:
                        self.invalid.add(eid)
            elif kind == 'content.withdrawn':
                if p['content'] != self.request['candidate']['content']:
                    self.error(e, 'foreign_content', '/payload/content')
                else:
                    self.global_veto = True
            elif kind == 'profile.erasure_requested':
                if p['profileId'] == self.opened['payload']['profileId']:
                    self.global_veto = True
                else:
                    self.error(e, 'foreign_profile', '/payload/profileId')
            if any(end == seq for _, end in self.windows):
                self.uncertain(seq)
            self.seen.add(e['eventId'])
        self.validate_sources()
        select(self.errors)
        return self.report()

    def commit_answer(self, e):
        p = e['payload']
        inp = self.reference(e, 'inputId', self.inputs)
        valid = self.declare(e, 'answerId')
        if not inp:
            return
        mode = inp['payload']['mode']
        origin = p['origin']
        if origin == 'direkt':
            if mode.startswith('handschrift'):
                self.error(e, 'direct_handwriting', '/payload/inputId'); valid = False
            elif self.mode is not None and mode != self.mode:
                self.error(e, 'mode_mismatch', '/payload/inputId'); valid = False
            elif int(inp['payload']['text']) != p['value']:
                self.error(e, 'direct_value_mismatch', '/payload/value'); valid = False
        else:
            rec = self.reference(e, 'fromRecognitionId', self.recognitions)
            if not rec:
                valid = False
            elif rec['payload']['inputId'] != p['inputId']:
                self.error(e, 'recognition_input_mismatch', '/payload/fromRecognitionId'); valid = False
            elif (origin == 'korrigiert') == (int(rec['payload']['reading']) == p['value']):
                self.error(e, 'recognition_value_mismatch', '/payload/value'); valid = False
        if any(x == T for x in self.answer_activity.values()):
            self.error(e, 'answer_not_retracted', '/payload/answerId'); valid = False
        if valid:
            self.answer_activity = {key: F for key in self.answer_activity}
            self.answers[p['answerId']] = e
            self.answer_activity[p['answerId']] = T
            self.answer, self.activity = e, T

    def move(self, e):
        p, actor = e['payload'], e['actor']
        valid = self.declare(e, 'moveId')
        for j, item in enumerate(p['items']):
            if item not in self.items:
                self.error(e, 'unknown_material', f'/payload/items/{j}'); valid = False
            elif self.items[item].position is not None and self.items[item].position != p['fromZone']:
                self.error(e, 'wrong_source', '/payload/fromZone'); valid = False
        if p['fromZone'] == p['toZone']:
            self.error(e, 'ineffective_move', '/payload/toZone'); valid = False
        if not valid:
            return
        before_layout = self.layout()
        before = {item: self.items[item] for item in p['items']}
        dependencies = {mid for mid, move in self.moves.items()
                        if move.activity != F and set(move.before) & set(before)}
        detour = actor == 'app' and bool(self.history)
        self.moves[p['moveId']] = Move(e, before, dependencies, detour=detour)
        for item in p['items']:
            prior = self.items[item]
            deps = prior.dependencies if prior.position is not None else frozenset()
            self.items[item] = Item(p['toZone'], actor, deps | {e['eventId']})
        self.material_since_gap.append(e)
        after = self.layout()
        if actor == 'app':
            self.support.append(e)
            target = 'ten.step' if before_layout == (8, 7, 0) and after in [(10, 5, 0), (5, 10, 0)] and not detour else 'unknown'
            self.support_targets[e['eventId']] = target
            if detour and after in [(10, 5, 0), (5, 10, 0)]:
                earlier = [m for m in self.moves.values() if m.detour and m.event is not e
                           and set(m.before) & set(before)]
                if earlier:
                    self.material_classes.add('P1-DETOUR-INVERSE')
        self.update_anchor(e)

    def undo(self, e):
        p = e['payload']
        move = self.reference(e, 'moveId', self.moves)
        if move is None:
            return
        valid = True
        if move.event['actor'] != e['actor']:
            self.error(e, 'undo_actor', '/actor'); valid = False
        if move.activity == F:
            self.error(e, 'inactive_move', '/payload/moveId'); valid = False
        downstream = [m for m in self.moves.values() if p['moveId'] in m.dependencies and m.activity != F]
        if any(m.activity == T for m in downstream):
            self.error(e, 'undo_dependency', '/payload/moveId'); valid = False
        if not valid:
            return
        gaps = [(s, t) for s, t in self.windows if move.event['seq'] <= t < e['seq']]
        chain = [m for m in downstream if m.event['actor'] == e['actor']
                 and set(m.before) & set(move.before)]
        if gaps and len(chain) >= 2:
            self.material_classes.add('P1-U07-' + e['actor'].upper())
        elif len(gaps) >= 2:
            self.material_classes.add('P1-UNDO-MULTIGAP')
        elif gaps and e['actor'] == 'app' and self.history:
            self.material_classes.add('P1-T05-RESTPROFILE')
        elif move.detour:
            child_between = [x for _, x in self.events if move.event['seq'] < x['seq'] < e['seq']
                             and x['actor'] == 'child' and x['type'] in ('material.moved', 'action.undone')]
            self.material_classes.add('P1-DETOUR-COMPOSITE' if child_between else 'P1-DETOUR-RESTORE')
        known = move.activity == T and not downstream
        for item, old in move.before.items():
            deps = old.dependencies | {move.event['eventId'], e['eventId']}
            if known:
                # Kind-Undo ist eine eigene neue Handlung, auch am Anfangsort.
                maker = 'child' if e['actor'] == 'child' else old.maker
                self.items[item] = Item(old.position, maker, deps)
            else:
                self.items[item] = Item(None, None, deps)
        move.activity = F
        # Die gültige äussere Rücknahme beweist die Pensionierung ihrer
        # beobachteten Nachfolger. Keine Ein-Slot-Annahme über die Lücke.
        for descendant in downstream:
            descendant.activity = F
        self.material_since_gap.append(e)
        self.update_anchor(e)

    def update_anchor(self, e):
        layout = self.layout()
        own = (layout in [(10, 5, 0), (5, 10, 0)]
               and not any(i.maker in ('app', None) for i in self.items.values()))
        if own and e['actor'] == 'child' and not self.material_classes:
            self.anchor = e
            self.history.append((e, self.dependencies()))
        else:
            self.anchor = None

    def observe_support(self, e):
        p = e['payload']
        self.support.append(e)
        key = p['textKey']
        target = 'unknown'
        if key in HELP:
            layout, text = HELP[key]
            for field, wanted in [('displayedText', text), ('kind', 'teilschritt'),
                                  ('target', 'ten.step'), ('effect', 'hinweis')]:
                if p[field] != wanted:
                    self.error(e, 'source_binding', '/payload/' + field)
            if self.layout() != layout:
                self.error(e, 'source_binding', '/payload/textKey')
            if p['channel'] == 'visuell':
                target = 'ten.step'
            else:
                self.deferred.add('P1-M-HELP-EXTENDED')
        else:
            self.deferred.add('P1-M-HELP-EXTENDED')
            if p['effect'] == 'neutral' and p['kind'] == 'demo':
                self.error(e, 'neutral_demo', '/payload/effect')
            elif p['effect'] == 'neutral' and p['kind'] in ('teilschritt', 'loesungsweg'):
                self.error(e, 'neutral_step', '/payload/effect')
        self.support_targets[e['eventId']] = target

    def validate_sources(self):
        self.sources = self.request['surfaceEvidence']
        previous = {}
        end = self.events[-1][1]['seq']
        self.signal_orders = {}
        for index, source in enumerate(self.sources):
            base = f'{self.prefix}/surfaceEvidence/{index}'

            def error(suffix):
                self.errors.append(ContractError(5, 'source_binding', 'data', base + suffix))

            if source['sourceId'] in previous:
                error('/sourceId')
            if source['derivedFrom'] is not None and source['derivedFrom'] not in previous:
                error('/derivedFrom')
            if not (0 <= source['fromSeq'] <= source['throughSeq'] <= end):
                error('/throughSeq')
            expected = {e['eventId'] for e in self.support
                        if source['fromSeq'] <= e['seq'] <= source['throughSeq']}
            actual = []
            for j, signal in enumerate(source['signals']):
                eid = signal['eventId']
                actual.append(eid)
                if eid not in expected:
                    error(f'/signals/{j}/eventId')
                    continue
                target = self.support_targets[eid]
                event = self.event_by_id[eid]
                if event['type'] == 'support.presented' and event['payload']['textKey'] in HELP and signal['target'] != target:
                    error(f'/signals/{j}/target')
                self.signal_orders.setdefault(eid, []).append(signal['order'])
            if source['complete'] and (len(actual) != len(set(actual)) or set(actual) != expected):
                error('/signals')
            previous[source['sourceId']] = source
        self.coverage = False
        roots = [s for s in self.sources if s['derivedFrom'] is None]
        complete_roots = [s for s in roots if s['complete'] and set(s['channels']) == CHANNELS
                          and s['fromSeq'] == 0 and s['throughSeq'] == end]
        # Eine belegte redundante Kopie ergänzt nichts und entwertet nichts.
        def redundant(source, root):
            parent = previous.get(source['derivedFrom'])
            seen = set()
            while parent is not None and parent['sourceId'] not in seen:
                if any(source[k] != parent[k] for k in ('fromSeq', 'throughSeq', 'channels', 'complete', 'signals')):
                    return False
                if parent is root:
                    return True
                seen.add(parent['sourceId'])
                parent = previous.get(parent['derivedFrom'])
            return False
        for root in complete_roots:
            if all(s is root or redundant(s, root) for s in self.sources):
                self.coverage = True
        if len(self.sources) > 1 and not self.coverage:
            if any(s['derivedFrom'] is not None for s in self.sources) or complete_roots:
                self.deferred.add('P1-COVERAGE-MULTISOURCE')
            else:
                self.deferred.add('P1-COVERAGE-PARTITIONS')
        self.unknown_order = {eid for eid, orders in self.signal_orders.items() if 'unknown' in orders}
        if self.anchor and any(e['eventId'] in self.unknown_order for e in self.support
                               if self.support_targets[e['eventId']] == 'ten.step'):
            if not self.deferred & {'P1-COVERAGE-MULTISOURCE', 'P1-COVERAGE-PARTITIONS'}:
                self.deferred.add('P1-COVERAGE-COINCIDENT')

    def before(self, anchor):
        if anchor is None:
            return U
        prefix = [e for e in self.support if e['seq'] <= anchor['seq']]
        if any(e['eventId'] not in self.invalid and e['eventId'] not in self.unknown_order
               and self.support_targets[e['eventId']] == 'ten.step' and e['seq'] < anchor['seq'] for e in prefix):
            return T
        uncertain = any(e['eventId'] in self.invalid or e['eventId'] in self.unknown_order
                        or self.support_targets[e['eventId']] == 'unknown' for e in prefix)
        # Ungeordnet kann auch ein im Eventlog späteres Signal vorher liegen.
        uncertain |= bool(self.unknown_order)
        if self.coverage and not uncertain and not any(s <= anchor['seq'] for s, _ in self.windows):
            return F
        return U

    def report(self):
        closed_id = self.closed['eventId'] if self.closed else None
        context_veto = self.global_veto or self.opened['eventId'] in self.invalid or closed_id in self.invalid
        context = F if context_veto else T if self.closed else U
        submitted = U if context_veto or not self.closed else truth(self.closed['payload']['reason'] == 'submitted')
        facts = {'observation.valid': context, 'attempt.submitted': submitted,
                 'observation.complete': T if self.closed and not self.windows else U,
                 'answer.activity': self.activity, 'answer.value.15': U, 'answer.deviation': U}
        result_valid = U
        answer, inp, rec = self.answer, None, None
        if answer:
            inp = self.inputs[answer['payload']['inputId']]
            rec = self.recognitions.get(answer['payload'].get('fromRecognitionId'))
            ids = {x['eventId'] for x in (answer, inp, rec) if x}
            invalid = bool(ids & self.invalid)
            definitive = answer['payload']['origin'] != 'automatisch_uebernommen'
            result_valid = F if invalid else T if self.activity == T and definitive else U
            if not invalid and definitive and self.activity == T:
                facts['answer.value.15'] = truth(answer['payload']['value'] == 15)
                facts['answer.deviation'] = truth(answer['payload']['value'] != 15)
        facts['proof.result.valid'] = conjunction(context, result_valid)
        layout = self.layout()
        material_invalid = bool(self.dependencies() & self.invalid)
        ten = layout in [(10, 5, 0), (5, 10, 0)]
        app = any(i.maker == 'app' for i in self.items.values())
        # Frischer vollständiger Kindaufbau nach Gap ist ausdrücklich Kern.
        if self.windows and any(e['actor'] == 'app' for e in self.material_since_gap) and any(e['actor'] == 'child' for e in self.material_since_gap):
            self.material_classes.add('P1-M-SEMANTIC-EXTENDED')
        if layout and not ten and not app and layout != (8, 7, 0):
            monotone_partial = layout[2] == 0 and 5 < layout[0] < 10
            if not monotone_partial:
                self.material_classes.add('P1-ALTERNATIVE-PATHS')
        material_class = next((x for x in MATERIAL_PRIORITY if x in self.material_classes), None)
        if material_class:
            self.deferred.add(material_class)
        stop = material_class not in (None, 'P1-ALTERNATIVE-PATHS', 'P1-DETOUR-INVERSE')
        known = layout is not None and not stop
        ten_child = truth(ten and not app and self.anchor is not None) if known else U
        ten_app = truth(ten and app) if known else U
        path_child = ten_child
        if material_class == 'P1-ALTERNATIVE-PATHS':
            path_child = U
        material_valid = F if material_invalid else T if known else U
        if material_invalid:
            ten_child = ten_app = path_child = U
        anchor = self.anchor if known and not material_invalid and ten_child == T else None
        facts.update({'board.ten.child': ten_child, 'board.ten.app': ten_app,
                      'board.path.child': path_child,
                      'proof.ten.valid': conjunction(context, material_valid),
                      'proof.path.valid': conjunction(context, material_valid)})
        # Ein vergangener Vollbeleg vor dem unsicheren Fenster bleibt separat.
        historical = [(e, deps) for e, deps in self.history
                      if not any(s <= e['seq'] <= end for s, end in self.windows)]
        valid_history = [(e, d) for e, d in historical if not d & self.invalid]
        history_invalid = bool(historical) and not valid_history and all(d & self.invalid for _, d in historical)
        if valid_history:
            hist, history_valid = T, T
        elif history_invalid:
            hist, history_valid = U, F
        elif self.windows or stop:
            hist, history_valid = U, U
        else:
            hist, history_valid = F, T
        facts.update({'history.ten.child': hist, 'proof.history.valid': conjunction(context, history_valid)})
        valid_support = [e for e in self.support if e['eventId'] not in self.invalid]
        support_unknown = any(e['eventId'] in self.invalid or self.support_targets[e['eventId']] == 'unknown' for e in self.support)
        no_help = self.coverage and not self.windows and not self.support
        facts['support.general'] = T if valid_support else F if no_help else U
        if any(self.support_targets[e['eventId']] == 'ten.step' for e in valid_support):
            facts['support.ten.received'] = T
        elif self.coverage and not self.windows and not support_unknown:
            facts['support.ten.received'] = F
        else:
            facts['support.ten.received'] = U
        facts['support.ten.before'] = self.before(anchor)
        rules = json.loads((CONTRACTS / 'rules.json').read_bytes())
        core_claims = {r['claimId'] for r in rules}
        unsupported = sorted(set(self.request['requestedClaims']) - core_claims)
        if unsupported:
            history_qualified = any(x.startswith('history.') for x in unsupported)
            help_states = {self.before(e) for e, _ in valid_history}
            if history_qualified and len(valid_history) >= 2 and len(help_states) >= 2:
                self.deferred.add('P1-HISTORY-QUALIFICATION')
            elif 'P1-M-FIELD-EXTENDED' not in self.deferred:
                self.deferred.add('P1-M-REPORT-EXTENDED')
        decisions, claims = {}, []
        for rule in rules:
            values = [facts[x] for x in rule['all']] + [{T: F, F: T, U: U}[facts[x]] for x in rule['none']]
            decision = {T: 'must_claim', F: 'must_not_claim', U: 'undecidable'}[conjunction(*values)]
            decisions[rule['claimId']] = decision
            if decision == 'must_claim' and rule['claimId'] in self.request['requestedClaims']:
                claims.append({'claimId': rule['claimId'], 'ruleId': rule['id'],
                               'ruleVersion': rule['version'], 'text': rule['wording']})
        return {'facts': facts, 'decisions': decisions, 'claims': claims,
                'witnesses': {'answerEventId': answer['eventId'] if answer else None,
                    'inputEventId': inp['eventId'] if inp else None,
                    'recognitionEventId': rec['eventId'] if rec else None,
                    'currentAnchorEventId': anchor['eventId'] if anchor else None,
                    'historicalAnchorEventIds': [e['eventId'] for e, _ in historical],
                    'supportEventIds': [e['eventId'] for e in self.support]},
                'integrity': {'uniqueEvents': len(self.events), 'deduplicated': self.duplicates,
                              'gapStarts': self.gap_starts},
                'deferred': sorted(self.deferred),
                'unsupportedClaims': [{'claimId': x, 'decision': 'undecidable'} for x in unsupported],
                'curriculumSourceStatus': 'offen'}
