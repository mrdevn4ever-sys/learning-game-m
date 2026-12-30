"""Nach der Planung eingetroffene Prüfungen, keine Freigabewertung."""
from collections import Counter
import hashlib
import json

from plan import JAHRESVERGLEICH, NEUE_TONPROBEN, STIMMENWAHL, ZIFFERNFELD
from plan import BERICHTE, FALLFRAGE, GRUPPEN, NACHLESEN, RECHENWEGE, LEKTIONSWEGE, VERGLEICHE, SCHREIBWEISEN, BILDHILFEN, RECHENSTART, RECHENWAAGE, SCHREIBSTART, ZAEHLBILDER, FACHWAHL, HAUSSKIZZEN, RUECKWEGE, SCHREIBPROBEN, TESTPROFILE, NACHRICHTEN, TONPROBEN, HEFTSTART, kennzahlen, verteilen, inventory, verlange


def lesen():
    roh = (BERICHTE / "ipad-zeitwerte-120.json").read_bytes()
    verlange(hashlib.sha256(roh).hexdigest() ==
             "32b7cb75487dc632257d684c6f4fdc77a4b4f7a0ecc79de34804d9379def131c", "Unbekannte Zeitquelle")
    return json.loads(roh)


def zuordnen(folgen, daten):
    lauf1, lauf2 = daten["läufe"]
    einträge = [(nummer, art, z["id"]) for nummer, g in enumerate(folgen, 1)
                for art in GRUPPEN for z in g[art]["definitions"]]
    zusatz = (3, "ui", FALLFRAGE)
    aktuell = {(i, "ui", n) for i, n in enumerate(NACHLESEN, 1)}
    verlange(len(einträge) == len({z[2] for z in einträge}) == 323 and zusatz in einträge,
             "Andere Zuordnung der Fallfrage")
    verlange(len(aktuell) == 3 and aktuell <= set(einträge), "Andere Gruppe der Leseübungen")
    neu = {(i, "ui", n) for i, n in enumerate(RECHENWEGE, 4)}
    verlange(len(neu) == 3 and neu <= set(einträge), "Andere Gruppe der Rechenwege")
    lektionen = {(i, "ui", n) for i, n in enumerate(LEKTIONSWEGE, 7)}
    verlange(len(lektionen) == 3 and lektionen <= set(einträge), "Andere Gruppe der Lektionswege")
    beispiele = {(i, "ui", n) for i, n in enumerate(VERGLEICHE, 1)}
    verlange(len(beispiele) == 3 and beispiele <= set(einträge), "Andere Gruppe der Antwortvergleiche")
    praxis = ({(10, "ui", n) for n in NACHRICHTEN[:8]} | {(10, "swiftdata", n) for n in TONPROBEN}
              | {(11, "ui", n) for n in NACHRICHTEN[21:]} | {(11, "swiftdata", n) for n in HEFTSTART}
              | {(12, "ui", n) for n in NACHRICHTEN[8:21]})
    verlange(len(praxis) == 32 and praxis <= set(einträge), "Andere Gruppe der Praxisproben")
    schrift = {(11, "ui", n) for n in SCHREIBWEISEN}
    verlange(len(schrift) == 4 and schrift <= set(einträge), "Andere Gruppe der Schreibweisen")
    bildhilfen = {(i, "ui", n) for i, n in enumerate(BILDHILFEN, 10)}
    verlange(len(bildhilfen) == 2 and bildhilfen <= set(einträge), "Andere Gruppe der Bildhilfen")
    rechenstart = {(i, "ui", n) for i, n in enumerate(RECHENSTART, 10)}
    verlange(len(rechenstart) == 2 and rechenstart <= set(einträge), "Andere Gruppe beim Rechenstart")
    waage = {(i, "ui", n) for i, n in enumerate(RECHENWAAGE, 10)}
    verlange(len(waage) == 2 and waage <= set(einträge), "Andere Gruppe der Rechenwaage")
    schreibstart = {(i, "ui", n) for i, n in enumerate(SCHREIBSTART, 10)}
    verlange(len(schreibstart) == 2 and schreibstart <= set(einträge), "Andere Gruppe beim Schreibstart")
    bilder = {(i, "ui", n) for i, n in enumerate(ZAEHLBILDER, 10)}
    verlange(len(bilder) == 2 and bilder <= set(einträge), "Andere Gruppe der Zählbilder")
    fachwahl = {(i, "ui", n) for i, n in enumerate(FACHWAHL, 10)}
    verlange(len(fachwahl) == 2 and fachwahl <= set(einträge), "Andere Gruppe der Fachwahl")
    skizzen = {(i, "ui", n) for i, n in enumerate(HAUSSKIZZEN, 10)}
    verlange(len(skizzen) == 2 and skizzen <= set(einträge), "Andere Gruppe der Hausskizzen")
    rueckwege = {(i, "ui", n) for i, n in enumerate(RUECKWEGE, 10)}
    verlange(len(rueckwege) == 2 and rueckwege <= set(einträge), "Andere Gruppe der Rückwege")
    schreibproben = {(i, "ui", n) for i, n in enumerate(SCHREIBPROBEN, 10)}
    verlange(len(schreibproben) == 2 and schreibproben <= set(einträge), "Andere Gruppe der Schreibproben")
    testprofile = {(i, "ui", n) for i, n in enumerate(TESTPROFILE, 10)}
    verlange(len(testprofile) == 2 and testprofile <= set(einträge), "Andere Gruppe der Testprofile")
    ergänzt = {(12, "ui", JAHRESVERGLEICH), (12, "ui", ZIFFERNFELD)} | {(12, "swiftdata", n) for n in NEUE_TONPROBEN}
    verlange(len(folgen) == 12 and len(ergänzt) == 5 and ergänzt <= set(einträge),
             "Andere Gruppe der fünf neuen Prüfungen")
    # Die 74 später hinzugekommenen Prüfungen haben keine historischen Messungen.
    alle = set(einträge) - {zusatz} - aktuell - neu - lektionen - beispiele - praxis - schrift - bildhilfen - rechenstart - waage - schreibstart - bilder - fachwahl - skizzen - rueckwege - schreibproben - testprofile - ergänzt
    vorher = [(z["folge"], z["art"], z["id"]) for z in daten["zuordnung"]["alle"]]
    # Nur die Stimmenwahl wechselt innerhalb der 249 historischen Fälle.
    # Die Quelle muss sie weiterhin in Folge zwei und nur dort ausweisen.
    alt = (2, "swiftdata", STIMMENWAHL)
    aktuell_stimme = (12, "swiftdata", STIMMENWAHL)
    verlange(alt in vorher and aktuell_stimme in alle, "Andere Zuordnung der Stimmenwahl")
    erwartet = (set(vorher) - {alt}) | {aktuell_stimme}
    verlange(len(alle) == len(vorher) == 249 and alle == erwartet
             and len({zeile[2] for zeile in alle}) == 249, "Anderer Geräteplan")
    aktiv = {name: n for n, art, name in alle if art == "ui"}
    gruppen = list(kennzahlen(folgen))
    fehler = {name for g in gruppen for name in g["nachprüfen"]}
    abbruch = {name for g in gruppen for name in g["unterbrochen"]}
    verlange(len(fehler) == 34 and len(abbruch) == 3, "Unvollständiger Ausgangsstand")
    erfasst, mängel = set(), set()

    def methode(name):
        key = "ChnobelUITests." + name.replace("/", ".")
        verlange(key in aktiv, "Unbekannte Oberflächenprüfung")
        return key

    for lauf, stand, anzahl, rot in [(lauf1, "8c83d24", 71, 12), (lauf2, "3abcd4b", 65, 6)]:
        zeilen = lauf["einträge"]
        verlange(lauf["produkt"].startswith(stand) and lauf["ergebnis"] == "failure"
                 and lauf["schritt"]["conclusion"] == "failure"
                 and len(zeilen) == lauf["beendet"] == anzahl and lauf["begonnen"] == anzahl + 1
                 and lauf["fehler"] == rot and len(lauf["ohneAbschluss"]) == 1,
                 "Anderer Ablauf")
        offen = methode(lauf["ohneAbschluss"][0])
        namen = {methode(z["name"]) for z in zeilen}
        verlange(len(namen) == anzahl and offen not in namen and
                 all(0 < z["sekunden"] < 305 * 60 for z in zeilen)
                 and Counter(z["ergebnis"] for z in zeilen) ==
                 Counter(failed=rot, passed=anzahl - rot), "Unvollständige Meldungen")
        abbruch.add(offen)
        erfasst.update(namen)
        mängel.update(methode(z["name"]) for z in zeilen if z["ergebnis"] == "failed")
    fehler.update(mängel)
    verlange(len(erfasst) == 86 and len(mängel) == 14 and len(fehler) == 37 and len(abbruch) == 5,
             "Unvollständiger Nachlauf")
    erg = [{"folge": i, "fehler": sorted(x for x in fehler if aktiv[x] == i),
            "unterbrochen": sorted(x for x in abbruch if aktiv[x] == i)} for i in range(1, 10)]
    verlange(erg == daten["zuordnung"]["gruppen"], "Andere Zuordnung")
    return erg


if __name__ == "__main__":
    for zeile in zuordnen(verteilen(inventory()), lesen()):
        print("NACHPRUEFUNG-V1", json.dumps(zeile, sort_keys=True))
