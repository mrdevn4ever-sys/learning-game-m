"""Kontrolliert die sekundengenauen Übungstermine in den bekannten Ansichten."""
from pathlib import Path
import unittest


ORDNER = Path(__file__).resolve().parents[4] / "produkt/App/Chnobel/Views"
STELLEN = {
    "ForscherView": 2, "LernkompassView": 4, "LernreiseView": 1, "MatheatelierView": 1,
    "MedienlaborView": 1, "PerspektivenspielView": 1, "PruefheftView": 3,
    "StationenView": 9, "Werkstattliste": 1, "WortkartenView": 4, "ZielwegeView": 1,
}
GENAU = ".formatted(date: .abbreviated, time: .standard)"


def pruefen(quellen):
    for name, anzahl in STELLEN.items():
        if quellen[name].count(GENAU) != anzahl:
            raise ValueError(name)
    kompass = quellen["LernkompassView"]
    for aufruf in ("tagesfrist(idee.frist)", "tagesfrist(frist)",
                   "aktualisieren(rückblick(b, frist: frist), ab: frist.nächsterWechsel)",
                   "aktualisieren(liste(plan, geladen: !alle.isEmpty), ab: plan.nächsterWechsel)",
                   "UIApplication.significantTimeChangeNotification"):
        if kompass.count(aufruf) != 1:
            raise ValueError(aufruf)


class Terminanzeige(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.quellen = {n: (ORDNER / (n + ".swift")).read_text(encoding="utf-8") for n in STELLEN}

    def test_quellen(self):
        self.assertEqual(sum(STELLEN.values()), 28)
        pruefen(self.quellen)

    def test_jede_stelle_einzeln_auf_minuten_zuruecksetzen(self):
        n = 0
        for name, text in self.quellen.items():
            teile = text.split(GENAU)
            for i in range(1, len(teile)):
                for alt in (".formatted()", GENAU.replace(".standard", ".shortened")):
                    ersetzt = GENAU.join(teile[:i]) + alt + GENAU.join(teile[i:])
                    with self.subTest(datei=name, stelle=i, ersatz=alt), self.assertRaises(ValueError):
                        pruefen(self.quellen | {name: ersetzt})
                    n += 1
        self.assertEqual(n, 56)

    def test_ohne_zeitwechsel_oder_mit_abgetrennter_anzeige(self):
        text = self.quellen["LernkompassView"]
        for aufruf in ("tagesfrist(idee.frist)", "tagesfrist(frist)", "frist.nächsterWechsel",
                       "plan.nächsterWechsel", "UIApplication.significantTimeChangeNotification"):
            with self.subTest(stelle=aufruf), self.assertRaises(ValueError):
                pruefen(self.quellen | {"LernkompassView": text.replace(aufruf, "nil")})


if __name__ == "__main__":
    unittest.main()
