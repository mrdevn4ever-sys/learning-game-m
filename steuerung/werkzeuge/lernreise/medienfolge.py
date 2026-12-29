"""Rückwärts vom MI-Register über 41 Laboraufträge in die sechs Hefte."""

from pathlib import Path
import json
import re
import sys


def prüfe(ok, hinweis):
    if not ok:
        raise ValueError(hinweis)


def lauf(basis):
    ordner = basis / "docs/lehrplan"
    produkt = basis / "produkt"
    quelle = (produkt / "Packages/Sources/TaskEngine/Medienfolge.swift").read_text(encoding="utf-8")
    zeilen = quelle.split('static let daten = #"""\n', 1)[1].split('\n    """#', 1)[0]
    neu = [z.strip().split("|") for z in zeilen.splitlines()]
    vorher = json.loads((produkt / "inhalte/lernreise/medienlabor-v1.json").read_text(encoding="utf-8"))
    swift = (produkt / "Packages/Sources/TaskEngine/Medieninhalt.swift").read_text(encoding="utf-8")
    prüfe(json.loads(swift.split('#"""', 1)[1].split('"""#', 1)[0]) == vorher, "Abweichung Bestand")
    alt = {a["code"]: a for a in vorher}
    karten = {r[0]: r for r in neu}
    prüfe(len(neu) == len(karten) == 20 and len(alt) == len(vorher) == 21, "Anzahl")
    prüfe(set(alt).isdisjoint(karten), "Doppelung")
    gelesen = "BDA ACD CDB ABC CAD ABD ADB BDA BCD BCA CAD CDA ABC CDB BAC CDB CBA CAB DAB DAC".split()
    schlüssel = {}
    for r, antwort in zip(neu, gelesen, strict=True):
        prüfe(len(r) == 18 and all(v.strip() for v in r), r[0])
        prüfe(sorted(r[-1]) == list("0123") and len(set(r[5:10:2])) == 3, r[0])
        prüfe(len({r[6], r[8], r[10], r[11]}) == 4, r[0])
        prüfe("".join(r[-1]["ABCD".index(b)] for b in antwort) == "012", r[0])
        schlüssel[r[0]] = antwort

    funde = (ordner / "medienlabor-bezuege.tsv").read_text(encoding="utf-8").splitlines()[1:]
    belege = {}
    andere_klasse = []
    nr = 0
    for kanton in ["LU", "BE"]:
        tsv = (ordner / f"stufen-{kanton}.tsv").read_text(encoding="utf-8")
        liste = [l.split("\t") for l in tsv.splitlines() if l.startswith(kanton + "\tMI.")]
        prüfe(len(liste) == 41 and {l[1] for l in liste} == set(alt) | set(karten), kanton)
        for l in liste:
            code = l[1]
            prüfe(bool(l[12]) == (code in alt), code)
            if code in alt:
                a = alt[code]
                klasse, titel, art = str(a["klasse"]), a["titel"], "Verständnisfrage"
                prüfe(l[12] == "labor-" + code + "-v1", code)
            else:
                klasse, titel, art = karten[code][1], karten[code][2], "Zuordnung"
                prüfe(klasse == l[14], code)
            if klasse != l[14]:
                andere_klasse.append((kanton, code, l[14], klasse))
            prüfe(funde[nr].split("\t") == [kanton, code, l[7], l[6], l[14], l[15],
                                            klasse, titel, art, schlüssel.get(code, "–")], code)
            belege.setdefault(code, []).append(f"[{kanton} · Blatt {l[7]}]" + f"({l[6]}#page={l[7]})")
            nr += 1
    prüfe(nr == len(funde) == 82 and len(andere_klasse) == 4, "Referenzen")
    prüfe({t[1:] for t in andere_klasse} == {("MI.1.2.b", "1", "2"), ("MI.1.3.c", "3", "4")}, "Jahrgänge")

    bekannt = set()
    gegen = 0
    for k in range(1, 7):
        inhalt = (ordner / f"medienkarten-{k}.md").read_text(encoding="utf-8")
        for block in inhalt.split("\n## ")[1:]:
            code = block.split("Für Erwachsene · ")[1].split(" · ")[0]
            prüfe(code not in bekannt, code)
            bekannt.add(code)
            if code in karten:
                r = karten[code]
                prüfe(r[1] == str(k), code)
                namen, wörter = r[5:10:2], [r[6], r[8], r[10], r[11]]
                optionen = "\n".join(f"- {b} · {wörter[int(p)]}" for b, p in zip("ABCD", r[17]))
                antwort = "\n".join(f"- {n} · {b} · {w}" for n, b, w in zip(namen, schlüssel[code], wörter))
                test = [r[2], r[3], r[4], "\n".join(f"{i}. {n}" for i,n in enumerate(namen, 1)),
                        optionen, r[12], r[13], antwort, r[14], r[15], r[16]]
            else:
                a = alt[code]
                prüfe(a["klasse"] == k, code)
                w, i = a["antworten"], a["richtig"]
                test = [a[f] for f in ("titel", "ziel", "wissen", "auftrag", "tipp", "beispiel", "frage")]
                test.extend([f"- A · {w[0]}\n- B · {w[1]}", "AB"[i] + " · " + w[i], a["warum"], a["wechsel"], a["pruefen"]])
            test.extend(belege[code])
            def stimmt(text):
                pos = 0
                for teil in test:
                    p = text.find(teil, pos)
                    if p < 0:
                        return False
                    pos = p + len(teil)
                return (text.count("<details>") == text.count("</details>") == 4
                        and len(re.findall(r"<details>\n<summary>[^<]+</summary>", text)) == 4)
            prüfe(stimmt(block), code)
            for feld in test + ["<details>", "</details>"]:
                prüfe(not stimmt(block.replace(feld, "")), (code, feld))
                gegen += 1
    prüfe(bekannt == set(belege) and gegen == 636, gegen)
    print("MEDIENFOLGE-V1", len(bekannt), len(alt), len(karten), nr, len(andere_klasse), gegen)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
