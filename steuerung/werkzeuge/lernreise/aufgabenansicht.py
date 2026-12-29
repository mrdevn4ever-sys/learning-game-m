"""Statische Gegenprobe zum Fehler Xcode 26.3 in NotebookView.swift.

Erkennt das beobachtete Muster bei regulären mehrzeiligen Rückgaben mit
lokalen Bindungen. Keine Swift-Typprüfung und keine Aussage zum Build.
"""
from hashlib import sha256
from pathlib import Path
import re
import sys

VORHER = "26d20728890a4d4bef9c3c241da6eb51ea0cf1b69a804bd6fb39a8f90d7b4035"


def suche(text):
    zeilen = text.splitlines()
    treffer = []
    anzahl = 0
    for i, zeile in enumerate(zeilen):
        if not re.search(r"\bsome (?:SwiftUI\.)?View\s*\{\s*$", zeile):
            continue
        anzahl += 1
        if ("ViewBuilder" in zeile or i and "@ViewBuilder" in zeilen[i-1]
                or re.search(r"\bvar body\b", zeile)):
            continue
        einzug = len(zeile) - len(zeile.lstrip(" "))
        ebene = []
        for z in zeilen[i+1:]:
            tiefe = len(z) - len(z.lstrip(" "))
            if tiefe == einzug and z.strip() == "}":
                break
            if tiefe == einzug + 4 and z.strip() and not z.strip().startswith("//"):
                ebene.append(z.strip())
        if (any(z.startswith(("let ", "var ")) for z in ebene)
                and not any(z.startswith("return ") for z in ebene)
                and any(re.match(r"[A-Z][\w.]*[\s({]", z) for z in ebene)):
            treffer.append(i + 1)
    return anzahl, treffer


def prüfen(root):
    dateien = sorted((root / "produkt/App/Chnobel").rglob("*.swift"))
    views = 0
    for pfad in dateien:
        zahl, stellen = suche(pfad.read_text(encoding="utf-8"))
        if stellen:
            raise ValueError((pfad, stellen))
        views += zahl
    ziel = (root / "produkt/App/Chnobel/Views/NotebookView.swift").read_bytes()
    gut = b"        return VStack(alignment: .leading, spacing: 20) {"
    if ziel.count(gut) != 1:
        raise ValueError("Aufgabenansicht")
    alt = ziel.replace(gut, gut.replace(b"return ", b""))
    if sha256(alt).hexdigest() != VORHER or suche(alt.decode())[1] != [99]:
        raise ValueError("Die Gegenprobe muss den Fehler aus 107eff2 reproduzieren")
    print("AUFGABENANSICHT-V1", len(dateien), views, 99)


if __name__ == "__main__":
    prüfen(Path(sys.argv[1]))
