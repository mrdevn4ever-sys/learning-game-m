"""Übung zur Trennung von Beobachtung und Vermutung, ohne Kinderdaten."""
import json
import unittest

from lernstationen import PFAD, ROOT, laden
from test_wechselhilfen import stationen


def waehlen(zeilen, aufgaben):
    index = {}
    felder = {"id", "spur", "erkannt", "idee", "hilfe", "plan", "abweg", "grund"}
    for fall in zeilen:
        if set(fall) != felder or any(not isinstance(t, str) or not t.strip() for t in fall.values()):
            raise ValueError("Felder")
        if len(set(fall.values())) != len(fall) or fall["id"] in index:
            raise ValueError("Doppelt")
        if not fall["hilfe"].endswith("?") or any(x in str(fall) for x in ("\u00df", "://", "@")):
            raise ValueError("Schreibweise")
        index[fall["id"]] = fall
    einsatz = {}
    for station in aufgaben:
        code = station["code"]
        if not code.startswith(("NMG.", "MI.")):
            continue
        stufe = station["klasse"]
        if not station.get("befund") or code in einsatz or stufe not in range(1, 7):
            raise ValueError("Station")
        bereich = ".".join(code.split(".")[:2])
        schluessel = bereich + "-" + str((1, 1, 3, 3, 5, 5)[stufe - 1])
        if schluessel not in index:
            raise ValueError("Kein Beispiel")
        fall = index[schluessel]
        if any(x in (station["befund"], station["frage"], *station["antworten"])
               for x in fall.values()):
            raise ValueError("Wiederverwendete Lösung oder Vorlage")
        einsatz[code] = schluessel
    if set(einsatz.values()) != set(index):
        raise ValueError("Unerreichbar")
    return einsatz


class Spurvergleich(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.faelle = laden(PFAD / "spurvergleich-v1.json")
        cls.aufgaben = list(stationen())

    def test_eingebettete_fassung(self):
        datei = ROOT / "produkt/Packages/Sources/TaskEngine/Forschernotiz.swift"
        text = datei.read_text(encoding="utf-8")
        self.assertEqual(text.count('let spurvergleichV1 = #"""'), 1)
        roh = text.split('let spurvergleichV1 = #"""')[1].split('"""#')[0]
        self.assertEqual(self.faelle, json.loads(roh))
        self.assertIn("from: Data(spurvergleichV1.utf8)", text)

    def test_station_und_alter(self):
        verteilung = waehlen(self.faelle, self.aufgaben)
        self.assertEqual(len(verteilung), 392)
        self.assertEqual(sum(c.startswith("NMG.") for c in verteilung), 351)
        self.assertEqual(len(set(verteilung.values())), 41)
        for feld in ("spur", "idee", "erkannt", "hilfe", "plan", "grund"):
            self.assertEqual(len({z[feld] for z in self.faelle}), 41)

    def test_fehlende_falsch_zugeordnete_und_doppelte_texte(self):
        for i, fall in enumerate(self.faelle):
            for falsch in (dict(fall, erkannt=fall["idee"]), dict(fall, plan=fall["abweg"]),
                           dict(fall, id="NMG.99-1"), dict(fall, hilfe="")):
                geaendert = self.faelle[:i] + [falsch] + self.faelle[i + 1:]
                with self.assertRaises(ValueError):
                    waehlen(geaendert, self.aufgaben)
            with self.assertRaisesRegex(ValueError, "Kein Beispiel"):
                waehlen(self.faelle[:i] + self.faelle[i + 1:], self.aufgaben)
        with self.assertRaisesRegex(ValueError, "Doppelt"):
            waehlen(self.faelle + [self.faelle[0]], self.aufgaben)
