"""Vergleicht die unveränderte Phase-0-Basis mit dem Stand der Lernreise.
Dies ist eine offene Entwicklungshilfe ohne Freigabe- oder Mergefunktion.
"""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))
from produkt.werkzeuge.ci.phase0_snapshot import inventory
from produkt.werkzeuge.ci.phase0_evidence import expected_rows

BASIS = "b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2"
HEFT = "1ce15ff878cd82b2d4e39aab701671ce758a55f9"
HEFT_HASH = "b18ed1c920e161902ba7ac699ec4506a462d2d0636e9c17d3c7276e4c0ea1bcb"
VERTRAG = "produkt/werkzeuge/ci/phase0-contract.json"
VERTRAG_HASH = "416847885a4e2ee6d3635590476f76698868ba94d59f1807c8e46a7a30eee9f5"
PFADE = ("produkt/Packages/Tests", "produkt/App/ChnobelTests", "produkt/App/ChnobelUITests")
QUELLEN = ("produkt/", ".github/workflows/", "MASTERPROMPT.md", "AGENTS.md")
VORHER = {
    "ChnobelTests.Phase0StoreTests.checkpointFailurePreservesPriorPageAndBlocksContinuation",
    "ChnobelTests.Phase0StoreTests.failureBeforeCommitRollsBackDraftAndDatabase",
    "ChnobelUITests.Phase0UITests.phase0AbortAndRestart",
}


def git(*args):
    return subprocess.check_output(["git", "--no-replace-objects", *args], cwd=ROOT)


def prüfen(bedingung, grund):
    if not bedingung:
        raise ValueError(grund)


def dateien(sha):
    raw = git("ls-tree", "-rz", sha, "--", *QUELLEN)
    result = {}
    for row in raw.rstrip(b"\0").split(b"\0"):
        meta, path = row.decode().split("\t", 1)
        mode, kind, oid = meta.split()
        prüfen(kind == "blob" and mode in {"100644", "100755"}, path)
        prüfen(path not in result and ".." not in Path(path).parts and not path.startswith("/"), path)
        result[path] = (mode, oid)
    return result


def definitionen(files):
    with TemporaryDirectory() as d:
        for path, (_, oid) in files.items():
            if path.startswith(PFADE) and path.endswith(".swift"):
                ziel = Path(d) / path
                ziel.parent.mkdir(parents=True, exist_ok=True)
                ziel.write_bytes(git("cat-file", "blob", oid))
        return inventory(Path(d))


def digest(tests):
    return sha256(json.dumps(tests, sort_keys=True).encode()).hexdigest()


def index(tests):
    prüfen(set(tests) == {"packages", "swiftdata", "ui"}, "Fehlende Prüfgruppe")
    return {(gruppe, row["framework"], row["id"]): row["definitionSha256"]
            for gruppe, lanes in tests.items() for row in expected_rows(lanes)}


def abgleich(alt, heft, neu):
    a, b, c = index(alt), index(heft), index(neu)
    prüfen(a.keys() <= b.keys() <= c.keys(), "Frühere Identität fehlt oder wurde umgehängt")
    geändert = {k[2] for k in a if a[k] != b[k]}
    prüfen(geändert == VORHER, "Abweichende historische Teständerungen")
    prüfen(all(b[k] == c[k] for k in b), "Änderung einer früheren Heftprüfung")
    return {
        "basis": len(a), "heft": len(b), "lernreise": len(c),
        "vorherGeändert": sorted(geändert),
        "zusätzlichZumHeft": sorted(k[2] for k in c.keys() - b.keys()),
        "gruppen": dict(Counter(k[0] for k in c)), "inventarSha256": digest(neu),
    }


def bericht(sha):
    prüfen(len(sha) == 40 and all(c in "0123456789abcdef" for c in sha), "Voller Commit erforderlich")
    git("merge-base", "--is-ancestor", BASIS, HEFT)
    git("merge-base", "--is-ancestor", HEFT, sha)
    alt, heft, neu = map(dateien, (BASIS, HEFT, sha))
    prüfen(alt.keys() <= heft.keys() <= neu.keys(), "Gelöschte Quellen")
    for path in set(alt) | set(neu):
        if path.startswith(("produkt/werkzeuge/ci/", ".github/", "produkt/vertraege/",
                            "produkt/werkzeuge/referenz", "produkt/werkzeuge/steuerung/", "MASTERPROMPT", "AGENTS")):
            prüfen(alt.get(path) == neu.get(path), "Veränderte Prüfgrundlage " + path)
    vertrag = git("cat-file", "blob", alt[VERTRAG][1])
    prüfen(sha256(vertrag).hexdigest() == VERTRAG_HASH, "Abweichender historischer Vertrag")
    vorher = definitionen(heft)
    prüfen(digest(vorher) == HEFT_HASH, "Falscher Heftstand")
    tests = abgleich(json.loads(vertrag)["tests"], vorher, definitionen(neu))
    delta = []
    for path in sorted(neu):
        if alt.get(path) == neu[path]:
            continue
        mode, oid = neu[path]
        delta.append({"pfad": path, "modus": mode, "blob": oid,
                      "sha256": sha256(git("cat-file", "blob", oid)).hexdigest(),
                      "seitHeftGeändert": heft.get(path) != neu[path]})
    return {"basis": BASIS, "heft": HEFT, "quelle": sha, "tests": tests, "änderungen": delta,
            "mergeberechtigt": False, "freigegeben": False}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("commit")
    parser.add_argument("--prüfen", type=Path)
    args = parser.parse_args()
    daten = bericht(args.commit)
    if args.prüfen:
        prüfen(daten == json.loads(args.prüfen.read_text(encoding="utf-8")), "Inventar stimmt nicht überein")
        print("Vergleich bestanden", daten["tests"]["gruppen"], len(daten["änderungen"]), "geänderte Pfade")
    else:
        print(json.dumps(daten, indent=2, ensure_ascii=False, sort_keys=True))
