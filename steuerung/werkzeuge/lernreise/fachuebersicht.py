"""Erzeuge die Fachübersicht aus den gebundenen Lernwegen und Kantonslisten."""
import argparse
import csv
import json
from pathlib import Path
import re

FACH = {
    "deutsch": ("Deutsch", "D"), "mathematik": ("Mathematik", "MA"),
    "englisch": ("Englisch", "E"), "franzoesisch": ("Französisch", "F"),
    "nmg": ("Natur, Mensch, Gesellschaft", "NMG"),
    "informatik": ("Medien und Informatik", "MI"), "musik": ("Musik", "MU"),
    "gestalten": ("Bildnerisches Gestalten", "BG"),
    "technik": ("Textiles und Technisches Gestalten", "TTG"),
    "sport": ("Bewegung und Sport", "BS"), "bne": ("Zusammenleben und Umwelt", None)
}


def prüfe(ok, ort):
    if not ok:
        raise ValueError(ort)


def lese(root, name):
    return (root / "produkt/Packages/Sources/TaskEngine" / (name + ".swift")).read_text(encoding="utf-8")


def inhalt(root, name):
    return json.loads(lese(root, name).split('#"""')[1].split('"""#')[0])


def gruppen(root):
    text = lese(root, "Lernpfad")
    fälle = re.split(r"case \(\.(\w+), ([1-6])\):", text)[1:]
    pläne, seiten, lektionen = {}, {}, set()
    for fach, klasse, teil in zip(fälle[::3], fälle[1::3], fälle[2::3]):
        key = (fach, int(klasse))
        prüfe(key not in pläne and fach in FACH, key)
        pläne[key] = []
        for titel, ids in re.findall(r'Gruppe\("([^"]+)",\s*"[^"]+",\s*(\[[^\]]+\])\)', teil):
            liste = json.loads(ids)
            prüfe(liste and titel and set(liste).isdisjoint(lektionen), key)
            seiten[liste[0]] = liste
            lektionen.update(liste)
            pläne[key].append((titel, liste[0]))
        prüfe(pläne[key] and len(pläne[key]) == teil.count("Gruppe("), key)
    prüfe((len(pläne), len(seiten), len(lektionen)) == (62, 147, 390), "Lernwege")
    prüfe(sum(map(len, seiten.values())) == 390, "Doppelte Lektion")
    return pläne, seiten


def prüfe_fragen(root, seiten):
    schlüssel = {f"modul-v1-{v}-{z}": z for z in seiten for v in "AB"}
    hilfen, fragen, hinweise = set(), {}, set()
    for art in ("SpracheZahl", "Welt", "Praxis"):
        for zeile in lese(root, "Modulfragen" + art).splitlines():
            if "|" not in zeile:
                continue
            f = [s.strip() for s in zeile.split("|")]
            prüfe(len(f) == 9 and all(f) and len(set(f[3:6])) == 3, zeile)
            prüfe(f[8].count("~") == 1 and all(t.strip() for t in f[8].split("~")), f[0])
            code = f"modul-v1-{f[1]}-{f[0]}"
            prüfe(code in schlüssel and code not in fragen, code)
            fragen[code] = f
    for zeile in lese(root, "Modulbeispiele").splitlines():
        if "|" in zeile:
            code, seite, beispiel = zeile.split("|")
            prüfe(code in schlüssel and code not in hilfen and beispiel.strip(), code)
            prüfe(seite in seiten[schlüssel[code]], seite)
            hilfen.add(code)
    for h in inhalt(root, "Modulhinweistext"):
        code = h["id"]
        prüfe(code in fragen and code not in hinweise and h["frage"] == fragen[code][2], code)
        prüfe(len(h["wege"]) == 2 and {w["wahl"] for w in h["wege"]} == set(fragen[code][4:6]), code)
        prüfe(all(w["text"].strip() for w in h["wege"]), code)
        hinweise.add(code)
    prüfe(set(fragen) == hilfen == hinweise == set(schlüssel), "Grundpaar")
    transfer = set()
    for t in inhalt(root, "Modulinhalt"):
        z = t["abschnitt"]
        prüfe(z in seiten and z not in transfer and t["basis"] in ("A", "B"), z)
        prüfe(all(t[f].strip() for f in ("tipp", "grund", "anschluss", "vergleich", "beispiel",
                                        "frage", "hinweis1", "hinweis2")), z)
        prüfe(len({t["richtig"], t["falsch1"], t["falsch2"]}) == 3, z)
        prüfe(t["frage"] not in [fragen[f"modul-v1-{v}-{z}"][2] for v in "AB"], z)
        transfer.add(z)
    prüfe(transfer == set(seiten), "Dritte Frage")


def tabelle(root, datei):
    pläne, seiten = gruppen(root)
    prüfe_fragen(root, seiten)
    auftrag = json.loads(datei.read_text(encoding="utf-8"))
    prüfe(len(auftrag["jahresaufgaben"]) == 64, "Jahresauftrag")
    prüfe(len({a["bezug"] for a in auftrag["jahresaufgaben"]}) == 64, "Doppelte Jahresaufgabe")
    gesamt = []
    for ort in ("LU", "BE"):
        datei = root / f"docs/lehrplan/stufen-{ort}.tsv"
        with datei.open(encoding="utf-8") as fd:
            zeilen = list(csv.DictReader(fd, delimiter="\t"))
        prüfe(len(zeilen) == len({z["Stufencode"] for z in zeilen}) == 1281, ort)
        prüfe(all(z["Kanton"] == ort and z["Station"] and z["Stationstitel"] and z["PDF-Blatt"]
                  and all(n.isdigit() and int(n) > 0 for n in z["PDF-Blatt"].split(" "))
                  and z["Quelle"].startswith(f"https://{ort.lower()}.lehrplan.ch/") for z in zeilen), ort)
        teile = []
        for fach, (titel, prefix) in FACH.items():
            if prefix in ("E", "F"):
                prefix = ("FS1" if (ort == "LU") == (prefix == "E") else "FS2") + prefix
            for klasse in range(1, 7):
                a = [a for a in auftrag["jahresaufgaben"] if a[ort] and
                     a["bezug"].startswith(f"{fach}-{klasse}-")]
                stufen = [z for z in zeilen if z["Stufencode"].split(".")[0] == prefix and
                          int(z["Stationsklasse"]) == klasse]
                if not a:
                    prüfe(fach in ("englisch", "franzoesisch") and not stufen and
                          klasse < (3 if prefix.startswith("FS1") else 5), (ort, fach, klasse))
                    continue
                g = pläne[fach, klasse]
                ids = [z for _, z in g]
                texte = [l for z in ids for l in seiten[z]]
                prüfe(bool(stufen) == (fach != "bne"), (ort, fach, klasse))
                belege = []
                for aufgabe in a:
                    code = aufgabe[ort]
                    if isinstance(code, list):
                        prüfe(code == [ort + "-BNE"] and fach == "bne" and klasse == 3, ort)
                        bezug = "Themenbezug BNE"
                    else:
                        quelle = next(z for z in zeilen if z["Stufencode"] == code)
                        blätter = [f'[Blatt {nr}]({quelle["Quelle"]}#page={nr})' for nr in quelle["PDF-Blatt"].split()]
                        bezug = code + " · " + ", ".join(blätter)
                    belege.append(aufgabe["titel"] + " · " + bezug)
                teile.append((ort, titel, klasse, len(texte), len(ids), len(ids) * 3,
                              len(stufen), len(a), " / ".join(belege), " / ".join(t for t, _ in g)))
        prüfe(len(teile) == 60 and [sum(t[i] for t in teile) for i in [3, 6, 7]] == [378, 1281, 62], ort)
        gesamt.extend(teile)
    prüfe([sum(t[5] for t in gesamt if t[0] == ort) for ort in ("LU", "BE")] == [426, 429], "Modulfragen")
    return gesamt


def bericht(rows, stand):
    prüfe(re.fullmatch(r"[0-9a-f]{40}", stand), "Produktversion")
    link = "https://github.com/mrdevn4ever-sys/learning-game-m/commit/" + stand
    ausgabe = ["""# Chnobel · Fächer und Klassen im Überblick

[App und Pakete]({stand}) · [Abgleich mit den 13 Kriterien](abnahme.md) · [Prüfung der 25 überarbeiteten Karten und 64 Jahresaufträge](auftragsbezug.md)

**Alle 11 Lernbereiche sind vertreten.** In jedem Kanton gibt es 60 Kombinationen aus Fach und Klasse mit jeweils einem Lernweg. In Luzern beginnt Englisch in Klasse 3, im deutschsprachigen Bern Französisch. Die zweite Fremdsprache kommt jeweils in Klasse 5 dazu.

| Profil | Lektionen | Lernwege | Abschnitte | Modulfragen | Jahresaufträge |
|---|---:|---:|---:|---:|---:|
| Luzern | 378 | 60 | 142 | 426 | 62 |
| Deutschsprachiges Bern | 378 | 60 | 143 | 429 | 62 |
| Beide Profile ohne Doppelzählung | 390 | 62 | 147 | 441 | 64 |

Jeder Abschnitt hat zwei Grundfragen und eine Anwendungsfrage. Jede der drei bietet Tipp, Erklärung, Beispiel, eine kleine Frage mit Vergleich und je einen Hinweis zu den beiden abweichenden Antworten. Die [Prüfung](../../steuerung/werkzeuge/lernreise/fachuebersicht.py) kontrolliert die Verknüpfung der Inhalte. Die Anzahl verschiedener Fragen sagt noch nichts über die Wirkung im Unterricht aus.

**So liest du die Tabellen.** Die Spalte «Stationen» zählt die im [Luzerner](stufen-LU.tsv) und [Berner Register](stufen-BE.tsv) verzeichneten Lernstationen nach der von Chnobel vorgeschlagenen Klasse. Die Stufen des Lehrplans beziehen sich auf Zyklen. Die Einstufung in ein bestimmtes Schuljahr ist eine Empfehlung der App. Die Stationen lassen sich mit den Lektionen und Fragen inhaltlich überschneiden.

Bei den Jahresaufträgen führen die Links zu den in den Registern genannten Blättern. Der Stufencode bezeichnet einen Teilbezug. «Zusammenleben und Umwelt» greift fachübergreifende Themen auf und hat keine weitere eigene Stationszählung. Die Papiereule in Klasse 3 ist dem Thema Bildung für Nachhaltige Entwicklung zugeordnet. Dafür liegt kein eigener Stufencode vor.

Die Zuordnungen und Zahlen belegen den Bestand. Eine unabhängige Beurteilung der fachlichen Tiefe und der tatsächlich erreichbaren Kompetenzen steht aus.

### Fächer hören

Das [Verzeichnis der Hörnamen](hoerwahl.md) führt zu den Fragenheften aller sechs Klassen. Die App zeigt die Fächer des gewählten Profils. Die Hörwahl erschliesst die vorhandenen Lektionen und wird in den Tabellen nicht als eigener Lernweg gezählt.

### Medien und Informatik

Die [sechs Laborhefte](medienlabor.md) enthalten pro Kanton 41 Aufträge. Bei zwei Stufen unterscheiden sich die empfohlenen Schuljahre für die Station und den Laborauftrag. [Beide Empfehlungen und die kantonalen Fundstellen](medienlabor-bezuege.tsv) stehen nebeneinander. Die Zahlen in der folgenden Tabelle zählen die Schuljahre der Stationen.""".replace("{stand}", link), ""]
    for ort, name in [("LU", "Luzern"), ("BE", "Deutschsprachiges Bern")]:
        ausgabe += [f"## {name}", "",
                    "| Fach | Klasse | Lektionen | Abschnitte | Modulfragen | Stationen | Jahresaufträge und Fundstellen |",
                    "|---|---:|---:|---:|---:|---:|---|"]
        daten = [r for r in rows if r[0] == ort]
        for _, fach, klasse, l, z, f, s, _, bezug, _ in daten:
            ausgabe.append(f"| {fach} | {klasse} | {l} | {z} | {f} | {s or 'fachübergreifend'} | {bezug} |")
        l, z, f, s, a = (sum(r[i] for r in daten) for i in range(3, 8))
        ausgabe += [f"| **Gesamt** | **1–6** | **{l}** | **{z}** | **{f}** | **{s}** | **{a} Aufträge** |", ""]
    return "\n".join(ausgabe)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("quelle", type=Path)
    parser.add_argument("aufträge", type=Path)
    args = parser.parse_args()
    stand = json.loads(args.aufträge.read_text(encoding="utf-8"))["stand"]
    print(bericht(tabelle(args.quelle, args.aufträge), stand), end="")
