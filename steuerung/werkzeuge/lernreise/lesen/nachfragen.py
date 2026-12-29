"""Prüft die Zuordnung einer Lesefrage zu Aussage und Quellenfassung.

Die Eingabedateien stammen aus demselben Projekt. Dieses Programm kann
Vertauschungen erkennen. Die fachliche Prüfung der Aussage bleibt offen.
"""
import hashlib
from itertools import permutations
from pathlib import Path
import runpy
import sys

lesen = runpy.run_path(str(Path(__file__).with_name("belege.py")))
erwarte, quellen, kontrolliere, stand = (lesen[k] for k in ("erwarte", "quellen", "kontrolliere", "stand"))

FRAGEN = "021c6fe599809c105c1fde9ef03caf1cdd9c6cf948f956263d341a0845bce77d"
BELEGE = "0eb94fe6cef4c8bcf7cb74f980294891febd839377769156acfe40a7f914c35f"


def tabelle(pfad, erwartet):
    roh = pfad.read_bytes()
    erwarte(hashlib.sha256(roh).hexdigest() == erwartet, pfad.name)
    return [z.split("\t") for z in roh.decode().splitlines()]


def eingebettet(src, name):
    text = (src / (name + ".swift")).read_text(encoding="utf-8")
    _, daten, _ = text.split('"""')
    return [z.split("|") for z in daten.strip().splitlines()]


def abgleich(ist, soll):
    erwarte(len(ist) == len(soll) == 120, "Anzahl")
    for i, z in enumerate(ist):
        erwarte(z == soll[i], f"Zeile {i+1}")


def ablehnen(ist, soll):
    try:
        abgleich(ist, soll)
    except ValueError:
        return
    raise ValueError("Veränderte Fragen angenommen")


def prüfen(root):
    produkt, doc = root / "produkt", root / "docs/lehrplan"
    src = produkt / "Packages/Sources/TaskEngine"
    register = quellen(produkt)
    _, *belege = tabelle(doc / "quellenfragen.tsv", BELEGE)
    kontrolliere(eingebettet(src, "Quellenaussagen"), belege, register)
    karte = {b[0]: b for b in belege}
    fragen = tabelle(doc / "nachfragen.tsv", FRAGEN)
    ist = eingebettet(src, "Quellenfragen")
    abgleich(ist, fragen)
    erwarte(len(register) == len(fragen) and set(karte) == {f[0] for f in fragen}, "Karten")
    erwarte(all(len(f) == 5 for f in fragen), "Spalten")
    erwarte(len({f[4] for f in fragen}) == 120, "Vorschläge")
    erwarte(len({s.casefold() for f in fragen for s in f[1:4]}) == 360, "Doppelte Frage")

    paare = []
    versuche = 0
    for i, f in enumerate(fragen):
        b = karte[f[0]]
        for j, frage in enumerate(f[1:4]):
            erwarte(frage.endswith("?") and frage.count("?") == 1 and frage == frage.strip(), f[0])
            paare.append([f[0], j, frage, b[8+j], b[7], b[12], f[4] if j == 2 else ""])
        for folge in permutations(f[1:4]):
            if list(folge) == f[1:4]:
                continue
            probe = ist.copy()
            probe[i] = [f[0], *folge, f[4]]
            ablehnen(probe, fragen)
            versuche += 1
        for feld in (0, 1, 2, 3, 4):
            probe = ist.copy()
            probe[i] = f.copy()
            probe[i][feld] = fragen[(i+1) % len(fragen)][feld]
            ablehnen(probe, fragen)
            versuche += 1
    ablehnen(ist[:-1], fragen)
    ablehnen(ist[1:] + ist[1:2], fragen)
    erwarte(versuche == 1200 and len(paare) == 360, "Nenner")
    print("FRAGEBELEG-V1", len(karte), len(paare), versuche + 2, stand(paare))


if __name__ == "__main__":
    prüfen(Path(sys.argv[1]))
