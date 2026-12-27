"""Alle Stufen mit zusätzlichen Aufträgen neben den bisherigen Lernformen abgleichen."""
import argparse
import json

from zusatzstationen import PFAD, ROOT, STUFEN, MEDIEN, VORSCHLÄGE, norm, laden, prüfe, stationen, stufenindex

NAMES = ("mathe", "deutsch", "fremd", "natur", "medien", "gestalten", "bewegung")
SUMMEN = (37, 24, 24, 26, 34, 26, 28)
FACH = {"MA": "mathe", "D": "deutsch", "FS": "fremd", "NMG": "natur", "MI": "medien",
        "BG": "gestalten", "TTG": "gestalten", "MU": "bewegung", "BS": "bewegung"}
REGISTER = "ee88b758f1cb31c7996506a20b9e1c7149e06edfc45f2fcd23bc2b04fbaaf5f2"
QUELLEN = [PFAD / ("parallel-" + n + "-v1.json") for n in NAMES]
NACHWEIS = PFAD / "parallel-quellen-v1.json"
ZIELE = [ROOT / f"produkt/Packages/Sources/TaskEngine/Parallelangebot{i}.swift" for i in range(1, 8)]
# Gebundene Differenz zum früheren Stufenbestand, keine Auswahl aus den zu prüfenden Aufgaben.
STUFENCODES = frozenset("""BG.2.A.2.1a BG.2.A.2.1c BG.2.A.2.2b BG.2.B.1.1a BG.2.B.1.3a BG.2.B.1.3b BG.2.B.1.5b
BG.2.C.1.3c BG.2.C.1.3d BG.2.C.2.a BG.2.C.2.c BG.3.B.1.1b BG.3.B.1.2a BS.1.A.1.3c
BS.1.A.1.3d BS.1.A.1.3e BS.3.B.1.1e BS.3.C.1.1c BS.3.C.1.2a BS.3.C.1.2c BS.4.A.1.a
BS.4.A.1.b BS.4.A.1.c BS.4.A.1.d BS.4.B.1.2a BS.4.B.1.4b BS.4.B.1.4c BS.4.B.1.5a D.2.B.1.e
D.2.C.1.c D.2.C.1.e D.4.B.1.c D.4.D.1.c D.4.E.1.d D.5.A.1.a D.5.C.1.b D.5.C.1.d D.5.D.1.b
D.5.D.1.c D.5.E.1.d D.6.A.1.d D.6.A.2.b D.6.A.2.d D.6.A.2.f D.6.A.2.g D.6.B.1.a D.6.B.1.d
D.6.C.1.c D.6.C.1.d D.6.C.1.e D.6.C.1.f D.6.C.1.g FS1E.1.A.1.b FS1E.1.A.1.c FS1E.1.C.1.a
FS1E.2.A.1.a FS1E.2.A.1.b FS1E.3.B.1.a FS1E.3.B.1.c FS1F.1.A.1.b FS1F.1.C.1.a FS1F.2.A.1.a
FS1F.2.A.1.b FS1F.3.A.1.a FS1F.3.A.1.b FS1F.3.A.1.c FS2E.1.A.1.c FS2E.1.C.1.a FS2E.2.A.1.a
FS2E.2.A.1.b FS2E.3.B.1.c FS2F.1.A.1.b FS2F.1.C.1.a FS2F.2.A.1.a FS2F.2.A.1.b FS2F.3.A.1.b
MA.1.A.1.a MA.1.A.2.b MA.1.A.2.g MA.1.A.3.a MA.1.A.3.b MA.1.A.3.c MA.1.A.3.e MA.1.A.4.b
MA.1.A.4.d MA.1.A.4.e MA.1.A.4.h MA.1.B.2.d MA.1.B.2.f MA.1.C.1.c MA.1.C.1.e MA.1.C.2.c
MA.1.C.2.d MA.1.C.2.g MA.2.A.2.c MA.2.A.3.b MA.2.A.3.e MA.2.B.2.d MA.2.C.2.a MA.2.C.4.d
MA.2.C.4.g MA.3.A.2.d MA.3.A.2.e MA.3.A.2.g MA.3.A.3.e MA.3.A.3.f MA.3.B.2.b MA.3.C.1.d
MA.3.C.1.e MA.3.C.1.f MA.3.C.1.g MA.3.C.2.a MA.3.C.2.b MI.1.1.a MI.1.1.b MI.1.1.c MI.1.2.b
MI.1.2.e MI.1.3.a MI.1.3.b MI.1.3.c MI.1.3.d MI.1.3.e MI.1.3.f MI.1.4.a MI.1.4.b MI.1.4.c
MI.2.1.b MI.2.1.c MI.2.1.e MI.2.1.g MI.2.2.a MI.2.2.c MI.2.2.d MI.2.2.e MI.2.2.f MI.2.3.a
MI.2.3.b MI.2.3.c MI.2.3.d MI.2.3.e MI.2.3.f MI.2.3.g MI.2.3.h MI.2.3.i MI.2.3.j MI.2.3.k
MU.2.A.1.b MU.2.A.1.d MU.2.A.1.e MU.5.B.1.c MU.6.A.1.1a MU.6.A.1.1c MU.6.A.1.1d MU.6.A.1.1e
MU.6.A.1.1f MU.6.A.1.1g MU.6.B.1.a MU.6.B.1.d MU.6.B.1.g NMG.1.3.a NMG.10.1.a NMG.10.1.b
NMG.10.1.c NMG.10.1.e NMG.10.1.f NMG.10.3.f NMG.11.4.c NMG.12.3.a NMG.2.1.d NMG.2.2.e
NMG.2.4.b NMG.2.6.a NMG.3.2.b NMG.3.2.e NMG.3.3.a NMG.4.2.a NMG.4.3.b NMG.4.4.1e NMG.5.2.2c
NMG.6.3.e NMG.6.4.c NMG.6.5.g NMG.7.3.c NMG.8.3.d NMG.9.1.f TTG.1.A.1.a TTG.1.A.1.b
TTG.1.B.1.1b TTG.1.B.1.2a TTG.2.A.1.b TTG.2.A.3.b TTG.2.B.1.3a TTG.2.B.1.3b TTG.2.B.1.3c
TTG.2.B.1.4c TTG.2.D.1.4b TTG.2.E.1.1b TTG.3.B.1.a""".split())


def fassungen():
    return [z for name in "MA D FS NMG MI sport musik gestalten".split()
            for z in laden(STUFEN / (name + ".json"))["eintraege"]]


def index(zeilen):
    prüfe(len(STUFENCODES) == 199 and STUFENCODES.isdisjoint(VORSCHLÄGE | MEDIEN), "Differenz zum Ausgangsbestand")
    plan = stufenindex(zeilen, REGISTER, STUFENCODES)
    for k in ("LU", "BE"):
        prüfe(sum(k in z for z in plan.values()) == 187, k + " · Bestand")
    return plan


def prüfen(gruppen, zeilen, belege):
    daten = stationen(gruppen, index(zeilen), belege, NAMES, SUMMEN, lambda c, fach: FACH[fach])
    for f, n in (("BS", 15), ("MU", 13), ("BG", 13), ("TTG", 13), ("FS1E", 7), ("FS1F", 7), ("FS2E", 5), ("FS2F", 5)):
        prüfe(sum(t["code"].startswith(f + ".") for t in daten) == n, f + " · Anzahl")
    return daten


def daten():
    return prüfen([laden(q) for q in QUELLEN], fassungen(), laden(NACHWEIS))


def erzeugen(gruppe, i):
    zeilen = [json.dumps(t, ensure_ascii=False, separators=(",", ":")) for t in gruppe]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/parallelstationen.py\n'
            'extension Lernstation {\n    static let parallel' + str(i) + ' = #"""\n    [\n    '
            + ",\n    ".join(zeilen) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    schreiben = parser.parse_args().schreiben
    gruppen = [laden(q) for q in QUELLEN]
    prüfen(gruppen, fassungen(), laden(NACHWEIS))
    for i, (gruppe, ziel) in enumerate(zip(gruppen, ZIELE, strict=True), 1):
        ausgabe = erzeugen(gruppe, i).encode()
        if schreiben:
            ziel.write_bytes(ausgabe)
        prüfe(ziel.read_bytes() == ausgabe, "Abweichende Stationen " + str(i))
    print("199 Stationen, 187 Verweise je Kanton und sieben eingebettete Fassungen geprüft.")
