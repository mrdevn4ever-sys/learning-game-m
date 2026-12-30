"""Synthetische Gegenproben, unabhängig von einer iPad-Installation."""
from contextlib import redirect_stderr, redirect_stdout
from hashlib import sha256
from io import BytesIO, StringIO
from pathlib import Path
import sys
import unittest
from unittest.mock import patch


sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    import heftstand as h
finally:
    sys.path.pop(0)


KOPF = "import UIKit\nimport XCTest\n\nfinal class ReiseheftUITests: XCTestCase {\n"
HILFE = "    @MainActor private func start() -> XCUIApplication {\n        return XCUIApplication()\n    }\n"
NAMEN = tuple(h.SOLL)
BLOECKE = [
    "    @MainActor func " + name + "() {\n"
    "        if true {\n"
    '            XCTAssertTrue(true, "ä }")\n'
    "        }\n"
    "    }\n"
    for name in NAMEN
]
QUELLE = (KOPF + HILFE + "\n".join(BLOECKE) + "}\n").encode()
SOLL = {name: sha256(block.encode()).hexdigest() for name, block in zip(NAMEN, BLOECKE)}


class HeftstandTests(unittest.TestCase):
    def probe(self, daten):
        with patch.object(h, "SOLL", SOLL):
            return h.pruefen(daten)

    def abgelehnt(self, *proben):
        for i, daten in enumerate(proben):
            with self.subTest(nr=i), self.assertRaises(ValueError):
                self.probe(daten)

    def test_feste_werte_sind_nicht_die_testdaten(self):
        self.assertEqual(len(set(h.SOLL.values())), 9)
        for wert in h.SOLL.values():
            self.assertRegex(wert, r"^[0-9a-f]{64}$")
        with self.assertRaises(ValueError):
            h.pruefen(QUELLE)

    def test_alle_neun_mit_verschachtelung(self):
        self.assertEqual(self.probe(QUELLE), 9)
        self.assertEqual(self.probe(QUELLE.replace(b"UIKit", b"CoreGraphics")), 9)

    def test_neue_tests_und_helfer_erlaubt(self):
        extra = b"    @MainActor func testNeu() {\n        XCTAssertTrue(true)\n    }\n"
        neu = QUELLE.replace(HILFE.encode(), extra + HILFE.replace("return", "// Hilfe\n        return").encode())
        neu += b"final class BetriebUITests: XCTestCase {\n" + extra + b"}\n"
        self.assertEqual(self.probe(neu), 9)

    def test_jeder_fehlende_oder_doppelte_test(self):
        for block in BLOECKE:
            b = block.encode()
            self.abgelehnt(QUELLE.replace(b, b""), QUELLE.replace(b, b+b))

    def test_jede_einzelne_aenderung(self):
        for block in BLOECKE:
            b = block.encode()
            for änderung in (b.replace(b"true", b"false"), b.replace(b"XCT", b" XCT"),
                             b.replace(b"if true", b"// Zusatz\n        if true"),
                             b.replace("ä".encode(), "a\u0308".encode())):
                self.abgelehnt(QUELLE.replace(b, änderung))

    def test_attribute_und_signatur(self):
        a = b"    @MainActor func "
        for ersatz in (b"    func ", b"    @MainActor private func ", b"    @available(*)\n" + a,
                       b"    @MainActor\n    func ", b"    @MainActor  func "):
            self.abgelehnt(QUELLE.replace(a, ersatz, 1))
        self.abgelehnt(QUELLE.replace(b"() {", b"() throws {", 1))

    def test_namensmehrdeutigkeit(self):
        name = NAMEN[0].encode()
        self.abgelehnt(QUELLE + b"// " + name + b"\n",
                       QUELLE.replace(HILFE.encode(), b"    private func " + name + b"(_ x: Int) {\n    }\n"))

    def test_ausgeblendete_methoden(self):
        b = BLOECKE[0].encode()
        for anfang, ende in ((b"/*", b"*/"), (b"#if false", b"#endif"), (b'"""', b'"""')):
            self.abgelehnt(QUELLE.replace(b, anfang + b"\n" + b + ende + b"\n"))

    def test_falsche_klasse_und_erweiterung(self):
        b = BLOECKE[-1].encode()
        self.abgelehnt(QUELLE.replace(b"ReiseheftUITests", b"Fremd"),
                       QUELLE.replace(b, b"") + b"final class BetriebUITests: XCTestCase {\n" + b + b"}\n",
                       QUELLE + b"extension ReiseheftUITests {\n}\n", QUELLE + QUELLE)

    def test_unvollstaendige_oder_verschachtelte_deklaration(self):
        self.abgelehnt(QUELLE[:-2], QUELLE + b"}\n", QUELLE.replace(b"    }\n", b"", 1),
                       QUELLE.replace(b"        return", b"        func testFremd() {}\n        return", 1))

    def test_unlesbar_oder_zu_gross(self):
        self.abgelehnt(b"", b"\xff", QUELLE[:-1], QUELLE.replace(b"\n", b"\r\n"),
                       QUELLE + b"// \x00\n", QUELLE + b"//" + b"x" * h.GRENZE + b"\n")

    def aufruf(self, args):
        aus, fehler = StringIO(), StringIO()
        with redirect_stdout(aus), redirect_stderr(fehler):
            code = h.main(args)
        return code, aus.getvalue(), fehler.getvalue()

    def test_fester_pfad_und_erfolg(self):
        with patch.object(h, "SOLL", SOLL), patch.object(Path, "is_symlink", return_value=False), \
                patch.object(Path, "is_file", return_value=True), \
                patch.object(Path, "open", autospec=True, return_value=BytesIO(QUELLE)) as lesen:
            self.assertEqual(self.aufruf(["app"]), (0, "HEFTSTAND-V1 9\n", ""))
            lesen.assert_called_once_with(Path("app/produkt/App/ChnobelUITests/ReiseheftUITests.swift"), "rb")

    def test_keine_private_ausgabe(self):
        self.assertEqual(self.aufruf([]), (2, "", "HEFTSTAND-V1 AUFRUF\n"))
        self.assertEqual(self.aufruf(["a", "b"]), (2, "", "HEFTSTAND-V1 AUFRUF\n"))
        for fehler in (ValueError("PRIVAT"), OSError("PRIVAT")):
            with patch.object(h, "lesen", side_effect=fehler):
                self.assertEqual(self.aufruf(["PRIVAT"]), (1, "", "HEFTSTAND-V1 ABGELEHNT\n"))

    def test_keine_umleitungen(self):
        for pos in range(len(h.DATEI.parts)):
            with patch.object(Path, "is_symlink", side_effect=[False]*pos + [True]), \
                    patch.object(Path, "open") as lesen:
                self.assertEqual(self.aufruf(["app"]), (1, "", "HEFTSTAND-V1 ABGELEHNT\n"))
                lesen.assert_not_called()


if __name__ == "__main__":
    unittest.main()
