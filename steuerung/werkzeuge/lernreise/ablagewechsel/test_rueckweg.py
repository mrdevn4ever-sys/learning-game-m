"""Kleine, selbst erzeugte Journalpaare für die Rückwärtsprobe."""

import base64
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import tempfile
import unittest

from rueckweg import abgleich


def _summe(daten):
    return base64.standard_b64encode(hashlib.sha256(daten).digest()).decode("ascii")


def _kodieren(profil, züge):
    innen = json.dumps(dict(version="lernreise-v1", profil=profil, schritte=züge),
                       ensure_ascii=False, indent=2).encode()
    return json.dumps(dict(summe=_summe(innen), daten=base64.standard_b64encode(innen).decode())).encode()


def _station(nr, name, **werte):
    id_ = dict(kanton="Bern", code="D.1.A.1.a", nummer=1)
    return {"aktion": {"stationV1": {"_0": id_, "_1": {name: werte}}}, "zeit": 1000 + nr}


def _beleg(v2):
    frage = "Wo ist der Ball?\nSieh genau hin." if v2 else "Wo liegt er?"
    grund = "Der Ball liegt im Korb." if v2 else "Im Korb ist der Ball."
    tipp = ("Zeige in der Frage, woran du die passende Antwort erkennst." if v2 else
            "Erkläre, was an der anderen Antwort nicht zur Frage passt. Vergleiche mit dem Beispiel.")
    text = f"Gewählt wurde «Im Haus.». Hier passt «Im Korb.». {grund} {tipp}"
    bericht = "\n".join(("Bern · 1. Klasse · D.1.A.1.a · Der Ball · Versuch 1", frage,
                         "Gewählte Antwort weicht ab.", text, "Geöffnete Hilfen zum Auftrag · 0 von 3.",
                         "Grenze der Aussage.", "Noch keine zweite Aufgabe."))
    return dict(frage=frage, grund=grund, impuls="Was siehst du?", schritt="Suche den Ball.",
                erklärung=text, bericht=bericht, passt=False)


class RückwegTest(unittest.TestCase):
    def setUp(self):
        ordner = tempfile.TemporaryDirectory()
        self.addCleanup(ordner.cleanup)
        self.ziel = Path(ordner.name)
        self.plan, self.alt, self.neu = [], [], []
        self.dateien = {}
        heft = {k: _beleg(True)[k] for k in ("frage", "impuls", "schritt", "grund")}
        heft.update(richtig=1, antworten=["Im Haus.", "Im Korb."])
        for nr, profil in enumerate(("original", "hase", "vogel", "original"), 1):
            v2, pause = nr > 2, nr in (2, 4)
            fall = dict(nr=nr, code="D.1.A.1.a", klasse=1, kanton="BE", profil=profil,
                        fassung=2 if v2 else 1, pause=pause)
            self.plan.append((fall, heft, dict(heft, frage="Die heutige Fassung.")))
            frage = _station(nr, "zurFrageV2" if v2 else "zurFrage")
            start = [{"zeit": 1000 + nr, "aktion": {"profil": {"_0": "Bern", "_1": 1}}},
                     _station(nr, "öffnen"), frage]
            wahl = [_station(nr, "auswahlV2", vertauscht=True) if v2 else _station(nr, "auswahl"),
                    _station(nr, "abgeben", _0={"wahl": {"_0": 1 if v2 else 0}})]
            alt = start + ([_station(nr, "zurück")] if pause else wahl)
            self.alt.append(self._speichern("original", nr, profil, alt))
            if pause:
                self.neu.append(self._speichern("erneut", nr, profil, alt + [frage] + wahl))
        self._schreiben()

    def _speichern(self, reihe, nr, profil, züge):
        pfad = self.ziel / reihe / str(nr) / "Lernreise" / (profil + ".json")
        pfad.parent.mkdir(parents=True, exist_ok=True)
        roh = _kodieren(profil, züge)
        pfad.write_bytes(roh)
        self.dateien[reihe, nr] = (pfad, züge)
        return dict(nr=nr, eingang=_summe(roh), ausgang=_summe(roh), vorher=_beleg(nr > 2))

    def _schreiben(self):
        for name, daten in (("alt", self.alt), ("erneut", self.neu)):
            (self.ziel / (name + ".jsonl")).write_text(
                "".join(json.dumps(d, ensure_ascii=False) + "\n" for d in daten), encoding="utf-8")

    def test_beide_fassungen_und_nur_pausierte_fälle(self):
        ergebnis = abgleich(self.ziel, self.plan)
        self.assertEqual(ergebnis["fälle"], 2)
        self.assertEqual(ergebnis["fassungen"], {"zurFrage": 1, "zurFrageV2": 1})
        self.assertEqual(ergebnis["profile"], {"hase": 1, "original": 1})
        self.assertNotEqual(ergebnis["pausiert"], ergebnis["erneut"])

    def test_abweichende_ereignisse_auch_mit_stimmenden_summen(self):
        pfad, gültig = self.dateien["erneut", 4]
        for index, ersatz in (
            (1, _station(4, "hilfe", _0=1)), (2, _station(4, "zurFrage")), (4, _station(4, "zurFrageV3")),
            (4, _station(4, "zurFrage")), (4, _station(5, "zurFrageV2")),
            (5, _station(4, "auswahlV2", vertauscht=False)), (5, _station(4, "auswahl")),
            (6, _station(4, "abgeben", _0={"wahl": {"_0": 0}})),
            (6, _station(4, "abgeben", _0={"wahl": {"_0": True}})),
        ):
            fehler = deepcopy(gültig)
            fehler[index] = ersatz
            self.neu[1] = self._speichern("erneut", 4, pfad.stem, fehler)
            self._schreiben()
            with self.subTest(index=index, zug=ersatz), self.assertRaisesRegex(ValueError, "Ereignisfolge"):
                abgleich(self.ziel, self.plan)

    def test_alte_und_erneute_hashwerte(self):
        for reihe, eintrag in (("alt", self.alt[1]), ("erneut", self.neu[0])):
            for feld in ("eingang", "ausgang"):
                wert = eintrag[feld]
                eintrag[feld] = _summe(b"andere Daten")
                self._schreiben()
                with self.subTest(reihe=reihe, feld=feld), self.assertRaisesRegex(ValueError, "Dateiprüfsumme"):
                    abgleich(self.ziel, self.plan)
                eintrag[feld] = wert

    def test_geänderter_beleg_oder_gleichzeitig_falsche_referenz(self):
        self.neu[0]["vorher"]["schritt"] = "Etwas anderes."
        self._schreiben()
        with self.assertRaisesRegex(ValueError, "Geänderter Beleg"):
            abgleich(self.ziel, self.plan)
        self.neu[0]["vorher"] = _beleg(False)
        for d in (self.alt[-1], self.neu[-1]):
            d["vorher"]["impuls"] = "Kann das stimmen?"
        self._schreiben()
        with self.assertRaisesRegex(ValueError, "impuls"):
            abgleich(self.ziel, self.plan)

    def test_anzahl_reihenfolge_und_schlüssel(self):
        richtig = self.neu
        for falsch in (richtig[:1], richtig[::-1], richtig + [None], [richtig[0], richtig[0]],
                       [dict(richtig[0], nr=2.0), richtig[1]], [dict(richtig[0], mehr=True), richtig[1]]):
            self.neu = falsch
            self._schreiben()
            with self.subTest(länge=len(falsch)), self.assertRaises(ValueError):
                abgleich(self.ziel, self.plan)
        self.neu = richtig
        self._schreiben()
        pfad = self.ziel / "erneut.jsonl"
        pfad.write_text(pfad.read_text(encoding="utf-8").replace('"nr": 2', '"nr": 2, "nr": 2'),
                        encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "Doppeltes Feld"):
            abgleich(self.ziel, self.plan)

    def test_unerwartete_kopie(self):
        (self.ziel / "erneut" / "unerwartet.json").write_text("{}", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "Bestand"):
            abgleich(self.ziel, self.plan)


if __name__ == "__main__":
    unittest.main()
