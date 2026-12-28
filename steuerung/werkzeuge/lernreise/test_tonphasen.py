"""Synthetische Zeitfenster. Keine Geräte- oder Freigabeprüfung."""
import io
import json
import unittest
from unittest.mock import patch

import tonphasen


WARNUNG = ("Thread running at User-interactive quality-of-service class waiting on a "
           "lower QoS thread running at Default quality-of-service class. "
           "Investigate ways to avoid priority inversions.")


def zeile(zeit, text, pid=375):
    return {"timestamp": "2026-12-28 17:20:" + zeit + "+0100", "processID": pid,
            "processImagePath": "/beispiel/Chnobel.app/Chnobel", "eventMessage": text}


def marke(zeit, art, pid=375):
    return zeile(zeit, "ChnobelTon " + art, pid)


class Tonphasen(unittest.TestCase):
    def auswertung(self, eintraege, anzahl):
        r = tonphasen.bericht(json.dumps(eintraege))
        self.assertEqual(r["Prioritaetsmeldungen"], anzahl)
        self.assertEqual(sum(sum(r[k].values()) for k in
                             ("Prozess_und_Zeitfenster", "Nur_Zeitfenster", "Unklar")), anzahl)
        return r

    def test_alle_meldungen_auch_doppelte_und_weitere_nach_zwanzig(self):
        a = [zeile("01.000", WARNUNG, 364) for _ in range(31)]
        a.extend([marke("02.015", "Schreiben"), marke("02.016", "SchreibenBeendet"),
                  zeile("04.100", WARNUNG), zeile("04.100", WARNUNG),
                  marke("08.912", "Endpuffer"), marke("08.913", "Endpuffer"),
                  marke("08.914", "Empfangen"), marke("08.915", "Aufbau"),
                  zeile("08.921", "Priority Inversion"), marke("08.934", "Player"),
                  marke("09.001", "Abspielen"), marke("09.004", "Gestartet")])
        r = self.auswertung(a[::-1], 34)
        self.assertEqual(r["Unklar"], {"Prozess_ohne_Marken": 31})
        self.assertEqual(r["Prozess_und_Zeitfenster"], {"Pufferempfang": 2, "Player_aufbauen": 1})
        self.assertEqual(r["Davon_weitere_zur_gleichen_Zeit_im_selben_Prozess"], 31)

    def test_zeitfenster_erfordert_eindeutigen_prozess(self):
        r = self.auswertung([
            marke("00", "Stimme"), marke("05", "Synthesizer"),
            marke("03", "Stopp", 899), marke("07", "Gestoppt", 899),
            zeile("02", WARNUNG, None), zeile("04", WARNUNG, None),
            zeile("04", WARNUNG, 899), zeile("04", WARNUNG, 375), zeile("04", WARNUNG, 555),
        ], 5)
        self.assertEqual(r["Prozesse_mit_Tonmarken"], 2)
        self.assertEqual(r["Nur_Zeitfenster"], {"Stimme": 1})
        self.assertEqual(r["Prozess_und_Zeitfenster"], {"Stoppen": 1, "Stimme": 1})
        self.assertEqual(r["Unklar"], {"Mehrere_Prozesse": 1, "Prozess_ohne_Marken": 1})

    def test_starts_und_unklare_meldungen_pro_tonprozess(self):
        r = self.auswertung([
            marke("00", "Abspielen"), zeile("01", WARNUNG), marke("02", "Gestartet"),
            marke("03", "Abspielen"), zeile("04", WARNUNG, None), marke("05", "Gestartet"),
            marke("06", "Abspielen", 988), marke("07", "KeinStart", 988),
            zeile("08", WARNUNG, 988),
        ], 3)
        self.assertEqual(r["Nur_Zeitfenster"], {"Start": 1})
        self.assertEqual(r["Pro_Tonprozess"], [
            {"Starts": 2, "Prioritaetsmeldungen": 1, "Phasen": {"Start": 1}, "Unklar": 0},
            {"Starts": 0, "Prioritaetsmeldungen": 1, "Phasen": {}, "Unklar": 1},
        ])

    def test_ueberlappung_und_gleiche_zeit_bleiben_offen(self):
        r = self.auswertung([
            marke("01", "Trennen"), marke("02", "Aufbau"), marke("04", "Getrennt"),
            marke("05", "Player"), marke("06", "Abspielen"),
            zeile("00", WARNUNG), zeile("02", WARNUNG), zeile("03", WARNUNG),
            zeile("05.000", WARNUNG), zeile("09", WARNUNG), zeile("unbekannt", WARNUNG),
        ], 6)
        self.assertEqual(r["Prozess_und_Zeitfenster"], {})
        self.assertEqual(r["Unklar"], {"Zeitgleich_mit_Marke": 2, "Mehrere_Phasen": 1,
                                        "Kein_eindeutiges_Zeitfenster": 2, "Zeit_fehlt": 1})

    def test_tagwechsel_zeitzone_und_fehlende_zone(self):
        a = marke("00", "Suche") | {"timestamp": "2026-12-27 23:59:59.500000+0000"}
        b = marke("00", "SucheBeendet") | {"timestamp": "2026-12-28 01:00:00.100000+0100"}
        meldung = zeile("00", WARNUNG)
        r = self.auswertung([a, b, meldung | {"timestamp": "2026-12-28T00:00:00.000001Z"},
                             meldung | {"timestamp": "2026-12-28 00:00:00.000001"}], 2)
        self.assertEqual(r["Prozess_und_Zeitfenster"], {"Stimmenwahl": 1})
        self.assertEqual(r["Unklar"], {"Kein_eindeutiges_Zeitfenster": 1})

    def test_abbruch_keine_zuordnung_ueber_neuen_start(self):
        r = self.auswertung([
            marke("00", "SchreibenBeendet"), marke("03", "Frist"), zeile("04", WARNUNG),
            marke("05", "SchreibenBeendet"), marke("08", "Empfang"), zeile("09", WARNUNG),
            marke("10", "Endpuffer"), marke("11", "SchreibenBeendet"), zeile("12", WARNUNG),
        ], 3)
        self.assertEqual(r["Unklar"], {"Kein_eindeutiges_Zeitfenster": 3})

    def test_kompakt_und_unlesbare_zeit(self):
        s = "\n".join(["Timestamp               Ty Process[PID:TID]",
                       "2026-12-28 20:46:13.654 Df Chnobel[311:ebf] ChnobelTon Player",
                       "2026-12-28 20:46:13.713 E  Chnobel[311:0x234] [com.apple] " + WARNUNG,
                       "2026-12-28 20:46:13.726 Df Chnobel[311:ebf] ChnobelTon Abspielen",
                       "ohne Zeit " + WARNUNG])
        r = tonphasen.bericht(s)
        self.assertEqual(r["Prioritaetsmeldungen"], 2)
        self.assertEqual(r["Prozess_und_Zeitfenster"], {"Vorbereiten": 1})
        self.assertEqual(r["Unklar"], {"Zeit_fehlt": 1})

    def test_alle_phasen_mit_und_ohne_warnung(self):
        for start, (phase, enden) in tonphasen.FENSTER.items():
            for ende in enden:
                with self.subTest(start=start, ende=ende):
                    zeilen = [marke("02", start), marke("04", ende)]
                    self.assertEqual(self.auswertung(zeilen, 0)["Unklar"], {})
                    zeilen.append(zeile("03", WARNUNG))
                    self.assertEqual(self.auswertung(zeilen, 1)["Prozess_und_Zeitfenster"], {phase: 1})

    def test_fremder_prozess_und_andere_meldung(self):
        r = self.auswertung([
            zeile("00", WARNUNG) | {"processImagePath": "/anderes/ChnobelUITests"},
            zeile("01", "Sonstige Meldung") | {"subsystem": "com.apple.ThreadPerformanceChecker"},
            zeile("02", "Thread Performance Checker"), marke("03", "unbekannt"),
        ], 0)
        self.assertEqual(r["Sonstige_ThreadPerformance_Eintraege"], 2)
        self.assertEqual(r["Tonmarken"], 0)

    def test_ausgabe_ohne_rohdaten_auch_bei_fehlern(self):
        zeilen = [marke("02", "Stopp"), marke("04", "Gestoppt"),
                  zeile("03", WARNUNG + " NUR_TESTTEXT")]
        for text, code in [(json.dumps(zeilen), 0), ("[NUR_TESTTEXT", 2), ("[]", 2),
                           ("NUR_TESTTEXT", 2), ("[null]", 2)]:
            with patch("sys.stdin", io.StringIO(text)), patch("sys.stdout", io.StringIO()) as out, \
                    patch("sys.stderr", io.StringIO()) as err:
                self.assertEqual(tonphasen.main(), code)
                for geheim in ("NUR_TESTTEXT", "375", "2026-12-28", "User-interactive", "/beispiel"):
                    self.assertNotIn(geheim, out.getvalue() + err.getvalue())
