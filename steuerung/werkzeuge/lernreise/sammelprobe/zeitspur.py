"""Lokale Zuordnung der neun Intel-Einstiege. Keine Freigabe oder erneute Ausführung."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import sys


FÄLLE = (
    "ChnobelUITests/ReiseheftUITests/testLuzernRouteBelongsToProfileAfterRestart",
    "ChnobelUITests/LernmaterialUITests/testSelbstSchreibenBleibtVonDerKurzantwortGetrennt",
    "ChnobelUITests/LernmaterialUITests/testAntwortformInHausaufgabeOhneAbgabeUeben",
    "ChnobelUITests/LernmaterialUITests/testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung",
    "ChnobelUITests/LernmaterialUITests/testSchreibprobeNachFehlversuchBerichtigen",
    "ChnobelUITests/LernmaterialUITests/testSchreibprobeSchutzUndWechselOhneUebernahme",
    "ChnobelUITests/LernmaterialUITests/testVomKurzterminZurAnderenAufgabeOhneVorweggenommeneAntwort",
    "ChnobelUITests/LernreiseUITests/testStartMitFehlenderStoreIDBleibtGesperrt",
    "ChnobelUITests/LernreiseUITests/testDoppelteTestkennungOeffnetKeinProfil",
)
ZEILE = re.compile(r"^(?:\d{4}-\d\d-\d\dT[\d:.]+Z )?"
                   r"(EINSTIEG-STAND-V1|ZEITSPUR-V1|EINSTIEG-SPUR-V1|EINSTIEG-V1) (.*)$")
SCHRITTE = ("xcodebuild", "summary", "tests", "abgleich")


def verlange(gültig):
    if not gültig:
        raise ValueError("Unvollständige oder widersprüchliche Messung")


def eindeutig(paare):
    obj = dict(paare)
    verlange(len(obj) == len(paare))
    return obj


def lesen(zeilen):
    for zeile in zeilen:
        m = ZEILE.fullmatch(zeile.rstrip("\r\n"))
        if m:
            wert = json.loads(m[2], object_pairs_hook=eindeutig)
            verlange(isinstance(wert, dict))
            yield m[1], wert


def auswerten(zeilen, produkt):
    """Nur Namen aus der festen Auswahl, Laufzeit, Status und überprüfte Zeilennummern."""
    verlange(re.fullmatch(r"[0-9a-f]{40}", produkt))
    werte = iter(lesen(zeilen))

    def nimm(kennung, pos=None):
        name, daten = next(werte, (None, None))
        verlange(kennung == name)
        if pos is not None:
            verlange(type(daten["position"]) is int and daten["position"] == pos)
        return daten

    messungen = []
    for i in range(1, 10):
        verlange(nimm("EINSTIEG-STAND-V1", i)["schritt"] == "start")
        zeit = nimm("ZEITSPUR-V1", i)
        spur = nimm("EINSTIEG-SPUR-V1", i)
        schritt = nimm("EINSTIEG-STAND-V1", i)["schritt"]
        verlange(schritt in SCHRITTE)
        messungen.append((zeit, spur, schritt))

    ende = nimm("EINSTIEG-V1")
    verlange(next(werte, None) is None and ende["produkt"] == produkt and ende["freigabe"] is False)
    verlange(isinstance(ende["resultate"], list) and len(ende["resultate"]) == len(FÄLLE))
    liste = []
    for fall, (t, spur, schritt), z in zip(FÄLLE, messungen, ende["resultate"], strict=True):
        verlange(z["fall"] == fall and z["schritt"] == schritt and type(z["bestanden"]) is bool)
        verlange(isinstance(z["spur"], list) and len(z["spur"]) <= 36
                 and all(x in ("start", "vordergrund", "profil", "station", "treffer",
                               "bereit", "tap", "klasse", "offen") for x in z["spur"]))
        for k in ("zeilen", "startzeilen", "zuordnungUnklar", "spur"):
            verlange((k in spur) == (k in z) and type(spur.get(k)) is type(z.get(k))
                     and spur.get(k) == z.get(k))
        for art in ("zeilen", "startzeilen"):
            zahlen = z.get(art, [])
            verlange(isinstance(zahlen, list) and all(type(n) is int for n in spur.get(art, []))
                     and all(type(n) is int and 1 <= n <= 99999 for n in zahlen)
                     and zahlen == sorted(set(zahlen)))
        verlange(type(z.get("zuordnungUnklar", False)) is bool)
        verlange(t["limit"] == 600000 and type(t["limit"]) is int
                 and type(t["ms"]) is int and t["ms"] >= 0)
        ausgang = t["ausgang"]
        verlange(ausgang in ("beendet", "Abbruch", "Fehler", "Zeitgrenze"))
        spät = t["ms"] > 600000 or ausgang == "Zeitgrenze"
        verlange(t["zuLang"] is spät)
        nach = spät or ausgang != "beendet"
        verlange(("nachmessung" in z) == nach)
        vollständig = z["nachmessung"]["vollständigNachFrist"] if nach else False
        verlange(type(vollständig) is bool and not (nach and z["bestanden"]))
        if ausgang in ("Zeitgrenze", "Abbruch"):
            verlange(schritt == "xcodebuild")
        if vollständig or z["bestanden"]:
            verlange(ausgang == "beendet" and schritt == "abgleich"
                     and not any(z.get(a) for a in ("zeilen", "startzeilen", "zuordnungUnklar", "baumhinweis")))
        if z["bestanden"]:
            befund = "fristgerecht"
        elif vollständig:
            befund = "erst_nach_frist"
        elif ausgang == "Zeitgrenze":
            befund = "zeitabbruch"
        elif z.get("zuordnungUnklar"):
            befund = "unklar"
        elif z["zeilen"] or z.get("startzeilen"):
            befund = "pruefstelle"
        else:
            befund = "ohne_erfolgsnachweis"
        liste.append(dict(fall=fall, ms=t["ms"], überFrist=spät, befund=befund,
                          zeilen=z["zeilen"], startzeilen=z.get("startzeilen", [])))
    anzahl = Counter(x["befund"] for x in liste)
    verlange(ende["bestanden"] is (anzahl["fristgerecht"] == len(FÄLLE)))
    return dict(produkt=produkt, freigabe=False, anzahl=dict(anzahl), messungen=liste)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("protokoll", type=Path)
    parser.add_argument("produkt")
    args = parser.parse_args()
    try:
        with args.protokoll.open(encoding="utf-8") as f:
            ergebnis = auswerten(f, args.produkt)
    except (OSError, ValueError, KeyError, TypeError, RecursionError):
        sys.exit("Zuordnung der neun Bedienproben nicht belegt.")
    print(json.dumps(ergebnis, ensure_ascii=False, indent=2))
