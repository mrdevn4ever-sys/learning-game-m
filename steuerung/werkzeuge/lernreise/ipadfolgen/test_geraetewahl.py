"""Synthetische Inventare. Kein Xcode, kein Gerätezugriff und kein echtes Profil."""
import json
from pathlib import Path
import subprocess
import sys
import unittest

import geraetewahl as wahl


SYSTEM = "com.apple.CoreSimulator.SimRuntime.iOS-"
TYP = "com.apple.CoreSimulator.SimDeviceType."
A = "11111111-2222-4333-8444-5555555555AB"
B = "99999999-2222-4333-8444-5555555555CD"
C = "EEEEEEEE-2222-4333-8444-5555555555EF"
AIR = "iPad-Air-11-inch-M3"
PRO = "iPad-Pro-13-inch-M4-16GB"


def gerät(modell=AIR, kennung=A, verfügbar=True):
    return {"deviceTypeIdentifier": TYP + modell, "udid": kennung, "isAvailable": verfügbar,
            "name": "Privat\n::warning::Fremdtext", "dataPath": "/Privat"}


def inventar(*geräte):
    return {"devices": {SYSTEM + "26-2": list(geräte)}}


def ausführen(text):
    return subprocess.run(
        [sys.executable, "-I", "-B", str(Path(__file__).with_name("geraetewahl.py"))],
        input=text, capture_output=True, text=True, check=False, timeout=10,
    )


class Gerätewahl(unittest.TestCase):
    def test_neueste_numerische_version_vor_modell(self):
        daten = {"devices": {SYSTEM + "26-9": [gerät()], SYSTEM + "26-10": [gerät(PRO, B)],
                              SYSTEM + "27": [gerät("iPhone-17", C)]}}
        self.assertEqual(wahl.wählen(daten), (B, "iOS-26-10", PRO))

    def test_patchversion(self):
        daten = {"devices": {SYSTEM + "18-2-1": [gerät()], SYSTEM + "18-2-10": [gerät(PRO, B)]}}
        self.assertEqual(wahl.wählen(daten), (B, "iOS-18-2-10", PRO))

    def test_gleiche_laufzeit_immer_gleiches_modell(self):
        for a, b in ((A, B), (B, A)):
            for reihenfolge in ([gerät(AIR, a), gerät(PRO, b)], [gerät(PRO, b), gerät(AIR, a)]):
                self.assertEqual(wahl.wählen(inventar(*reihenfolge)), (a, "iOS-26-2", AIR))

    def test_zwei_instanzkennungen_des_selben_modells(self):
        self.assertEqual(wahl.wählen(inventar(gerät(AIR, B), gerät(AIR, A.lower())))[0], A)

    def test_mindestversion_und_ältere_modellformate(self):
        for typ in ("iPad--10th-generation-", "iPad-Pro--12-9-inch---6th-generation--8GB",
                    "iPad-mini-A17-Pro", "iPad-A16", "iPad-Air-13-inch-M2", "iPad-Pro-11-inch-M5-12GB"):
            with self.subTest(typ=typ):
                daten = {"devices": {SYSTEM + "18-0": [gerät(typ)]}}
                self.assertEqual(wahl.wählen(daten), (A, "iOS-18-0", typ))

    def test_keine_geeigneten_geräte(self):
        for daten in ({"devices": {}}, inventar(), inventar(gerät(verfügbar=False)),
                      inventar(gerät("iPhone-16")), {"devices": {SYSTEM + "17-9": [gerät()]}}):
            with self.assertRaises(ValueError):
                wahl.wählen(daten)

    def test_unverfügbare_neuere_laufzeit_wird_nicht_gewählt(self):
        daten = {"devices": {SYSTEM + "26-0": [gerät(AIR, A, False)], SYSTEM + "18-0": [gerät(PRO, B)]}}
        self.assertEqual(wahl.wählen(daten), (B, "iOS-18-0", PRO))

    def test_echte_verfügbarkeitsangabe(self):
        for wert in ("false", 1, 0, None, []):
            with self.assertRaises(ValueError):
                wahl.wählen(inventar(gerät(verfügbar=wert)))

    def test_fremde_laufzeiten(self):
        for runtime in ("fremd.iOS-26-2", SYSTEM + "26-2\n", SYSTEM + "26-2-beta",
                        SYSTEM + "026-2", SYSTEM + "２６-2", SYSTEM.replace("iOS-", "tvOS-") + "26-2"):
            with self.assertRaises(ValueError):
                wahl.wählen({"devices": {runtime: [gerät()]}})

    def test_modellkennung_statt_anzeigename(self):
        for typ in ("Fremd.iPad-Air-11-inch-M3", "iPad-Text", AIR + ".privat", AIR + "\n", AIR + "\x00",
                    "iPad-Ａ16", AIR + "\nIPAD_ID=" + B):
            with self.assertRaises(ValueError):
                wahl.wählen(inventar(gerät(typ)))

    def test_kennung_darf_keine_weitere_umgebungsvariable_setzen(self):
        for wert in (None, "00000000-0000-0000-0000-000000000000", A.replace("-", ""), A + "\n",
                     A + "\nIPAD_ID=" + B, A + " ", "$A", A[:-1] + "Z"):
            with self.assertRaises(ValueError):
                wahl.wählen(inventar(gerät(kennung=wert)))

    def test_doppelte_kennung_auch_bei_anderer_plattform(self):
        for daten in (inventar(gerät(), gerät(PRO, A.lower())),
                      {"devices": {SYSTEM + "26-0": [gerät()], SYSTEM + "18-0": [gerät(PRO)]}},
                      inventar(gerät(), gerät("iPhone-17"))):
            with self.assertRaises(ValueError):
                wahl.wählen(daten)

    def test_unvollständiges_inventar(self):
        for daten in ({}, [], {"devices": 0}, {"devices": {SYSTEM + "26": None}},
                      inventar(None), inventar({}), inventar({"isAvailable": True, "udid": A})):
            with self.assertRaises(ValueError):
                wahl.wählen(daten)

    def test_nur_feste_formate_in_beiden_ausgaben(self):
        r = ausführen(json.dumps(inventar(gerät())))
        self.assertEqual(r.returncode, 0)
        self.assertEqual(r.stdout, A + "\n")
        self.assertEqual(r.stderr, "IPADMODELL-V1 iOS-26-2 " + AIR + "\n")

    def test_keine_fremdtexte_oder_kennung_im_fehlerfall(self):
        gültig = json.dumps(inventar(gerät()))
        for text in ("Privat", "{}", gültig.replace('{"devices":', '{"devices": {}, "devices":'),
                     gültig.replace('"isAvailable": true', '"isAvailable": false, "isAvailable": true'),
                     gültig.replace(AIR, "iPad-Privat")):
            r = ausführen(text)
            self.assertEqual(r.returncode, 1)
            self.assertEqual(r.stdout, "")
            self.assertEqual(r.stderr, "Keine eindeutige Auswahl eines verfügbaren iPads ab iOS 18 möglich.\n")


if __name__ == "__main__":
    unittest.main()
