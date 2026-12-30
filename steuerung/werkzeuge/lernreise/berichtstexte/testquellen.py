"""Nur Testdaten. Historische Prüfungen behalten ihre ursprünglichen Eingaben.

Der normale Aufruf der Prüfer lehnt fremde Quellen ab. Für die Tests
historischer Stände wird ein eigenes Verzeichnis aus den festgelegten
Git-Objekten angelegt. Keine Nachladung, kein Checkout, kein Programmstart
aus dem historischen Quellbaum.
"""
from hashlib import sha1
import os
from pathlib import Path
import re
import subprocess
import tempfile


def identisch(daten, objekt):
    return sha1(f"blob {len(daten)}\0".encode() + daten).hexdigest() == objekt


def kopie(testklasse, wurzel, stand):
    ziel = tempfile.TemporaryDirectory()
    testklasse.addClassCleanup(ziel.cleanup)
    basis = Path(ziel.name)
    for pfad, objekt in stand["quellen"].items():
        if (Path(pfad).is_absolute() or ".." in Path(pfad).parts or "\\" in pfad
                or not re.fullmatch("[a-f0-9]{40}", objekt)):
            raise ValueError("Ungültige Testquelle")
        quelle = wurzel / pfad
        if quelle.is_symlink() or not quelle.resolve().is_relative_to(wurzel.resolve()):
            raise ValueError("Unzulässiger Quellpfad")
        daten = quelle.read_bytes() if quelle.is_file() else None
        if daten is None or not identisch(daten, objekt):
            probe = subprocess.run(["git", "-C", str(wurzel), "--no-replace-objects",
                                    "cat-file", "blob", objekt], capture_output=True,
                                   env={**os.environ, "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0"})
            if probe.returncode or not identisch(probe.stdout, objekt):
                raise ValueError("Historisches Git-Objekt für " + pfad + " fehlt")
            daten = probe.stdout
        ausgabe = basis / pfad
        ausgabe.parent.mkdir(parents=True, exist_ok=True)
        ausgabe.write_bytes(daten)
    return basis
