"""Lokale Speicherproben ohne App-Daten oder Netzwerkzugriff."""

import hashlib
import json
import unittest
from base64 import standard_b64encode
from copy import deepcopy

from journal import fassungen, prüfen


def _json(wert):
    return json.dumps(wert, ensure_ascii=False, indent=2).encode("utf-8")


def _hülle(daten):
    return dict(summe=standard_b64encode(hashlib.sha256(daten).digest()).decode(),
                daten=standard_b64encode(daten).decode())


def _datei(inhalt):
    return _json(_hülle(_json(inhalt)))


def _station(name, zeit, **werte):
    kennung = dict(kanton="Bern", code="MA.1.A.1.a", nummer=1)
    return {"zeit": zeit, "aktion": {"stationV1": {"_0": kennung, "_1": {name: werte}}}}


class JournalTest(unittest.TestCase):
    def setUp(self):
        self.schritte = [
            {"aktion": {"profil": {"_0": "Bern", "_1": 1}}, "zeit": 100},
            _station("öffnen", 101), _station("zurFrageV2", 102), _station("zurück", 103),
            _station("zurFrageV3", 104), _station("zurück", 105), _station("zurFrage", 106),
            _station("zurück", 107), _station("zurFrageV2", 108),
            _station("auswahlV2", 109, vertauscht=False),
        ]
        self.inhalt = dict(version="lernreise-v1", schritte=self.schritte, profil="hase")

    def test_alle_profile_und_tatsächliche_aufrufe(self):
        for profil in ("original", "hase", "vogel"):
            with self.subTest(profil=profil):
                daten = prüfen(_datei({**self.inhalt, "profil": profil}), profil)
                self.assertEqual(daten, self.schritte)
                self.assertEqual(fassungen(daten), ["zurFrageV2", "zurFrageV3", "zurFrage", "zurFrageV2"])

    def test_formatierung_und_originalbytes(self):
        kompakt = json.dumps(self.inhalt, ensure_ascii=True, sort_keys=True,
                             separators=(",", ":")).encode("ascii")
        eingerückt = _json(self.inhalt)
        self.assertNotEqual(kompakt, eingerückt)
        for daten in (kompakt, eingerückt):
            roh = _json(_hülle(daten)).replace(b"/", b"\\/")
            self.assertEqual(prüfen(roh, "hase"), self.schritte)
        falsch = dict(_hülle(kompakt), summe=_hülle(eingerückt)["summe"])
        with self.assertRaises(ValueError):
            prüfen(_json(falsch), "hase")

    def test_fremde_aktionen_und_eigene_karte(self):
        andere = [
            {"aktion": {"wählen": {"_0": 2}}, "zeit": 0, "karte": "testkarte"},
            {"aktion": {"weiter": {}}, "zeit": 11},
            {"aktion": {"neuerWegV9": {"_1": {"zurFrageV9": {}}}}, "zeit": 253402300799},
        ]
        self.assertEqual(prüfen(_datei(dict(self.inhalt, schritte=andere)), "hase"), andere)
        self.assertEqual(fassungen(andere), [])

    def test_profil_und_version(self):
        for im_buch, gesucht in (("hase", "vogel"), ("Hase", "Hase"), ("", ""), ("wolf", "wolf")):
            with self.subTest(profil=im_buch, gesucht=gesucht), self.assertRaises(ValueError):
                prüfen(_datei(dict(self.inhalt, profil=im_buch)), gesucht)
        for version in ("lernreise-v2", "lernreise", 1, None):
            with self.subTest(version=version), self.assertRaises(ValueError):
                prüfen(_datei(dict(self.inhalt, version=version)), "hase")

    def test_abschnitt_und_ungültige_kodierung(self):
        inhalt = _json(self.inhalt)
        roh = _datei(self.inhalt)
        for fehler in (roh[:-1], roh[:20], b"", b"null", b"\xff", roh + b"{}",
                       _json(_hülle(inhalt[:-1])), _json(_hülle(b"\xff")), _json(_hülle(b"[]"))):
            with self.subTest(länge=len(fehler)), self.assertRaises(ValueError):
                prüfen(fehler, "hase")
        hülle = _hülle(inhalt)
        for feld, wert in (("summe", hülle["summe"].rstrip("=")),
                           ("summe", hashlib.sha256(inhalt).hexdigest()),
                           ("summe", 23), ("daten", None), ("daten", "xyz"),
                           ("daten", hülle["daten"] + "\n"), ("daten", "%!" + hülle["daten"])):
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                prüfen(_json({**hülle, feld: wert}), "hase")

    def test_schlüssel_fehlen_oder_kommen_hinzu(self):
        for objekt, kodieren in ((_hülle(_json(self.inhalt)), _json), (self.inhalt, _datei)):
            for feld in [*objekt, "fremd"]:
                falsch = objekt.copy()
                if feld in objekt:
                    del falsch[feld]
                else:
                    falsch[feld] = False
                with self.subTest(feld=feld), self.assertRaises(ValueError):
                    prüfen(kodieren(falsch), "hase")
        for schritte in (None, {}, [], [None], [False], ["zurFrage"]):
            with self.subTest(schritte=schritte), self.assertRaises(ValueError):
                prüfen(_datei(dict(self.inhalt, schritte=schritte)), "hase")

    def test_doppelte_felder_trotz_stimmender_summe(self):
        roh = _datei(self.inhalt)
        with self.assertRaises(ValueError):
            prüfen(b'{"summe":"falsch",' + roh[1:], "hase")
        daten = _json(self.inhalt)
        for name in ("profil", "aktion", "zeit", "stationV1", "_1", "code", "zurFrageV2"):
            feld = f'"{name}":'.encode()
            fehler = daten.replace(feld, feld + b"null," + feld, 1)
            self.assertNotEqual(fehler, daten)
            with self.subTest(feld=name), self.assertRaises(ValueError):
                prüfen(_json(_hülle(fehler)), "hase")
        with self.assertRaises(ValueError):
            prüfen(_json(_hülle(b'{"profi\\u006c":"hase",' + daten[1:])), "hase")

    def test_stationsfassung_und_form_der_ereignisse(self):
        s = _station("zurFrageV2", 123)
        werte = s["aktion"]["stationV1"]
        falsch = [
            _station("zurFrageV4", 123), _station("zurFrageV1", 123), _station("zurFrage", 123, _0=0),
            dict(s, zeit=False), dict(s, zeit=-1), dict(s, zeit=253402300800), dict(s, karte=1),
            dict(s, fremd=True), dict(s, aktion={"stationV3": werte}), dict(s, aktion={}),
            dict(s, aktion={"stationV1": werte, "weiter": {}}), {"aktion": s["aktion"]},
        ]
        for änderung in ({"_1": None}, {"_1": {}}, {"_1": {"zurFrage": {}, "zurFrageV3": {}}},
                         {"_1": {"zurFrageV2": None}}, {"_2": {}}, {"_0": {"code": "D.1.A.1.a"}}):
            falsch.append(dict(s, aktion={"stationV1": {**werte, **änderung}}))
        for feld, wert in (("nummer", True), ("nummer", 0), ("code", ""), ("kanton", "BE")):
            kopie = deepcopy(s)
            kopie["aktion"]["stationV1"]["_0"][feld] = wert
            falsch.append(kopie)
        for nr, fehler in enumerate(falsch):
            schritte = [s, fehler]
            with self.subTest(fall=nr, weg="direkt"), self.assertRaises(ValueError):
                fassungen(schritte)
            with self.subTest(fall=nr, weg="Datei"), self.assertRaises(ValueError):
                prüfen(_datei(dict(self.inhalt, schritte=schritte)), "hase")


if __name__ == "__main__":
    unittest.main()
