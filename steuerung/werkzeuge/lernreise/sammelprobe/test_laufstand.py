from copy import deepcopy
import unittest

from laufstand import einordnen


def beispiel():
    lauf = dict(id=7, head_sha="a" * 40, head_branch="ci/ipad-plan", run_attempt=1,
                status="completed", conclusion="failure")
    job = dict(id=91, run_id=7, head_sha=lauf["head_sha"], run_attempt=1,
               status="completed", conclusion="cancelled", runner_id=0, steps=[])
    return dict(lauf=lauf, aufträge=dict(jobs=[job], total_count=1))


def gruppe():
    b = beispiel()
    jobs = b["aufträge"]["jobs"]
    start = jobs[0]
    start["name"] = "pakete"
    for nr in range(1, 12):
        jobs.append(dict(start, id=91 + nr, name=f"folge{nr}", conclusion="skipped",
                         runner_id=None, steps=[]))
    jobs.append(dict(start, id=103, name="vereinigung", runner_id=8, conclusion="failure", steps=[
        dict(name="Set up job", status="completed", conclusion="success"),
        dict(name="Run actions/checkout@" + "f" * 40, status="completed", conclusion="success"),
        dict(name="Beide unveränderten Quellstände prüfen", status="completed", conclusion="success"),
        dict(name="Jede der 42 Identitäten für diesen Versuch genau einmal abgleichen",
             status="completed", conclusion="failure"),
        dict(name="Post Run actions/setup-python@" + "a" * 40, status="completed", conclusion="skipped"),
        dict(name="Complete job", status="completed", conclusion="success")]))
    b["aufträge"]["total_count"] = len(jobs)
    return b


class LaufstandTests(unittest.TestCase):
    def test_abbruch_ohne_zuweisung(self):
        x, = einordnen([beispiel()])
        self.assertEqual(x["befund"], "Ohne Zuteilung abgebrochen")
        self.assertEqual(x["ohneZuteilung"], [91])
        self.assertEqual(x["schrittfehler"], [])
        self.assertEqual(x["pruefausfuehrung"], dict(status="nicht_gestartet", grund="keine_zuteilung",
                                                    uebersprungen=[], abgleich=None))
        self.assertFalse(x["freigabe"])

    def test_vereinigung_rot_ohne_pruefstart(self):
        b = gruppe()
        b["aufträge"]["jobs"].reverse()
        x, = einordnen([b])
        self.assertEqual(x["befund"], "Schritt fehlgeschlagen")
        self.assertEqual(x["schrittfehler"], [dict(job=103, schritte=[
            "Jede der 42 Identitäten für diesen Versuch genau einmal abgleichen"])])
        self.assertEqual(x["ohneZuteilung"], [91])
        self.assertEqual(x["weitere"], list(range(92, 103)))
        self.assertEqual(x["pruefausfuehrung"], dict(status="nicht_gestartet", grund="nur_abgleich",
                                                    uebersprungen=x["weitere"], abgleich=103))
        self.assertFalse(x["freigabe"])

    def test_auch_einstieg_und_vergleich_uebersprungen(self):
        b = gruppe()
        jobs = b["aufträge"]["jobs"]
        jobs.append(dict(jobs[1], id=104, name="einstieg"))
        b["aufträge"]["total_count"] = len(jobs)
        self.assertEqual(einordnen([b])[0]["pruefausfuehrung"]["grund"], "nur_abgleich")
        jobs[-2].update(conclusion="skipped", runner_id=0, steps=[])
        x, = einordnen([b])
        self.assertEqual(x["befund"], "Unvollständig")
        self.assertEqual(x["pruefausfuehrung"], dict(status="nicht_gestartet", grund="keine_zuteilung",
                                                    uebersprungen=list(range(92, 105)), abgleich=None))

    def test_gemischte_gruppe_und_unbekannte_rollen_bleiben_offen(self):
        erfolg = dict(name="Testprojekt bauen", status="completed", conclusion="success")
        for index, werte in [(0, dict(runner_id=15)), (1, dict(runner_id=17)),
                             (1, dict(steps=[erfolg])), (1, dict(name="folge2")),
                             (1, dict(name="andere")), (1, dict(conclusion="cancelled")),
                             (1, dict(conclusion="success", runner_id=17, steps=[erfolg])),
                             (-1, dict(name="probe")), (-1, dict(runner_id=None))]:
            b = gruppe()
            b["aufträge"]["jobs"][index].update(werte)
            with self.subTest(index=index, werte=werte):
                self.assertEqual(einordnen([b])[0]["pruefausfuehrung"]["status"], "ungeklaert")

    def test_vereinigung_mit_zusaetzlichen_oder_widerspruechlichen_schritten(self):
        for neues in [dict(name="iPad testen", status="completed", conclusion="success"),
                      dict(name="Complete job", status="in_progress", conclusion="success"),
                      dict(name="Set up job", status="completed", conclusion="cancelled"),
                      dict(name="Set up job", conclusion="success"),
                      dict(name="Jede der 42 Identitäten für diesen Versuch genau einmal abgleichen",
                           status="completed", conclusion="failure")]:
            b = gruppe()
            b["aufträge"]["jobs"][-1]["steps"].append(neues)
            with self.subTest(schritt=neues):
                x, = einordnen([b])
                self.assertEqual(x["befund"], "Schritt fehlgeschlagen")
                self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")

    def test_widerspruechlicher_lauferfolg_und_runner_allein(self):
        for b in [beispiel(), gruppe()]:
            b["lauf"]["conclusion"] = "success"
            self.assertEqual(einordnen([b])[0]["pruefausfuehrung"]["status"], "ungeklaert")
        b = beispiel()
        b["aufträge"]["jobs"][0]["runner_id"] = 8
        x, = einordnen([b])
        self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")
        self.assertFalse(x["freigabe"])

    def test_boolean_ist_keine_kennung_und_keine_anzahl(self):
        for feld, wert in [("id", True), ("run_id", True), ("run_attempt", True),
                           ("runner_id", False), ("runner_id", True), ("runner_id", 0.0),
                           ("runner_id", -1), ("total_count", True)]:
            b = beispiel()
            j = b["aufträge"]["jobs"][0]
            b["lauf"]["id"] = j["run_id"] = 1
            ziel = b["aufträge"] if feld == "total_count" else j
            ziel[feld] = wert
            with self.subTest(feld=feld, wert=wert), self.assertRaises(ValueError):
                einordnen([b])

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
        self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")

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
        self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")

    def test_guter_einzelschritt_verdeckt_keine_widersprueche(self):
        b = beispiel()
        b["lauf"]["conclusion"] = "success"
        j = b["aufträge"]["jobs"][0]
        j.update(conclusion="success", runner_id=8)
        for zustand, ergebnis in [("queued", "success"), ("in_progress", "success"),
                                  ("completed", "cancelled"), ("completed", "unbekannt"),
                                  ("completed", None), ("completed", "failure")]:
            j["steps"] = [dict(name="Start", status="completed", conclusion="success"),
                          dict(name="Probe", status=zustand, conclusion=ergebnis)]
            with self.subTest(zustand=zustand, ergebnis=ergebnis):
                x, = einordnen([b])
                self.assertEqual(x["befund"], "Unvollständig")
                self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")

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

    def test_fehler_und_abgebrochener_folgeschritt_bleiben_getrennt(self):
        b = beispiel()
        j = b["aufträge"]["jobs"][0]
        j.update(runner_id=8, conclusion="failure", steps=[
            dict(name="Neun Proben", status="completed", conclusion="failure"),
            dict(name="Einstellungen", status="completed", conclusion="success"),
            dict(name="Gerätebuild", status="in_progress", conclusion=None),
            dict(name="Schlussvergleich", status="pending", conclusion=None)])
        x, = einordnen([b])
        self.assertEqual(x["schrittfehler"], [dict(job=91, schritte=["Neun Proben"])])
        self.assertEqual(x["ohneEndstand"], [
            dict(job=91, schritt="Gerätebuild", letzterStatus="in_progress"),
            dict(job=91, schritt="Schlussvergleich", letzterStatus="pending")])
        self.assertEqual(x["pruefausfuehrung"]["status"], "ungeklaert")
        self.assertFalse(x["freigabe"])

    def test_kein_schritturteil_bei_widerspruechlichem_status(self):
        b = beispiel()
        j = b["aufträge"]["jobs"][0]
        for status, ergebnis in (("in_progress", "failure"), ("queued", "timed_out"),
                                 ("completed", None), ("pending", "success")):
            j.update(runner_id=8, conclusion="failure",
                     steps=[dict(name="Probe", status=status, conclusion=ergebnis)])
            x, = einordnen([b])
            self.assertEqual(x["schrittfehler"], [])
            self.assertEqual(x["befund"], "Unvollständig")
            self.assertEqual(x["ohneEndstand"][0]["schritt"], "Probe")
            self.assertFalse(x["freigabe"])
        self.assertEqual(einordnen([gruppe()])[0]["ohneEndstand"], [])
