"""Lokaler Quellenvergleich und isolierte statische Tests für das Chnobel-Lernheft.
Eine erfolgreiche Ausführung bestätigt ausschliesslich den offenen Entwicklungsvergleich.
"""
import argparse
import hashlib
import inspect
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
import unicodedata

BASIS = "b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2"
STAND = "4f8bc662dc79ff93f21bb9c3eac1fffd7599734c"
CI = "produkt/werkzeuge/ci/"
REV = CI + "phase0-source-revision-01.json"
REG = CI + "phase0-python-suites.json"
TOOLS = "produkt/App/Tools/"
ICON = TOOLS + "test_app_icon.py"
ZUSATZ = sorted("test_app_icon.AppIconTests." + s for s in (
    "test_icon_selection_cannot_be_removed", "test_icon_does_not_replace_privacy_manifest"))
ALTE_IDS = "c2f7579f1cbf2f67b0687e41bf252010a2c54eb3ce095bf187593f7eb16e0113"
ALLE_IDS = "11465c599d635b124935b575a48f9f2a36403c89452ec5d823b9f095361d38ff"
OFFEN = ("produkt/App/", "produkt/Packages/", "produkt/inhalte/",
         "produkt/werkzeuge/lernreise/", "produkt/werkzeuge/reisemath/",
         "docs/", "steuerung/werkzeuge/lernreise/")
TEXTE = {"README.md", "steuerung/STATUS.md", "steuerung/BLOCKER.md"}


def fordere(wert, grund):
    if not wert:
        raise ValueError(grund)


def digest(daten):
    return hashlib.sha256(daten).hexdigest()


def id_digest(ids):
    fordere(ids and len(set(ids)) == len(ids), "Leere oder doppelte Testliste")
    return digest(("\n".join(sorted(ids)) + "\n").encode())


def git(*args, daten=None):
    return subprocess.check_output(["git", "--no-replace-objects", "-c", "protocol.allow=never",
                                    *args], input=daten)


# Rohbytes der ersten Revision aus BASIS. Die lokale Bindung prüft auch
# Exporte ohne Git. Sie ersetzt weder den externen Aussteller noch dessen Belege.
REV_SHA256 = "99648172a3d69854356181f3e4ffdc1d4ad764fd7d92909badd460675464ec28"


def revision_lesen(roh):
    fordere(digest(roh) == REV_SHA256, "Historische Revisionsdatei abweichend")
    return json.loads(roh)


def verzeichnisse(pfade):
    # Auch die Schreibweise gemeinsamer Eltern muss eindeutig sein.
    # Eine Datei darf unter einem anderen Namen kein Verzeichnis belegen.
    ordner = set()
    for pfad in pfade:
        teile = pfad.split("/")
        for i in range(1, len(teile)):
            ordner.add("/".join(teile[:i]))
    formen = {unicodedata.normalize("NFC", p.casefold()) for p in (*pfade, *ordner)}
    fordere(len(formen) == len(pfade) + len(ordner), "Verzeichniskollision")


def dateien(sha):
    fordere(re.fullmatch("[a-f0-9]{40}", sha) and git("cat-file", "-t", sha) == b"commit\n",
            "Vollständige Commit-ID erforderlich")
    ergebnis = {}
    eindeutig = set()
    for zeile in git("ls-tree", "-rz", "--full-tree", sha).rstrip(b"\0").split(b"\0"):
        meta, pfad = zeile.decode().split("\t", 1)
        modus, art, blob = meta.split()
        key = unicodedata.normalize("NFC", pfad.casefold())
        fordere(art == "blob" and modus in ("100644", "100755") and key not in eindeutig
                and not re.search(r"[\\:\x00-\x1f]", pfad)
                and all(p not in ("", ".", "..", ".git") and p == p.rstrip(". ") for p in key.split("/")),
                "Unerwarteter Git-Eintrag")
        eindeutig.add(key)
        ergebnis[pfad] = (modus, blob)
    verzeichnisse(ergebnis)
    return ergebnis


def lesen(ids):
    namen = sorted(set(ids))
    dat = io.BytesIO(git("cat-file", "--batch", daten=("\n".join(namen) + "\n").encode()))
    roh = {}
    for name in namen:
        blob, art, laenge = dat.readline().decode().split()
        wert = dat.read(int(laenge))
        fordere((blob, art, len(wert), dat.read(1)) == (name, "blob", int(laenge), b"\n"), "Git-Blob fehlt")
        roh[name] = wert
    return roh


def delta(alt, neu):
    fordere(alt.keys() <= neu.keys(), "Gelöschte Datei")
    return sorted(p for p in neu if neu[p] != alt.get(p))


def schutz(alt, vorher, neu):
    seit = delta(vorher, neu)
    for p in delta(alt, neu) + seit:
        fordere(p in TEXTE or p.startswith(OFFEN), "Geschützte Grundlage " + p)
        fordere(neu[p][0] == "100644", "Dateimodus " + p)
        if p in seit:
            fordere(not p.startswith((TOOLS, "docs/adr/")) and "/Phase0Fixtures/" not in p,
                    "Geänderte Prüfquelle " + p)
    return set(seit)


def statische_ids(ids, register):
    alt = sorted(i for i in ids if i not in ZUSATZ)
    fordere(len(alt) == register["expected"] == 102 and id_digest(alt) == register["idsSha256"] == ALTE_IDS,
            "102 historische Test-IDs abweichend")
    fordere(sorted(ids) == sorted(alt + ZUSATZ) and id_digest(ids) == ALLE_IDS,
            "Ergänzende Testliste abweichend")
    return alt


class Ergebnis(unittest.TestResult):
    def __init__(self):
        super().__init__()
        self.gestartet, self.erfolgreich = [], []

    def startTest(self, test):
        self.gestartet.append(test.id())
        super().startTest(test)

    def addSuccess(self, test):
        self.erfolgreich.append(test.id())
        super().addSuccess(test)


def vollstaendig(resultat, ids):
    fordere(resultat.wasSuccessful() and not resultat.skipped and not resultat.expectedFailures
            and not resultat.unexpectedSuccesses and resultat.testsRun == len(ids)
            and sorted(resultat.gestartet) == sorted(resultat.erfolgreich) == sorted(ids),
            "Statische Tests unvollständig oder fehlerhaft")


def faelle(suite):
    for test in suite:
        if isinstance(test, unittest.TestSuite):
            yield from faelle(test)
        else:
            yield test


def statisch(quellen):
    register = json.loads(quellen[REG])["suites"]["swift-static"]
    soll = {f["path"]: f["sha256"] for f in register["files"]}
    soll[ICON] = "7dd73f370bbfb4849ac3406705d32cce4a0c9f30685e0c2d731ea5cf4b4b9ecb"
    ist = {p: digest(v) for p, v in quellen.items() if p.startswith(TOOLS + "test_") and p.endswith(".py")}
    fordere(ist == soll, "Testdateien oder Rohbytes abweichend")
    with tempfile.TemporaryDirectory() as ordner:
        root = Path(ordner).resolve()
        for p, daten in quellen.items():
            if p.startswith(("produkt/App/", "produkt/Packages/", "produkt/vertraege/")):
                ziel = root / p
                ziel.parent.mkdir(parents=True, exist_ok=True)
                ziel.write_bytes(daten)
        loader = unittest.TestLoader()
        suite = loader.discover(str(root / TOOLS), pattern="test_*.py")
        fordere(not loader.errors, "Fehler bei der Testsuche")
        ids = []
        for t in faelle(suite):
            pfad = Path(inspect.getfile(type(t))).resolve().relative_to(root).as_posix()
            fordere(pfad in soll and Path(pfad).stem == t.id().split(".")[0], "Falsche Testherkunft")
            ids.append(t.id())
        alt = statische_ids(ids, register)
        result = Ergebnis()
        suite.run(result)
        vollstaendig(result, ids)
        return dict(historischeIDs=alt, historischSha256=ALTE_IDS, zusatzIDs=ZUSATZ,
                    gesamtSha256=ALLE_IDS, dateien=ist, ausgeführt=result.testsRun,
                    erfolgreich=len(result.erfolgreich), übersprungen=len(result.skipped))


def bericht(sha):
    neu = dateien(sha)
    git("merge-base", "--is-ancestor", STAND, sha)
    alt, vorher = dateien(BASIS), dateien(STAND)
    seit = schutz(alt, vorher, neu)
    alle = delta(alt, neu)
    produkt = [p for p in alle if p.startswith("produkt/")]
    basisdateien = {p for p in neu if p.startswith(("produkt/App/", "produkt/Packages/",
                                                   "produkt/vertraege/"))} | {REG, REV}
    objekte = lesen(t[p][1] for t in [alt, vorher, neu] for p in basisdateien | set(alle) | seit if p in t)
    quellen = {p: objekte[neu[p][1]] for p in basisdateien}
    revision = revision_lesen(quellen[REV])
    wurzeln = []
    for eintrag in revision["currentTrees"]:
        p = eintrag["path"]
        baum = git("rev-parse", sha + ":" + p).decode().strip()
        wurzeln.append(dict(pfad=p, erwartet=eintrag["tree"], ermittelt=baum,
                            abweichend=baum != eintrag["tree"]))

    def zeile(stand, pfad):
        if pfad in stand:
            modus, name = stand[pfad]
            daten = objekte[name]
            return dict(modus=modus, blob=name, bytes=len(daten), sha256=digest(daten))
        return None

    return dict(zweck="Lokale Entwicklungsdiagnose", quelle=sha, basis=BASIS, vorher=STAND,
                produktbaum=git("rev-parse", sha + ":produkt").decode().strip(),
                historischerPayload=revision["payloadCommit"], historischeDeltas=len(revision["deltaFiles"]),
                historischesManifestSha256=digest(quellen[REV]), registerSha256=digest(quellen[REG]),
                wurzeln=wurzeln, pfadeGesamt=len(neu), abweichendePfade=len(alle),
                davonProdukt=len(produkt), seitVorher=len(seit),
                differenzen=[dict(pfad=p, basis=zeile(alt, p), vorher=zeile(vorher, p),
                                   jetzt=zeile(neu, p), seitVorher=p in seit, seitBasis=p in alle)
                             for p in sorted(set(alle) | seit)],
                statisch=statisch(quellen), phase0CI="NOT_RUN", native="NOT_RUN",
                integrationBlocked=True, authenticated=False, candidateApproved=False,
                mergeAuthorized=False, releaseAuthorized=False, uploadAuthorized=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("commit")
    args = parser.parse_args()
    try:
        fordere(sys.flags.isolated and sys.dont_write_bytecode, "Mit python -I -B aufrufen")
        print(json.dumps(bericht(args.commit), ensure_ascii=False, sort_keys=True, indent=2))
    except (ValueError, subprocess.CalledProcessError, OSError) as exc:
        sys.exit(str(exc))
