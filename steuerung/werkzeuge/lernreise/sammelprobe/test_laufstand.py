from copy import deepcopy
import unittest

from laufstand import einordnen


def beispiel():
    lauf = dict(id=7, head_sha="a" * 40, head_branch="ci/ipad-plan", run_attempt=1,
                status="completed", conclusion="failure")
    job = dict(id=91, run_id=7, head_sha=lauf["head_sha"], run_attempt=1,
               status="completed", conclusion="cancelled", runner_id=0, steps=[])
    return dict(lauf=lauf, aufträge=dict(jobs=[job], total_count=1))


class LaufstandTests(unittest.TestCase):
    def test_abbruch_ohne_zuweisung(self):
        x, = einordnen([beispiel()])
        self.assertEqual(x["befund"], "Ohne Zuteilung abgebrochen")
        self.assertEqual(x["ohneZuteilung"], [91])
        self.assertEqual(x["schrittfehler"], [])
        self.assertFalse(x["freigabe"])

    def test_gemischte_jobs(self):
        b = beispiel()
        j = b["aufträge"]
        job = dict(j["jobs"][0], id=92, runner_id=18, conclusion="success",
                   steps=[dict(name="Speichern", conclusion="success")])
        j["total_count"] += 1
        j["jobs"].append(job)
        self.assertEqual(einordnen([b])[0]["befund"], "Unvollständig")
        job["steps"][0]["conclusion"] = job["conclusion"] = "failure"
        x, = einordnen([b])
        self.assertEqual(x["befund"], "Schritt fehlgeschlagen")
        self.assertEqual(x["ohneZuteilung"], [91])
        self.assertEqual(x["schrittfehler"], [dict(job=92, schritte=["Speichern"])])

    def test_erfolgsstatus_allein_reicht_nicht(self):
        b = beispiel()
        j = b["aufträge"]["jobs"][0]
        j["conclusion"] = b["lauf"]["conclusion"] = "success"
        j["runner_id"] = 8
        for status in ("skipped", "failure", "cancelled"):
            j["steps"] = [dict(name="Probe", conclusion=status)]
            self.assertEqual(einordnen([b])[0]["befund"], "Unvollständig")
        j["steps"][0]["conclusion"] = "success"
        x, = einordnen([b])
        self.assertEqual(x["befund"], "Jobs erfolgreich")
        self.assertFalse(x["freigabe"])

    def test_stand_versuch_und_lauf(self):
        for feld, wert in [("head_sha", "b" * 40), ("run_attempt", 2), ("run_id", 70),
                           ("status", "queued"), ("conclusion", "anderes")]:
            b = beispiel()
            b["aufträge"]["jobs"][0][feld] = wert
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                einordnen([b])

    def test_leere_unvollstaendige_und_doppelte_liste(self):
        b = beispiel()
        for anzahl, faktor in [(0, 0), (2, 1), (2, 2)]:
            neu = deepcopy(b)
            neu["aufträge"]["total_count"] = anzahl
            neu["aufträge"]["jobs"] *= faktor
            with self.assertRaises(ValueError):
                einordnen([neu])
        for daten in [[], [b, deepcopy(b)]]:
            with self.assertRaises(ValueError):
                einordnen(daten)
