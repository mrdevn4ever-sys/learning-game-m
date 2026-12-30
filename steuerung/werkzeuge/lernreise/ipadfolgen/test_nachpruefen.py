"""Zusätzliche Prüfungen zur Nachverfolgung der beiden Zeitüberschreitungen."""
import unittest
from copy import deepcopy

from nachpruefen import lesen, zuordnen
from plan import JAHRESVERGLEICH, NEUE_TONPROBEN, STIMMENWAHL, ZIFFERNFELD
from plan import FALLFRAGE, NACHLESEN, RECHENWEGE, LEKTIONSWEGE, VERGLEICHE, SCHREIBWEISEN, BILDHILFEN, RECHENSTART, RECHENWAAGE, SCHREIBSTART, ZAEHLBILDER, FACHWAHL, HAUSSKIZZEN, RUECKWEGE, SCHREIBPROBEN, TESTPROFILE, NACHRICHTEN, TONPROBEN, HEFTSTART, filterliste, inventory, verteilen


class Nachpruefung(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folgen = verteilen(inventory())

    def setUp(self):
        self.daten = lesen()

    def pruefen(self):
        return zuordnen(self.folgen, self.daten)

    def test_tatsaechliche_zuordnung(self):
        gruppen = self.pruefen()
        self.assertEqual([len(z["fehler"]) for z in gruppen], [4, 4, 3, 5, 4, 4, 4, 4, 5])
        self.assertEqual([len(z["unterbrochen"]) for z in gruppen], [1, 2, 0, 0, 0, 0, 0, 0, 2])

    def test_verlorener_fall(self):
        self.daten["zuordnung"]["alle"].pop()
        self.assertRaises(ValueError, self.pruefen)

    def test_falsche_gruppe(self):
        self.daten["zuordnung"]["alle"][0]["folge"] = 10
        self.assertRaises(ValueError, self.pruefen)

    def test_abbruch_als_erfolg(self):
        self.daten["läufe"][1]["ergebnis"] = "success"
        self.assertRaises(ValueError, self.pruefen)

    def test_abweichende_fehlerliste(self):
        self.daten["zuordnung"]["gruppen"][3]["fehler"].pop()
        self.assertRaises(ValueError, self.pruefen)

    def test_doppelt_gemeldet(self):
        zeilen = self.daten["läufe"][0]["einträge"]
        zeilen[0]["name"] = zeilen[1]["name"]
        self.assertRaises(ValueError, self.pruefen)

    def test_offen_und_beendet_im_selben_lauf(self):
        lauf = self.daten["läufe"][0]
        lauf["ohneAbschluss"] = [lauf["einträge"][0]["name"]]
        self.assertRaises(ValueError, self.pruefen)

    def test_fallfrage_ohne_historische_messung(self):
        self.assertEqual([i for i, g in enumerate(self.folgen, 1)
                          for z in g["ui"]["definitions"] if z["id"] == FALLFRAGE], [3])
        self.assertNotIn(FALLFRAGE, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def verschieben(self, ziel):
        folgen = deepcopy(self.folgen)
        gruppe = folgen[2]["ui"]["definitions"]
        fall = next(z for z in gruppe if z["id"] == FALLFRAGE)
        if ziel != 2:
            gruppe.remove(fall)
        if ziel is not None:
            folgen[ziel]["ui"]["definitions"].append(fall)
        with self.assertRaisesRegex(ValueError, "Andere Zuordnung der Fallfrage"):
            zuordnen(folgen, self.daten)

    def test_fallfrage_fehlt(self):
        self.verschieben(None)

    def test_fallfrage_doppelt(self):
        self.verschieben(2)

    def test_fallfrage_verschoben(self):
        self.verschieben(1)

    def test_drei_neue_faelle_nur_in_ihrem_teil(self):
        for i, name in enumerate(NACHLESEN):
            self.assertEqual([j for j, teil in enumerate(self.folgen)
                              for z in teil["ui"]["definitions"] if z["id"] == name], [i])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertTrue(all(sum(z["id"] not in RECHENWEGE + LEKTIONSWEGE + VERGLEICHE + NACHRICHTEN + SCHREIBWEISEN + BILDHILFEN + RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in teil["ui"]["definitions"]) == (23 if i < 9 else (2 if i == 11 else 0))
                            for i, teil in enumerate(self.folgen)))

    def test_tausch_trotz_richtiger_anzahl(self):
        folgen = deepcopy(self.folgen)
        for i in range(2):
            gruppe = folgen[i]["ui"]["definitions"]
            next(z for z in gruppe if z["id"] == NACHLESEN[i])["id"] = NACHLESEN[1 - i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Leseübungen"):
            zuordnen(folgen, self.daten)

    def test_rechenwege_nur_in_ihrem_teil(self):
        for i, name in enumerate(RECHENWEGE, 3):
            self.assertEqual([j for j, teil in enumerate(self.folgen)
                              for z in teil["ui"]["definitions"] if z["id"] == name], [i])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual([sum(z["id"] not in LEKTIONSWEGE + VERGLEICHE + NACHRICHTEN + SCHREIBWEISEN + BILDHILFEN + RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in teil["ui"]["definitions"])
                          for teil in self.folgen], [23] * 3 + [24] * 3 + [23] * 3 + [0, 0, 2])

    def test_rechenwege_vertauscht(self):
        folgen = deepcopy(self.folgen)
        for i in range(2):
            gruppe = folgen[i + 3]["ui"]["definitions"]
            next(z for z in gruppe if z["id"] == RECHENWEGE[i])["id"] = RECHENWEGE[1 - i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Rechenwege"):
            zuordnen(folgen, self.daten)

    def test_lektionswege_nur_in_ihrem_teil(self):
        for i, name in enumerate(LEKTIONSWEGE, 6):
            self.assertEqual([j for j, teil in enumerate(self.folgen)
                              for z in teil["ui"]["definitions"] if z["id"] == name], [i])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual([sum(z["id"] not in VERGLEICHE + NACHRICHTEN + SCHREIBWEISEN + BILDHILFEN + RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in teil["ui"]["definitions"])
                          for teil in self.folgen], [23] * 3 + [24] * 6 + [0, 0, 2])

    def test_lektionswege_vertauscht(self):
        folgen = deepcopy(self.folgen)
        for i in range(2):
            gruppe = folgen[i + 6]["ui"]["definitions"]
            next(z for z in gruppe if z["id"] == LEKTIONSWEGE[i])["id"] = LEKTIONSWEGE[1 - i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Lektionswege"):
            zuordnen(folgen, self.daten)

    def test_antwortvergleiche_nur_in_ihrem_teil(self):
        for i, name in enumerate(VERGLEICHE):
            self.assertEqual([j for j, teil in enumerate(self.folgen)
                              for z in teil["ui"]["definitions"] if z["id"] == name], [i])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual([sum(z["id"] not in NACHRICHTEN + SCHREIBWEISEN + BILDHILFEN + RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in teil["ui"]["definitions"])
                          for teil in self.folgen], [24] * 9 + [0, 0, 2])

    def test_antwortvergleiche_vertauscht(self):
        folgen = deepcopy(self.folgen)
        for i in range(2):
            gruppe = folgen[i]["ui"]["definitions"]
            next(z for z in gruppe if z["id"] == VERGLEICHE[i])["id"] = VERGLEICHE[1 - i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Antwortvergleiche"):
            zuordnen(folgen, self.daten)

    def test_ziffernfeld_bleibt_eindeutig_in_der_zwoelften_gruppe(self):
        for nummer in range(11):
            folgen = deepcopy(self.folgen)
            hier = folgen[11]["ui"]["definitions"]
            dort = folgen[nummer]["ui"]["definitions"]
            i = next(i for i, z in enumerate(hier) if z["id"] == ZIFFERNFELD)
            hier[i], dort[0] = dort[0], hier[i]
            with self.subTest(folge=nummer + 1), self.assertRaises(ValueError):
                zuordnen(folgen, self.daten)

    def test_praxisproben_nur_in_ihrem_teil(self):
        self.assertEqual([teil["ui"]["expected"] for teil in self.folgen], [24] * 9 + [18, 17, 15])
        self.assertEqual([teil["swiftdata"]["expected"] for teil in self.folgen], [13] + [4] * 11)
        for nummer, art, namen in [(9, "ui", NACHRICHTEN[:8] + BILDHILFEN[:1] + RECHENSTART[:1] + RECHENWAAGE[:1] + SCHREIBSTART[:1] + ZAEHLBILDER[:1] + FACHWAHL[:1] + HAUSSKIZZEN[:1] + RUECKWEGE[:1] + SCHREIBPROBEN[:1] + TESTPROFILE[:1]), (9, "swiftdata", TONPROBEN),
                                   (10, "ui", NACHRICHTEN[21:] + SCHREIBWEISEN + BILDHILFEN[1:] + RECHENSTART[1:] + RECHENWAAGE[1:] + SCHREIBSTART[1:] + ZAEHLBILDER[1:] + FACHWAHL[1:] + HAUSSKIZZEN[1:] + RUECKWEGE[1:] + SCHREIBPROBEN[1:] + TESTPROFILE[1:]), (10, "swiftdata", HEFTSTART),
                                   (11, "ui", NACHRICHTEN[8:21] + (JAHRESVERGLEICH, ZIFFERNFELD))]:
            self.assertCountEqual([z["id"] for z in self.folgen[nummer][art]["definitions"]], namen)
            for name in namen:
                self.assertEqual([j for j, teil in enumerate(self.folgen)
                                  for z in teil[art]["definitions"] if z["id"] == name], [nummer])
                self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})

    def test_folge_zwoelf_herkunft_und_filter(self):
        # Die Namen sind unabhängig von der Reihenfolge im Produktinventar.
        ui = "ChnobelUITests.LernmaterialUITests.test"
        ton = "ChnobelTests.TonpfadTests."
        aus_zehn = tuple(ui + n for n in (
            "MaerchenMitZweiHilfenUndFreiemHinweisvergleich",
            "FreilaufenRueckwegUeberZweiFelder",
            "HoerprobeFehlendesBuchUndErstvergleich",
            "BildRadiererNachRueckgaengigWiederStempeln",
            "HausblattFarbfrageOhneAntwortImTitel",
            "SatzzeichenStartenKeineHoerprobe",
        ))
        aus_elf = tuple(ui + n for n in (
            "BeideTippsUndMusterBeimVergleichSichtbar",
            "ZweitePostStartetOhneMusterUndEntwurf",
            "EnglischeZahlMitEigenemHoertipp",
            "WegMitVertauschterReihenfolge",
            "FranzoesischeGruppeVorBekanntemTag",
            "AbfahrtszeitVorRichtigemGleis",
            "VollstaendigeHoerprobeZurueckZumText",
        ))
        self.assertEqual(NACHRICHTEN[8:14], aus_zehn)
        self.assertEqual(NACHRICHTEN[14:21], aus_elf)
        self.assertEqual(ZIFFERNFELD, "ChnobelUITests.ReiseheftUITests.testZweitesFeldEntfernenUndErsteZifferBehalten")
        self.assertEqual(JAHRESVERGLEICH, ui + "JahresvergleichMitAusgangsbildernNachNeustart")
        self.assertEqual(STIMMENWAHL, ton + "stimmenwahlOhneSynthese")
        self.assertCountEqual(NEUE_TONPROBEN, [ton + n for n in (
            "uebergabeZwischenVorlesetasten", "unterbruchOhneAutomatischenNeustart",
            "formtonEndeUndWiederholung")])
        erwartet = {"ui": aus_zehn + aus_elf + (JAHRESVERGLEICH, ZIFFERNFELD),
                    "swiftdata": (STIMMENWAHL,) + NEUE_TONPROBEN}
        filterwerte = []
        for art, namen in erwartet.items():
            self.assertCountEqual([z["id"] for z in self.folgen[11][art]["definitions"]], namen)
            for name in namen:
                self.assertEqual([i for i, f in enumerate(self.folgen, 1)
                                  for z in f[art]["definitions"] if z["id"] == name], [12])
                filterwerte.append("-only-testing:" + name.replace(".", "/") +
                                   ("()" if art == "swiftdata" else ""))
        self.assertCountEqual(filterliste(self.folgen[11]), filterwerte)
        self.assertEqual([(z["folge"], z["art"], z["id"]) for z in self.daten["zuordnung"]["alle"]
                          if z["id"] in erwartet["ui"] + erwartet["swiftdata"]],
                         [(2, "swiftdata", STIMMENWAHL)])
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_folge_zwoelf_einzelfall_fehlt_doppelt_fremd_oder_vertauscht(self):
        for art in ("ui", "swiftdata"):
            for i, zeile in enumerate(self.folgen[11][art]["definitions"]):
                for fehler in ("fehlt", "doppelt", "fremd", "vertauscht"):
                    with self.subTest(name=zeile["id"], fehler=fehler):
                        folgen = deepcopy(self.folgen)
                        gruppe = folgen[11][art]["definitions"]
                        if fehler == "fehlt":
                            gruppe.pop(i)
                        elif fehler == "doppelt":
                            gruppe[i] = gruppe[i - 1]
                        elif fehler == "fremd":
                            gruppe[i]["id"] = "Fremder.Fall"
                        else:
                            # Die Anzahl und die gesamte Namensmenge bleiben gleich.
                            andere = folgen[1][art]["definitions"]
                            gruppe[i], andere[0] = andere[0], gruppe[i]
                        with self.assertRaises(ValueError):
                            zuordnen(folgen, self.daten)

    def test_stimmenwahl_bleibt_in_der_historischen_quelle_in_folge_zwei(self):
        alt = next(z for z in self.daten["zuordnung"]["alle"] if z["id"] == STIMMENWAHL)
        self.assertEqual(alt["folge"], 2)
        alt["folge"] = 12
        with self.assertRaisesRegex(ValueError, "Andere Zuordnung der Stimmenwahl"):
            self.pruefen()

    def test_bildhilfen_je_einmal_zusaetzlich_zur_bisherigen_belegung(self):
        erwartet = [
            (10, "ChnobelUITests.ReiseheftUITests.testBildhilfeStartOhneTonUndWiederkehr"),
            (11, "ChnobelUITests.ReiseheftUITests.testBildhilfeRechnenOhneHinweisOderEingabe"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in BILDHILFEN], erwartet)
        self.assertEqual([sum(z["id"] not in BILDHILFEN + RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [8, 7, 15])
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_bildhilfen_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        for i, name in enumerate(BILDHILFEN):
            gruppe = folgen[9 + i]["ui"]["definitions"]
            next(z for z in gruppe if z["id"] == name)["id"] = BILDHILFEN[1 - i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Bildhilfen"):
            zuordnen(folgen, self.daten)

    def test_bildhilfe_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(BILDHILFEN):
            for ersatz in (BILDHILFEN[1 - i], "ChnobelUITests.ReiseheftUITests.testFremdeBildhilfe"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    next(z for z in gruppe if z["id"] == name)["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_rechenstart_je_einmal_nach_der_bildhilfe(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testRechenstartWechseltAufLeeresBlattUndHaeltProfil"),
            (11, "ChnobelUITests.LernmaterialUITests.testRechenstartNimmtOffenesBildWiederAuf"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in RECHENSTART], erwartet)
        self.assertEqual([sum(z["id"] not in RECHENSTART + RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [9, 8, 15])
        for (nr, name), hilfe in zip(erwartet, BILDHILFEN, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-10:-8], ["-only-testing:" + n.replace(".", "/") for n in (hilfe, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_rechenstart_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == RECHENSTART[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == RECHENSTART[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe beim Rechenstart"):
            zuordnen(folgen, self.daten)

    def test_rechenstart_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(RECHENSTART):
            for ersatz in (RECHENSTART[1 - i], "ChnobelUITests.LernmaterialUITests.testFremderRechenstart"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    next(z for z in gruppe if z["id"] == name)["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_rechenwaage_je_einmal_nach_dem_rechenstart(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testRechenwaageImHausblattMitGegenprobe"),
            (11, "ChnobelUITests.LernmaterialUITests.testFragehilfeWaageUndNeuerVersuch"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in RECHENWAAGE], erwartet)
        self.assertEqual([sum(z["id"] not in RECHENWAAGE + SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [10, 9, 15])
        for (nr, name), start in zip(erwartet, RECHENSTART, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-9:-7], ["-only-testing:" + n.replace(".", "/") for n in (start, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_rechenwaage_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == RECHENWAAGE[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == RECHENWAAGE[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Rechenwaage"):
            zuordnen(folgen, self.daten)

    def test_rechenwaage_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(RECHENWAAGE):
            for ersatz in (None, RECHENWAAGE[1 - i], "ChnobelUITests.LernmaterialUITests.testFremdeRechenwaage"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_schreibstart_je_einmal_nach_der_rechenwaage(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testSchreibstartWaehltZahlUndWechseltZuTasten"),
            (11, "ChnobelUITests.LernmaterialUITests.testSchreibstartVerwirftProbeUndSchuetztEntwurf"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in SCHREIBSTART], erwartet)
        self.assertEqual([sum(z["id"] not in SCHREIBSTART + ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [11, 10, 15])
        for (nr, name), waage in zip(erwartet, RECHENWAAGE, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-8:-6], ["-only-testing:" + n.replace(".", "/") for n in (waage, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_schreibstart_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == SCHREIBSTART[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == SCHREIBSTART[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe beim Schreibstart"):
            zuordnen(folgen, self.daten)

    def test_schreibstart_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(SCHREIBSTART):
            for ersatz in (None, SCHREIBSTART[1 - i], "ChnobelUITests.LernmaterialUITests.testFremderSchreibstart"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_zaehlbilder_je_einmal_nach_dem_schreibstart(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testZaehlbilderVergleichenUndErneutProbieren"),
            (11, "ChnobelUITests.LernmaterialUITests.testFreiePlaetzeBleibenNachDerWahlPruefbar"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in ZAEHLBILDER], erwartet)
        self.assertEqual([sum(z["id"] not in ZAEHLBILDER + FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [12, 11, 15])
        for (nr, name), start in zip(erwartet, SCHREIBSTART, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-7:-5], ["-only-testing:" + n.replace(".", "/") for n in (start, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_zaehlbilder_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == ZAEHLBILDER[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == ZAEHLBILDER[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Zählbilder"):
            zuordnen(folgen, self.daten)

    def test_zaehlbild_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(ZAEHLBILDER):
            for ersatz in (None, ZAEHLBILDER[1 - i], "ChnobelUITests.LernmaterialUITests.testFremdesZaehlbild"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_fachwahl_je_einmal_nach_den_zaehlbildern(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testHausKurzaufgabeMitFachwechselUndFrischemBlatt"),
            (11, "ChnobelUITests.LernmaterialUITests.testTageszielLeereFachwahlUndZurueckZumThema"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in FACHWAHL], erwartet)
        self.assertEqual([sum(z["id"] not in FACHWAHL + HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [13, 12, 15])
        for (nr, name), bild in zip(erwartet, ZAEHLBILDER, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-6:-4], ["-only-testing:" + n.replace(".", "/") for n in (bild, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_fachwahl_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == FACHWAHL[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == FACHWAHL[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Fachwahl"):
            zuordnen(folgen, self.daten)

    def test_fachwahl_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(FACHWAHL):
            for ersatz in (None, FACHWAHL[1 - i], "ChnobelUITests.LernmaterialUITests.testFremdeFachwahl"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_hausskizzen_je_einmal_nach_der_fachwahl(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testHausSkizzeStricheUndTextGetrenntBerichtigen"),
            (11, "ChnobelUITests.LernmaterialUITests.testHausSkizzeNachSpeichernWiederOeffnen"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in HAUSSKIZZEN], erwartet)
        self.assertEqual([sum(z["id"] not in HAUSSKIZZEN + RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [14, 13, 15])
        for (nr, name), wahl in zip(erwartet, FACHWAHL, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-5:-3], ["-only-testing:" + n.replace(".", "/") for n in (wahl, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_hausskizzen_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == HAUSSKIZZEN[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == HAUSSKIZZEN[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Hausskizzen"):
            zuordnen(folgen, self.daten)

    def test_hausskizze_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(HAUSSKIZZEN):
            for ersatz in (None, HAUSSKIZZEN[1 - i], "ChnobelUITests.LernmaterialUITests.testFremdeHausskizze"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_rueckwege_je_einmal_nach_den_hausskizzen(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testSchweizerThemenwechselUndRueckkehrZurFrage"),
            (11, "ChnobelUITests.LernmaterialUITests.testBauplanErsteWahlUndRueckkehrZumFeld"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in RUECKWEGE], erwartet)
        self.assertEqual([sum(z["id"] not in RUECKWEGE + SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [15, 14, 15])
        for (nr, name), skizze in zip(erwartet, HAUSSKIZZEN, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-4:-2], ["-only-testing:" + n.replace(".", "/") for n in (skizze, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_rueckwege_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == RUECKWEGE[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == RUECKWEGE[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Rückwege"):
            zuordnen(folgen, self.daten)

    def test_rueckweg_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(RUECKWEGE):
            for ersatz in (None, RUECKWEGE[1 - i], "ChnobelUITests.LernmaterialUITests.testFremderRueckweg"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_schreibproben_je_einmal_nach_den_rueckwegen(self):
        erwartet = [
            (10, "ChnobelUITests.LernmaterialUITests.testSchreibprobeNachFehlversuchBerichtigen"),
            (11, "ChnobelUITests.LernmaterialUITests.testSchreibprobeSchutzUndWechselOhneUebernahme"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in SCHREIBPROBEN], erwartet)
        self.assertEqual([sum(z["id"] not in SCHREIBPROBEN + TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [16, 15, 15])
        for (nr, name), weg in zip(erwartet, RUECKWEGE, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-3:-1], ["-only-testing:" + n.replace(".", "/") for n in (weg, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_schreibproben_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == SCHREIBPROBEN[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == SCHREIBPROBEN[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Schreibproben"):
            zuordnen(folgen, self.daten)

    def test_schreibprobe_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(SCHREIBPROBEN):
            for ersatz in (None, SCHREIBPROBEN[1 - i], "ChnobelUITests.LernmaterialUITests.testFremdeSchreibprobe"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_testprofile_je_einmal_nach_den_schreibproben(self):
        erwartet = [
            (10, "ChnobelUITests.LernreiseUITests.testStartMitFehlenderStoreIDBleibtGesperrt"),
            (11, "ChnobelUITests.LernreiseUITests.testDoppelteTestkennungOeffnetKeinProfil"),
        ]
        self.assertEqual([(i, z["id"]) for i, f in enumerate(self.folgen, 1)
                          for z in f["ui"]["definitions"] if z["id"] in TESTPROFILE], erwartet)
        self.assertEqual([sum(z["id"] not in TESTPROFILE for z in f["ui"]["definitions"])
                          for f in self.folgen], [24] * 9 + [17, 16, 15])
        for (nr, name), weg in zip(erwartet, SCHREIBPROBEN, strict=True):
            optionen = filterliste(self.folgen[nr - 1])
            self.assertEqual(optionen[-2:], ["-only-testing:" + n.replace(".", "/") for n in (weg, name)])
            self.assertNotIn(name, {z["id"] for z in self.daten["zuordnung"]["alle"]})
        self.assertEqual(self.pruefen(), self.daten["zuordnung"]["gruppen"])

    def test_testprofile_vertauscht_trotz_gleicher_anzahl(self):
        folgen = deepcopy(self.folgen)
        zehn, elf = [f["ui"]["definitions"] for f in folgen[9:11]]
        i = next(i for i, z in enumerate(zehn) if z["id"] == TESTPROFILE[0])
        j = next(i for i, z in enumerate(elf) if z["id"] == TESTPROFILE[1])
        zehn[i], elf[j] = elf[j], zehn[i]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Testprofile"):
            zuordnen(folgen, self.daten)

    def test_testprofil_fehlt_oder_ist_doppelt(self):
        for i, name in enumerate(TESTPROFILE):
            for ersatz in (None, TESTPROFILE[1 - i], "ChnobelUITests.LernreiseUITests.testFremdesTestprofil"):
                with self.subTest(name=name, ersatz=ersatz):
                    folgen = deepcopy(self.folgen)
                    gruppe = folgen[9 + i]["ui"]["definitions"]
                    prüfung = next(z for z in gruppe if z["id"] == name)
                    if ersatz is None:
                        gruppe.remove(prüfung)
                    else:
                        prüfung["id"] = ersatz
                    with self.assertRaises(ValueError):
                        zuordnen(folgen, self.daten)

    def test_verschobene_schreibweise_erkannt(self):
        for code in SCHREIBWEISEN:
            folgen = deepcopy(self.folgen)
            gruppe = folgen[10]["ui"]["definitions"]
            i = next(i for i, z in enumerate(gruppe) if z["id"] == code)
            alt = {r["id"] for r in self.daten["zuordnung"]["alle"]}
            erste = folgen[0]["ui"]["definitions"]
            j = next(j for j, z in enumerate(erste) if z["id"] in alt)
            gruppe[i], erste[j] = erste[j], gruppe[i]
            with self.assertRaisesRegex(ValueError, "Andere Gruppe der Schreibweisen"):
                zuordnen(folgen, self.daten)

    def tausch_mit_zehn(self, art):
        folgen = deepcopy(self.folgen)
        eins = folgen[0][art]["definitions"]
        zehn = folgen[9][art]["definitions"]
        alt = {r["id"] for r in self.daten["zuordnung"]["alle"]}
        j = next(i for i, r in enumerate(eins) if r["id"] in alt)
        eins[j], zehn[0] = zehn[0], eins[j]
        with self.assertRaisesRegex(ValueError, "Andere Gruppe der Praxisproben"):
            zuordnen(folgen, self.daten)

    def test_praxisproben_vertauscht(self):
        self.tausch_mit_zehn("ui")

    def test_tonproben_vertauscht(self):
        self.tausch_mit_zehn("swiftdata")
