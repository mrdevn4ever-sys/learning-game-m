"""Diagnose am unveränderten Prüfer. Ausschliesslich künstliche Ergebnisbäume."""
from contextlib import redirect_stdout
from copy import deepcopy
from io import StringIO
import json
import unittest
from unittest.mock import patch

from beleg import ergebnis
from lauf import auswertung
from test_folgen import IPAD, KONTEXT, probe


class Baumhinweis(unittest.TestCase):
    def setUp(self):
        def fall(modul, art):
            return dict(expected=1, definitions=[
                dict(module=modul, suite="Probe", name="testEingabe", framework=art,
                     testId="Probe.testEingabe", id=modul + ".Probe.testEingabe")
            ])
        self.gruppe = {"swiftdata": fall("ChnobelTests", "swift-testing"),
                       "ui": fall("ChnobelUITests", "xctest")}
        self.summary, self.baum, self.protokoll = probe(self.gruppe)
        self.knoten = self.baum["testNodes"]
        self.args = (1, self.gruppe, KONTEXT, IPAD, 0, self.summary, self.baum, self.protokoll)

    def abgewiesen(self):
        vor = deepcopy(self.args)
        with self.assertRaises(ValueError) as original:
            ergebnis(*self.args)
        with redirect_stdout(StringIO()) as ausgabe, self.assertRaises(ValueError) as diagnose:
            auswertung(*self.args)
        self.assertEqual(diagnose.exception.args, original.exception.args)
        self.assertEqual(self.args, vor)
        return ausgabe.getvalue()

    def hinweis(self, **erwartet):
        self.assertEqual(self.abgewiesen(), "BAUMHINWEIS-V1 " + json.dumps(erwartet, sort_keys=True) + "\n")

    def test_nur_feste_kategorien_ohne_werte_oder_pfade(self):
        self.knoten[1]["children"] = [
            {"nodeType": "Runtime Warning", "name": "Geheim", "nodeIdentifier": "/privat/datei"},
            {"nodeType": "Runtime Warning", "message": "Freitext", "children": [{"name": "Auszug"}]},
            {"nodeType": "Test Case", "result": "Passed", "name": "Fremd"},
            {"nodeType": "Warning\\n::error::Inhalt"},
            {"nodeType": ["Anhang"]}, None, "Antwort"
        ]
        self.hinweis(fall=2, soll=2, kinder=7, arten={"Laufzeitwarnung": 2, "Testfall": 1, "Sonstiges": 4})

    def test_nur_erster_abbruch_mit_sollposition_trotz_anderer_reihenfolge(self):
        nativ, ui = self.knoten
        nativ["children"] = [{"nodeType": "Attachment"}]
        ui.update(name="testEingabe()", nodeIdentifier="Probe/testEingabe()",
                  children=[{"nodeType": "Test Case Run"}])
        suite = dict(nodeType="Test Suite", name="Probe", result="Passed", children=[ui])
        modul = dict(nodeType="UI test bundle", name="ChnobelUITests.xctest", result="Passed", children=[suite])
        self.knoten[:] = [dict(nodeType="Test Plan", result="Passed", children=[modul, nativ])]
        self.hinweis(fall=1, soll=2, kinder=1, arten={"Durchlauf": 1})

    def test_unbekannte_oder_widerspruechliche_identitaet_ohne_zuordnung(self):
        for feld, wert in [("name", "testEingabe"), ("name", "/fremder/pfad.txt"),
                           ("nodeIdentifier", "ChnobelUITests.Probe.testEingabe"), ("nodeIdentifier", {})]:
            with self.subTest(feld=feld):
                vorher = deepcopy(self.knoten[0])
                self.knoten[0].update({feld: wert, "children": [{"nodeType": "Warning"}]})
                self.hinweis(fall=1, soll=None, kinder=1, arten={"Warnung": 1})
                self.knoten[0] = vorher

    def test_unveraenderter_erfolg_und_keine_diagnose_fuer_andere_fehler(self):
        with redirect_stdout(StringIO()) as ausgabe:
            self.assertEqual(auswertung(*self.args), ergebnis(*self.args))
        self.assertEqual(ausgabe.getvalue(), "")
        self.knoten[0]["result"] = "Skipped"
        self.assertEqual(self.abgewiesen(), "")
        self.knoten[0].update(result="Passed", children=[{"nodeType": "Runtime Warning"}])
        self.summary["runtimeWarningCount"] = 1
        self.assertEqual(self.abgewiesen(), "")

    def test_urspruengliche_ausnahme_bleibt_auch_bei_defekter_ausgabe(self):
        self.knoten[0]["children"] = [{"nodeType": "Runtime Warning"}]
        with self.assertRaises(ValueError) as ursprung:
            ergebnis(*self.args)
        with patch("lauf.ergebnis", side_effect=ursprung.exception) as pruefung, \
                patch("builtins.print", side_effect=BrokenPipeError()) as ausgabe, \
                self.assertRaises(ValueError) as wieder:
            auswertung(*self.args)
        self.assertIs(wieder.exception, ursprung.exception)
        pruefung.assert_called_once_with(*self.args)
        ausgabe.assert_called_once()
        for art in [AttributeError, KeyError, TypeError, StopIteration, ValueError, OSError]:
            with self.subTest(art=art), patch("lauf.ergebnis", side_effect=ursprung.exception), \
                    patch("lauf.baumhinweis", side_effect=art("Vertraulich")), \
                    redirect_stdout(StringIO()) as konsole, self.assertRaises(ValueError) as erneut:
                auswertung(*self.args)
            self.assertIs(erneut.exception, ursprung.exception)
            self.assertEqual(konsole.getvalue(), "")
