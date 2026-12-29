"""Kantonsbezüge, separate Sachantworten und Reihenfolge der 42 Klassenratsfälle."""
from pathlib import Path
import json
import re
import sys


def prüfe(ok, ort):
    if not ok:
        raise ValueError(ort)


def vergleich(block, r, zeile, links):
    klasse, thema, titel, szene, a, b, c, d, tipp, schritt, frage, ja, nein, grund, neu, lösung = r
    code, eins, zwei, wahl, antwort = zeile
    prüfe(code == f"rat-{klasse}-{thema}", code)
    prüfe(set((eins, zwei)) == {ja, nein} and ja != nein and wahl in ("A", "B"), code)
    prüfe((eins if wahl == "A" else zwei) == antwort == ja, code)
    teile = re.split(r"<details>\n|</details>", block)
    prüfe(len(teile) == 13, code)
    for i, (name, text) in enumerate([
            ("Ein Tipp", tipp), ("Anders darstellen", schritt),
            ("Sachantwort vergleichen", f"**{ja}**\n\n{grund}"),
            ("Was folgt aus Idee 1?", b), ("Was folgt aus Idee 2?", d),
            ("Eine mögliche Lösung", lösung)]):
        prüfe(teile[i * 2 + 1] == f"<summary>{name}</summary>\n\n{text}\n\n", code)
    vorn = teile[0].strip().splitlines()
    prüfe(vorn[0].endswith(" · " + titel) and vorn[2] == szene and vorn[6] == frage, code)
    prüfe(vorn[8:] == ["- A · " + eins, "- B · " + zwei], code)
    prüfe(not teile[2].strip() and not teile[4].strip(), code)
    prüfe(teile[6].strip() == "**Idee 1**\n\n" + a and teile[8].strip() == "**Idee 2**\n\n" + c, code)
    prüfe(teile[10].strip().endswith("**Jetzt ändert sich etwas**\n\n" + neu), code)
    bezug = "Für Erwachsene · " + links[0]["thema"]
    for link in links:
        bezug += " · [" + link["kanton"] + "]" + "(" + link["url"] + ")"
    prüfe(teile[12].strip().splitlines()[0] == bezug + " · " + code, code)


def lauf(basis):
    ordner = basis / "docs/lehrplan"
    paket = basis / "produkt/Packages"
    quelle = (paket / "Sources/TaskEngine/Klassenrat.swift").read_text(encoding="utf-8")
    werte = quelle.split('static let daten = #"""\n', 1)[1].split('\n    """#', 1)[0]
    daten = [z.strip().split("|") for z in werte.splitlines()]
    prüfe(len(daten) == 42 and all(len(z) == 16 and all(z) for z in daten), "Umfang")
    for nr in (2, 3, 4, 5, 6, 7, 8, 9, 10, 13, 14, 15):
        prüfe(len({z[nr] for z in daten}) == 42, f"Doppelter Text in Spalte {nr}")
    themen = json.loads((ordner / "primarstufe/bne_matrix.json").read_text(encoding="utf-8"))["eintraege"]
    lu, be = [[x for x in themen if x["kanton"] == k] for k in ("LU", "BE")]
    prüfe(len(lu) == len(be) == 7 and [x["thema"] for x in lu] == [x["thema"] for x in be], "Profile")
    gelesen = (ordner / "klassenrat-antworten.tsv").read_text(encoding="utf-8").splitlines()[1:]
    tabelle = [z.split("\t") for z in gelesen]
    test = (paket / "Tests/TaskEngineTests/PerspektivenspielTests.swift").read_text(encoding="utf-8")
    probe = test.split("private var lesung:", 1)[1].split('"""')[1]
    prüfe(len(tabelle) == 42 and [z[4] for z in tabelle] ==
          [z.strip() for z in probe.splitlines() if z.strip()], "Antworten")
    prüfe(set(z[3] for z in tabelle) == {"A", "B"}, "Wahlpositionen")
    fehler = 0
    for k in range(1, 7):
        heft = (ordner / f"klassenrat-{k}.md").read_text(encoding="utf-8")
        blöcke = heft.split("\n## ")[1:]
        prüfe(len(blöcke) == 7, k)
        for j, thema in enumerate(("rat", "natur", "rollen", "wohl", "welt", "kultur", "kauf")):
            i = 7 * (k - 1) + j
            r, block, t = daten[i], blöcke[j], tabelle[i]
            prüfe(r[:2] == [str(k), thema] and block.startswith(f"{j+1} · "), i)
            links = [lu[j], be[j]]
            vergleich(block, r, t, links)
            änderungen = [(block.replace(r[n], "FEHLT"), t) for n in range(2, 16)]
            änderungen.extend((block.replace(x, "FEHLT", 1), t) for x in
                              ["<details>", "</details>", lu[j]["url"], be[j]["url"]])
            änderungen.append((block, t[:3] + ["B" if t[3] == "A" else "A", t[4]]))
            for kopie, z in änderungen:
                try:
                    vergleich(kopie, r, z, links)
                except ValueError:
                    fehler += 1
                else:
                    raise ValueError(f"Änderung übersehen in {t[0]}")
    prüfe(fehler == 798, "Fehlerproben")
    print("KLASSENRAT-V1", len(daten), len(daten)*2, len(tabelle), fehler)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
