"""Vergleicht die 16 Mitteilungen und die zugehörigen Formulierungen mit den offenen Schulbeispielen."""
from pathlib import Path
import json
import sys


def prüfen(sammlung, familien, zeilen):
    if len(familien) != 8 or len(sammlung) != 16 or len(zeilen) != 16:
        raise ValueError("Nachrichtenbestand")
    quellen = {r["id"]: r for r in familien}
    ausgang = {m["ton"] for r in familien for m in r["meldungen"]}
    if len(ausgang) != 16 or len(quellen) != 8:
        raise ValueError("Katalog")
    erwartung = {(f, i) for f in quellen for i in range(2)}
    belegt = set()
    texte = set()
    antworten = set()
    for k in sammlung:
        key = k["id"], k["nummer"]
        if (key not in erwartung or key in belegt or k["ton"] in ausgang or k["ton"] in texte
                or set(k) != {"id", "nummer", "ton", "auftrag", "tipp", "erst", "auch", "grund"}):
            raise ValueError("Meldung")
        if any(not isinstance(v, str) or not v.strip() for n, v in k.items() if n != "nummer"):
            raise ValueError("Text fehlt")
        r = quellen[k["id"]]
        if not (3 <= r["stufe"] <= 6 and r["fach"] in ("englisch", "franzoesisch")):
            raise ValueError("Angebot")
        if zeilen.get(key) != k["erst"] or k["erst"] in antworten or k["auch"] in antworten or k["erst"] == k["auch"]:
            raise ValueError("Antwort")
        if any(a in k["auftrag"] for a in (k["erst"], k["auch"], k["ton"])):
            raise ValueError("Verratene Lösung")
        belegt.add(key)
        texte.add(k["ton"])
        antworten.update([k["erst"], k["auch"]])
    if belegt != erwartung or len(antworten) != 32:
        raise ValueError("Zuordnung")


def main(root):
    quelle = root / "produkt/Packages/Sources/TaskEngine/Sprachmittlung.swift"
    katalog = root / "produkt/inhalte/lernreise/sprachmittlung-v1.json"
    begleiter = Path(__file__).resolve().parents[3] / "docs/lehrplan/nachrichtenwechsel-v1.json"
    text = quelle.read_text(encoding="utf-8")
    kopf = 'private static let texte = #"""'
    if text.count(kopf) != 1:
        raise ValueError("Datenblock")
    gruppe = json.loads(text.split(kopf)[1].split('"""#')[0])
    daten = json.loads(begleiter.read_text(encoding="utf-8"))
    if daten["aufgaben"] != gruppe or daten["version"] != 1:
        raise ValueError("Unterschiedliche Texte")
    serien = json.loads(katalog.read_text(encoding="utf-8"))["familien"]
    lösungen = {(z["id"], z["nummer"]): z["wortlaut"] for z in daten["vergleich"]}
    prüfen(gruppe, serien, lösungen)
    n = 0
    for i, zeile in enumerate(gruppe):
        for feld, falsch in (("ton", gruppe[(i+1) % 16]["ton"]), ("nummer", 1-zeile["nummer"]),
                             ("auch", zeile["erst"]), ("auftrag", zeile["erst"]), ("grund", ""), ("erst", gruppe[(i+1) % 16]["erst"])):
            kopie = list(gruppe)
            kopie[i] = dict(zeile, **{feld: falsch})
            try:
                prüfen(kopie, serien, lösungen)
            except ValueError:
                n += 1
            else:
                raise ValueError((i, feld))
    print("WEITERGABE-V1", len(serien), len(gruppe), 2*len(gruppe), n)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
