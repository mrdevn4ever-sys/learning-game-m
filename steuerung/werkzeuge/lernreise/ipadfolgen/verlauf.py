"""Prüft die Git-Voraussetzung der Geräteprobe lokal ohne Netzverbindung.

Mit Python 3 und Git ausführen. Die Gegenprobe verwendet ausschliesslich
temporäre Arbeitskopien und die beiden im Aufruf angegebenen Vorlagen.
"""

import argparse
from pathlib import Path
import re
import subprocess
import tempfile


def verlauf(stand, app):
    """Schmale Struktur der beiden erzeugten Vorlagen, kein allgemeiner YAML-Leser."""
    muster = r"^      - uses: actions/checkout@[a-f0-9]{40}\n        with:\n((?:          .+\n)+)"
    blöcke = re.findall(muster, stand, re.M)
    if not blöcke or "quellen/release_pruefen.py" not in stand:
        raise ValueError("Geräteprobe nicht gefunden")
    block = blöcke[0].splitlines()
    felder = [zeile.strip().split(": ", 1) for zeile in block]
    werte = dict(felder)
    if (len(werte) != len(felder) or werte.get("persist-credentials") != "false"
            or not re.fullmatch(r"'[a-f0-9]{40}'", werte.get("ref", ""))
            or werte.get("path", "") != app or werte.get("fetch-depth") != "0"):
        raise ValueError("Produktquelle ohne vollständige Historie")
    return werte["ref"][1:-1]


def prüfen(gerät, paket):
    produkt = verlauf(gerät, "app")
    if verlauf(paket, "") != produkt:
        raise ValueError("Verschiedene Referenzen")
    for falsch in (gerät.replace("          fetch-depth: 0\n", "", 1),
                   gerät.replace("fetch-depth: 0", "fetch-depth: 1", 1),
                   gerät.replace("fetch-depth: 0", "fetch-depth: 0\n          fetch-depth: 1", 1),
                   gerät.replace("path: app", "path: quelle", 1)):
        try:
            verlauf(falsch, "app")
        except ValueError:
            continue
        raise ValueError("Gegenprobe nicht erkannt")

    with tempfile.TemporaryDirectory() as tmp:
        ort = Path(tmp)
        projekt = ort / "projekt"
        projekt.mkdir()

        def git(pfad, *args, ok=True):
            return subprocess.run(["git", "--no-replace-objects", "-c", "protocol.allow=never",
                                   "-c", "protocol.file.allow=always", *args], cwd=pfad,
                                  capture_output=True, check=ok, text=True)

        git(projekt, "init", "-q")
        refs = []
        for i in range(3):
            (projekt / "stand").write_text(str(i), encoding="ascii")
            git(projekt, "add", "stand")
            git(projekt, "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                "-c", "commit.gpgsign=false", "commit", "-q", "-m", str(i))
            refs.append(git(projekt, "rev-parse", "HEAD").stdout.strip())
        for ziel, tiefe in [("kurz", ["--depth=1"]), ("voll", [])]:
            git(ort, "clone", "-q", *tiefe, projekt.as_uri(), ziel)
            pfad = ort / ziel
            if git(pfad, "rev-parse", "HEAD").stdout.strip() != refs[-1]:
                raise ValueError("Produktstand")
            for alt in refs[:-1]:
                lesen = git(pfad, "ls-tree", "-rz", "--full-tree", alt, ok=False)
                davor = git(pfad, "merge-base", "--is-ancestor", alt, refs[-1], ok=False)
                erwartet = ziel == "voll"
                if (lesen.returncode == 0) != erwartet or (davor.returncode == 0) != erwartet:
                    raise ValueError("Vorgänger oder Abstammung")
    print("VERLAUF-V1", produkt, 2, 4, 8)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("geraet", type=Path)
    parser.add_argument("ipad", type=Path)
    a = parser.parse_args()
    prüfen(a.geraet.read_text(encoding="utf-8"), a.ipad.read_text(encoding="utf-8"))
