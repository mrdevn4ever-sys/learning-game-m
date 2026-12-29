"""Hörnamen, Profil, gedruckte Frage und Position aus getrennten Quellen vergleichen."""
from pathlib import Path
import re
import sys


def prüfe(ok, ort):
    if not ok:
        raise ValueError(ort)


def lauf(basis):
    pfad = basis / "produkt/Packages/Sources/TaskEngine"
    hefte = basis / "docs/lehrplan"

    def daten(name):
        text = (pfad / (name + ".swift")).read_text(encoding="utf-8")
        roh = text.split('private static let inhalt = #"""\n', 1)[1].split('\n    """#', 1)[0]
        return [z.strip().split("|") for z in roh.splitlines()]

    namen = daten("Hoerwahl")
    titel = dict(namen)
    fragen = {r[0]: (r[1], "Welche Idee passt?", "welche-idee-passt") for r in daten("Lektionswahl")}
    fragen.update({r[0]: (r[2], "Stimmt das?", "stimmt-das") for r in daten("Lektionsheft")})
    prüfe(len(namen) == len(titel) == 390 and set(titel) == set(fragen), "Register")
    index = (hefte / "hoerwahl.md").read_text(encoding="utf-8")
    quelle = (pfad / "Reisekarte.swift").read_text(encoding="utf-8")
    fächer = dict(re.findall(r'case \.(\w+): "([^"]+)"', quelle))
    folge = ["mathematik", "deutsch", "englisch", "franzoesisch", "nmg", "informatik",
             "bne", "musik", "gestalten", "technik", "sport"]
    prüfe(set(folge) == set(fächer), "Fächer")
    gesehen, wege, gegen = [set(), set()], 0, 0
    for klasse in range(1, 7):
        datei = "fragen-klasse-" + str(klasse) + ".md"
        druck = (hefte / datei).read_text(encoding="utf-8")
        seite = index.split("## Klasse " + str(klasse) + "\n", 1)[1].split("\n## ", 1)[0]
        nummer = 0
        for fach in folge:
            ids = sorted(i for i in fragen if int(i.split("-")[1]) == klasse and
                         (i.startswith(fach + "-") or fach == "mathematik" and i.startswith("ma-")))
            if not ids:
                prüfe(klasse < 3 and fach in ("englisch", "franzoesisch"), fach)
                continue
            orte = [0, 1]
            if klasse < 5 and fach in ("englisch", "franzoesisch"):
                orte = [0] if fach == "englisch" else [1]
            for ort in orte:
                gesehen[ort].update(ids)
                wege += 1
            profil = " und ".join(["Luzern", "Bern"][i] for i in orte)
            kopf = "### " + fächer[fach] + " · " + profil + "\n"
            prüfe(seite.count(kopf) == 1, kopf)
            block = seite.split(kopf, 1)[1].split("\n### ", 1)[0]
            zeilen = [z for z in block.splitlines() if re.match(r"^\| \d+ \|", z)]
            prüfe(len(zeilen) == len(ids) == len({titel[i] for i in ids}), kopf)
            for platz, key in enumerate(ids, 1):
                nummer += 1
                frage, art, anker = fragen[key]
                name = titel[key]
                prüfe(5 <= len(name) <= 38 and all(c.isalpha() or c == " " for c in name), key)
                code = f"Heft {klasse} Frage {nummer}"
                ziel = f"{datei}#{nummer}--{anker}"
                soll = f"| {platz} | {name} | [{code}]" + f"({ziel}) |"
                def passt(zeile):
                    treffer = re.fullmatch(r"\| (\d+) \| ([^|]+) \| \[Heft (\d+) Frage (\d+)\]\(([^)]+)\) \|", zeile)
                    return treffer and treffer.groups() == (str(platz), name, str(klasse), str(nummer), ziel)

                prüfe(passt(zeilen[platz - 1]), key)
                for zuvor, danach in [(f"| {platz} |", f"| {platz + 1} |"),
                                     (name, titel[ids[platz % len(ids)]]),
                                     (code, f"Heft {klasse} Frage {nummer + 1}"),
                                     (ziel, f"{datei}#{nummer + 1}--{anker}")]:
                    prüfe(not passt(soll.replace(zuvor, danach)), (key, zuvor))
                    gegen += 1
                absatz = f"### {nummer} · {art}\n\n{frage}\n"
                prüfe(druck.count(absatz) == 1, (key, code))
                rest = druck.split(absatz, 1)[1].split("\n### ", 1)[0]
                prüfe("**" + code + "**" in rest, code)
        prüfe(nummer == druck.count("### ") == seite.count("| [Heft "), klasse)
    prüfe(wege == 120 and all(len(s) == 378 for s in gesehen) and
          gesehen[0] | gesehen[1] == set(titel), "Profile")
    print("HOERWAHL-V1", len(titel), wege, len(gesehen[0]), len(gesehen[1]), gegen)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
