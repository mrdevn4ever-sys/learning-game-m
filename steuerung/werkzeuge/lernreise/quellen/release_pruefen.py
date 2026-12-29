"""Lokaler Git-Quellenvergleich mit 104 bestehenden und 8 zusätzlichen statischen Tests.

Aufruf im Repository mit python -I -B release_pruefen.py <vollständige Commit-ID>.
Die Diagnose ist unabhängig vom historischen Pflichtlauf und erteilt keine Freigabe.
"""
import argparse
import inspect
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pruefen as p

RELEASE_TEST = p.TOOLS + "test_release_settings.py"
# Vorab geprüfte Rohbytes. Kein anderer Pfad unter Tools darf von p.STAND abweichen.
WERKZEUGE = {
    p.TOOLS + "generate_project.py": "0f3cafc06175b92d7270faa3567d082d104bed617a925c333f1b127c7f59e4ae",
    p.TOOLS + "verify_static.py": "98805cb313a02b0513438843d343d746a48997bcc141b2430441ceb6a6648d0d",
    RELEASE_TEST: "cc9ef7484cd4ba4b4d30480b0f76b55ddee12535c8ac6f6af2788588e22ae1cc",
}
RELEASE_IDS = sorted("test_release_settings.ReleaseSettingsTests." + name for name in (
    "test_app_requires_both_configurations",
    "test_archive_action_is_mandatory_and_unique",
    "test_archive_contains_only_the_app",
    "test_device_only_identity_overrides_fail",
    "test_generated_release_settings",
    "test_info_requires_build_setting_references",
    "test_release_rejects_debug_at_project_and_target_level",
    "test_version_and_app_defaults_cannot_drift",
))
RELEASE_SHA = "201991c3db5718366405094c00e19a4f7efa41d05437bac347f1531e60088af9"
GESAMT_SHA = "8cb0b1b6569a43bf77ed16cd035fa9b8413c7c76aa4b08dcfc2a7c8df9f262ca"


def schutz(alt, vorher, neu):
    # Erst die drei Ausnahmen einzeln verifizieren. Danach den unveränderten
    # historischen Pfadschutz mit diesen drei festen Werkzeugversionen anwenden.
    seit = set(p.delta(vorher, neu))
    p.fordere(WERKZEUGE.keys() <= seit, "Die drei gebundenen Werkzeugänderungen sind erforderlich")
    werkzeuge = {pfad: neu[pfad] for pfad in WERKZEUGE}
    daten = p.lesen(blob for _, blob in werkzeuge.values())
    for pfad, (modus, blob) in werkzeuge.items():
        p.fordere(modus == "100644" and p.digest(daten[blob]) == WERKZEUGE[pfad],
                  "Werkzeugbindung verletzt " + pfad)
    p.schutz(alt, vorher | werkzeuge, neu)
    return seit


def statische_ids(ids, register):
    alt = p.statische_ids([i for i in ids if i not in RELEASE_IDS], register)
    neu = sorted(i for i in ids if i in RELEASE_IDS)
    p.fordere(len(neu) == 8 and neu == RELEASE_IDS and p.id_digest(neu) == RELEASE_SHA,
              "Acht zusätzliche Test-IDs abweichend")
    p.fordere(len(ids) == 112 and p.id_digest(ids) == GESAMT_SHA, "Gesamte Testliste abweichend")
    return alt


def statisch(quellen):
    # Auch am Importpunkt die tatsächlich zu materialisierenden Bytes prüfen.
    for pfad, erwartet in WERKZEUGE.items():
        p.fordere(pfad in quellen and p.digest(quellen[pfad]) == erwartet,
                  "Werkzeugbindung verletzt " + pfad)
    register = json.loads(quellen[p.REG])["suites"]["swift-static"]
    soll = {f["path"]: f["sha256"] for f in register["files"]}
    soll[p.ICON] = "7dd73f370bbfb4849ac3406705d32cce4a0c9f30685e0c2d731ea5cf4b4b9ecb"
    soll[RELEASE_TEST] = WERKZEUGE[RELEASE_TEST]
    ist = {pfad: p.digest(daten) for pfad, daten in quellen.items()
           if pfad.startswith(p.TOOLS + "test_") and pfad.endswith(".py")}
    p.fordere(ist == soll, "Testdateien oder Rohbytes abweichend")
    with tempfile.TemporaryDirectory() as ordner:
        root = Path(ordner).resolve()
        for pfad, daten in quellen.items():
            if pfad.startswith(("produkt/App/", "produkt/Packages/", "produkt/vertraege/")):
                ziel = root / pfad
                ziel.parent.mkdir(parents=True, exist_ok=True)
                ziel.write_bytes(daten)
        loader = unittest.TestLoader()
        suite = loader.discover(str(root / p.TOOLS), pattern="test_*.py")
        p.fordere(not loader.errors, "Fehler bei der Testsuche")
        ids = []
        for t in p.faelle(suite):
            pfad = Path(inspect.getfile(type(t))).resolve().relative_to(root).as_posix()
            p.fordere(pfad in soll and Path(pfad).stem == t.id().split(".")[0], "Falsche Testherkunft")
            ids.append(t.id())
        alt = statische_ids(ids, register)
        result = p.Ergebnis()
        suite.run(result)
        p.vollstaendig(result, ids)
        return dict(historischeIDs=alt, historischSha256=p.ALTE_IDS, zusatzIDs=p.ZUSATZ,
                    bisherSha256=p.ALLE_IDS, releaseIDs=RELEASE_IDS, releaseSha256=RELEASE_SHA,
                    gesamtSha256=GESAMT_SHA, dateien=ist, werkzeugeSha256=WERKZEUGE,
                    ausgeführt=result.testsRun, erfolgreich=len(result.erfolgreich),
                    übersprungen=len(result.skipped))


def bericht(sha):
    neu = p.dateien(sha)
    p.git("merge-base", "--is-ancestor", p.STAND, sha)
    alt, vorher = p.dateien(p.BASIS), p.dateien(p.STAND)
    seit = schutz(alt, vorher, neu)
    alle = p.delta(alt, neu)
    basisdateien = {pfad for pfad in neu if pfad.startswith(
        ("produkt/App/", "produkt/Packages/", "produkt/vertraege/"))} | {p.REG, p.REV}
    objekte = p.lesen(t[pfad][1] for t in (alt, vorher, neu)
                      for pfad in basisdateien | set(alle) | seit if pfad in t)
    quellen = {pfad: objekte[neu[pfad][1]] for pfad in basisdateien}
    revision = p.revision_lesen(quellen[p.REV])
    wurzeln = []
    for eintrag in revision["currentTrees"]:
        pfad = eintrag["path"]
        baum = p.git("rev-parse", sha + ":" + pfad).decode().strip()
        wurzeln.append(dict(pfad=pfad, erwartet=eintrag["tree"], ermittelt=baum,
                            abweichend=baum != eintrag["tree"]))

    def zeile(stand, pfad):
        if pfad in stand:
            modus, name = stand[pfad]
            daten = objekte[name]
            return dict(modus=modus, blob=name, bytes=len(daten), sha256=p.digest(daten))
        return None

    return dict(zweck="Lokale Entwicklungsdiagnose mit zusätzlichen Release-Einstellungen",
                quelle=sha, basis=p.BASIS, vorher=p.STAND,
                produktbaum=p.git("rev-parse", sha + ":produkt").decode().strip(),
                historischerPayload=revision["payloadCommit"], historischeDeltas=len(revision["deltaFiles"]),
                historischesManifestSha256=p.digest(quellen[p.REV]), registerSha256=p.digest(quellen[p.REG]),
                wurzeln=wurzeln, pfadeGesamt=len(neu), abweichendePfade=len(alle),
                davonProdukt=sum(pfad.startswith("produkt/") for pfad in alle), seitVorher=len(seit),
                differenzen=[dict(pfad=pfad, basis=zeile(alt, pfad), vorher=zeile(vorher, pfad),
                                   jetzt=zeile(neu, pfad), seitVorher=pfad in seit, seitBasis=pfad in alle)
                             for pfad in sorted(set(alle) | seit)],
                statisch=statisch(quellen), phase0CI="NOT_RUN", native="NOT_RUN",
                integrationBlocked=True, authenticated=False, candidateApproved=False,
                mergeAuthorized=False, releaseAuthorized=False, uploadAuthorized=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("commit")
    args = parser.parse_args()
    try:
        p.fordere(sys.flags.isolated and sys.dont_write_bytecode, "Mit python -I -B aufrufen")
        print(json.dumps(bericht(args.commit), ensure_ascii=False, sort_keys=True, indent=2))
    except (ValueError, subprocess.CalledProcessError, OSError) as exc:
        sys.exit(str(exc))
