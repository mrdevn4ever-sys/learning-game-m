"""Gegenproben mit künstlichen Statuszeilen und ohne Ausführung der App."""
import json
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from pathlib import Path

import zeitspur as z


STAND = "3" * 40


def beispiel():
    einträge, fälle = [], []
    for i, name in enumerate(z.FÄLLE, 1):
        zeit = dict(position=i, ausgang="beendet", ms=600000, limit=600000, zuLang=False, marken=[])
        spur = dict(position=i, spur=[], zeilen=[])
        fälle.append(dict(fall=name, bestanden=True, schritt="abgleich", spur=[], zeilen=[]))
        einträge.extend([["EINSTIEG-STAND-V1", dict(position=i, schritt="start")],
                         ["ZEITSPUR-V1", zeit], ["EINSTIEG-SPUR-V1", spur],
                         ["EINSTIEG-STAND-V1", dict(position=i, schritt="abgleich")]])
    einträge.append(["EINSTIEG-V1", dict(produkt=STAND, resultate=fälle, bestanden=True, freigabe=False)])
    return einträge


def protokoll(werte):
    return ["Anderer Text\n"] + ["2026-12-30T10:25:22.2222222Z " + k + " " + json.dumps(v) + "\n"
                                for k, v in werte]


class Zeitspur(unittest.TestCase):
    def test_identitaeten_bis_zur_grenze_ohne_freigabe(self):
        daten = beispiel()
        daten[1][1]["marken"] = [[5, "Tap", "privater_text"]]
        bericht = z.auswerten(protokoll(daten), STAND)
        self.assertEqual(bericht["anzahl"], {"fristgerecht": 9})
        self.assertFalse(bericht["freigabe"])
        self.assertNotIn("privater_text", json.dumps(bericht))
        self.assertEqual([e["fall"] for e in bericht["messungen"]], list(z.FÄLLE))

    def test_eine_millisekunde_zu_spaet_bleibt_fehlgeschlagen(self):
        for i in range(9):
            daten = beispiel()
            daten[i*4+1][1].update(ms=600001, zuLang=True)
            ende = daten[-1][1]
            ende.update(bestanden=False)
            ende["resultate"][i].update(bestanden=False, nachmessung={"vollständigNachFrist": True})
            self.assertEqual(z.auswerten(protokoll(daten), STAND)["anzahl"],
                             {"fristgerecht": 8, "erst_nach_frist": 1})
            ende["bestanden"] = True
            with self.assertRaises(ValueError):
                z.auswerten(protokoll(daten), STAND)

    def test_abbruch_pruefstelle_und_unbekannt_getrennt(self):
        a = beispiel()
        ende = a[-1][1]
        ende["bestanden"] = False
        for i, (grund, info) in enumerate([("Zeitgrenze", {}), ("Fehler", {"zeilen": [2, 99]}),
                                          ("Fehler", {"zuordnungUnklar": True}), ("Abbruch", {})]):
            a[i*4+1][1].update(ausgang=grund, zuLang=i == 0)
            a[i*4+2][1].update(info)
            a[i*4+3][1].update(schritt="xcodebuild")
            ende["resultate"][i].update(**info, schritt="xcodebuild", bestanden=False,
                                        nachmessung={"vollständigNachFrist": False})
        b = z.auswerten(protokoll(a), STAND)
        self.assertEqual(b["anzahl"], {"fristgerecht": 5, "zeitabbruch": 1, "pruefstelle": 1,
                                       "unklar": 1, "ohne_erfolgsnachweis": 1})

    def test_keine_annahme_fehlender_oder_doppelter_marken(self):
        daten = protokoll(beispiel())
        for i in range(1, len(daten)):
            for fall in (daten[:i] + daten[i+1:], daten[:i] + daten[i:i+1] + daten[i:]):
                with self.assertRaises(ValueError):
                    z.auswerten(fall, STAND)
        daten[2] = daten[2].replace('"position": 1', '"position": 1, "position": 1')
        with self.assertRaises(ValueError):
            z.auswerten(daten, STAND)

    def test_fremde_vertauschte_und_widerspruechliche_werte(self):
        for nr, k, v in [(0, "position", True), (1, "position", 2), (1, "limit", 900000),
                         (1, "ms", 600001), (1, "ms", -1), (1, "ausgang", "Zeitgrenze"),
                         (2, "zeilen", [41]), (3, "schritt", "tests"),
                         (-1, "produkt", "a"*40), (-1, "freigabe", True), (-1, "bestanden", False)]:
            a = beispiel()
            a[nr][1][k] = v
            with self.assertRaises(ValueError):
                z.auswerten(protokoll(a), STAND)
        a = beispiel()
        f = a[-1][1]["resultate"]
        f[0], f[1] = f[1], f[0]
        with self.assertRaises(ValueError):
            z.auswerten(protokoll(a), STAND)

    def test_spur_aus_einem_anderen_lauf_oder_ohne_endbefund(self):
        for k, v in (("spur", ["privater_name"]), ("zeilen", [True]), ("startzeilen", [0]),
                     ("zuordnungUnklar", True), ("baumhinweis", "Warnung")):
            a = beispiel()
            a[2][1][k] = v
            a[-1][1]["resultate"][0][k] = v
            with self.assertRaises(ValueError):
                z.auswerten(protokoll(a), STAND)
        a = beispiel()
        for wert in (a[2][1], a[-1][1]["resultate"][0]):
            wert.pop("spur")
        with self.assertRaises((KeyError, ValueError)):
            z.auswerten(protokoll(a), STAND)

    def test_fehler_meldet_keinen_fremden_inhalt(self):
        with TemporaryDirectory() as ordner:
            p = Path(ordner, "probe")
            p.write_text("EINSTIEG-STAND-V1 privater_text\n", encoding="utf-8")
            r = subprocess.run([sys.executable, "-IB", z.__file__, p, STAND], capture_output=True)
            self.assertNotEqual(r.returncode, 0)
            self.assertEqual(r.stdout, b"")
            self.assertNotIn(b"privater_text", r.stderr)
