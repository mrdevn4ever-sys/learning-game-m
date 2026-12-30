"""Zeitlich verteilte Zusatzdiagnose. Ersetzt keine Freigabeprüfung."""
from collections import Counter
import hashlib
import json
from pathlib import Path

from produkt.werkzeuge.ci.phase0_evidence import expected_rows
from produkt.werkzeuge.ci.phase0_snapshot import inventory

STAND = "a4a05c4dcfbadb4082e1a976669ef53439526d83"
INVENTAR = "52f2660c7acff68d0a2f9096b691368f224a2fd7feff78142f7045638806f6ce"
ANZAHL = {"packages": 2494, "swiftdata": 57, "ui": 266}
BISHER = 9
FOLGEN = BISHER + 3
GRUPPEN = ("swiftdata", "ui")
REGISTRIERT = "ChnobelUITests.Phase0UITests"
SUITES = ("AblagemessungTests", "Phase0StoreTests", "ProfilfreigabeTests", "TonpfadTests")
LESETIPP = "ChnobelUITests.ReiseheftUITests.testReadingHintReportsTwoPlaybackStarts"
FALLFRAGE = "ChnobelUITests.LernmaterialUITests.testFallFrageVorDenIdeenUndDenkauftrag"
NACHLESEN = (
    "ChnobelUITests.LernmaterialUITests.testNachlesenVomTextZumEigenenVersuchUndZurueck",
    "ChnobelUITests.LernmaterialUITests.testFragehilfeGrosseRechnungUndGetrennterRest",
    "ChnobelUITests.LernmaterialUITests.testFragehilfeBruchvergleichUndUhrzeitMitAbstand",
)
RECHENWEGE = (
    "ChnobelUITests.LernmaterialUITests.testRechenwegMitZwischenschrittUndRuecknahme",
    "ChnobelUITests.LernmaterialUITests.testRechenwegGleicheGruppenOhneRest",
    "ChnobelUITests.LernmaterialUITests.testVomKartentippZurDenkaufgabeUndZurueck",
)
LEKTIONSWEGE = (
    "ChnobelUITests.LernmaterialUITests.testAussageWahlHinweisUndVerdeckterVergleich",
    "ChnobelUITests.LernmaterialUITests.testKompassLektionscheckUndAbschnittBleibenGetrennt",
    "ChnobelUITests.LernmaterialUITests.testThemenDirektNachDerVertiefungsrunde",
)
VERGLEICHE = (
    "ChnobelUITests.LernmaterialUITests.testAussageZweiEntwuerfeUndLeererNeustart",
    "ChnobelUITests.LernmaterialUITests.testAussageDreiFremdeIdeenOhneEigeneEingabe",
    "ChnobelUITests.LernmaterialUITests.testWiederholungUndLektionsangabeHoerenOhneNeuenVersuch",
)
NACHRICHTEN = (
    "ChnobelUITests.LernmaterialUITests.testBarrierefreiheitVonProfilLernreiseUndJahresauftrag",
    "ChnobelUITests.LernmaterialUITests.testIdeenNachAndererWahlBleibenVomTerminGetrennt",
    "ChnobelUITests.LernmaterialUITests.testIdeenMitZweiHilfenUndOffenerWahl",
    "ChnobelUITests.LernmaterialUITests.testIdeenBeiUnsicherheitUndAbweichenderAntwort",
    "ChnobelUITests.LernmaterialUITests.testPapierauftragNachRueckblickMitGleicherFrist",
    "ChnobelUITests.LernmaterialUITests.testPapierblattSuchenHilfeUndWechselOhneEintrag",
    "ChnobelUITests.LernmaterialUITests.testPapierEntwurfBehaltenUndVerwerfen",
    "ChnobelUITests.LernmaterialUITests.testHinweiseVergleichenKorrekturOhneVerschobenenTermin",
    "ChnobelUITests.LernmaterialUITests.testMaerchenMitZweiHilfenUndFreiemHinweisvergleich",
    "ChnobelUITests.LernmaterialUITests.testFreilaufenRueckwegUeberZweiFelder",
    "ChnobelUITests.LernmaterialUITests.testHoerprobeFehlendesBuchUndErstvergleich",
    "ChnobelUITests.LernmaterialUITests.testBildRadiererNachRueckgaengigWiederStempeln",
    "ChnobelUITests.LernmaterialUITests.testHausblattFarbfrageOhneAntwortImTitel",
    "ChnobelUITests.LernmaterialUITests.testSatzzeichenStartenKeineHoerprobe",
    "ChnobelUITests.LernmaterialUITests.testBeideTippsUndMusterBeimVergleichSichtbar",
    "ChnobelUITests.LernmaterialUITests.testZweitePostStartetOhneMusterUndEntwurf",
    "ChnobelUITests.LernmaterialUITests.testEnglischeZahlMitEigenemHoertipp",
    "ChnobelUITests.LernmaterialUITests.testWegMitVertauschterReihenfolge",
    "ChnobelUITests.LernmaterialUITests.testFranzoesischeGruppeVorBekanntemTag",
    "ChnobelUITests.LernmaterialUITests.testAbfahrtszeitVorRichtigemGleis",
    "ChnobelUITests.LernmaterialUITests.testVollstaendigeHoerprobeZurueckZumText",
    "ChnobelUITests.LernmaterialUITests.testLeeresBildBekommtErstenHandgriff",
    "ChnobelUITests.LernmaterialUITests.testUmschlagMitGeschlossenerOberseite",
    "ChnobelUITests.LernmaterialUITests.testSatzzeichenLassenDirektesNachschauenOffen",
)
SCHREIBWEISEN = (
    "ChnobelUITests.LernmaterialUITests.testDeutschEinsetzenVorDemGanzenWort",
    "ChnobelUITests.LernmaterialUITests.testDeutschSpielZweiterTippBleibtBeiDerFrage",
    "ChnobelUITests.LernmaterialUITests.testDeutschSternPassendeWahlOhneFehlertipp",
    "ChnobelUITests.LernmaterialUITests.testDeutschUmlautBeideBeschriftungenUndRueckkehrZurEingabe",
)
BILDHILFEN = (
    "ChnobelUITests.ReiseheftUITests.testBildhilfeStartOhneTonUndWiederkehr",
    "ChnobelUITests.ReiseheftUITests.testBildhilfeRechnenOhneHinweisOderEingabe",
)
RECHENSTART = (
    "ChnobelUITests.LernmaterialUITests.testRechenstartWechseltAufLeeresBlattUndHaeltProfil",
    "ChnobelUITests.LernmaterialUITests.testRechenstartNimmtOffenesBildWiederAuf",
)
RECHENWAAGE = (
    "ChnobelUITests.LernmaterialUITests.testRechenwaageImHausblattMitGegenprobe",
    "ChnobelUITests.LernmaterialUITests.testFragehilfeWaageUndNeuerVersuch",
)
SCHREIBSTART = (
    "ChnobelUITests.LernmaterialUITests.testSchreibstartWaehltZahlUndWechseltZuTasten",
    "ChnobelUITests.LernmaterialUITests.testSchreibstartVerwirftProbeUndSchuetztEntwurf",
)
ZAEHLBILDER = (
    "ChnobelUITests.LernmaterialUITests.testZaehlbilderVergleichenUndErneutProbieren",
    "ChnobelUITests.LernmaterialUITests.testFreiePlaetzeBleibenNachDerWahlPruefbar",
)
FACHWAHL = (
    "ChnobelUITests.LernmaterialUITests.testHausKurzaufgabeMitFachwechselUndFrischemBlatt",
    "ChnobelUITests.LernmaterialUITests.testTageszielLeereFachwahlUndZurueckZumThema",
)
HAUSSKIZZEN = (
    "ChnobelUITests.LernmaterialUITests.testHausSkizzeStricheUndTextGetrenntBerichtigen",
    "ChnobelUITests.LernmaterialUITests.testHausSkizzeNachSpeichernWiederOeffnen",
)
RUECKWEGE = (
    "ChnobelUITests.LernmaterialUITests.testSchweizerThemenwechselUndRueckkehrZurFrage",
    "ChnobelUITests.LernmaterialUITests.testBauplanErsteWahlUndRueckkehrZumFeld",
)
SCHREIBPROBEN = (
    "ChnobelUITests.LernmaterialUITests.testSchreibprobeNachFehlversuchBerichtigen",
    "ChnobelUITests.LernmaterialUITests.testSchreibprobeSchutzUndWechselOhneUebernahme",
)
TESTPROFILE = (
    "ChnobelUITests.LernreiseUITests.testStartMitFehlenderStoreIDBleibtGesperrt",
    "ChnobelUITests.LernreiseUITests.testDoppelteTestkennungOeffnetKeinProfil",
)
HEFTSTART = (
    "ChnobelTests.Phase0StoreTests.reservierungVorErsterZeile",
    "ChnobelTests.Phase0StoreTests.unterbruchNachErstemCommit",
    "ChnobelTests.Phase0StoreTests.auswahlUndHinweisBleibenBeimSchreiben",
    "ChnobelTests.Phase0StoreTests.keineUebernahmeFremderReservierung",
)
TONPROBEN = (
    "ChnobelTests.TonpfadTests.englischeBestellungUndBerichtigung",
    "ChnobelTests.TonpfadTests.franzoesischeEinladungUndGruppengroesse",
    "ChnobelTests.TonpfadTests.fragewortUndBindewortGetrenntBuchstabiert",
    "ChnobelTests.TonpfadTests.haltenUndSilbenAlsVerschiedeneAnweisungen",
)
ZIFFERNFELD = "ChnobelUITests.ReiseheftUITests.testZweitesFeldEntfernenUndErsteZifferBehalten"
JAHRESVERGLEICH = "ChnobelUITests.LernmaterialUITests.testJahresvergleichMitAusgangsbildernNachNeustart"
NEUE_TONPROBEN = (
    "ChnobelTests.TonpfadTests.uebergabeZwischenVorlesetasten",
    "ChnobelTests.TonpfadTests.unterbruchOhneAutomatischenNeustart",
    "ChnobelTests.TonpfadTests.formtonEndeUndWiederholung",
)
STIMMENWAHL = "ChnobelTests.TonpfadTests.stimmenwahlOhneSynthese"
QUELLEN = ("d476ff6", "87b835d")
BERICHTE = Path(__file__).resolve().parents[4] / "docs/lehrplan"


def verlange(ok, grund):
    if not ok:
        raise ValueError(grund)


def hashwert(daten):
    return hashlib.sha256(json.dumps(daten, sort_keys=True).encode()).hexdigest()


def binden(daten):
    verlange({k: g["expected"] for k, g in daten.items()} == ANZAHL
             and hashwert(daten) == INVENTAR, "Fremdes oder verändertes Testinventar")
    return {k: expected_rows(g) for k, g in daten.items()}


def zeitwerte():
    # Ausschliesslich zur Verteilung. Historische Resultate zählen nie als Beleg.
    zeiten, fehler, abbruch = {}, set(), set()
    for stand in QUELLEN:
        quelle = BERICHTE / f"ipad-{stand}-b23fde2.json"
        bericht = json.loads(quelle.read_text(encoding="utf-8"))
        verlange(bericht["stand"].startswith(stand), "Zeitquelle verwechselt")
        for eintrag in bericht["einträge"]:
            name = "ChnobelUITests." + eintrag["name"].replace("/", ".")
            ms = round(eintrag["sekunden"] * 1000)
            verlange(ms > 0 and eintrag["ergebnis"] in ("passed", "failed"), "Zeitwert")
            zeiten[name] = max(ms, zeiten.get(name, 0))
            if eintrag["ergebnis"] == "failed":
                fehler.add(name)
        abbruch.update("ChnobelUITests." + n.replace("/", ".") for n in bericht["ohneAbschluss"])
    return zeiten, fehler, abbruch


def erweiterung():
    # Nur die verdichteten Messwerte, kein Geräteprotokoll und keine
    # Antworten. Die Blob-ID bindet auch die Herkunft der Messwerte.
    daten = (BERICHTE / "ipad-zeitwerte-115.json").read_bytes()
    objekt = b"blob %d\0" % len(daten) + daten
    verlange(hashlib.sha1(objekt, usedforsecurity=False).hexdigest() ==
             "18007215d0681b709d8c2e5985d3d67a360d4732", "Andere Zeitquelle")
    bericht = json.loads(daten)
    zeiten, fehler = {}, set()
    for z in bericht["zeilen"]:
        name = "ChnobelUITests." + z["name"].replace("/", ".")
        verlange(name not in zeiten and type(z["maxMS"]) is int and z["maxMS"] > 0
                 and 0 <= z["fehlgeschlagen"] <= z["beendet"], "Messwerte")
        zeiten[name] = z["maxMS"]
        if z["fehlgeschlagen"]:
            fehler.add(name)
    verlange(len(zeiten) == 142 and len(fehler) == 25, "Unvollständige Messreihe")
    return zeiten, fehler


def einzelproben():
    daten = (BERICHTE / "ipad-zeitwerte-116.json").read_bytes()
    verlange(hashlib.sha256(daten).hexdigest() ==
             "425d981e7c54b916e0add8e65db022e87b50edb003c9d6ff099e8a6b9de73063", "Andere Einzelproben")
    bericht = json.loads(daten)
    zeiten, fehler = {}, set()
    for z in bericht["zeilen"]:
        name = "ChnobelUITests." + z["name"].replace("/", ".")
        verlange(name not in zeiten and type(z["maxMS"]) is int and z["maxMS"] > 0
                 and 0 <= z["fehlgeschlagen"] <= z["beendet"], "Einzelzeiten")
        zeiten[name] = z["maxMS"]
        if z["fehlgeschlagen"]:
            fehler.add(name)
    verlange(len(zeiten) == 86 and len(fehler) == 11 and
             sum(z["beendet"] for z in bericht["zeilen"]) == 93 and
             sum(z["fehlgeschlagen"] for z in bericht["zeilen"]) == 12, "Einzelproben fehlen")
    return zeiten, fehler


def verteilen(daten):
    soll = binden(daten)
    zeiten, fehler, abbruch = zeitwerte()
    weitere, auffällig = erweiterung()
    for name, ms in weitere.items():
        zeiten[name] = max(ms, zeiten.get(name, 0))
    neueZeiten, ausfälle = einzelproben()
    for name, ms in neueZeiten.items():
        zeiten[name] = max(ms, zeiten.get(name, 0))
    neu = ausfälle - (auffällig | fehler)
    verlange(len(neu) == 6, "Überschneidungen bei Einzelproben")
    zusätzlich = auffällig - fehler
    verlange(len(zusätzlich) == 15, "Frühere Abweichungen")
    namen = {r["id"] for r in soll["ui"]}
    verlange((set(zeiten) | abbruch | {LESETIPP}) <= namen, "Zeitquelle passt nicht")
    # Grössere der beobachteten Dauern, mindestens sechs Minuten für ungesehene
    # oder fehlgeschlagene Fälle. Kein Testlimit und keine Laufzeitprognose.
    def gewicht(name):
        return max(zeiten.get(name, 360000), 360000 if name in fehler | zusätzlich | neu else 0,
                   900000 if name in abbruch else 0)

    sonder = [r for r in soll["ui"] if not r["name"].startswith("test")]
    verlange(len(sonder) == 10 and all(r["module"] + "." + r["suite"] == REGISTRIERT
             for r in sonder), "Unerwartete explizite Registrierung")
    # Halte die 249 bisherigen Zuordnungen für den historischen Vergleich stabil.
    # Die neue Fallfrage erhält ihren eigenen Platz im kürzesten UI-Teil.
    zusatz = [r for r in soll["ui"] if r["id"] == FALLFRAGE]
    verlange(len(zusatz) == 1, "Fallfrage fehlt oder ist doppelt")
    leseproben = [r for r in soll["ui"] if r["id"] in NACHLESEN]
    verlange(Counter(r["id"] for r in leseproben) == Counter(NACHLESEN), "Leseübungen unvollständig")
    rechenproben = [r for r in soll["ui"] if r["id"] in RECHENWEGE]
    verlange(Counter(r["id"] for r in rechenproben) == Counter(RECHENWEGE), "Rechenwege unvollständig")
    lektionen = [r for r in soll["ui"] if r["id"] in LEKTIONSWEGE]
    verlange(Counter(r["id"] for r in lektionen) == Counter(LEKTIONSWEGE), "Lektionswege unvollständig")
    beispiele = [r for r in soll["ui"] if r["id"] in VERGLEICHE]
    verlange(Counter(r["id"] for r in beispiele) == Counter(VERGLEICHE), "Antwortvergleiche unvollständig")
    praxis = [r for r in soll["ui"] if r["id"] in NACHRICHTEN]
    verlange(Counter(r["id"] for r in praxis) == Counter(NACHRICHTEN), "Praxisproben unvollständig")
    schreibweisen = [r for r in soll["ui"] if r["id"] in SCHREIBWEISEN]
    verlange(len(schreibweisen) == 4 and Counter(r["id"] for r in schreibweisen) == Counter(SCHREIBWEISEN),
             "Schreibweisen unvollständig")
    bildhilfen = [r for r in soll["ui"] if r["id"] in BILDHILFEN]
    verlange(len(set(BILDHILFEN)) == 2 and Counter(r["id"] for r in bildhilfen) == Counter(BILDHILFEN),
             "Bildhilfen unvollständig oder doppelt")
    rechenstart = [r for r in soll["ui"] if r["id"] in RECHENSTART]
    verlange(len(RECHENSTART) == len(set(RECHENSTART)) == 2
             and Counter(r["id"] for r in rechenstart) == Counter(RECHENSTART),
             "Rechenstart unvollständig oder doppelt")
    waage = [r for r in soll["ui"] if r["id"] in RECHENWAAGE]
    verlange(len(RECHENWAAGE) == len(set(RECHENWAAGE)) == 2
             and Counter(r["id"] for r in waage) == Counter(RECHENWAAGE),
             "Rechenwaage unvollständig oder doppelt")
    schreibstart = [r for r in soll["ui"] if r["id"] in SCHREIBSTART]
    verlange(len(SCHREIBSTART) == len(set(SCHREIBSTART)) == 2
             and Counter(r["id"] for r in schreibstart) == Counter(SCHREIBSTART),
             "Schreibstart unvollständig oder doppelt")
    bilder = [r for r in soll["ui"] if r["id"] in ZAEHLBILDER]
    verlange(len(ZAEHLBILDER) == len(set(ZAEHLBILDER)) == 2
             and Counter(r["id"] for r in bilder) == Counter(ZAEHLBILDER),
             "Zählbilder unvollständig oder doppelt")
    fachwahl = [r for r in soll["ui"] if r["id"] in FACHWAHL]
    verlange(len(FACHWAHL) == len(set(FACHWAHL)) == 2
             and Counter(r["id"] for r in fachwahl) == Counter(FACHWAHL),
             "Fachwahl unvollständig oder doppelt")
    skizzen = [r for r in soll["ui"] if r["id"] in HAUSSKIZZEN]
    verlange(len(HAUSSKIZZEN) == len(set(HAUSSKIZZEN)) == 2
             and Counter(r["id"] for r in skizzen) == Counter(HAUSSKIZZEN),
             "Hausskizzen unvollständig oder doppelt")
    rueckwege = [r for r in soll["ui"] if r["id"] in RUECKWEGE]
    verlange(len(RUECKWEGE) == len(set(RUECKWEGE)) == 2
             and Counter(r["id"] for r in rueckwege) == Counter(RUECKWEGE),
             "Rückwege unvollständig oder doppelt")
    schreibproben = [r for r in soll["ui"] if r["id"] in SCHREIBPROBEN]
    verlange(len(SCHREIBPROBEN) == len(set(SCHREIBPROBEN)) == 2
             and Counter(r["id"] for r in schreibproben) == Counter(SCHREIBPROBEN),
             "Schreibproben unvollständig oder doppelt")
    testprofile = [r for r in soll["ui"] if r["id"] in TESTPROFILE]
    verlange(len(TESTPROFILE) == len(set(TESTPROFILE)) == 2
             and Counter(r["id"] for r in testprofile) == Counter(TESTPROFILE),
             "Testprofile unvollständig oder doppelt")
    jahresvergleich = [r for r in soll["ui"] if r["id"] == JAHRESVERGLEICH]
    verlange(len(jahresvergleich) == 1, "Jahresvergleich fehlt oder ist doppelt")
    ziffernfeld = [r for r in soll["ui"] if r["id"] == ZIFFERNFELD]
    verlange(len(ziffernfeld) == 1, "Ziffernfeld fehlt oder ist doppelt")
    gebundene_ui = (jahresvergleich + ziffernfeld + sonder + zusatz + leseproben + rechenproben + lektionen + beispiele
                    + praxis + schreibweisen + bildhilfen + rechenstart + waage + schreibstart + bilder + fachwahl + skizzen + rueckwege + schreibproben + testprofile)
    bloecke = [sonder] + [[r] for r in soll["ui"] if r not in gebundene_ui]
    def rang(block):
        return (-sum(gewicht(r["id"]) for r in block), block[0]["id"])

    # Globale Swift-Tests haben keinen Suite-Teil im Namen. Wähle sie gemeinsam
    # über das Modul und nimm die vier benannten Suites nur in den Folgeteilen auf.
    frei = [r for r in soll["swiftdata"] if not r["suite"]]
    gebunden = [r for r in soll["swiftdata"] if r["suite"] and r["id"] not in TONPROBEN + HEFTSTART + NEUE_TONPROBEN]
    verlange(len(frei) == 13 and {r["suite"] for r in gebunden} == set(SUITES), "Swift-Suiten")
    folgen = [{"swiftdata": frei, "ui": []}]
    folgen.extend({"swiftdata": gebunden[i::BISHER - 1], "ui": []} for i in range(BISHER - 1))
    zeit = [0] * BISHER
    risiko = [0] * BISHER
    def kategorie(block):
        ids = {r["id"] for r in block}
        if ids & abbruch:
            return 0
        if ids & fehler:
            return 1
        if ids & zusätzlich:
            return 2
        return 3 if ids & neu else 4

    # Zuerst die zwei Abbrüche getrennt verteilen. Die drei Gruppen
    # früherer Fehler bleiben auch bei gleichen Methodennamen disjunkt.
    grenze = (ANZAHL["ui"] - len(jahresvergleich) - len(ziffernfeld) - len(RECHENWEGE) - len(LEKTIONSWEGE) - len(VERGLEICHE) - len(NACHRICHTEN)
              - len(SCHREIBWEISEN) - len(BILDHILFEN) - len(RECHENSTART) - len(RECHENWAAGE)
              - len(SCHREIBSTART) - len(ZAEHLBILDER) - len(FACHWAHL) - len(HAUSSKIZZEN) - len(RUECKWEGE) - len(SCHREIBPROBEN) - len(TESTPROFILE) + BISHER - 1) // BISHER
    for block in sorted(bloecke, key=lambda b: (kategorie(b), rang(b))):
        heikel = kategorie(block) < 4
        platz = [i for i in range(BISHER) if len(folgen[i]["ui"]) + len(block) <= grenze]
        verlange(platz, "Zusammenhängender Testblock passt in keine Folge")
        index = min(platz, key=lambda i: (risiko[i] if heikel else 0, zeit[i], i))
        folgen[index]["ui"].extend(block)
        zeit[index] += -rang(block)[0]
        risiko[index] += int(heikel)
    index = min(range(BISHER), key=lambda i: (len(folgen[i]["ui"]), zeit[i], i))
    verlange(index == 2 and len(folgen[index]["ui"]) < grenze, "Platz für Fallfrage")
    folgen[index]["ui"].extend(zusatz)
    # Alle bisherigen Methoden bleiben an ihrem Platz. In den ersten
    # drei Gruppen ist jeweils genau ein Platz bis zur Obergrenze frei.
    for i, name in enumerate(NACHLESEN):
        verlange(len(folgen[i]["ui"]) == grenze - 1, "Platz für Leseübungen")
        folgen[i]["ui"].append(next(r for r in leseproben if r["id"] == name))
    # Die 213 bisherigen UI-Methoden behalten ihre Gruppe.
    for i, name in enumerate(RECHENWEGE, 3):
        verlange(len(folgen[i]["ui"]) == grenze, "Platz für Rechenwege")
        folgen[i]["ui"].append(next(r for r in rechenproben if r["id"] == name))
    for i, name in enumerate(LEKTIONSWEGE, 6):
        verlange(len(folgen[i]["ui"]) == grenze, "Platz für Lektionswege")
        folgen[i]["ui"].append(next(r for r in lektionen if r["id"] == name))
    for i, name in enumerate(VERGLEICHE):
        verlange(len(folgen[i]["ui"]) == grenze, "Platz für Antwortvergleiche")
        folgen[i]["ui"].append(next(r for r in beispiele if r["id"] == name))
    # Die 289 bisherigen Fälle behalten ihre Gruppe und ihre historischen Zuordnungen.
    ton = [r for r in soll["swiftdata"] if r["id"] in TONPROBEN]
    verlange(len(ton) == 4 and Counter(r["id"] for r in ton) == Counter(TONPROBEN)
             and len(praxis) == 24, "Unvollständige Ton- oder Praxisproben")
    # Die neun historischen Gruppen behalten ihre Belegung.
    start = [r for r in soll["swiftdata"] if r["id"] in HEFTSTART]
    verlange(len(start) == 4 and Counter(r["id"] for r in start) == Counter(HEFTSTART),
             "Unvollständige Eröffnungsproben")
    # Zwei genau gebundene Gruppen zu je 14 UI- und vier nativen Fällen.
    # Die Trennung hängt von den Namen ab, nie von der Reihenfolge im Inventar.
    folgen.append({"swiftdata": ton, "ui": [r for r in praxis if r["id"] in NACHRICHTEN[:14]]})
    folgen.append({"swiftdata": start, "ui": [r for r in praxis if r["id"] in NACHRICHTEN[14:]] + schreibweisen})
    # Erst nach der bisherigen Verteilung je eine Bildhilfe an Folge 10 und 11 binden.
    for i, name in enumerate(BILDHILFEN, BISHER):
        verlange(len(folgen[i]["ui"]) == 14, "Bisherige Belegung vor den Bildhilfen")
        folgen[i]["ui"].append(next(r for r in bildhilfen if r["id"] == name))
    # Die bisherigen 300 Fälle sind verteilt. Die beiden Rechenstarts folgen den Bildhilfen.
    for i, name in enumerate(RECHENSTART, BISHER):
        verlange(len(folgen[i]["ui"]) == 15, "Bisherige Belegung vor dem Rechenstart")
        folgen[i]["ui"].append(next(r for r in rechenstart if r["id"] == name))
    # Erst nach den 302 bisherigen Fällen kommen die beiden Aufgaben zur Waage.
    for i, name in enumerate(RECHENWAAGE, BISHER):
        verlange(len(folgen[i]["ui"]) == 16, "Bisherige Belegung vor der Rechenwaage")
        folgen[i]["ui"].append(next(r for r in waage if r["id"] == name))
    # Die bisherigen 304 Fälle bleiben in derselben Folge.
    for i, name in enumerate(SCHREIBSTART, BISHER):
        verlange(len(folgen[i]["ui"]) == 17, "Bisherige Belegung vor dem Schreibstart")
        folgen[i]["ui"].append(next(r for r in schreibstart if r["id"] == name))
    # Die bisherigen 306 Fälle bleiben in derselben Folge.
    for i, name in enumerate(ZAEHLBILDER, BISHER):
        verlange(len(folgen[i]["ui"]) == 18, "Bisherige Belegung vor den Zählbildern")
        folgen[i]["ui"].append(next(r for r in bilder if r["id"] == name))
    # Die bisherigen 308 Fälle bleiben in derselben Folge.
    for i, name in enumerate(FACHWAHL, BISHER):
        verlange(len(folgen[i]["ui"]) == 19, "Bisherige Belegung vor der Fachwahl")
        folgen[i]["ui"].append(next(r for r in fachwahl if r["id"] == name))
    # Die bisherigen 310 Fälle bleiben in derselben Folge.
    for i, name in enumerate(HAUSSKIZZEN, BISHER):
        verlange(len(folgen[i]["ui"]) == 20, "Bisherige Belegung vor den Hausskizzen")
        folgen[i]["ui"].append(next(r for r in skizzen if r["id"] == name))
    # Die bisherigen 312 Fälle bleiben in derselben Folge.
    for i, name in enumerate(RUECKWEGE, BISHER):
        verlange(len(folgen[i]["ui"]) == 21, "Bisherige Belegung vor den Rückwegen")
        folgen[i]["ui"].append(next(r for r in rueckwege if r["id"] == name))
    # Die bisherigen 314 Fälle bleiben in derselben Folge.
    for i, name in enumerate(SCHREIBPROBEN, BISHER):
        verlange(len(folgen[i]["ui"]) == 22, "Bisherige Belegung vor den Schreibproben")
        folgen[i]["ui"].append(next(r for r in schreibproben if r["id"] == name))
    # Die bisherigen 316 Fälle bleiben in derselben Folge.
    for i, name in enumerate(TESTPROFILE, BISHER):
        verlange(len(folgen[i]["ui"]) == 23, "Bisherige Belegung vor den Testprofilen")
        folgen[i]["ui"].append(next(r for r in testprofile if r["id"] == name))
    # Erst die bisherige Verteilung vollständig nachbilden. So verändert die
    # Sortierung der drei neuen Tonproben keine der übrigen Swift-Zuordnungen.
    verlange([len(f["ui"]) for f in folgen] == [24] * 11 and
             [len(f["swiftdata"]) for f in folgen] == [13, 5] + [4] * 9,
             "Andere Ausgangsbelegung vor Folge zwölf")
    neue_töne = [r for r in soll["swiftdata"] if r["id"] in NEUE_TONPROBEN]
    verlange(len(set(NEUE_TONPROBEN)) == 3 and
             Counter(r["id"] for r in neue_töne) == Counter(NEUE_TONPROBEN),
             "Neue Tonproben unvollständig oder doppelt")

    def verlegen(nummer, art, namen):
        quelle = folgen[nummer - 1][art]
        treffer = [r for r in quelle if r["id"] in namen]
        verlange(Counter(r["id"] for r in treffer) == Counter(namen),
                 f"Andere Ausgangsgruppe für Verlegung aus Folge {nummer}")
        folgen[nummer - 1][art] = [r for r in quelle if r["id"] not in namen]
        return treffer

    # Die neue Folge braucht mindestens 14 Bedienfälle und vier native
    # Prüfungen. Genau 13 alte Bedienfälle und die Stimmenwahl wechseln.
    stimmenwahl = verlegen(2, "swiftdata", (STIMMENWAHL,))
    zehn = verlegen(10, "ui", NACHRICHTEN[8:14])
    elf = verlegen(11, "ui", NACHRICHTEN[14:21])
    folgen.append({"swiftdata": stimmenwahl + neue_töne, "ui": zehn + elf + jahresvergleich + ziffernfeld})
    verlange(all(14 <= len(f["ui"]) <= 24 and 4 <= len(f["swiftdata"]) <= 13 for f in folgen),
             "Grösse der Diagnosegruppen")
    verlange(len(folgen) == FOLGEN, "Falsche Gruppenzahl")
    for gruppe in GRUPPEN:
        verlange(Counter(r["id"] for f in folgen for r in f[gruppe])
                 == Counter(r["id"] for r in soll[gruppe]), "Unvollständige Verteilung")
    return [{g: {"definitions": sorted(f[g], key=lambda r: r["id"]), "expected": len(f[g])}
             for g in GRUPPEN} for f in folgen]


def filterliste(folge):
    filterwerte = []
    ausnahmen = []
    for g in GRUPPEN:
        zeilen = expected_rows(folge[g])
        if g == "ui":
            # Die Definitionen bleiben nach Kennung sortiert. Nur der Filter hängt
            # die Testprofile an die unveränderte Reihenfolge der bisherigen Fälle.
            paare = (RECHENSTART, RECHENWAAGE, SCHREIBSTART, ZAEHLBILDER, FACHWAHL, HAUSSKIZZEN, RUECKWEGE, SCHREIBPROBEN, TESTPROFILE)
            nachrang = {name: rang for rang, paar in enumerate(paare, 1) for name in paar}
            zeilen = sorted(zeilen, key=lambda r: nachrang.get(r["id"], 0))
        if g == "swiftdata" and all(not r["suite"] for r in zeilen):
            filterwerte.append("ChnobelTests")
            ausnahmen = ["-skip-testing:ChnobelTests/" + s for s in SUITES]
            continue
        for r in zeilen:
            if r["id"].startswith(REGISTRIERT + "."):
                argument = REGISTRIERT.replace(".", "/")
                if argument in filterwerte:
                    continue
            else:
                argument = r["id"].replace(".", "/")
                if r["framework"] == "swift-testing":
                    argument += "()"
            filterwerte.append(argument)
    return ["-only-testing:" + f for f in filterwerte] + ausnahmen


def nachlauf():
    daten = (BERICHTE / "ipad-zeitwerte-117.json").read_bytes()
    verlange(hashlib.sha256(daten).hexdigest() ==
             "6cfe7b1ebe43c60aff89e25a49201054bba54629c55f6924a089cb1d969630c2", "Anderer Nachlauf")
    bericht = json.loads(daten)
    zeilen = bericht["einträge"]
    def name(eintrag):
        return "ChnobelUITests." + eintrag.replace("/", ".")
    alle = {name(z["name"]) for z in zeilen}
    fehler = {name(z["name"]) for z in zeilen if z["ergebnis"] == "failed"}
    offen = {name(n) for n in bericht["ohneAbschluss"]}
    verlange(len(alle) == len(zeilen) == 67 and len(fehler) == 10 and len(offen) == 1
             and not alle & offen and bericht["begonnen"] == 68, "Nachlauf unvollständig")
    return alle, fehler, offen


def kennzahlen(folgen):
    zeiten, fehler, abbruch = zeitwerte()
    weitere, auffällig = erweiterung()
    separat, einzel = einzelproben()
    gemessen, ergänzung, letzter = nachlauf()
    gruppe = einzel | auffällig | fehler
    verlange(gemessen <= (set(zeiten) | set(weitere) | set(separat)) and
             len(ergänzung - gruppe) == 2, "Abweichung der Zeitquellen")
    for n, f in enumerate(folgen, 1):
        namen = {r["id"] for r in expected_rows(f["ui"])}
        yield {"folge": n, "inventar": hashwert(f), "ui": len(namen),
               "nativ": len(expected_rows(f["swiftdata"])),
               "mitZeit": len(namen & set(zeiten)), "mitFehler": len(namen & fehler),
               "mitZusatzfehler": len(namen & (auffällig - fehler)),
               "alleFehler": len(namen & (auffällig | fehler)),
               "alleZeitwerte": len(namen & (set(zeiten) | set(weitere))),
               "neueFehler": len(namen & (einzel - (auffällig | fehler))),
               "vereinigtFehler": len(namen & (einzel | auffällig | fehler)),
               "vereinigtZeiten": len(namen & (set(zeiten) | set(weitere) | set(separat))),
               "nachlauf": sorted(namen & (ergänzung - gruppe)),
               "nachprüfen": sorted(namen & (gruppe | ergänzung)),
               "unterbrochen": sorted(namen & (abbruch | letzter)),
               "mitAbbruch": len(namen & abbruch), "lesetipp": LESETIPP in namen}


if __name__ == "__main__":
    for zeile in kennzahlen(verteilen(inventory())):
        print(json.dumps(zeile, sort_keys=True))
