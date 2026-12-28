"""Offene Gegenproben ohne Git-Schreibzugriff und ohne Swift-Ausführung."""
from copy import deepcopy
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import erhaltung as e


class ErhaltungTests(unittest.TestCase):
    def setUp(self):
        self.blob = e.git_id("blob", b"Beispiel\n")
        self.dateien = {"abc.txt": ("100644", self.blob), "abc/a": ("100644", self.blob),
                        "abc/b": ("100755", self.blob), "abc0": ("100644", self.blob)}
        self.baum = e.baeume(self.dateien)
        self.export = {"sha": self.baum[""], "truncated": False,
                       "tree": [dict(path=p, mode=m, type="blob", sha=s) for p, (m, s) in self.dateien.items()]
                       + [dict(path="abc", mode="040000", type="tree", sha=self.baum["abc"])]}

    def test_git_reihenfolge_und_modus(self):
        roh = bytes.fromhex(self.blob)
        innen = e.git_id("tree", b"100644 a\0" + roh + b"100755 b\0" + roh)
        oben = e.git_id("tree", b"100644 abc.txt\0" + roh + b"40000 abc\0" + bytes.fromhex(innen) + b"100644 abc0\0" + roh)
        self.assertEqual(self.baum, {"abc": innen, "": oben})
        self.export["tree"].reverse()
        self.assertEqual(e.lese_export(self.export), (self.dateien, self.baum))

    def test_fremder_baum_und_geaenderte_blaetter(self):
        for i, row in enumerate(self.export["tree"]):
            for key, wert in [("sha", "a" * 40), ("mode", "100755" if row["mode"] == "100644" else "100644"),
                              ("path", "fremd"), ("type", "commit")]:
                with self.subTest(pfad=row["path"], feld=key), self.assertRaises(ValueError):
                    neu = deepcopy(self.export)
                    neu["tree"][i][key] = wert
                    e.lese_export(neu)

    def test_halbe_und_doppelte_exporte(self):
        for feld, wert in [("truncated", True), ("truncated", 0), ("sha", "a" * 40),
                           ("tree", self.export["tree"][:-1]), ("tree", self.export["tree"][1:]),
                           ("tree", self.export["tree"] * 2)]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                e.lese_export(self.export | {feld: wert})
        with self.assertRaises(ValueError):
            json.loads('{"tree": [], "tree": []}', object_pairs_hook=e.eindeutig)

    def test_keine_aliasse_oder_umleitungen(self):
        for pfad in ["../fremd", "abc//a", "abc/../a", "/abc", ".Git/config", "abc\\d", "abc:stream",
                     "ABC/a", "ABC/c", "abc", "abc.txt/f", "abc./text", "abc /text", "abc/\x00"]:
            with self.subTest(pfad=pfad), self.assertRaises(ValueError):
                e.baeume(self.dateien | {pfad: ("100644", self.blob)})
        for modus in ["120000", "160000", "040000"]:
            with self.assertRaises(ValueError):
                e.baeume({"a": (modus, self.blob)})

    def test_rohbytes_der_drei_werkzeuge(self):
        werkzeuge = {k: (e.v.ROOT / k).read_bytes() for k in e.release.WERKZEUGE}
        neu = {k: ("100644", e.git_id("blob", w)) for k, w in werkzeuge.items()}
        self.assertEqual(e.schutz({}, {}, neu, werkzeuge), sorted(neu))
        for k in werkzeuge:
            with self.subTest(pfad=k), self.assertRaises(ValueError):
                e.schutz({}, {}, neu, werkzeuge | {k: werkzeuge[k] + b" "})
        for pfad in ["produkt/werkzeuge/ci/test.py", "docs/adr/fremd", "produkt/App/Tools/fremd.py",
                     "produkt/Packages/Tests/Phase0Fixtures/neu", ".github/workflows/anders.yml"]:
            with self.subTest(pfad=pfad), self.assertRaises(ValueError):
                e.schutz({}, {}, neu | {pfad: ("100644", self.blob)}, werkzeuge)
        with self.assertRaises(ValueError):
            e.schutz({"docs/alt.md": ("100644", self.blob)}, {}, neu, werkzeuge)

    def test_keine_verkuerzte_kennung(self):
        for wert in ("HEAD", "a" * 39, "A" * 40, "0" * 40 + "\n", "0" * 41, None):
            with self.assertRaises(ValueError):
                e.kennung(wert)

    def test_swift_grammatik_ohne_ausfuehrung(self):
        def pruefung(zeile):
            return e.v.inventory(e.Lesebaum({
                "produkt/Packages/Tests/ModulTests/Fall.swift": zeile,
                "produkt/App/ChnobelTests/Beispiel.swift": b"@Test func speichern() {}",
                "produkt/App/ChnobelUITests/Bild.swift": b"class Bild: XCTestCase { func testBild() {} }"
            }))
        test = b"@Test func offen() {}"
        vorher = pruefung(test)
        self.assertEqual(vorher["packages"]["definitions"][0]["id"], "ModulTests.offen")
        self.assertEqual(vorher["ui"]["definitions"][0]["framework"], "xctest")
        for zeile in [test * 2, b"struct A {}", b"@Test func ("]:
            with self.assertRaises(ValueError):
                pruefung(zeile)

    def test_alle_frueheren_testdefinitionen_bleiben_gebunden(self):
        def eintrag(name):
            modul, suite, funktion = name.split(".")
            return dict(id=name, module=modul, suite=suite, name=funktion, file="Beispiel.swift",
                        framework="swift-testing", testId=suite + "." + funktion, definitionSha256="0" * 64)
        basis = {"packages": {"expected": 4, "definitions":
                 [eintrag(i) for i in sorted(e.v.VORHER)] + [eintrag("A.B.C")]}}
        for lane in ("ui", "swiftdata"):
            basis[lane] = {"expected": 1, "definitions": [eintrag(lane + ".B.C")]}
        heft = deepcopy(basis)
        for row in heft["packages"]["definitions"][:3]:
            row["definitionSha256"] = "1" * 64
        neu = deepcopy(heft)
        neu["packages"]["definitions"].append(eintrag("A.B.D"))
        neu["packages"]["expected"] += 1
        aktuell = e.definitionserhalt(basis, heft, neu, e.v.digest(neu))
        self.assertEqual(aktuell["zusätzlichZumHeft"], ["A.B.D"])
        with self.assertRaises(ValueError):
            e.definitionserhalt(basis, heft, neu, "f" * 64)
        for i in range(4):
            for key, wert in [("file", "Fremd.swift"), ("definitionSha256", "2" * 64), ("framework", "xctest")]:
                with self.subTest(position=i, feld=key), self.assertRaises(ValueError):
                    anders = deepcopy(neu)
                    anders["packages"]["definitions"][i][key] = wert
                    e.definitionserhalt(basis, heft, anders)
            with self.subTest(position=i), self.assertRaises(ValueError):
                anders = deepcopy(neu)
                del anders["packages"]["definitions"][i]
                anders["packages"]["expected"] -= 1
                e.definitionserhalt(basis, heft, anders)


if __name__ == "__main__":
    unittest.main()
