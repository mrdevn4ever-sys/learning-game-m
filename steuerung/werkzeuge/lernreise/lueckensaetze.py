"""Prüft die Zuordnung der eigenen Lückenbeispiele zu den bestehenden Wortkarten."""
import json
from pathlib import Path
import re
import sys
import unicodedata

from satzbau import prüfen as quellregister


def norm(t):
    t = unicodedata.normalize("NFC", t.casefold()).replace("’", "'")
    return re.sub(r"\s+([?!])", r"\1", " ".join(t.split()))


def tabelle(root):
    quelle = [z.split("\t") for z in quellregister(root).splitlines()]
    kopf = quelle[0][:6] + ["Lückensatz", "Einzusetzen", "Übersetzung", "Hinweis"] + quelle[0][10:]
    karten = quelle[1:]
    dat = root / "produkt/inhalte/lernreise/lueckensaetze-v1.json"
    zeilen = json.loads(dat.read_text(encoding="utf-8"))
    einträge = {z["code"]: z for z in zeilen}
    kontexte = {norm(s) for k in karten for s in k[7:9]}
    if len(einträge) != 248 or len(zeilen) != 248 or len(karten) != 248 or len(kontexte) != 496:
        raise ValueError("Bestand")
    ausgabe = [kopf]
    for k in karten:
        z = einträge[k[3]]
        m = re.fullmatch(r"([^\[\]]*)\[([^\[\]]+)\]([^\[\]]*)", z["satz"])
        if not m or norm(m[2]) != norm(k[5]):
            raise ValueError(k[3])
        loch = m[1] + "____" + m[3]
        ausgabe.append(k[:6] + [loch, m[2], z["deutsch"], z["tipp"]] + k[10:])
        kontexte.add(norm(m[1] + m[2] + m[3]))
    if len(kontexte) != 744:
        raise ValueError("Doppelte Beispiele")
    if any(not feld or any(x in feld for x in "\n\r\t") or feld[0] in "+-=@"
           for z in ausgabe for feld in z):
        raise ValueError("Tabellenfeld")
    return "".join("\t".join(z) + "\n" for z in ausgabe)


def antworten(root, protokoll):
    daten = root / "produkt/inhalte/lernreise"
    aktuell = {z["code"]: z for z in json.loads((daten / "lueckensaetze-v1.json").read_text(encoding="utf-8"))}
    andere = {z["code"]: z for z in json.loads((daten / "lueckenvarianten-v1.json").read_text(encoding="utf-8"))}
    test = (root / "produkt/Packages/Tests/TaskEngineTests/LueckensatzTests.swift").read_text(encoding="utf-8")
    eingaben = re.findall(r'^\s+"(FS[12][EF]\.[^"]+)": "([^"]+)",$', test, re.M)
    if len(eingaben) != 248 or len(dict(eingaben)) != 248:
        raise ValueError("Fehlende Testantwort")
    folge = protokoll.read_text(encoding="utf-8").splitlines()[1:]
    if len(folge) != 248:
        raise ValueError("Versuchszahl")
    gleich = neu = geändert = 0
    for idx, (row, record) in enumerate(zip(folge, eingaben, strict=True)):
        nr, teil, code, loch, de, tipp, text, wort, vorher, nachher, wechsel = row.split("\t")
        z = aktuell[code]
        if int(nr) != idx+1 or int(teil) != (idx%3)+1 or record != (code, text):
            raise ValueError("Kennung, Reihenfolge oder Antwort")
        if "[" + wort + "]" not in z["satz"]:
            raise ValueError("Wortlaut")
        anders = (loch.replace("____", "[" + wort + "]"), de, tipp) != (z["satz"], z["deutsch"], z["tipp"])
        if wechsel != ("ja" if anders else "nein"):
            raise ValueError("Änderungsangabe")
        geändert += anders
        def form(s):
            return re.sub(r"\s+([?!])", r"\1", " ".join(unicodedata.normalize("NFC", s.replace("’", "'")).split()))
        if form(wort) == form(text) and vorher == nachher == "gleich":
            gleich += 1
        elif (vorher == "offen" and nachher == "zweites Beispiel"
              and code in andere and form(andere[code]["alternative"]) == form(text)
              and andere[code]["satz"] == z["satz"]):
            neu += 1
        else:
            raise ValueError(code)
    if (gleich, neu, geändert) != (237, 11, 8):
        raise ValueError("Vergleich")
    print("237 gleiche Texte, 11 Zweitfassungen und 8 geänderte Vorgaben abgeglichen")


if __name__ == "__main__":
    soll = Path(__file__).resolve().parents[3] / "docs/lehrplan/lueckensaetze.tsv"
    if soll.read_bytes() != tabelle(Path(sys.argv[1])).encode("utf-8"):
        raise SystemExit("Abweichende Wortkarten oder Lücken")
    print("248 Lückensätze, 744 unterschiedliche Beispiele und 248 Fundstellen abgeglichen")
    antworten(Path(sys.argv[1]), soll.with_name("wortlaut-8ed4869.tsv"))
