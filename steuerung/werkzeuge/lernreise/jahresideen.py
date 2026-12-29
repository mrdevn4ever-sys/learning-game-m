"""Offener Test der Ideenpaare und acht Rechnungen, ohne Lernstandsurteil."""
import json
import re
import sys
from pathlib import Path
from statistics import mean, median

# Auswahl aus einer getrennten Lesung von Frage und beiden Texten ohne Schlüssel.
# In der Reihenfolge der 64 bisherigen Jahresaufträge. Kein Freigabevotum.
LESUNG = "1111011100000101110001010001110010001111010010010000101010011111"


def einmal(einträge):
    if len(dict(einträge)) != len(einträge):
        raise ValueError("Doppelte Kennung")
    return dict(einträge)


def lesen(ordner, datei, name):
    text = (ordner / datei).read_text(encoding="utf-8")
    _, block = text.split('let ' + name + ' = #"""')
    return json.loads(block.split('"""#', 1)[0], object_pairs_hook=einmal)


def prüfen(daten, alt):
    if len(daten) != 64 or len(alt) != 64 or set(daten) != {a["bezug"] for a in alt}:
        raise ValueError("Register")
    fragen = set()
    for karte, lösung in zip(alt, LESUNG, strict=True):
        k = karte["bezug"]
        z = daten[k]
        if type(z["richtig"]) is not int or z["richtig"] != int(lösung) or len(z["ideen"]) != 2:
            raise ValueError(k + " Auswahl")
        texte = [z["frage"], *z["ideen"], z["tipp"], z["schritt"], z["grund"], z["weiter"], z["beispiel"]]
        if len(set(texte)) != 8 or not all(type(t) is str and t.strip() == t and 5 <= len(t) <= m
                                           for t, m in zip(texte, (155, 88, 88, 155, 155, 200, 155, 155), strict=True)):
            raise ValueError(k + " Texte")
        for text in texte:
            if "«" in re.sub("«[^«»]+»", "", text) or text.count("«") != text.count("»"):
                raise ValueError(k + " Sprachgrenze")
        for f in (z["frage"], z["weiter"]):
            if not f.endswith("?") or f in fragen or f in (karte["auftrag"], karte["frage"], karte["wechsel"]):
                raise ValueError(k + " Anschluss")
            fragen.add(f)


def rechenprobe(daten, alt):
    def fall(i):
        z = daten[alt[i]["bezug"]]
        return z["frage"], z["ideen"][z["richtig"]], z["grund"]

    def zahlen(text):
        return list(map(int, re.findall("[0-9]+", text)))

    f, a, g = fall(0)
    braun, weiss, korb = zahlen(f)
    gut = [zahlen(a) == [braun + weiss - korb] and "1 weisses" in g]
    f, a, g = fall(9)
    bündel, je, lose, ab = zahlen(f)
    gut.append(zahlen(a) == [bündel*je + lose - ab] and "14 lose" in g)
    f, a, _ = fall(18)
    n, je = zahlen(f)[:2]
    gut.append(n % je == 0 and a == f"Ich brauche {n//je} Beutel.")
    f, a, _ = fall(29)
    weg, alles, anfang, rund = zahlen(f)
    gut.append(alles == anfang and rund > weg and a == f"Ich zähle zum Ergebnis {rund-weg} dazu.")
    f, a, g = fall(40)
    rot, blau = zahlen(f)
    gut.append("Viertel" in f and blau//4 - rot//4 == 2 and "blauen Beutel sind zwei" in a
               and zahlen(g) == [rot, rot//4, blau, blau//4])
    f, a, _ = fall(51)
    *altzeit, neu = zahlen(f)
    zeiten = altzeit[:-1] + [neu]
    gut.append(zahlen(a) == [mean(zeiten)-mean(altzeit), median(zeiten)] and median(altzeit) == median(zeiten))
    f, a, _ = fall(62)
    platz, schon, mehr = zahlen(f)
    gut.append(zahlen(a) == [platz-schon, mehr+schon-platz])
    f, a, g = fall(63)
    l, b, x, y = zahlen(f)
    gut.append(l + b == x + y and zahlen(a) == [2*(l+b), x*y-l*b]
               and zahlen(g)[-2:] == [l*b, x*y])
    if not all(gut):
        raise ValueError(f"Rechenprobe {gut}")
    return len(gut)


def main(root):
    pfad = root / "produkt/Packages/Sources/TaskEngine"
    alt = lesen(pfad, "Jahresinhalt.swift", "inhalt")
    daten = lesen(pfad, "Jahresfrage.swift", "ideenblatt")
    prüfen(daten, alt)
    anzahl = rechenprobe(daten, alt)
    erkannt = 0
    for k, z in daten.items():
        for falsch in (dict(richtig=1-z["richtig"]), dict(richtig=bool(z["richtig"])),
                       dict(ideen=z["ideen"][:1]), dict(schritt=z["tipp"]),
                       dict(weiter=z["frage"]), dict(grund="")):
            try:
                prüfen({**daten, k: {**z, **falsch}}, alt)
            except ValueError:
                erkannt += 1
            else:
                raise ValueError("Gegenprobe " + k)
    print("JAHRESIDEEN-V1", len(daten), 2*len(daten), anzahl, erkannt)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
