"""Zweites Aufgabenheft, zwei unterschiedliche Irrwege und Zeitrechnungen prüfen."""
from collections import Counter
from pathlib import Path
import re
import sys


def prüfen(ok, wo):
    if not ok:
        raise ValueError(wo)


def zeit(uhr):
    h, m = map(int, uhr.split(":"))
    return 60 * h + m


def ab(minuten):
    h, m = divmod(minuten, 60)
    return f"{h:02}:{m:02}"


def dauer(minuten):
    return f"{minuten} Minuten"


def lauf(basis):
    ordner = basis / "produkt/Packages/Sources/TaskEngine"
    swift = (ordner / "Reisewerkstatt.swift").read_text(encoding="utf-8")
    daten = swift.split('static let daten = #"""\n', 1)[1].split('\n    """#', 1)[0]
    karten = [z.strip().split("|") for z in daten.splitlines()]
    fahrplan = (ordner / "Fahrplan.swift").read_text(encoding="utf-8")
    orte = re.findall(r'\.init\(ort: "([^"]+)"', fahrplan)
    heft = (basis / "docs/lehrplan/reiseaufgaben.md").read_text(encoding="utf-8")
    seiten = heft.split("\n### ")[1:]
    prüfen(len(karten) == len(orte) == len(seiten) == 36, "Umfang")
    prüfen(len({k[3] for k in karten}) == 36, "Doppelung")
    lösungen = [
        f"{3 + 2} Kinder", "Die Blume", "Ring", f"{6 - 2} Enten", "Der Schwan", "Laut",
        f"{10 - 6} Plätze", str(9 + 3), f"{9 + 7} Koffer", f"{12 - 5} Kinder", str(8 - 3), f"{6 + 9} Personen",
        min(u for u in ("07:10", "07:40") if u >= "07:15"), dauer(zeit("08:05") - zeit("07:40")),
        ab(zeit("11:48") + 17), min(u for u in ("10:05", "10:35") if u >= "10:08"),
        dauer(zeit("11:10") - zeit("10:35")), ab(zeit("08:54") + 19),
        min((36, "Linde"), (32, "Ahorn"), (33, "Tanne"))[1],
        min(u for u in ("09:37", "09:40", "09:50") if zeit(u) >= zeit("09:32") + 7),
        dauer(zeit("10:02") - zeit("09:12")), min((44 - 10, "Blau"), (47 - 20, "Grün"), (46 - 16, "Weiss"))[1],
        min(u for u in ("13:55", "14:00", "14:12") if zeit(u) >= zeit("13:47") + 9),
        dauer(zeit("14:25") - zeit("13:20")),
        ab(zeit("16:52") + 14 - 4), ab(next(t for t in range(zeit("16:54"), 1440, 15) if t >= zeit("17:02") + 9)),
        dauer(zeit("17:24") + 26 - zeit("17:09") - 31),
        ab(zeit("11:56") + 11 - 4), ab(next(t for t in range(zeit("11:55"), 1440, 8) if t >= zeit("12:03") + 6)),
        dauer(zeit("13:00") - zeit("12:11") - 32 - 9),
        ab(zeit("18:05") - 28 - 9), dauer(zeit("18:05") - zeit("17:50") - 9),
        "Rot um " + dauer((27 + 19) - (32 + 11)), ab(zeit("16:12") - 29 - 8),
        dauer(zeit("16:12") - zeit("15:58") - 3 - 8), "Stern um " + dauer((30 + 12) - (34 + 6))
    ]
    ziele = Counter()
    gegen = 0
    wechsel = 0
    for i, (eintrag, ort, seite, lösung) in enumerate(zip(karten, orte, seiten, lösungen, strict=True)):
        klasse, route, halt, frage, a, b, c, ziel, tipp1, tipp2, weg = eintrag
        z = int(ziel)
        prüfen([klasse, route, halt] == [str(1 + i // 6), "zug" if i % 6 < 3 else "schiff", str(i % 3)], i)
        prüfen(len(set((a, b, c))) == 3 and [a, b, c][z] == lösung and tipp1 != tipp2, i)
        prüfen(frage not in fahrplan and (f"## Klasse {klasse}\n" in heft), i)
        for erster in range(3):
            if erster == z:
                continue
            for zweiter in range(3):
                prüfen((lösung == [a, b, c][zweiter]) == (zweiter == z), (i, erster, zweiter))
                wechsel += 1
        ziele[z] += 1
        kopf = f"{route.title()} · Halt {int(halt) + 1} · {ort}"
        felder = [kopf, frage, f"- **A** {a}", f"- **B** {b}", f"- **C** {c}",
                  tipp1, tipp2, f"**{'ABC'[z]} · {lösung}**", weg]
        for j, hilfe in zip([x for x in range(3) if x != z], [tipp1, tipp2], strict=True):
            prüfen(f"<summary>Hinweis zu {'ABC'[j]}</summary>\n\n{hilfe}\n" in seite, i)
        def passt(blatt):
            return (blatt.startswith(kopf + "\n\n" + frage + "\n\n")
                    and "\n".join(felder[2:5]) + "\n" in blatt
                    and all("\n\n" + f + "\n\n" in blatt for f in felder[5:])
                    and blatt.count("<details>") == blatt.count("</details>") == 4)

        prüfen(passt(seite), i)
        for feld in felder:
            kopie = seite.replace(feld, feld[0] + "?" + feld[1:], 1)
            prüfen(not passt(kopie), (i, feld))
            gegen += 1
    prüfen(ziele == {0: 12, 1: 12, 2: 12} and gegen == 324, "Positionen")
    print("REISEPROBE-V1", len(karten), len(karten) * 2, wechsel, gegen)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
