"""Bindet die flüchtigen Gegenproben an Auftrag und Antwortformen derselben Version."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
QUELLE = ROOT / "produkt/inhalte/lernreise/antwortspuren-v1.json"
FRAGEN = QUELLE.with_name("freifragen-v1.json")
ZIEL = ROOT / "produkt/Packages/Sources/TaskEngine/Spurinhalt.swift"
FELDER = {"abschnitt", "frage", "format", "art", "passend", "abweichend"}
ZUSATZ = {"stelle", "impuls", "variante", "weitere", "präzisierung", "erneut"}


def fordere(ok, ort):
    if not ok:
        raise ValueError(ort)


def eindeutig(paare):
    d = dict(paare)
    fordere(len(d) == len(paare), "Doppeltes Feld")
    return d


def laden(pfad):
    return json.loads(pfad.read_bytes(), object_pairs_hook=eindeutig)


def klar(s, n):
    return (isinstance(s, str) and s == s.strip() and s.isprintable() and 0 < len(s) <= n
            and not any(z in s for z in [chr(223), "://", "@", "\\", '"""', ";"]))


def norm(s):
    return " ".join(s[:-1].split() if s.endswith((".", "?", "!")) else s.split()).lower().replace("’", "'")


def prüfen(daten):
    quellen = laden(FRAGEN)
    fordere(len(daten) == len(quellen) == 147, "Umfang")
    wörter, zahlen, weitere, offen = set(), [], 0, 0
    for d, f in zip(daten, quellen, strict=True):
        id_ = f["abschnitt"]
        fordere(isinstance(d, dict) and set(d) == FELDER | ZUSATZ, id_)
        fordere(all(d[k] == f[k] for k in FELDER), id_ + " Zuordnung")
        fordere(d["präzisierung"] is None or klar(d["präzisierung"], 150), id_)
        fordere(isinstance(d["weitere"], list) and isinstance(d["variante"], dict), id_)
        if f["art"] == "zahl":
            fordere(d["stelle"] is None and d["impuls"] is None and not d["variante"], id_)
            zahlen.append(id_)
        else:
            fordere(klar(d["stelle"], 80) and d["stelle"] in f["frage"], id_ + " Fundstelle")
            fordere(set(d["variante"]) <= set(f["abweichend"]), id_ + " Form")
            for s in (d["impuls"], *d["variante"].values()):
                fordere(klar(s, 210) and s not in wörter and s not in f.values(), id_ + " Impuls")
                wörter.add(s)
            for s in (d["stelle"], d["impuls"], *d["variante"].values()):
                for lösung in f["passend"]:
                    muster = r"(?<!\w)" + re.escape(lösung) + r"(?!\w)"
                    fordere(not re.search(muster, s, re.I), id_ + " Lösung im Hinweis")
        fordere(isinstance(d["erneut"], dict), id_)
        if d["weitere"] or d["erneut"]:
            fordere(f["art"] == "wort", id_)
            formen = f["passend"] + f["abweichend"] + d["weitere"] + list(d["erneut"])
            fordere(all(klar(w, 65) for w in d["weitere"]), id_)
            fordere(len({norm(w) for w in formen}) == len(formen), id_ + " Doppelung")
            fordere(all(klar(k, 65) and klar(w, 180) for k, w in d["erneut"].items()), id_)
            weitere += len(d["weitere"])
            offen += len(d["erneut"])
    swift = ZIEL.with_name("Zahlenspur.swift").read_text(encoding="utf-8")
    liste = re.findall(r'^\s*case "([^"]+)":\s*$', swift, re.M)
    fordere(liste == zahlen and len(liste) == 74, "Reihenfolge und Deckung")
    fordere(len(wörter) == 74 and weitere == 94 and offen == 9, "Formen")
    return daten


def erzeugen(daten):
    zeilen = [" " + json.dumps(z, ensure_ascii=False, separators=(",", ":")) for z in prüfen(daten)]
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/antwortspuren.py --schreiben\n'
            'extension Antwortspur {\n    static let inhalt = #"""\n[\n'
            + ",\n".join(zeilen) + '\n]\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    soll = erzeugen(laden(QUELLE)).encode("utf-8")
    if parser.parse_args().schreiben:
        ZIEL.write_bytes(soll)
    fordere(soll == ZIEL.read_bytes(), "Spurinhalt.swift stimmt nicht mit der Quelle überein")
    print("147 Aufgaben, 74 Zahlenproben, 73 Fundstellen, 94 zusätzliche Wortformen, 9 Formrückfragen.")
