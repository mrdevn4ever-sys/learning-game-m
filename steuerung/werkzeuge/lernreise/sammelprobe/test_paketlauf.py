"""Lokale Prüfung der Aufrufreihenfolge. Das Testprogramm ruft kein Swift auf."""
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest


SKRIPT = Path(__file__).with_name("paketlauf.sh")
ERSATZ = """#!/usr/bin/env bash
set -eu
printf '%s\\n' "$*" >> befehle
nr=$(wc -l < befehle)
if [[ $nr == "$BRUCH" ]]; then exit 71; fi
if [[ $nr == "$LEER" || $nr == 1 ]]; then exit 0; fi
printf 'Testausgabe\\n' > "${!#}"
"""


class Reihenfolge(unittest.TestCase):
    def aufruf(self, abbruch=0, leer=0, alt=""):
        with TemporaryDirectory() as tmp:
            basis = Path(tmp)
            ziel = basis / "frischer Lauf"
            ziel.mkdir()
            if alt:
                (ziel / alt).write_text("alt")
            ersatz = basis / "swift"
            ersatz.write_text(ERSATZ)
            ersatz.chmod(0o700)
            env = dict(os.environ, PATH=tmp + os.pathsep + os.environ["PATH"],
                       BRUCH=str(abbruch), LEER=str(leer))
            r = subprocess.run(["bash", str(SKRIPT), str(ziel)], cwd=tmp, env=env, capture_output=True)
            spur = basis / "befehle"
            zeilen = spur.read_text().replace(str(ziel), "ZIEL").splitlines() if spur.is_file() else []
            if alt:
                self.assertEqual((ziel / alt).read_text(), "alt")
            return r.returncode, zeilen

    def test_ein_bau_zwei_bibliotheken_ohne_filter(self):
        code, aufrufe = self.aufruf()
        self.assertEqual(code, 0)
        basis = "--package-path . --scratch-path ZIEL/pakete --jobs 4"
        self.assertEqual(aufrufe, [
            "build --build-tests " + basis,
            "test " + basis + " --skip-build --enable-xctest --disable-swift-testing --parallel --num-workers 1 --xunit-output ZIEL/gesamt.xml",
            "test " + basis + " --skip-build --disable-xctest --enable-swift-testing --no-parallel --xunit-output ZIEL/gesamt-swift-testing.xml"])

    def test_fehler_bleiben_fehler(self):
        for nr in (1, 2, 3):
            with self.subTest(schritt=nr):
                code, zeilen = self.aufruf(abbruch=nr)
                self.assertEqual((code, len(zeilen)), (71, nr))

    def test_ohne_bericht_keine_weiterarbeit(self):
        for nr in (2, 3):
            with self.subTest(schritt=nr):
                code, zeilen = self.aufruf(leer=nr)
                self.assertNotEqual(code, 0)
                self.assertEqual(len(zeilen), nr)

    def test_keine_wiederverwendung_alter_berichte_oder_bauordner(self):
        for name in ("gesamt.xml", "gesamt-swift-testing.xml", "pakete"):
            with self.subTest(datei=name):
                code, zeilen = self.aufruf(alt=name)
                self.assertNotEqual(code, 0)
                self.assertEqual(zeilen, [])


if __name__ == "__main__":
    unittest.main()
