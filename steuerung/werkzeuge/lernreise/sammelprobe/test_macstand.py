"""Synthetische Jobdaten. Kein Netzwerk, keine aktuelle Uhr und keine Laufdateien."""
from datetime import datetime, timezone
from itertools import permutations
import unittest

import macstand


JETZT = datetime(2026, 12, 30, 11, 56, tzinfo=timezone.utc)
REPO = "mrdevn4ever-sys/learning-game-m"


def _job(nr, lauf, erstellt, start, ende):
    api = f"https://api.github.com/repos/{REPO}"
    return dict(
        id=nr, run_id=lauf, run_attempt=1, head_sha=f"{lauf:040x}",
        name="Paketprüfung", head_branch="ci/ipad-beispiel",
        url=f"{api}/actions/jobs/{nr}", run_url=f"{api}/actions/runs/{lauf}",
        html_url=f"https://github.com/{REPO}/actions/runs/{lauf}/job/{nr}",
        check_run_url=f"{api}/check-runs/{nr}",
        labels=["macos-26"], runner_id=1000008601, runner_name="GitHub Actions 1000008601",
        runner_group_id=0, runner_group_name="GitHub Actions",
        created_at=erstellt, started_at=start, completed_at=ende,
        status="completed", conclusion="success",
        steps=[dict(number=1, name="Pakete prüfen", status="completed", conclusion="success",
                    started_at=start, completed_at=ende)])


def probe():
    """Pro Aufruf ein neuer erfolgreicher Mac-Job für Regel- und Konsolentests."""
    return [_job(163246001000, 52742000001, "2026-12-30T11:52:00Z",
                 "2026-12-30T11:52:10Z", "2026-12-30T11:53:00Z")]


def _ohne_runner(job, ende):
    abbruch = ende == "cancelled"
    return dict(job, conclusion=ende, steps=[], runner_id=0 if abbruch else None,
                runner_group_id=0 if abbruch else None, runner_name="" if abbruch else None,
                runner_group_name="" if abbruch else None)


class Macstand(unittest.TestCase):
    def test_ein_neuer_erfolg_liefert_die_jobnummer(self):
        daten = probe()
        wert = macstand.pruefen(daten, JETZT)
        self.assertIs(type(wert), int)
        self.assertEqual(wert, 163246001000)

    def test_leer_fehlend_oder_mehrfach(self):
        for daten in ([], [{}], probe() + probe()):
            with self.subTest(anzahl=len(daten)), self.assertRaises(ValueError):
                macstand.pruefen(daten, JETZT)
        for feld in ("id", "run_id", "run_attempt", "head_sha", "steps", "url", "run_url", "html_url", "started_at"):
            daten = probe()
            del daten[0][feld]
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                macstand.pruefen(daten, JETZT)

    def test_unfertig_falscher_rechner_oder_keine_ausfuehrung(self):
        for feld, werte in (
                ("status", ["queued", "in_progress"]),
                ("conclusion", [None, "cancelled", "failure", "skipped"]),
                ("labels", [["ubuntu-24.04"], ["macos-15"], ["macos-26", "self-hosted"]]),
                ("runner_group_name", ["Self-hosted", None]),
                ("runner_name", ["", "   "]), ("runner_id", [0, None, True, "1"]),
                ("steps", [[], [dict(name="Paket", status="completed", conclusion="skipped")],
                           [dict(name="Paket", status="in_progress", conclusion="success")],
                           [dict(name="", status="completed", conclusion="success")]])):
            for wert in werte:
                daten = probe()
                daten[0][feld] = wert
                with self.subTest(feld=feld, wert=wert), self.assertRaises(ValueError):
                    macstand.pruefen(daten, JETZT)

    def test_urls_gehoeren_zum_repo_zum_lauf_und_zum_job(self):
        job, = probe()
        for feld in ("url", "run_url", "html_url"):
            for falsch in (job[feld].replace(REPO, "andere/learning-game-m"), job[feld] + "9"):
                with self.subTest(feld=feld, url=falsch), self.assertRaises(ValueError):
                    macstand.pruefen([dict(job, **{feld: falsch})], JETZT)

    def test_alter_zukuenftiger_oder_unmoeglicher_zeitraum(self):
        for zeiten in [
                ("11:49:00", "11:50:00", "11:51:31"),
                ("11:51:00", "11:51:31", "11:53:00"),
                ("11:51:32", "11:51:32", "11:53:00"),
                ("11:52:11", "11:52:10", "11:53:00"),
                ("11:52:00", "11:52:10", "11:52:10"),
                ("11:52:00", "11:52:10", "11:52:09"),
                ("11:52:00", "11:52:10", "11:56:01")]:
            job = _job(163246001000, 52742000001, *(f"2026-12-30T{z}Z" for z in zeiten))
            with self.subTest(zeiten=zeiten), self.assertRaises(ValueError):
                macstand.pruefen([job], JETZT)

    def test_wiederholung_des_ausfalls_ist_keine_unabhaengige_probe(self):
        erneut = _job(163246001300, 52741800395, "2026-12-30T11:54:00Z",
                      "2026-12-30T11:54:10Z", "2026-12-30T11:55:00Z")
        erneut["run_attempt"] = 2
        with self.assertRaises(ValueError):
            macstand.pruefen([erneut], JETZT)

    def test_alter_abbruch_und_uebersprungene_folge(self):
        vorher = _ohne_runner(_job(163230000101, 52741000001, "2026-12-30T11:36:30Z",
                                   "2026-12-30T11:36:30Z", "2026-12-30T11:51:31Z"), "cancelled")
        # Übersprungene Folge ohne Ausführung, mit dem beobachteten Sekundenversatz.
        folge = _ohne_runner(_job(163230000102, 52741000001, "2026-12-30T11:51:32Z",
                                 "2026-12-30T11:51:32Z", "2026-12-30T11:51:31Z"), "skipped")
        with self.assertRaises(ValueError):
            macstand.pruefen([vorher, folge], JETZT)
        ok, = probe()
        for reihe in permutations([vorher, folge, ok]):
            self.assertEqual(macstand.pruefen(list(reihe), JETZT), ok["id"])

    def test_neuer_abbruch_sperrt_bis_zum_naechsten_erfolg(self):
        alt, = probe()
        abbruch = _ohne_runner(_job(163246001100, 52742000002, "2026-12-30T11:53:10Z",
                                   "2026-12-30T11:53:10Z", "2026-12-30T11:53:50Z"), "cancelled")
        # Auch ein erst später abgeschlossener, vorher gestarteter Job genügt nicht.
        parallel = _job(163246001150, 52742000004, "2026-12-30T11:53:15Z",
                        "2026-12-30T11:53:40Z", "2026-12-30T11:54:05Z")
        for reihe in ([alt, abbruch], [abbruch, alt], [parallel, abbruch]):
            with self.assertRaises(ValueError):
                macstand.pruefen(reihe, JETZT)
        neu = _job(163246001200, 52742000003, "2026-12-30T11:54:00Z",
                   "2026-12-30T11:54:10Z", "2026-12-30T11:55:00Z")
        for reihe in permutations([alt, abbruch, neu]):
            self.assertEqual(macstand.pruefen(list(reihe), JETZT), neu["id"])

    def test_zugeteilte_abgebrochene_ausfuehrung_entwertet_frueheren_erfolg(self):
        alt, = probe()
        defekt = _job(163246001100, 52742000002, "2026-12-30T11:53:10Z",
                      "2026-12-30T11:53:15Z", "2026-12-30T11:53:50Z")
        neu = _job(163246001200, 52742000003, "2026-12-30T11:54:00Z",
                   "2026-12-30T11:54:10Z", "2026-12-30T11:55:00Z")
        fehler = dict(defekt["steps"][0], conclusion="failure")
        for grund in ("failure", "timed_out", "cancelled"):
            for rest in ("in_progress", "pending", "completed"):
                offen = dict(number=2, name="Bauen", status=rest, conclusion=None, completed_at=None)
                job = dict(defekt, conclusion=grund, steps=[fehler, offen])
                for reihe in ([alt, job], [job, alt], [alt, dict(job, steps=[])]):
                    with self.subTest(grund=grund, rest=rest), self.assertRaises(ValueError):
                        macstand.pruefen(reihe, JETZT)
                for reihe in permutations([alt, job, neu]):
                    self.assertEqual(macstand.pruefen(list(reihe), JETZT), neu["id"])

    def test_ein_roter_test_ist_kein_nachweis_eines_verbindungsverlusts(self):
        alt, = probe()
        rot = _job(163246001100, 52742000002, "2026-12-30T11:53:10Z",
                   "2026-12-30T11:53:15Z", "2026-12-30T11:53:50Z")
        rot["conclusion"] = rot["steps"][0]["conclusion"] = "failure"
        self.assertEqual(macstand.pruefen([rot, alt], JETZT), alt["id"])
        with self.assertRaises(ValueError):
            macstand.pruefen([rot], JETZT)
