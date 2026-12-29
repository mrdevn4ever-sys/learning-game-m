"""Fehler in gespeicherten Ereignissen und Berichten gezielt einschleusen."""
from copy import deepcopy
import unittest

from matrix import (TIPP, erwartete_schritte, prüfen_schritte,
                    rückmeldungen)


FALL = dict(nr=4, klasse=1, fassung=2, kanton="BE", profil="original", code="BG.1.A.1.a", pause=True)
HEFT = dict(antworten=["rot", "blau"], richtig=0, impuls="Tipp", schritt="Schritt",
            grund="Grund", frage="Welche Farbe?\nSchau hin.")
ALT = dict(HEFT, frage="Welche Farbe war es?", grund="Vorher", impuls="Alte Hilfe")


def zug(name, wert=None, nummer=1):
    id_ = {"code": "BG.1.A.1.a", "kanton": "Bern", "nummer": nummer}
    station = {"_0": id_, "_1": {name: wert if wert is not None else {}}}
    return {"zeit": 1000 * nummer + 4, "aktion": {"stationV1": station}}


def beleg(heft, nummer, passt):
    text = "Gewählt wurde «blau». " if nummer == 1 else ""
    text += "Hier passt «rot». " + heft["grund"] + " Auch möglich · hellrot"
    if not passt:
        text += " " + TIPP
    art = "Gewählte Antwort" if nummer == 1 else "Eingegebener Wortlaut"
    urteil = art + (" passt." if passt else " weicht ab.")
    bericht = "\n".join([f"Bern · 1. Klasse · BG.1.A.1.a · Farbe · Versuch {nummer}",
                         heft["frage"], urteil, text, "Geöffnete Hilfen zum Auftrag · 0 von 3.",
                         "Grenze", "Aufgabe"])
    hilfen = {k: "" if passt else heft[k] for k in ("impuls", "schritt", "grund")}
    return dict(frage=heft["frage"], bericht=bericht, erklärung=text, passt=passt, **hilfen)


class MatrixTest(unittest.TestCase):
    def setUp(self):
        self.alt = {"vorher": beleg(ALT, 1, False)}
        self.neu = dict(deepcopy(self.alt), zusätzlich=beleg(HEFT, 2, True), gegenprobe=beleg(HEFT, 2, False))
        self.offen = [{"zeit": 1004, "aktion": {"profil": {"_0": "Bern", "_1": 1}}},
                      zug("öffnen"), zug("werk", {"_0": {"auslassen": {}}}), zug("zurFrageV2"), zug("zurück")]
        self.fertig = self.offen + [
            zug("zurFrageV3"), zug("auswahlV2", {"vertauscht": True}),
            zug("abgeben", {"_0": {"wahl": {"_0": 0}}}),
            zug("öffnen", nummer=2), zug("werk", {"_0": {"auslassen": {}}}, 2),
            zug("zurFrageV3", nummer=2), zug("abgeben", {"_0": {"wort": {"_0": 0}}}, 2)
        ]

    def test_beide_zustände_und_berichte(self):
        prüfen_schritte(FALL, ALT, self.offen, False)
        prüfen_schritte(FALL, HEFT, self.fertig, True)
        rückmeldungen(FALL, ALT, HEFT, self.alt, self.neu)

    def test_keine_fehlenden_oder_doppelten_schritte(self):
        for i, schritt in enumerate(self.fertig):
            for zusatz in [[], [schritt] * 2]:
                with self.subTest(i=i, anzahl=len(zusatz)), self.assertRaises(ValueError):
                    prüfen_schritte(FALL, HEFT, self.fertig[:i] + zusatz + self.fertig[i+1:], True)

    def test_daten_jeder_aktion(self):
        for i, falsch in [(0, {"zeit": 1004, "aktion": {"profil": {"_0": "Bern", "_1": True}}}),
                          (1, dict(zug("öffnen"), zeit=1005)), (2, zug("musik", {"_0": {"auslassen": {}}})),
                          (3, zug("zurFrage")), (4, zug("zurück", {"_0": None})),
                          (5, zug("zurFrageV2")), (6, zug("auswahlV2", {"vertauscht": 1})),
                          (7, zug("abgeben", {"_0": {"wahl": {"_0": 99}}})), (8, zug("öffnen")),
                          (11, zug("abgeben", {"_0": {"wahl": {"_0": 0}}}, 2))]:
            with self.subTest(i=i), self.assertRaises(ValueError):
                liste = self.fertig.copy()
                liste[i] = falsch
                prüfen_schritte(FALL, HEFT, liste, True)

    def test_frühere_wahl_und_zahl_im_zweiten_versuch(self):
        fall = dict(FALL, fassung=1, pause=False, kanton="LU", code="MA.1.A.1.a")
        heft = dict(HEFT, antworten=["1\u2009200", "2,5"])
        züge = list(erwartete_schritte(fall, heft, True))
        self.assertEqual([z["aktion"]["stationV1"]["_1"] for z in züge], [
            {"öffnen": {}}, {"zurFrage": {}}, {"auswahl": {}}, {"abgeben": {"_0": {"wahl": {"_0": 1}}}},
            {"öffnen": {}}, {"zurFrageV3": {}}, {"abgeben": {"_0": {"zahl": {"_0": "passend"}}}}])

    def test_alte_und_neue_antworten(self):
        for key in self.neu:
            for feld in self.neu[key]:
                with self.subTest(beleg=key, feld=feld), self.assertRaises(ValueError):
                    neu = deepcopy(self.neu)
                    neu[key][feld] = 1 if feld == "passt" else "falsch"
                    rückmeldungen(FALL, ALT, HEFT, self.alt, neu)

    def test_kopf_urteil_erklärung_hilfen(self):
        for fehler in ["Bern", "1. Klasse", FALL["code"], "Versuch 2", "Schau hin.", " weicht ab.",
                       "Hier passt", "0 von 3."]:
            with self.subTest(fehler=fehler), self.assertRaises(ValueError):
                neu = deepcopy(self.neu)
                b = neu["gegenprobe"]
                b["bericht"] = b["bericht"].replace(fehler, "falsch")
                rückmeldungen(FALL, ALT, HEFT, self.alt, neu)

    def test_geschönte_erklärung_auch_im_bericht(self):
        for falsch in ["", "erneut", " Auch möglich · blau", " Auch möglich · hellrot\nZusatz"]:
            with self.subTest(falsch=falsch), self.assertRaises(ValueError):
                neu = deepcopy(self.neu)
                for feld in ("bericht", "erklärung"):
                    b = neu["zusätzlich"]
                    b[feld] = b[feld].replace(" Auch möglich · hellrot", falsch)
                rückmeldungen(FALL, ALT, HEFT, self.alt, neu)


if __name__ == "__main__":
    unittest.main()
