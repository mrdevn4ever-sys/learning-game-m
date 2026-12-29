"""Ergänzender Erhaltungsabgleich, ohne Integration oder Freigabe.

Im vollständigen lokalen Git-Repository mit installiertem Swift-Parser:
  python -I -B steuerung/werkzeuge/lernreise/quellen/erhaltung.py COMMIT

Alternativ für eine lesende Arbeitskopie ohne .git:
  python -B steuerung/werkzeuge/lernreise/quellen/erhaltung.py COMMIT --export PFAD

PFAD enthält für BASIS, HEFT, STAND und COMMIT je <commit>.json mit der
vollständigen rekursiven Git-Trees-Antwort zum *Wurzelbaum* des Commits
(sha, truncated=false, tree mit path/mode/type/sha). Benötigte Blobinhalte
liegen unter ihrer 40-stelligen Git-ID oder bytegleich im lokalen Checkout.
Exportdateien belegen weder die Zuordnung zum Commit noch seine Abstammung.
Beide Wege prüfen nur offene Definitionen. Kein historischer Test wird
ersetzt oder als ausgeführt gewertet. Kein unabhängiger Vertrauensanker.
"""
import argparse
from collections import defaultdict
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
import unicodedata

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import pruefen as p
import release_pruefen as release
import vergleich as v


def eindeutig(pairs):
    daten = dict(pairs)
    p.fordere(len(daten) == len(pairs), "Doppelter JSON-Schlüssel")
    return daten


def git_id(art, roh):
    # Adressierung vorhandener Git-Objekte. Inhaltsnachweise nutzen SHA-256.
    kopf = art.encode() + b" " + str(len(roh)).encode() + b"\0"
    return hashlib.sha1(kopf + roh).hexdigest()


def kennung(s):
    p.fordere(isinstance(s, str) and re.fullmatch("[a-f0-9]{40}", s), "Ungültige Git-ID")
    return s


def baeume(dateien):
    """Ermittelt alle Teilbaum-IDs aus den Blattpfaden, inklusive Modus und Git-Sortierung."""
    ordner = defaultdict(dict)
    eindeutig = set()
    for pfad, (modus, blob) in dateien.items():
        key = unicodedata.normalize("NFC", pfad.casefold())
        p.fordere(modus in ("100644", "100755") and key not in eindeutig
                  and not re.search(r"[\\:\x00-\x1f]", pfad)
                  and all(s not in ("", ".", "..", ".git") and s == s.rstrip(". ") for s in key.split("/")),
                  "Unzulässiger Git-Pfad oder Modus")
        eindeutig.add(key)
        parent, _, name = pfad.rpartition("/")
        ordner[parent][name] = (modus, kennung(blob))
        while parent:
            parent, _, teil = parent.rpartition("/")
            ordner[parent].setdefault(teil, ("40000", None))
    p.fordere(len({unicodedata.normalize('NFC', s.casefold()) for s in ordner} | eindeutig)
              == len(ordner) + len(dateien), 'Verzeichniskollision')
    result = {}
    for parent in sorted(ordner, key=len, reverse=True):
        eintraege = []
        for name, (modus, oid) in ordner[parent].items():
            pfad = parent + "/" + name if parent else name
            p.fordere((pfad in result) == (oid is None), "Datei und Verzeichnis kollidieren")
            if oid is None:
                oid = result[pfad]
            wert = modus.encode() + b" " + name.encode() + b"\0" + bytes.fromhex(oid)
            eintraege.append((name.encode() + (b"/" if modus == "40000" else b""), wert))
        result[parent] = git_id("tree", b"".join(wert for _, wert in sorted(eintraege)))
    p.fordere("" in result, "Leerer Baum")
    return result


def lese_export(daten):
    p.fordere(daten["truncated"] is False and type(daten["tree"]) is list, "Unvollständiger Baumexport")
    dateien, baum = {}, {"": kennung(daten["sha"])}
    for eintrag in daten["tree"]:
        pfad, typ = eintrag["path"], eintrag["type"]
        p.fordere(isinstance(pfad, str) and pfad not in dateien and pfad not in baum, "Doppelter Pfad")
        if typ == "tree":
            p.fordere(eintrag["mode"] == "040000", "Unerwarteter Baummodus")
            baum[pfad] = kennung(eintrag["sha"])
        else:
            p.fordere(typ == "blob", "Unerwarteter Objekttyp")
            dateien[pfad] = (eintrag["mode"], kennung(eintrag["sha"]))
    p.fordere(baeume(dateien) == baum, "Abweichender Baumexport")
    return dateien, baum


def quelle(commit, export):
    if export is not None:
        daten = json.loads((export / (kennung(commit) + ".json")).read_bytes(), object_pairs_hook=eindeutig)
        return lese_export(daten)
    dateien = p.dateien(kennung(commit))
    baum = baeume(dateien)
    p.fordere(p.git("rev-parse", commit + "^{tree}").decode().strip() == baum[""], "Git-Baum weicht ab")
    return dateien, baum


def inhalte(dateien, export):
    if export is None:
        roh = p.lesen(oid for _, oid in dateien.values())
    result = {}
    for pfad, (_, oid) in dateien.items():
        if export is None:
            daten = roh[oid]
        else:
            datei = export / kennung(oid)
            if not datei.exists():
                datei = v.ROOT / pfad
            p.fordere(not datei.is_symlink() and datei.resolve() == Path(os.path.abspath(datei)), "Umgeleitete Datei")
            daten = datei.read_bytes()
        p.fordere(git_id("blob", daten) == oid, "Abweichender Inhalt " + pfad)
        result[pfad] = daten
    return result


class Lesebaum:
    """Nur lesbarer Pfadadapter für die unveränderte Grammatikprüfung inventory()."""
    def __init__(self, daten, pfad=PurePosixPath(".")):
        self.daten, self.pfad = daten, pfad
        self.name = pfad.name

    def __truediv__(self, teil):
        return Lesebaum(self.daten, self.pfad / teil)

    def __lt__(self, anderer):
        return self.pfad < anderer.pfad

    def relative_to(self, anderer):
        return self.pfad.relative_to(anderer.pfad)

    def read_bytes(self):
        return self.daten[str(self.pfad)]

    def rglob(self, muster):
        for name in self.daten:
            pfad = PurePosixPath(name)
            if pfad.is_relative_to(self.pfad) and pfad.match(muster):
                yield Lesebaum(self.daten, pfad)


def inventar(dateien, export):
    tests = {pfad: eintrag for pfad, eintrag in dateien.items()
             if pfad.startswith(tuple(s + "/" for s in v.PFADE)) and pfad.endswith(".swift")}
    return v.inventory(Lesebaum(inhalte(tests, export)))


def schutz(alt, stand, neu, werkzeuge):
    p.fordere(set(werkzeuge) == set(release.WERKZEUGE), "Ungenaue Werkzeugliste")
    for pfad, erwartet in release.WERKZEUGE.items():
        p.fordere(neu[pfad][0] == "100644" and stand.get(pfad) != neu[pfad]
                  and p.digest(werkzeuge[pfad]) == erwartet, "Werkzeugbindung verletzt " + pfad)
    p.schutz(alt, stand | {pfad: neu[pfad] for pfad in werkzeuge}, neu)
    return p.delta(alt, neu)


def historisch(alt, basisbaum, daten):
    p.fordere(p.digest(daten[v.VERTRAG]) == v.VERTRAG_HASH, "Abweichender Phase-0-Vertrag")
    vertrag = json.loads(daten[v.VERTRAG], object_pairs_hook=eindeutig)
    p.fordere(p.digest(daten[p.REV]) == p.REV_SHA256, "Historische Revisionsdatei abweichend")
    revision = json.loads(daten[p.REV], object_pairs_hook=eindeutig)
    payload = revision["currentFileInventory"]
    dateien = {row["path"]: (row["mode"], row["blob"]) for row in payload}
    p.fordere(len(payload) == len(dateien) == 706 and p.REV not in dateien
              and dateien | {p.REV: alt[p.REV]} == alt, "Historischer Payload weicht ab")
    wurzeln = {r["path"]: r["tree"] for r in revision["currentTrees"]}
    p.fordere(len(wurzeln) == len(revision["currentTrees"]) == 6
              and set(wurzeln) == {r["path"] for r in vertrag["sources"]}
              and all(basisbaum.get(k) == tree for k, tree in wurzeln.items()), "Sechs historische Wurzeln erwartet")
    pfade = {r["path"] for r in revision["deltaFiles"]}
    p.fordere(len(pfade) == len(revision["deltaFiles"]) == 10, "Historische Änderungsliste weicht ab")
    return vertrag["tests"], wurzeln, pfade


def definitionserhalt(tests, vorher, aktuell, vorgabe=None):
    vergleich = v.abgleich(tests, vorher, aktuell)
    # Auch Verschieben zwischen Dateien bei gleichem Methodenrumpf erfassen.
    for schritt, (alt, neu) in enumerate(((tests, vorher), (vorher, aktuell))):
        for gruppe in alt:
            index = {r["id"]: r for r in neu[gruppe]["definitions"]}
            for row in alt[gruppe]["definitions"]:
                jetzt = index[row["id"]]
                if schritt == 0 and row["id"] in v.VORHER:
                    jetzt = jetzt | {"definitionSha256": row["definitionSha256"]}
                p.fordere(jetzt == row, "Geänderte Testherkunft " + row["id"])
    if vorgabe is not None:
        p.fordere(vergleich["inventarSha256"] == vorgabe, "Testinventar stimmt nicht mit Vorgabe überein")
    return vergleich


def bericht(commit, export=None, inventar_sha256=None):
    alt, basisbaum = quelle(p.BASIS, export)
    heft, _ = quelle(v.HEFT, export)
    stand, _ = quelle(p.STAND, export)
    neu, baum = quelle(commit, export)
    if export is None:
        for früher, später in [(p.BASIS, v.HEFT), (v.HEFT, commit), (p.STAND, commit)]:
            p.git("merge-base", "--is-ancestor", früher, später)
    p.delta(alt, heft)
    p.delta(heft, neu)
    tests, wurzeln, früher = historisch(alt, basisbaum, inhalte({k: alt[k] for k in (v.VERTRAG, p.REV)}, export))
    werkzeuge = inhalte({k: neu[k] for k in release.WERKZEUGE}, export)
    delta = schutz(alt, stand, neu, werkzeuge)
    vorher, aktuell = inventar(heft, export), inventar(neu, export)
    p.fordere(v.digest(vorher) == v.HEFT_HASH, "Historischer Heftstand weicht ab")
    vergleich = definitionserhalt(tests, vorher, aktuell, inventar_sha256)
    return dict(zweck="Offener Erhaltungsabgleich ohne Freigabe", commit=commit, baum=baum[""],
                datenquelle="Git" if export is None else "Baumexport ohne Nachweis der Commitzuordnung",
                abstammungGeprüft=export is None, basis=p.BASIS, heft=v.HEFT, werkzeugstand=p.STAND,
                dateien=len(neu), neuePfade=len(neu.keys() - alt.keys()), geändertePfade=len(delta) - len(neu) + len(alt),
                gelöschtePfade=0, zusätzlichePfadeAusserhalbZehnerliste=len(set(delta) - früher),
                deltaSha256=p.digest(json.dumps([[pfad, *neu[pfad]] for pfad in delta]).encode()),
                quellbäume={k: dict(basis=w, jetzt=baum[k], gleich=w == baum[k]) for k, w in wurzeln.items()},
                identitäten={k: wert for k, wert in vergleich.items() if k != "zusätzlichZumHeft"},
                zusätzlichZumHeft=len(vergleich["zusätzlichZumHeft"]),
                inventarVorgabeAbgeglichen=inventar_sha256 is not None, phase0CI="NOT_RUN", native="NOT_RUN",
                integrationBlocked=True, authenticated=False, candidateApproved=False,
                mergeAuthorized=False, releaseAuthorized=False, uploadAuthorized=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("commit")
    parser.add_argument("--export", type=Path)
    parser.add_argument("--inventar", help="Erwartete SHA-256 des kanonischen Swift-Testinventars")
    args = parser.parse_args()
    try:
        print(json.dumps(bericht(args.commit, args.export, args.inventar), ensure_ascii=False, indent=2, sort_keys=True))
    except (ValueError, KeyError, TypeError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(str(exc))
