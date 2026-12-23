"""Gegenproben im Speicher und echter Lauf gegen die feste historische Entwicklungsfassung."""
import json
from pathlib import Path
import subprocess
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pruefen as p


class Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.d = json.loads(subprocess.check_output([sys.executable, "-I", "-B", p.__file__, p.STAND]))
        cls.alt = cls.d["statisch"]["historischeIDs"]
        cls.register = dict(expected=102, idsSha256=p.ALTE_IDS)

    def test_sechs_wurzeln_gesamtdelta(self):
        self.assertEqual((self.d["historischeDeltas"], self.d["abweichendePfade"],
                          self.d["davonProdukt"], self.d["seitVorher"]), (10, 66, 46, 0))
        self.assertEqual(len(self.d["wurzeln"]), 6)
        self.assertEqual([i["pfad"] for i in self.d["wurzeln"] if i["abweichend"]],
                         ["produkt/App", "produkt/Packages"])
        self.assertEqual(len(self.d["differenzen"]), 66)

    def test_keine_freigabe(self):
        self.assertIs(self.d["integrationBlocked"], True)
        for key in ("authenticated", "candidateApproved", "mergeAuthorized",
                    "releaseAuthorized", "uploadAuthorized"):
            self.assertIs(self.d[key], False)
        self.assertEqual(self.d["phase0CI"], "NOT_RUN")
        self.assertEqual(self.d["native"], "NOT_RUN")

    def test_echte_ausfuehrung_und_register(self):
        s = self.d["statisch"]
        self.assertEqual(p.id_digest(self.alt), p.ALTE_IDS)
        self.assertEqual((len(self.alt), len(s["zusatzIDs"]), s["ausgeführt"], s["erfolgreich"],
                          s["übersprungen"]), (102, 2, 104, 104, 0))

    def test_fremder_test_trotz_gleicher_anzahl(self):
        with self.assertRaisesRegex(ValueError, "historische"):
            p.statische_ids(["fremd"] + self.alt[1:] + p.ZUSATZ, self.register)

    def test_fehlende_oder_doppelte_neue_identitaet(self):
        for zusatz in ([], p.ZUSATZ[:1], [p.ZUSATZ[0]] * 2):
            with self.subTest(zusatz=zusatz), self.assertRaises(ValueError):
                p.statische_ids(self.alt + zusatz, self.register)

    def test_uebersprungener_fall(self):
        result = p.Ergebnis()
        result.testsRun = 1
        result.gestartet = result.erfolgreich = ["test"]
        result.skipped.append(("test", "skip"))
        with self.assertRaises(ValueError):
            p.vollstaendig(result, ["test"])

    def test_geaenderte_grundlagen(self):
        for pfad in (p.REG, p.REV, p.ICON, "produkt/vertraege/README.md", ".github/workflows/pruefung.yml",
                     "produkt/Packages/Tests/Phase0Fixtures/cases.json", "steuerung/gedaechtnis/beleg"):
            stand = {pfad: ("100644", "alt")}
            with self.subTest(pfad=pfad), self.assertRaises(ValueError):
                p.schutz(stand, stand, {pfad: ("100644", "neu")})

    def test_entfernte_datei_und_moduswechsel(self):
        stand = {"produkt/App/a.swift": ("100644", "alt")}
        for d in ({}, {"produkt/App/a.swift": ("100755", "alt")}):
            with self.assertRaises(ValueError):
                p.schutz(stand, stand, d)

    def test_fremde_quelle(self):
        for sha in ("HEAD", p.STAND[:7], p.STAND.upper(), p.STAND + ":produkt"):
            with self.assertRaises(ValueError):
                p.dateien(sha)

    def test_rueckkehr_zur_basis_bleibt_sichtbar(self):
        basis = {"produkt/App/a.swift": ("100644", "alt")}
        stand = {"produkt/App/a.swift": ("100644", "neu")}
        self.assertEqual(p.schutz(basis, stand, basis), set(basis))


if __name__ == "__main__":
    unittest.main()
