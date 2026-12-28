"""Zeitlich verteilte Zusatzdiagnose. Ersetzt keine Freigabeprüfung."""
from collections import Counter
import hashlib
import json
from pathlib import Path

from produkt.werkzeuge.ci.phase0_evidence import expected_rows
from produkt.werkzeuge.ci.phase0_snapshot import inventory

STAND = "55092a9625559b08807131dee8483d38c491ad78"
INVENTAR = "a577daf67afad0b5b05c4ac7f7f6d49f66c0a550237749915f134507f38e5de8"
ANZAHL = {"packages": 1332, "swiftdata": 46, "ui": 178}
FOLGEN = 9
GRUPPEN = ("swiftdata", "ui")
REGISTRIERT = "ChnobelUITests.Phase0UITests"
SUITES = ("AblagemessungTests", "Phase0StoreTests", "ProfilfreigabeTests", "TonpfadTests")
LESETIPP = "ChnobelUITests.ReiseheftUITests.testReadingHintReportsTwoPlaybackStarts"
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


def verteilen(daten):
    soll = binden(daten)
    zeiten, fehler, abbruch = zeitwerte()
    namen = {r["id"] for r in soll["ui"]}
    verlange((set(zeiten) | abbruch | {LESETIPP}) <= namen, "Zeitquelle passt nicht")
    # Grössere der beobachteten Dauern, mindestens sechs Minuten für ungesehene
    # oder fehlgeschlagene Fälle. Kein Testlimit und keine Laufzeitprognose.
    def gewicht(name):
        return max(zeiten.get(name, 360000), 360000 if name in fehler else 0,
                   900000 if name in abbruch else 0)

    sonder = [r for r in soll["ui"] if not r["name"].startswith("test")]
    verlange(len(sonder) == 10 and all(r["module"] + "." + r["suite"] == REGISTRIERT
             for r in sonder), "Unerwartete explizite Registrierung")
    bloecke = [sonder] + [[r] for r in soll["ui"] if r not in sonder]
    def rang(block):
        return (-sum(gewicht(r["id"]) for r in block), block[0]["id"])

    # Globale Swift-Tests haben keinen Suite-Teil im Namen. Wähle sie gemeinsam
    # über das Modul und nimm die vier benannten Suites nur in den Folgeteilen auf.
    frei = [r for r in soll["swiftdata"] if not r["suite"]]
    gebunden = [r for r in soll["swiftdata"] if r["suite"]]
    verlange(len(frei) == 13 and {r["suite"] for r in gebunden} == set(SUITES), "Swift-Suiten")
    folgen = [{"swiftdata": frei, "ui": []}]
    folgen.extend({"swiftdata": gebunden[i::FOLGEN - 1], "ui": []} for i in range(FOLGEN - 1))
    zeit = [0] * FOLGEN
    risiko = [0] * FOLGEN
    for block in sorted(bloecke, key=rang):
        heikel = any(r["id"] in fehler | abbruch for r in block)
        index = min(range(FOLGEN), key=lambda i: (risiko[i] if heikel else 0, zeit[i], i))
        folgen[index]["ui"].extend(block)
        zeit[index] += -rang(block)[0]
        risiko[index] += int(heikel)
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


def kennzahlen(folgen):
    zeiten, fehler, abbruch = zeitwerte()
    for n, f in enumerate(folgen, 1):
        namen = {r["id"] for r in expected_rows(f["ui"])}
        yield {"folge": n, "inventar": hashwert(f), "ui": len(namen),
               "nativ": len(expected_rows(f["swiftdata"])),
               "mitZeit": len(namen & set(zeiten)), "mitFehler": len(namen & fehler),
               "mitAbbruch": len(namen & abbruch), "lesetipp": LESETIPP in namen}


if __name__ == "__main__":
    for zeile in kennzahlen(verteilen(inventory())):
        print(json.dumps(zeile, sort_keys=True))
