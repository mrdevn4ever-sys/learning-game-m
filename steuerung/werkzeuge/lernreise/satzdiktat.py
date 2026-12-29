"""Prüft die Sprechtexte ohne Systemstimme auf Vollständigkeit und Satzgrenzen."""
import csv
import json
from pathlib import Path
import re
import sys


def form(text):
    return " ".join(text.replace("’", "'").split()).replace(" ?", "?").replace(" !", "!")


def prüfen(root):
    katalog = root / "produkt/inhalte/lernreise"
    with (root / "docs/lehrplan/satzbau.tsv").open(encoding="utf-8") as f:
        wörter = {z["Stufencode der Wortkarte"]: z["Ausdruck"] for z in csv.DictReader(f, delimiter="\t")}

    def lese(name):
        return json.loads((katalog / (name+"-v1.json")).read_text(encoding="utf-8"))

    def verdeckt(code, ausdruck, auftrag):
        if re.search(r"(?<!\w)"+re.escape(form(ausdruck))+r"(?!\w)", form(auftrag), re.I):
            raise ValueError((code, "Ausdruck im Auftrag"))

    gezählt = [0, 0]
    texte = set()
    for profil in ("fs1e", "fs1f", "fs2e", "fs2f"):
        for z in lese("satzbau-"+profil):
            code = z["code"]
            wort = form(wörter[code])
            verdeckt(code, wort, z["deutsch"])
            verdeckt(code, wort, z["wechsel"])
            for n, feld in enumerate(("erst", "dann")):
                segmente = z[feld].split("|")
                satz = form(" ".join(segmente))
                fund = re.search(r"(?<!\w)"+re.escape(wort)+r"(?!\w)", satz, re.I)
                if not fund or any(not any(map(str.isalpha, t)) for t in segmente):
                    raise ValueError((code, feld, "Ausdruck oder Abschnitt"))
                gezählt[n] += int(fund.group() != wort)
                texte.add(satz)
            if code == "FS1F.5.D.1.a" and "weglassen" in z["tipp"].lower():
                raise ValueError("Verneinung im Auftrag prüfen")
    paar = len(texte)
    lücken = {z["code"]: z["satz"] for z in lese("lueckensaetze")}
    for z in lese("lueckensaetze"):
        verdeckt(z["code"], wörter[z["code"]], z["deutsch"])
    varianten = {z["code"]: z for z in lese("lueckenvarianten")}
    if wörter.keys() != lücken.keys() or not varianten.keys() <= lücken.keys():
        raise ValueError("Kennungen")
    aussen = innen = 0
    for code, markiert in lücken.items():
        davor, wort, danach = re.split(r"[\[\]]", markiert)
        formen = [wort]
        if code in varianten:
            v = varianten[code]
            if v["satz"] != markiert:
                raise ValueError((code, "Variante"))
            formen.append(v["alternative"])
        for variante in formen:
            satz = davor + variante + danach
            teile = [davor.strip()] if davor.strip() else []
            rand = re.search(r"[^\W_]", danach)
            if rand:
                teile.extend([variante + danach[:rand.start()].strip(), danach[rand.start():]])
            else:
                teile.append(variante + danach)
            if (not 2 <= len(teile) <= 3 or any(not any(map(str.isalpha, t)) for t in teile)
                    or form(" ".join(teile)) != form(satz) or len(satz) > 240):
                raise ValueError((code, "Teile", teile))
            aussen += int(bool(re.match(r"\s*[.!?,:;]", danach)))
            innen += int(variante.endswith("?"))
            texte.add(form(satz))
    werte = (paar, *gezählt, len(lücken), len(varianten), aussen, innen, len(texte))
    if werte != (496, 58, 70, 248, 50, 127, 8, 794):
        raise ValueError(werte)
    print("SATZDIKTAT-V1", *werte)


if __name__ == "__main__":
    prüfen(Path(sys.argv[1]))
