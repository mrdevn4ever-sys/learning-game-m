"""Gegenrechnungen und Zuordnung der Zusatzaufgaben aus beiden Heftteilen."""
from pathlib import Path
import re
import sys


PAARE = {
    "ma-1-differenz": ((10-4, "10"), (7-5, "7 5")),
    "ma-1-enten": ((9-4, "9 4"), (6-2, "6 2")),
    "ma-1-ergänzen": ((8-3, "8 3"), (10-6, "10 6")),
    "mathematik-1-paare-zusatz": ((6-4, "6 4"), (8-5, "8 5")),
    "mathematik-1-zerlegen-zusatz": ((9-7, "9 7"), (7-3, "7 3")),
    "ma-1-summe": ((9+6, "9 6"), (7+5, "7 5")),
    "ma-1-doppelt": ((2*6, "6"), (2*8, "8")),
    "ma-2-differenz": ((15-8, "15 8"), (32-7, "32 7")),
    "ma-2-doppelt": ((2*27, "27"), (2*35, "35")),
    "ma-2-reihen": ((5*4, "5 4"), (3*7, "3 7")),
    "ma-2-summe": ((37+8, "37 8"), (58+6, "58 6")),
    "ma-2-teilen": ((24/4, "24 4"), (27/3, "27 3")),
    "mathematik-2-spiegel-zusatz": ((2*4, "4"), (14/2, "14")),
    "mathematik-2-zehner-zusatz": ((5*10+3, "5 10 3"), (80/10, "84")),
    "ma-2-ergänzen": ((80-74, "74 80"), (100-87, "87 100")),
    "ma-3-differenz": ((431-97, "431 97"), (684-198, "684 198")),
    "ma-3-ergänzen": ((800-563, "563 800"), (603-479, "479 603")),
    "ma-3-geld": ((500-365, "5 3 65"), (1000-760, "7 60")),
    "ma-3-reihen": ((9*7, "9 7"), (8*6, "8 6")),
    "ma-3-teilen": ((63/7, "63 7"), (72/9, "72 9")),
    "mathematik-3-balken-zusatz": ((13-8, "13 8"), (7*2-4*2, "7 4 2")),
    "mathematik-3-raster-zusatz": ((10-1, "10"), (5+4+1, "5 4")),
    "ma-3-summe": ((5*100+7, "5 7"), (8*100+3*10, "8 3")),
    "ma-4-differenz": ((913-698, "698 913"), (1000-748, "748 1000")),
    "ma-4-geld": ((475+285, "4 75 2 85"), (1000-325-490, "3 25 4 90")),
    "ma-4-reihen": ((7*26, "7 26"), (12*18, "12 18")),
    "ma-4-summe": ((998+57, "998 57"), (783+249, "783 249")),
    "ma-4-teilen": ((432/8, "432 8"), (525/7, "525 7")),
    "mathematik-4-kombinieren-zusatz": ((4*6, "4 6"), (3*2*5, "3 2 5")),
    "mathematik-4-schaetzen-zusatz": ((500+300, "491 308"), (900-400, "936 404")),
    "ma-5-anteil": ((45/5*3, "45"), (56/8*5, "56")),
    "ma-5-fläche": ((9*7, "9 7"), (84/7, "84 7")),
    "ma-5-geld": ((2000-1245, "12 45 20"), (5000-3890, "38 90 50")),
    "ma-5-mittelwert": (((5+8+14)/3, "5 8 14"), ((11+13+16+8)/4, "11 13 16 8")),
    "ma-5-preise": ((1250/5, "5 12 50"), (1680/8, "8 16 80")),
    "ma-5-reihen": ((13*24, "13 24"), (18*32, "18 32")),
    "ma-5-teilen": ((672/8, "672 8"), (864/9, "9 864")),
    "ma-5-uhr": ((60-43+16, "8 43 9 16"), (60-55+60+8, "16 55 18 08")),
    "ma-5-umfang": ((2*(13+6), "13 6"), (46/2-15, "46 15")),
    "mathematik-5-streifen-zusatz": ((16/4*3, "16"), (15/3*2, "")),
    "ma-5-ausgleich": ((3*6/2, "6 2"), ((28-8)/5, "28 8 5")),
    "mathematik-5-komma-zusatz": ((90-84, "0 9 0 84"), (125+8, "1 25 0 08")),
    "ma-6-anteil": ((960/8*3, "960"), (1500/5*3, "1500")),
    "ma-6-ausgleich": ((46+38-59, "46 38 59"), (96-27+13, "13 96 27")),
    "ma-6-fläche": ((32*25, "32 25"), (24*18-6*5, "24 18 6 5")),
    "ma-6-geld": ((10000-6325, "63 25 100"), (5000-1640-1895, "16 40 18 95 50")),
    "ma-6-mittelwert": (((12+14+19+23)/4, "12 14 19 23"), (5*18-15-20-14-19, "18 15 20 14 19")),
    "ma-6-preise": ((42/6*11, "6 42 11"), (54*8/36, "8 36 54")),
    "ma-6-reihen": ((39*26, "39 26"), (21*48, "21 48")),
    "ma-6-teilen": ((1512/18, "1512 18"), (2304/24, "2304 24")),
    "ma-6-uhr": ((2*60+60/4, "2 25"), (3*60/4+18, "0 75 18")),
    "ma-6-umfang": ((2*(14+9), "14 9"), (2*(16+8)-2*(12+12), "16 8 12")),
    "mathematik-6-daten-zusatz": ((9, "13 5 20 8 9"), ((10+16)/2, "4 18 9 16 10 27")),
    "mathematik-6-plaene-zusatz": ((9*200/100, "9 1 200"), (750*100/2500, "750 1 2500")),
}


def lesen(text, merkmal):
    start = '    private static let ' + merkmal + ' = #"""\n'
    if text.count(start) != 1:
        raise ValueError(merkmal)
    s, ende, _ = text.split(start)[1].partition('\n    """#')
    if not ende:
        raise ValueError("Unvollständige Quelle")
    return [z.removeprefix("    ").split("|") for z in s.splitlines()]


def korrekt(f, key, nummer):
    erwartet, zahlen = PAARE[key][nummer]
    return (len(f) == 7 and all(s.strip() for s in f)
            and f[0] == key and int(erwartet) == erwartet and f[1] == str(int(erwartet))
            and f[2].isascii() and f[2].isdigit() and 0 <= int(f[2]) < 10000
            and f[2] == str(int(f[2])) and f[1] != f[2]
            and " ".join(re.findall(r"[0-9]+", f[3])) == zahlen
            and len(set(f[3:])) == 4)


def pruefen(quelle, heft):
    wahl = (quelle / "Lektionswahl.swift").read_text(encoding="utf-8")
    aussage = (quelle / "Lektionsheft.swift").read_text(encoding="utf-8")
    aktiv = [z[0] for text in (wahl, aussage) for z in lesen(text, "inhalt")
             if z[0].startswith(("ma-", "mathematik-"))]
    if len(aktiv) != 54 or set(aktiv) != set(PAARE) or len(PAARE) != 54:
        raise ValueError("Zuordnung der Lernseiten")
    eingaben = lesen(wahl, "reihen")
    n = dict.fromkeys(aktiv, 0)
    fragen = set()
    anzahl = 0
    begleittext = Path(heft).read_text(encoding="utf-8")
    for f in eingaben:
        key = f[0]
        if key not in n or n[key] > 1 or not korrekt(f, key, n[key]):
            raise ValueError(f"Falsche Zusatzrechnung {key}")
        if f[3] in fragen or not all(t in begleittext for t in (f[3], f[5], f[6])):
            raise ValueError(f"Fragetext oder Lernweg {key}")
        fragen.add(f[3])
        for index, wert in [(1, str(int(f[1]) + 1)), (3, f[3]+" 8"), (2, f[1]), (5, ""), (6, f[4])]:
            kopie = f.copy()
            kopie[index] = wert
            if korrekt(kopie, key, n[key]):
                raise ValueError(f"Veränderung unerkannt {key}")
            anzahl += 1
        n[key] += 1
    if set(n.values()) != {2} or len(fragen) != 108 or anzahl != 540:
        raise ValueError("Aufgabenzahl")
    print("HEFTRECHNUNG-V1", len(n), len(fragen), anzahl)


if __name__ == "__main__":
    pruefen(Path(sys.argv[1]), sys.argv[2])
