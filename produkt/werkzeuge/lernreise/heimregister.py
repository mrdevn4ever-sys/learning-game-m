"""Offline-Register aus den redaktionellen Quellen reproduzierbar herstellen."""
import argparse
import json
from lernziele import ROOT, lesen, fordere

ZIEL = ROOT / "produkt/Packages/Sources/TaskEngine/Lehrplanregister.swift"


def bauen():
    daten, quellen = {}, []

    def quelle(q, ort):
        fordere(q["kanton"] == ort and q["url"].startswith("https://" + ort.lower() + ".lehrplan.ch/"),
                "Kanton oder Herkunft")
        info = {k: q[k] for k in ("ausgabe", "abruf", "url")}
        if info not in quellen:
            quellen.append(info)
        return quellen.index(info)

    def neu(id_, zeile, ort, code, funde):
        text = next(zeile[k] for k in ("teilziel", "teilhandlung", "taetigkeit", "bezug") if k in zeile)
        eintrag = daten.setdefault(id_, dict(ziel=text, grenze=zeile["grenze"]))
        fordere(ort not in eintrag and funde and text and zeile["grenze"], "Fehler bei " + id_)
        eintrag[ort] = dict(code=code, funde=[quelle(q, ort) for q in funde])

    def finde(d, id_):
        treffer = [q for q in d["quellen"] if q.get("id") == id_]
        fordere(len(treffer) == 1, "Quellenkennung " + id_)
        return treffer[0]

    ersatz = lesen("ersatz-v2")
    vertiefung = lesen("vertiefung-v2")["ersatz"]
    for ort in ("LU", "BE"):
        for name in ("lernreise-v1", "vertiefung-v1"):
            quelle_alt = lesen(name)
            for k in quelle_alt["karten"]:
                id_ = k["id"]
                fach = id_.split("-")[0]
                if id_ in ersatz["ersatz"] or (k[ort] is None and fach != "bne"):
                    continue
                belege = [q for q in quelle_alt["quellen"] if q["kanton"] == ort and q["fach"] == fach]
                neu(vertiefung.get(id_, id_), k, ort, k[ort], belege)
        for k in ersatz["karten"]:
            b = k[ort]
            neu(k["id"], k, ort, b["stufenbezug"], [finde(ersatz, b["quelle"])])
        sp = lesen("sprachzusatz-lernziele")
        for k in sp["lektionen"]:
            if k[ort]:
                neu(k["id"], k, ort, " · ".join(k[ort]["codes"]), [finde(sp, k[ort]["quelle"])])
        ma = lesen("mathematik-lernziele")
        for k in ma["lektionen"] + ma["reihen"]:
            neu(k["id"], k, ort, k[ort], [finde(ma, ort)])
        bne = lesen("bne-zusatz-lernziele")
        for k in bne["lektionen"] + bne["anwendungen"]:
            neu(k["id"], k, ort, k[ort], [finde(bne, x) for x in k["quellen"][ort]])
        fordere(sum(ort in e for e in daten.values()) == 402, "Profilbestand")
    fordere(len(daten) == 414, "Gesamtbestand")
    inhalt = json.dumps(dict(quellen=quellen, daten=daten), ensure_ascii=False, sort_keys=True, indent=1)
    fordere('"""' not in inhalt and "\\#" not in inhalt, "Unerwartete Textmarkierung")
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/heimregister.py --schreiben\n'
            'extension Lehrplanbezug {\n    static let register = #"""\n'
            + inhalt + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    text = bauen()
    if args.schreiben:
        ZIEL.write_bytes(text.encode("utf-8"))
    fordere(ZIEL.read_bytes() == text.encode("utf-8"), "Register weicht ab")
    print("414 Einträge, je 402 pro Kanton, Register stimmt mit den Quellen überein.")
