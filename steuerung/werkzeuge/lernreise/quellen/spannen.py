"""Öffentlicher Vergleich von Git-Objekten ohne Übernahme oder Freigabe.

Aus dem vollständigen Git-Repository mit Python 3.14 und den gepinnten
Abhängigkeiten der vorhandenen Erhaltungsprüfung aufrufen. Die Ausgabe
enthält keine Quelltexte. Die Dokumentation beschreibt die Bytebereiche.
"""
import argparse
from collections import Counter
from difflib import SequenceMatcher
from itertools import accumulate
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import erhaltung as e
import pruefen as p


def kanon(wert):
    return json.dumps(wert, ensure_ascii=False, sort_keys=True, separators=(",", ":"),
                      allow_nan=False).encode("utf-8")


def blöcke(alt, neu):
    """Abweichende Zeilengruppen auf ihre wirklich verschiedenen Byteenden kürzen."""
    if alt == neu:
        return []
    if not alt or not neu or b"\0" in alt or b"\0" in neu:
        return [(0, len(alt), 0, len(neu))]
    a, b = alt.splitlines(keepends=True), neu.splitlines(keepends=True)
    links = list(accumulate(map(len, a), initial=0))
    rechts = list(accumulate(map(len, b), initial=0))
    ausgabe = []
    for art, i, j, k, l in SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if art == "equal":
            continue
        x, y, u, v = links[i], links[j], rechts[k], rechts[l]
        while x < y and u < v and alt[x] == neu[u]:
            x, u = x + 1, u + 1
        while x < y and u < v and alt[y-1] == neu[v-1]:
            y, v = y - 1, v - 1
        if x != y or u != v:
            ausgabe.append((x, y, u, v))
    return ausgabe


def teile(alt, neu):
    return [dict(vor=[x, y], nach=[u, v], vorSha256=p.digest(alt[x:y]), nachSha256=p.digest(neu[u:v]))
            for x, y, u, v in blöcke(alt, neu)]


def rekonstruieren(alt, neu, liste):
    """Nur die angegebenen Spannen austauschen. Beide Richtungen müssen vollständig sein."""
    a = b = 0
    vor, nach = bytearray(), bytearray()
    for eintrag in liste:
        x, y = eintrag["vor"]
        u, v = eintrag["nach"]
        p.fordere(all(type(i) is int for i in (x, y, u, v)) and
                  a <= x <= y <= len(alt) and b <= u <= v <= len(neu),
                  "Ungeordnete oder ungültige Grenzen")
        p.fordere(alt[a:x] == neu[b:u] and alt[x:y] != neu[u:v], "Lücke oder unveränderter Bereich")
        p.fordere(p.digest(alt[x:y]) == eintrag["vorSha256"] and p.digest(neu[u:v]) == eintrag["nachSha256"],
                  "Abweichender Inhalt eines Bereichs")
        nach += alt[a:x] + neu[u:v]
        vor += neu[b:u] + alt[x:y]
        a, b = y, v
    nach += alt[a:]
    vor += neu[b:]
    p.fordere(nach == neu and vor == alt, "Rekonstruktion unvollständig")
    p.fordere(kanon(liste) == kanon(teile(alt, neu)), "Andere Aufteilung")


def datei(meta, roh):
    if meta is None:
        p.fordere(roh == b"", "Unbekannter Altbestand")
        return None
    modus, blob = meta
    p.fordere(e.git_id("blob", roh) == blob, "Falsche Datei")
    return dict(modus=modus, blob=blob, bytes=len(roh), sha256=p.digest(roh))


def gruppe(pfad, wurzeln):
    treffer = [w for w in wurzeln if pfad.startswith(w + "/")]
    p.fordere(len(treffer) <= 1, "Überlappende Wurzeln")
    return treffer[0] if treffer else "ausserhalb"


def index(alt, neu, daten, wurzeln):
    ergebnis = []
    for pfad in p.delta(alt, neu):
        a, b = alt.get(pfad), neu[pfad]
        links, rechts = daten[a[1]] if a else b"", daten[b[1]]
        bereiche = teile(links, rechts)
        rekonstruieren(links, rechts, bereiche)
        ergebnis.append(dict(pfad=pfad, wurzel=gruppe(pfad, wurzeln),
                             vor=datei(a, links), nach=datei(b, rechts), bereiche=bereiche))
    return ergebnis


def zusammenfassung(liste, wurzeln):
    antwort = {}
    for w in [*sorted(wurzeln), "ausserhalb"]:
        gruppe = [z for z in liste if z["wurzel"] == w]
        vorhanden = sum(z["vor"] is not None for z in gruppe)
        antwort[w] = dict(geändert=vorhanden, neu=len(gruppe) - vorhanden,
                          bereiche=sum(len(z["bereiche"]) for z in gruppe),
                          indexSha256=p.digest(kanon(gruppe)))
    return antwort


def abgleich(erwartet, gelesen):
    # Exakter typisierter Vergleich, auch False und 0 bleiben verschieden.
    p.fordere(kanon(erwartet) == kanon(gelesen), "Index weicht von den Git-Quellen ab")


def gitpfade(stand):
    roh = p.git("diff-tree", "--no-commit-id", "--no-renames", "--no-ext-diff",
                "--no-textconv", "--name-status", "-r", "-z", p.BASIS, stand)
    teile = roh.decode("utf-8").split("\0")
    p.fordere(teile.pop() == "" and len(teile) % 2 == 0, "Git-Pfadliste")
    return sorted(zip(teile[1::2], teile[::2], strict=True))


def bericht(stand, details=False):
    # Die vorhandenen Prüfungen bestimmen Referenz und erlaubten Umfang.
    belegpfad = HERE.parents[3] / "docs/lehrplan" / ("erhaltung-" + e.kennung(stand)[:7] + ".json")
    beleg = json.loads(belegpfad.read_bytes(), object_pairs_hook=e.eindeutig)
    p.fordere(beleg["commit"] == stand and beleg["basis"] == p.BASIS and beleg["integrationBlocked"] is True,
              "Kein passender Erhaltungsbericht")
    inventar = beleg["identitäten"]["inventarSha256"]
    geprüft = e.bericht(stand, inventar_sha256=inventar)
    abgleich(geprüft, beleg)
    alt, _ = e.quelle(p.BASIS, None)
    neu, _ = e.quelle(stand, None)
    wurzeln = beleg["quellbäume"]
    anfrage = set()
    for pfad in p.delta(alt, neu):
        anfrage.add(neu[pfad][1])
        if pfad in alt:
            anfrage.add(alt[pfad][1])
    liste = index(alt, neu, p.lesen(anfrage), wurzeln)
    pfade = [(z["pfad"], "M" if z["vor"] else "A") for z in liste]
    p.fordere(pfade == gitpfade(stand), "Abweichende Git-Pfade")
    anzahl = Counter(art for _, art in pfade)
    p.fordere(anzahl == {"A": beleg["neuePfade"], "M": beleg["geändertePfade"]},
              "Zählung der Dateien")
    gruppen = zusammenfassung(liste, wurzeln)
    for w, meta in wurzeln.items():
        p.fordere(meta["gleich"] == (gruppen[w]["geändert"] + gruppen[w]["neu"] == 0),
                  "Unterschied zwischen Pfaden und Baum " + w)
    kurz = dict(version=1, basis=p.BASIS, stand=stand, baum=beleg["baum"],
                inventarSha256=inventar, erhaltungSha256=p.digest(kanon(beleg)),
                indexSha256=p.digest(kanon(liste)), gruppen=gruppen,
                pfade=len(pfade), bereiche=sum(len(z["bereiche"]) for z in liste),
                geändert=anzahl["M"], neu=anzahl["A"], integrationBlocked=True,
                authenticated=False, candidateApproved=False, mergeAuthorized=False,
                releaseAuthorized=False, uploadAuthorized=False)
    if details:
        kurz["dateien"] = liste
    else:
        kurz["bestand"] = [dict(pfad=z["pfad"], bereiche=len(z["bereiche"]),
                                indexSha256=p.digest(kanon(z))) for z in liste if z["vor"]]
    return kurz


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("commit", type=e.kennung)
    parser.add_argument("--details", action="store_true")
    parser.add_argument("--vergleichen", type=Path, help="Vorhandenen Index exakt gegen Git prüfen")
    args = parser.parse_args()
    p.fordere(sys.flags.isolated and sys.dont_write_bytecode, "Mit python -I -B ausführen")
    wert = bericht(args.commit, args.details)
    if args.vergleichen:
        abgleich(wert, json.loads(args.vergleichen.read_bytes(), object_pairs_hook=e.eindeutig))
    sys.stdout.buffer.write(kanon(wert) + b"\n")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, TypeError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(str(exc))
