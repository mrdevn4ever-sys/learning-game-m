from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess
import sys
import unittest
from unittest.mock import patch

import yaml
import buendeln as b

P = "a" * 40
W = "b" * 40


def eingabe(daten):
    return daten, sha256(daten).hexdigest()


def beispiel(namen, produkt=P):
    env = {"STAND": produkt, "EXPECTED_SOURCE_SHA": produkt}
    jobs = {}
    if namen == b.LERNPLAN:
        env.update(PRODUKT=produkt, WERKZEUG=W, WERKZEUGE=W)
    for name in sorted(namen):
        jobs[name] = {"runs-on": "ubuntu-24.04", "steps": [
            {"uses": "actions/checkout@" + "f"*40,
             "with": {"ref": W if name == "bereiche" else produkt, "persist-credentials": "false"}},
            {"run": "echo " + name}]}
    if namen == b.KERN:
        jobs["teilprobe"]["env"] = {"WERKZEUG": produkt}
    return yaml.safe_dump({"name": "Probe", "on": {"push": {"branches": ["ci/lernplan-probe"]}},
                           "permissions": {"contents": "read"}, "env": env, "jobs": jobs},
                          sort_keys=False).encode()


class BuendelTests(unittest.TestCase):
    def setUp(self):
        self.a, self.b = beispiel(b.KERN), beispiel(b.LERNPLAN)

    aufruf = ('python -I -B quelle/steuerung/werkzeuge/lernreise/aufgabenansicht.py app '
              '| tee "$RUNNER_TEMP/rueckgabe"')
    vergleich = """grep -Fx 'AUFGABENANSICHT-V1 70 940 99' "$RUNNER_TEMP/rueckgabe" """.strip()

    def plan(self, *befehle):
        d = b.lesen(self.b)
        d["jobs"]["teilprobe"]["steps"].extend({"run": z} for z in befehle)
        return eingabe(yaml.safe_dump(d, sort_keys=False).encode())

    def test_profilstart_prueft_heft_vor_ausgabe(self):
        plan = self.plan(self.aufruf, self.vergleich, 'node test_bildstellen.cjs alt neu --profilstart')
        alt = b.buendeln(eingabe(self.a), plan)
        with patch.object(b, "ansichten") as ansicht, patch.object(b.subprocess, "run") as starten:
            starten.return_value = subprocess.CompletedProcess([], 0, b"HEFTSTAND-V1 9\n", b"")
            self.assertEqual(b.buendeln(eingabe(self.a), plan, app=Path("quelle")), alt)
            ansicht.assert_called_once()
            starten.assert_called_once_with([sys.executable, "-I", "-B",
                                             Path(b.__file__).resolve().with_name("heftstand.py"),
                                             Path("quelle")], capture_output=True)

    def test_profilstart_lehnt_fehler_und_fremde_ausgaben_ab(self):
        plan = self.plan(self.aufruf, self.vergleich, 'node test_bildstellen.cjs alt neu --profilstart')
        ok = b"HEFTSTAND-V1 9\n"
        with patch.object(b, "ansichten"), patch.object(b.subprocess, "run") as starten:
            for code, aus, fehler in [(1, ok, b""), (0, ok, b"fremd"), (0, ok * 2, b""),
                                       (0, b"", b""), (0, b"HEFTSTAND-V1 8\n", b"")]:
                starten.return_value = subprocess.CompletedProcess([], code, aus, fehler)
                with self.assertRaisesRegex(ValueError, "Historische Reisehefttests"):
                    b.buendeln(eingabe(self.a), plan, app=Path("."))

    def test_ansichten_gleiche_ausgabe_ohne_ausfuehrung_der_vorlage(self):
        plan = self.plan(self.aufruf + "\n" + self.vergleich)
        alt = b.buendeln(eingabe(self.a), plan)
        probe = subprocess.CompletedProcess([], 0, b"AUFGABENANSICHT-V1 70 940 99\n")
        with patch.object(b.subprocess, "run", return_value=probe) as run:
            self.assertEqual(alt, b.buendeln(eingabe(self.a), plan, app=Path("quelle")))
            run.assert_called_once_with([sys.executable, "-I", "-B",
                                        Path(b.__file__).resolve().parents[1] / "aufgabenansicht.py",
                                        Path("quelle")], capture_output=True)

    def test_ansichten_fehlende_doppelte_und_fremde_schritte(self):
        a, v = self.aufruf, self.vergleich
        for schritte in [(a,), (v,), (v, a), (a, v), ("# " + a + "\n" + v,),
                         (a + "\n# " + v,), (a + "\n" + v + "\n" + v,),
                         (v + "\n" + a,), (a + "\n" + v.replace("rueckgabe", "anders"),)]:
            with self.subTest(schritte=schritte), patch.object(b.subprocess, "run") as run:
                with self.assertRaisesRegex(ValueError, "nicht eindeutig"):
                    b.buendeln(eingabe(self.a), self.plan(*schritte), app=Path("."))
                run.assert_not_called()

    def test_ansichten_falsche_zahlen_und_fehlende_messung(self):
        plan = self.plan(self.aufruf + "\n" + self.vergleich)
        for status, zahl in [(0, "69 940 99"), (0, "70 941 99"), (0, "70 940 98"),
                             (1, "70 940 99"), (0, ""), (0, "70 940 99\nZusatz")]:
            probe = subprocess.CompletedProcess([], status, ("AUFGABENANSICHT-V1 " + zahl + "\n").encode())
            with self.subTest(zahl=zahl), patch.object(b.subprocess, "run", return_value=probe):
                with self.assertRaisesRegex(ValueError, "Aufgabenansicht"):
                    b.buendeln(eingabe(self.a), plan, app=Path("."))

    def test_ansichten_ohne_appbaum_bleibt_ausgabe_leer(self):
        with TemporaryDirectory() as ordner:
            a, p, liste = [Path(ordner) / n for n in ["kern.yml", "plan.yml", "liste"]]
            plan, wert = self.plan(self.aufruf + "\n" + self.vergleich)
            a.write_bytes(self.a)
            p.write_bytes(plan)
            liste.write_text("")
            cmd = [sys.executable, "-B", b.__file__, a, p, "--geprueft", eingabe(self.a)[1], wert,
                   "--zweige", liste, "--app", ordner]
            probe = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(probe.returncode, 0)
            self.assertEqual(probe.stdout, b"")
            self.assertIn(b"Aufgabenansicht", probe.stderr)

    def test_jobs_und_lokale_quelle_bleiben_erhalten(self):
        text = b.buendeln(eingabe(self.a), eingabe(self.b))
        d = b.lesen(text)
        self.assertEqual(len(d["jobs"]), 8)
        self.assertEqual(d["permissions"], {"contents": "read"})
        self.assertEqual(d["jobs"]["teilprobe"]["env"]["WERKZEUG"], P)
        self.assertEqual(d["env"]["WERKZEUG"], W)
        self.assertEqual(d["jobs"]["teilprobe_werkstatt"], b.lesen(self.b)["jobs"]["teilprobe"])
        self.assertEqual(text.split("\njobs:\n")[1], self.a.decode().split("\njobs:\n")[1] +
                         self.b.decode().split("\njobs:\n")[1].replace("  teilprobe:\n", "  teilprobe_werkstatt:\n"))

    def test_gepruefte_bytes_sind_erforderlich(self):
        with self.assertRaises(ValueError):
            b.buendeln((self.a + b"\n", eingabe(self.a)[1]), eingabe(self.b))

    def test_andere_quelle(self):
        with self.assertRaises(ValueError):
            b.buendeln(eingabe(self.a), eingabe(beispiel(b.LERNPLAN, "c" * 40)))

    def test_abweichung_trotz_passender_pruefsumme(self):
        for vorher, nachher in [(b"contents: read", b"contents: write"),
                                 (b"  inventar:", b"  antwortfolgen:"),
                                 (b"echo inventar", b"git push"),
                                 (b"echo inventar", b"echo secrets.TEST"),
                                 (b"checkout@", b"upload-artifact@"),
                                 (b"ref: " + P.encode(), b"ref: " + W.encode()),
                                 (b"ref: " + P.encode(), b"ref: main"),
                                 (b"runs-on:", b"permissions: write-all\n    runs-on:"),
                                 (b"persist-credentials: 'false'", b"persist-credentials: 'true'"),
                                 (b"  verlauf:", b"  anderer:")]:
            with self.subTest(fall=vorher):
                neu = self.a.replace(vorher, nachher, 1)
                self.assertNotEqual(self.a, neu)
                with self.assertRaises(ValueError):
                    b.buendeln(eingabe(neu), eingabe(self.b))

    def test_namenswechsel_ist_keine_neue_pruefung(self):
        alt = b.buendeln(eingabe(self.a), eingabe(self.b))
        zweig, = b.lesen(alt)["on"]["push"]["branches"]
        neu = self.a.replace(b"ci/lernplan-probe", b"ci/lernplan-nochmal")
        self.assertEqual(alt, b.buendeln(eingabe(neu), eingabe(self.b)))
        with self.assertRaisesRegex(ValueError, "bereits"):
            b.buendeln(eingabe(neu), eingabe(self.b), [zweig])

    def test_bereits_eingeplante_einzelteile_sperren_die_gruppe(self):
        a = eingabe(self.a.replace(b"ci/lernplan-probe", b"ci/lernheft-einzeln"))
        p = eingabe(self.b.replace(b"ci/lernplan-probe", b"ci/lernplan-einzeln"))
        erwartet = b.buendeln(a, p)
        self.assertEqual(erwartet, b.buendeln(a, p, ["ci/lernheft-anderer-stand", "ci/lernplan-alt"]))
        name, = b.lesen(erwartet)["on"]["push"]["branches"]
        for zweig in ["ci/lernheft-einzeln", "ci/lernplan-einzeln", name]:
            for davor in ["", "refs/heads/"]:
                with self.subTest(zweig=zweig, davor=davor):
                    with self.assertRaisesRegex(ValueError, "bereits"):
                        b.buendeln(a, p, ["ci/lernplan-alt", " " + davor + zweig + "\r\n"])

    def test_kein_yaml_wenn_nur_der_kern_schon_laeuft(self):
        with TemporaryDirectory() as ordner:
            a, p, liste = [Path(ordner) / n for n in ["kern.yml", "plan.yml", "liste"]]
            kern = self.a.replace(b"ci/lernplan-probe", b"ci/lernheft-einzeln")
            a.write_bytes(kern)
            p.write_bytes(self.b)
            liste.write_text("refs/heads/ci/lernheft-einzeln\n")
            cmd = [sys.executable, "-B", b.__file__, a, p, "--geprueft",
                   eingabe(kern)[1], eingabe(self.b)[1], "--zweige", liste]
            neu = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(neu.returncode, 0)
            self.assertEqual(neu.stdout, b"")
            self.assertIn(b"bereits", neu.stderr)

    def test_umbenannte_einzelzweige_und_jobs(self):
        a, p = eingabe(self.a), eingabe(self.b)
        ganz = b.buendeln(a, p).encode()
        for vorlage in [self.a, self.b, ganz]:
            vorher = b.lesen(vorlage)
            vorher["name"] = "Neuer Titel"
            vorher["on"]["push"]["branches"] = ["ci/lernplan-kopie"]
            vorher["jobs"] = {"kopie": next(iter(vorher["jobs"].values()))}
            roh = yaml.safe_dump(vorher).encode()
            with self.assertRaisesRegex(ValueError, "bereits"):
                b.buendeln(a, p, vorher=[roh])

    def test_andere_quellen_und_geaenderte_schritte_bleiben_moeglich(self):
        a, p = eingabe(self.a), eingabe(self.b)
        anders = beispiel(b.KERN, "c" * 40)
        jetzt = self.a.replace(b"echo ", b"echo anders ")
        extra = self.a.replace(b"  STAND:", b"  VARIANTE: zwei\n  STAND:")
        self.assertNotEqual(extra, self.a)
        self.assertEqual(b.buendeln(a, p), b.buendeln(a, p, vorher=[anders, jetzt, extra]))
        with self.assertRaisesRegex(ValueError, "bereits"):
            b.buendeln(a, p, vorher=[anders, self.b])

    def test_ungueltige_eingereichte_vorlage(self):
        for daten in [b"", b"jobs: {}", b"env: {STAND: ab}\njobs: {eins: {}}",
                      self.a.replace(b"steps:", b"unbekannt:")]:
            with self.assertRaisesRegex(ValueError, "unvollst"):
                b.buendeln(eingabe(self.a), eingabe(self.b), vorher=[daten])

    def test_keine_ausgabe_beim_zweiten_aufruf(self):
        with TemporaryDirectory() as ordner:
            a, p, liste = [Path(ordner) / n for n in ["kern.yml", "plan.yml", "liste"]]
            a.write_bytes(self.a)
            p.write_bytes(self.b)
            liste.write_text("")
            cmd = [sys.executable, "-B", b.__file__, a, p, "--geprueft",
                   eingabe(self.a)[1], eingabe(self.b)[1], "--zweige", liste]
            aus = subprocess.run(cmd, check=True, capture_output=True)
            zweig, = b.lesen(aus.stdout)["on"]["push"]["branches"]
            liste.write_text(zweig + "\n")
            neu = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(neu.returncode, 0)
            self.assertEqual(neu.stdout, b"")
            self.assertIn(b"bereits", neu.stderr)


if __name__ == "__main__":
    unittest.main()
