"""RT-16: eigene synthetische Regressionen für den neuen Prüfer.

N20 bildet die vier im öffentlichen Register beschriebenen Varianten nach.
N21 bis N25 sind eigene zulässige Gegenbeispiele, keine übernommenen Prüfdaten.
Start im Repository mit PYTHONPATH=. python3 <Pfad>/rt16_faelle.py -v
"""
import unittest

from produkt.werkzeuge.referenz import ContractError
from produkt.werkzeuge.referenz.offene_spuren import Trace
from ruecknahme import auswerten as evaluate_trace


def abschliessen(spur, *luecken):
    """Gleiche Züge für beide Lückenformen. Erst nach dem Aufbau auslassen,
    damit die nachfolgenden Ereignisse ihre ursprüngliche Sequenz behalten.
    """
    spur.answer(15)
    spur.close()
    marker = [e["seq"] for e in spur.events if e["type"] == "condition.observed"]
    entfernen = {seq for seq, art in zip(marker, luecken, strict=True) if art == "seq"}
    return [e for e in spur.events if e["seq"] not in entfernen]


def zugpaar(name, a, b, gruppe=False):
    spur = Trace("rt16-" + name)
    # Die Zielzone von B ist die durch Undo A wiederhergestellte Zone.
    # Eine Prüfung ausschliesslich der Position würde den Fehler übersehen.
    a_items = spur.right[:2] if gruppe else spur.right[:1]
    b_items = [spur.left[0], spur.right[1]] if gruppe else spur.right[:1]
    alt = spur.move(a_items, "right", "left", a)
    spur.condition()
    neu = spur.move(b_items, "left", "right", b)
    spur.condition()
    return spur, alt, neu


class RuecknahmeTests(unittest.TestCase):
    def unzulaessig(self, events, code="undo_dependency"):
        with self.assertRaises(ContractError) as fehler:
            evaluate_trace(events)
        self.assertEqual(fehler.exception.code, code)

    def zulaessig(self, events, luecken=2):
        bericht = evaluate_trace(events)
        self.assertEqual(len(bericht["integrity"]["gapStarts"]), luecken)
        self.assertEqual(bericht["facts"]["observation.valid"], "wahr")
        self.assertEqual(bericht["facts"]["observation.complete"], "unbekannt")
        self.assertEqual(bericht["facts"]["answer.value.15"], "wahr")
        self.assertEqual(bericht["decisions"]["attempt.result.correct"], "must_claim")

    def n20(self, akteur, art):
        spur, a, b = zugpaar(f"n20-{akteur}-{art}", akteur, akteur)
        spur.undo(a, akteur)
        spur.undo(b, akteur)
        events = abschliessen(spur, art, art)
        # Der ganze Präfix bis einschliesslich Undo A bleibt zulässig.
        # Die zusätzliche Rücknahme muss schon vor der Antwort scheitern.
        i = next(i for i, e in enumerate(events)
                 if e["type"] == "action.undone" and e["payload"]["moveId"] == b)
        self.assertEqual(evaluate_trace(events[:i])["facts"]["observation.valid"], "wahr")
        self.unzulaessig(events[:i + 1])
        self.unzulaessig(events)
        self.unzulaessig(list(reversed(events + events)))

    def test_n20_kind_explizit(self):
        self.n20("child", "gap")

    def test_n20_kind_sequenz(self):
        self.n20("child", "seq")

    def test_n20_app_explizit(self):
        self.n20("app", "gap")

    def test_n20_app_sequenz(self):
        self.n20("app", "seq")

    def test_n21_undo_a_allein_bleibt_moeglich(self):
        # In der zweiten Lücke kann B bereits zurückgenommen worden sein.
        spur, a, _ = zugpaar("n21", "app", "child", gruppe=True)
        spur.undo(a, "app")
        self.zulaessig(abschliessen(spur, "gap", "seq"))

    def test_n22_beide_undos_in_umgekehrter_reihenfolge(self):
        spur, a, b = zugpaar("n22", "child", "app", gruppe=True)
        spur.undo(b, "app")
        spur.undo(a, "child")
        self.zulaessig(abschliessen(spur, "seq", "gap"))

    def test_n23_getrennte_gruppen_duerfen_a_vor_b_zuruecknehmen(self):
        spur = Trace("rt16-n23")
        a = spur.move(spur.right[:2], "right", "left", "child")
        spur.condition()
        b = spur.move(spur.left[:2], "left", "right", "app")
        spur.condition()
        spur.undo(a, "child")
        spur.undo(b, "app")
        self.zulaessig(abschliessen(spur, "seq", "seq"))

    def test_n24_neue_bewegung_mit_eigener_kennung(self):
        spur, a, b = zugpaar("n24", "child", "app")
        spur.undo(a, "child")
        c = spur.move(spur.right[:1], "right", "left", "app")
        self.assertNotEqual(c, b)
        spur.undo(c, "app")
        self.zulaessig(abschliessen(spur, "gap", "gap"))

    def test_n25_bruecke_kann_vor_c_beendet_sein(self):
        # B verbindet das zweite rechte Plättchen aus A mit dem ersten linken.
        # In der Lücke vor C kann B schon beendet sein. C berührt A nicht.
        spur, a, _ = zugpaar("n25", "child", "app", gruppe=True)
        c = spur.move(spur.left[:1], "left", "spare", "child")
        spur.undo(a, "child")
        spur.undo(c, "child")
        self.zulaessig(abschliessen(spur, "gap", "seq"))

    def test_ueberlappende_gruppen_mit_verschiedenen_akteuren(self):
        for a_actor, b_actor in [("child", "app"), ("app", "child")]:
            with self.subTest(a=a_actor, b=b_actor):
                spur, a, b = zugpaar("gruppen-" + a_actor, a_actor, b_actor, gruppe=True)
                spur.undo(a, a_actor)
                spur.undo(b, b_actor)
                self.unzulaessig(abschliessen(spur, "seq", "gap"))

    def test_beendete_kennung_bleibt_nach_weiterer_luecke_gesperrt(self):
        spur, a, b = zugpaar("drei", "child", "app")
        spur.undo(a, "child")
        spur.condition("interruption")
        spur.undo(b, "app")
        self.unzulaessig(abschliessen(spur, "gap", "seq", "interruption"))

    def test_gekoppelte_gruppe_mit_sicherem_folgezug(self):
        # Anders als bei N25 liegt zwischen B und C keine Lücke. B ist
        # Voraussetzung für C. Nach Undo A müssen B und C beendet sein.
        spur = Trace("rt16-bruecke")
        a = spur.move(spur.right[:1], "right", "left", "app")
        spur.condition()
        spur.move([spur.right[0], spur.left[0]], "left", "spare", "child")
        c = spur.move(spur.left[:1], "spare", "right", "app")
        spur.condition()
        spur.undo(a, "app")
        spur.undo(c, "app")
        self.unzulaessig(abschliessen(spur, "gap", "seq"))

    def test_fremde_ruecknahme_bleibt_akteurfehler(self):
        spur, a, _ = zugpaar("akteur", "app", "child")
        spur.undo(a, "child")
        self.unzulaessig(abschliessen(spur, "gap", "seq"), "undo_actor")

    def test_beobachtete_doppelte_ruecknahme_bleibt_inactive_move(self):
        spur = Trace("rt16-doppelt")
        a = spur.move()
        spur.undo(a)
        spur.condition()
        spur.undo(a)
        self.unzulaessig(abschliessen(spur, "seq"), "inactive_move")

    def test_ausgelassenes_inneres_undo_ist_moeglich(self):
        spur = Trace("rt16-fehlend")
        a = spur.move()
        b = spur.move(spur.right[:1], "left", "spare", "app")
        spur.undo(b, "app")
        fehlend = spur.events[-1]["seq"]
        spur.undo(a)
        events = abschliessen(spur)
        self.zulaessig([e for e in events if e["seq"] != fehlend], luecken=1)


if __name__ == "__main__":
    unittest.main()
