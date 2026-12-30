from hashlib import sha256
import json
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
SKRIPT = Path(__file__).with_name("paketlauf.sh").read_text(encoding="utf-8")
PAKET = (b.PAKETSTART + SKRIPT + b.PAKETENDE
         + """sed -n '/^PROBE-V1 /p; /^ZWEITE-V1 /p' "$RUNNER_TEMP/gesamt.log"\n"""
         + b.PAKETABGLEICH + b.BUCHDAUER + 'PY\ntest -z "$(git status --porcelain)"\n')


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
        jobs["inventar"]["steps"].append({"name": "Beide XML-Berichte", "if": "always()", "run": PAKET})
    return yaml.safe_dump({"name": "Probe", "on": {"push": {"branches": ["ci/lernplan-probe"]}},
                           "permissions": {"contents": "read"}, "env": env, "jobs": jobs},
                          sort_keys=False).encode()


def lauf(nr=41, status="in_progress", zweig="ci/lernheft-pruefung"):
    return dict(id=nr, head_branch=zweig, status=status, conclusion=None,
                repository={"full_name": b.PROJEKT})


def schreibe(ordner, status, zeilen, anzahl=None):
    wert = dict(total_count=len(zeilen) if anzahl is None else anzahl, workflow_runs=zeilen)
    (Path(ordner) / (status + ".json")).write_text(json.dumps(wert), encoding="utf-8")


def freier_stand(ordner):
    for status in b.OFFEN:
        schreibe(ordner, status, [])
    schreibe(ordner, "aktuell", [dict(lauf(status="completed"), conclusion="success")])
    return Path(ordner)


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

    def kern(self, *pakete):
        d = b.lesen(self.a)
        schritte = d["jobs"]["inventar"]["steps"]
        schritte.pop()
        schritte.extend(pakete)
        return eingabe(yaml.safe_dump(d, sort_keys=False).encode())

    def test_vor_beiden_ausgaben_auch_andere_staende_abwarten(self):
        import einzelprobe
        with TemporaryDirectory() as ordner:
            wurzel = freier_stand(ordner)
            kern, plan, einzel, liste = [wurzel / f for f in ("kern", "plan", "einzel", "liste")]
            kern.write_bytes(self.a)
            plan.write_bytes(self.b)
            a = b.lesen(self.a)
            a["jobs"] = {"inventar": a["jobs"]["inventar"]}
            einzel.write_bytes(yaml.safe_dump(a, sort_keys=False).encode())
            liste.write_text("")
            for status in b.OFFEN:
                auftrag = lauf(status=status, zweig="refs/heads/ci/lernplan-andererstand")
                freier_stand(ordner)
                schreibe(wurzel, status, [auftrag])
                schreibe(wurzel, "aktuell", [auftrag])
                with self.subTest(status=status), self.assertRaisesRegex(ValueError, "noch offen .*41"):
                    b.keine_parallele_probe(wurzel)
            for args in ([b.__file__, kern, plan, "--geprueft", eingabe(self.a)[1], eingabe(self.b)[1]],
                         [einzelprobe.__file__, einzel, "--geprueft", eingabe(einzel.read_bytes())[1],
                          "--vorher", plan]):
                cmd = [sys.executable, "-B", *args, "--zweige", liste]
                for option in ([], ["--laufstand", wurzel]):
                    ergebnis = subprocess.run(cmd + option, capture_output=True)
                    self.assertNotEqual(ergebnis.returncode, 0)
                    self.assertEqual(ergebnis.stdout, b"")
                    self.assertIn(b"noch offen" if option else b"--laufstand", ergebnis.stderr)

    def test_macjob_allein_und_abgeschlossene_proben(self):
        with TemporaryDirectory() as ordner:
            wurzel = freier_stand(ordner)
            tablet = lauf(22, zweig="ci/ipad-sprachpause")
            schreibe(wurzel, "in_progress", [tablet])
            schreibe(wurzel, "aktuell", [tablet, dict(lauf(status="completed"), conclusion="failure")])
            b.keine_parallele_probe(wurzel)
            # Auch eine spät sichtbare Warteschlange auf der jüngsten Seite zählt.
            schreibe(wurzel, "aktuell", [tablet, lauf(23, status="queued")])
            with self.assertRaisesRegex(ValueError, "noch offen .*23"):
                b.keine_parallele_probe(wurzel)

    def test_abgeschlossene_zweige_auch_nach_loeschung_beruecksichtigen(self):
        import einzelprobe
        with TemporaryDirectory() as ordner:
            wurzel = freier_stand(ordner)
            kern, plan, einzel, liste = [wurzel / f for f in ("kern", "plan", "einzel", "liste")]
            kern.write_bytes(self.a)
            plan.write_bytes(self.b)
            a = b.lesen(self.a)
            a["jobs"] = {"inventar": a["jobs"]["inventar"]}
            einzel.write_bytes(yaml.safe_dump(a, sort_keys=False).encode())
            liste.write_text("")
            gemeinsam = b.lesen(b.buendeln(eingabe(self.a), eingabe(self.b)))["on"]["push"]["branches"][0]
            gruppe = [b.__file__, kern, plan, "--geprueft", eingabe(self.a)[1], eingabe(self.b)[1]]
            allein = [einzelprobe.__file__, einzel, "--geprueft", eingabe(einzel.read_bytes())[1], "--vorher", plan]
            for args, zweig, ende in [(gruppe, gemeinsam, "failure"),
                                       (gruppe, "refs/heads/ci/lernplan-probe", "success"),
                                       (allein, "ci/lernplan-probe", "failure")]:
                with self.subTest(zweig=zweig, ende=ende):
                    auftrag = dict(lauf(status="completed", zweig=zweig), conclusion=ende)
                    schreibe(wurzel, "aktuell", [auftrag])
                    cmd = [sys.executable, "-B", *args, "--zweige", liste, "--laufstand", wurzel]
                    ergebnis = subprocess.run(cmd, capture_output=True)
                    self.assertNotEqual(ergebnis.returncode, 0)
                    self.assertEqual(ergebnis.stdout, b"")
                    self.assertIn(b"bereits", ergebnis.stderr)
                    # Ein anderer, abgeschlossener Lauf darf die Ausgabe nicht blockieren.
                    freier_stand(ordner)
                    self.assertTrue(subprocess.run(cmd, capture_output=True, check=True).stdout)

    def test_laufantworten_nicht_aus_unvollstaendigen_daten_ableiten(self):
        with TemporaryDirectory() as ordner:
            for status, zeilen, n in (
                ("in_progress", [], 1), ("in_progress", [], False), ("aktuell", [], 0),
                ("aktuell", [lauf()], 101), ("in_progress", [lauf(), lauf()], 2),
                ("queued", [lauf()], 1), ("in_progress", [dict(lauf(), id=True)], 1),
                ("in_progress", [dict(lauf(), conclusion="success")], 1),
                ("in_progress", [dict(lauf(), repository={"full_name": "fremd/app"})], 1),
                ("aktuell", [lauf(status="completed")], 1), ("aktuell", [lauf(status="unbekannt")], 1),
            ):
                wurzel = freier_stand(ordner)
                schreibe(wurzel, status, zeilen, n)
                with self.subTest(status=status, n=n, zeilen=zeilen), self.assertRaises(ValueError):
                    b.keine_parallele_probe(wurzel)
            wurzel = freier_stand(ordner)
            (wurzel / "pending.json").write_text('{"total_count":1,"total_count":0,"workflow_runs":[]}')
            with self.assertRaisesRegex(ValueError, "Doppelter JSON"):
                b.keine_parallele_probe(wurzel)
            (wurzel / "pending.json").unlink()
            with self.assertRaises(OSError):
                b.keine_parallele_probe(wurzel)

    def test_unvereinbare_zeitpunkte_nicht_mischen(self):
        with TemporaryDirectory() as ordner:
            wurzel = freier_stand(ordner)
            tablet = lauf(zweig="ci/ipad-sprachpause")
            schreibe(wurzel, "in_progress", [tablet])
            with self.assertRaisesRegex(ValueError, "Widersprüchlicher"):
                b.keine_parallele_probe(wurzel)
            schreibe(wurzel, "queued", [dict(tablet, status="queued")])
            with self.assertRaisesRegex(ValueError, "Zustandswechsel"):
                b.keine_parallele_probe(wurzel)

    def test_paketlauf_nur_im_neuen_inventar(self):
        alt = {"run": "swift test --parallel --num-workers 1 --xunit-output /ausgabe/gesamt.xml"}
        plan = self.plan("swift test --scratch-path /tmp/bau")
        for text in (PAKET, PAKET.replace(b.BUCHDAUER, "")):
            with self.subTest(dauer=b.BUCHDAUER in text):
                quelle = self.kern({"if": "always()", "run": text})
                früher = b.lesen(self.a)
                früher["jobs"] = {"kopie": {"runs-on": "ubuntu-24.04", "steps": [alt]}}
                roh = yaml.safe_dump(früher).encode()
                neu = b.buendeln(quelle, plan, vorher=[roh])
                self.assertEqual(b.lesen(neu)["jobs"]["inventar"]["steps"][-1]["run"], text)

    def test_paketlauf_muss_einmal_ausgefuehrt_werden(self):
        ok = {"if": "always()", "run": PAKET}
        alt = {"run": "swift test --parallel --num-workers 1 --xunit-output /ausgabe/gesamt.xml"}
        for schritte in [[], [alt], [ok, dict(ok)], [alt, ok], [ok, alt],
                         [ok, {"run": "docker run swift:6.2.1 swift  test --parallel"}],
                         [ok, {"run": "swift\\\n test"}], [ok, {"run": "swift-test"}],
                         [ok | {"if": "false"}], [ok | {"shell": "true {0}"}],
                         [ok | {"run": "exit 0\n" + PAKET}], [ok | {"run": PAKET + alt["run"]}]]:
            with self.subTest(fall=len(schritte)), self.assertRaisesRegex(ValueError, "Paketlauf"):
                b.buendeln(self.kern(*schritte), eingabe(self.b))

    def test_paketlauf_prueft_heredoc_fehlerweg_und_beide_berichte(self):
        for alt, neu in [
                ("if ! docker run", "# if ! docker run"),
                ("--network none swift:6.2.1", "--network host swift:6.2.1"),
                ("abdcae8 bash -s", "abdcae9 bash -s"),
                ("Packages:/code:ro", "Packages:/code:rw"),
                ("bash -s -- /ausgabe", "bash -s -- /tmp"),
                ("<<'PAKETLAUF'", "<<PAKETLAUF"), (SKRIPT, ""), (SKRIPT, SKRIPT * 2),
                ("# Aus dem Paketordner", "# Aus Paketordner"),
                ("swift build", "# swift build"), ("swift test", "# swift test"),
                ("--no-parallel", "--parallel"), ("--skip-build", "--skip-build --filter Tests"),
                ("  exit 1", "  exit 0"), ("python - <<'PY'", "# python - <<'PY'"),
                ("test = validate_swiftpm", "# test = validate_swiftpm"),
                (b.PAKETABGLEICH, ""), (b.PAKETABGLEICH, b.PAKETABGLEICH * 2),
                ('temp/"ausgabe/gesamt.xml"', 'temp/"ausgabe/falsch.xml"'),
                ('temp/"ausgabe/gesamt-swift-testing.xml"', 'temp/"ausgabe/gesamt.xml"'),
                ('inv["packages"]', 'inv["ui"]')]:
            with self.subTest(anfang=alt[:32]):
                text = PAKET.replace(alt, neu, 1)
                self.assertNotEqual(text, PAKET)
                with self.assertRaisesRegex(ValueError, "Paketlauf"):
                    b.buendeln(self.kern({"if": "always()", "run": text}), eingabe(self.b))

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
                   "--laufstand", freier_stand(liste.parent), "--zweige", liste, "--app", ordner]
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
                   eingabe(kern)[1], eingabe(self.b)[1], "--laufstand", freier_stand(liste.parent), "--zweige", liste]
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

    def test_schrittbezeichnung_allein_aendert_die_pruefung_nicht(self):
        a, p = eingabe(self.a), eingabe(self.b)
        for quelle in (self.a, self.b, b.buendeln(a, p).encode()):
            alt = b.lesen(quelle)
            for name, job in alt["jobs"].items():
                for nr, schritt in enumerate(job["steps"]):
                    schritt["name"] = "Anderer Titel " + str(nr)
                roh = yaml.safe_dump(dict(alt, jobs={"kopie": job})).encode()
                with self.subTest(job=name), self.assertRaisesRegex(ValueError, "bereits"):
                    b.buendeln(a, p, vorher=[roh])

    def test_argumentnamen_und_bedingungen_bleiben_erhalten(self):
        job = b.lesen(self.a)["jobs"]["inventar"]
        schritt = job["steps"][0]
        schritt["with"]["name"] = "alt"
        soll = b.pruefschritte(job)
        schritt["name"] = "Nur eine Beschriftung"
        self.assertEqual(b.pruefschritte(job), soll)
        for feld, inhalt in (("with", dict(schritt["with"], name="neu")),
                             ("id", "anders"), ("if", "false"), ("env", {"X": "1"})):
            neu = dict(job, steps=[schritt | {feld: inhalt}, *job["steps"][1:]])
            with self.subTest(feld=feld):
                self.assertNotEqual(b.pruefschritte(neu), soll)
        for falsch in (None, {}, {"name": "leer"}, {"run": 1}, {"uses": ""},
                       {"run": "  "}, {"run": "test", "uses": "a"}):
            with self.subTest(falsch=falsch), self.assertRaisesRegex(ValueError, "unvollst"):
                b.pruefschritte(dict(job, steps=[falsch]))

    def test_altstand_vor_jeder_ausgabe_beider_werkzeuge(self):
        import altstand
        import einzelprobe
        with TemporaryDirectory() as ordner:
            kern, plan, alt, liste, beleg = [Path(ordner) / f for f in
                                             ("kern", "plan", "alt", "zweige", "erhaltung")]
            liste.write_text("")
            alt.write_bytes(beispiel(b.KERN, "c" * 40))
            daten = {"commit": P, "basis": altstand.BASIS,
                     "quellbäume": {k: dict(basis=v, jetzt=v, gleich=True)
                                    for k, v in altstand.BAEUME.items()}}
            richtig = json.dumps(daten)
            daten["quellbäume"]["produkt/App"].update(jetzt="e" * 40, gleich=False)
            falsch = json.dumps(daten)
            aufruf = {"run": "python -B produkt/werkzeuge/ci/phase0_preflight.py --suite phase0-ci"}
            for fall in ("kern", "plan", "beide", "einzel", "ohne", "einzel-ohne"):
                a, p = b.lesen(self.a), b.lesen(self.b)
                einzeln = fall.startswith("einzel")
                if einzeln:
                    a["jobs"] = {"inventar": a["jobs"]["inventar"]}
                if fall in ("kern", "beide", "einzel"):
                    a["jobs"]["inventar"]["steps"].append(dict(aufruf))
                if fall in ("plan", "beide"):
                    p["jobs"]["teilprobe"]["steps"].append(dict(aufruf))
                for datei, wert in ((kern, a), (plan, p)):
                    datei.write_bytes(yaml.safe_dump(wert, sort_keys=False).encode())
                ka, pa = eingabe(kern.read_bytes()), eingabe(plan.read_bytes())
                if einzeln:
                    cmd = [sys.executable, "-B", einzelprobe.__file__, kern, "--geprueft", ka[1], "--vorher", alt]
                else:
                    cmd = [sys.executable, "-B", b.__file__, kern, plan, "--geprueft", ka[1], pa[1]]
                cmd.extend(["--laufstand", freier_stand(liste.parent), "--zweige", liste])
                with self.subTest(fall=fall):
                    if fall.endswith("ohne"):
                        normal = subprocess.run(cmd, check=True, capture_output=True)
                        extra = subprocess.run(cmd + ["--erhaltung", Path(ordner) / "fehlt"],
                                               check=True, capture_output=True)
                        self.assertEqual(normal.stdout, extra.stdout)
                        continue
                    for inhalt, hinweis in [(None, "--erhaltung"), ("", "ZUORDNUNG OFFEN"),
                                             (richtig.replace(P, W), "ZUORDNUNG OFFEN"),
                                             (falsch, "ABWEICHUNG produkt/App")]:
                        args = list(cmd)
                        if inhalt is not None:
                            beleg.write_text(inhalt)
                            args.extend(["--erhaltung", beleg])
                        r = subprocess.run(args, capture_output=True)
                        self.assertNotEqual(r.returncode, 0)
                        self.assertEqual(r.stdout, b"")
                        self.assertIn(hinweis, r.stderr.decode())
                    beleg.write_text(richtig)
                    ok = subprocess.run(cmd + ["--erhaltung", beleg], check=True, capture_output=True)
                    self.assertEqual(ok.stderr, b"")
                    if einzeln:
                        self.assertEqual(ok.stdout, ("EINZELPROBE-V1 " + P + "\n").encode())
                    else:
                        jobs = b.lesen(ok.stdout)["jobs"]
                        self.assertEqual(len(jobs), 8)
                        self.assertEqual(jobs["inventar"], a["jobs"]["inventar"])
                        self.assertEqual(jobs["teilprobe_werkstatt"], p["jobs"]["teilprobe"])

    def einzel(self):
        daten = b.lesen(self.a)
        daten["jobs"] = {"inventar": daten["jobs"]["inventar"]}
        return daten

    def test_bereits_gebuendeltes_inventar_auch_einzeln_sperren(self):
        import einzelprobe
        alt = b.buendeln(eingabe(self.a), eingabe(self.b)).encode()
        daten = eingabe(yaml.safe_dump(self.einzel(), sort_keys=False).encode())
        for vorher in [alt, alt.replace(b"inventar:", b"frueher:").replace(
                b"Beide XML-Berichte", b"Gepruefte Pakete")]:
            with self.subTest(), self.assertRaisesRegex(ValueError, "bereits"):
                einzelprobe.pruefen(*daten, [], [vorher])

    def test_einzelprobe_nach_gruppe_ohne_ausgabe(self):
        import einzelprobe
        with TemporaryDirectory() as ordner:
            neu, alt, liste = [Path(ordner) / n for n in ("neu.yml", "alt.yml", "liste")]
            neu.write_bytes(yaml.safe_dump(self.einzel(), sort_keys=False).encode())
            alt.write_text(b.buendeln(eingabe(self.a), eingabe(self.b)))
            liste.write_text(b.lesen(alt.read_bytes())["on"]["push"]["branches"][0] + "\n")
            cmd = [sys.executable, "-B", einzelprobe.__file__, neu, "--geprueft",
                   eingabe(neu.read_bytes())[1], "--laufstand", freier_stand(liste.parent), "--zweige", liste, "--vorher", alt]
            ergebnis = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(ergebnis.returncode, 0)
            self.assertEqual(ergebnis.stdout, b"")
            self.assertIn(b"bereits", ergebnis.stderr)

    def test_einzelprobe_respektiert_abweichungen_im_gesamtplan(self):
        import einzelprobe
        alt = b.buendeln(eingabe(self.a), eingabe(self.b)).encode()
        daten = eingabe(yaml.safe_dump(self.einzel(), sort_keys=False).encode())
        for vorher in [alt.replace(P.encode(), b"c" * 40), alt.replace(b"echo ", b"echo anders "),
                       alt.replace(b"  STAND:", b"  VARIANTE: zwei\n  STAND:"),
                       alt.replace(b"  WERKZEUGE: " + W.encode(), b"  WERKZEUGE: " + b"d" * 40),
                       alt.replace(b"ubuntu-24.04", b"ubuntu-22.04")]:
            with self.subTest():
                self.assertNotEqual(vorher, alt)
                self.assertEqual(einzelprobe.pruefen(*daten, [], [vorher]), P)
        for name in ("WERKZEUG", "PRODUKT", "WERKZEUGE"):
            with self.subTest(name=name):
                # Die im Gesamtplan zusätzlichen Variablen sind hier echte Eingaben.
                befehl = b"echo $" + name.encode()
                self.assertEqual(einzelprobe.pruefen(
                    *eingabe(daten[0].replace(b"echo inventar", befehl)), [],
                    [alt.replace(b"echo inventar", befehl)]), P)

    def test_keine_matrix_bei_einzelprobe_oder_gesamtplan(self):
        import einzelprobe
        for daten, name in ((self.einzel(), "inventar"), (b.lesen(self.a), "inventar"),
                            (b.lesen(self.b), "bereiche")):
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Matrix"):
                daten["jobs"][name]["strategy"] = {"matrix": {"durchgang": ["1", "2", "3"]}}
                wert = eingabe(yaml.safe_dump(daten, sort_keys=False).encode())
                if len(daten["jobs"]) == 1:
                    einzelprobe.pruefen(*wert, [], [self.b])
                elif name == "bereiche":
                    b.buendeln(eingabe(self.a), wert)
                else:
                    b.buendeln(wert, eingabe(self.b))

    def test_einzelprobe_liefert_nur_bei_geaendertem_inhalt_eine_kennung(self):
        import einzelprobe
        neu = b.lesen(self.a)
        neu["jobs"] = {"inventar": neu["jobs"]["inventar"]}
        daten = eingabe(yaml.safe_dump(neu, sort_keys=False).encode())
        kopie = b.lesen(daten[0])
        kopie["jobs"]["inventar"]["steps"][-1]["name"] = "Anderer Titel"
        kopie["jobs"] = {"anders": kopie["jobs"]["inventar"]}
        alt = yaml.safe_dump(kopie).encode()
        for zweige, vergleich in (([], [alt]), ([], [self.a]), ([], []),
                                    (["refs/heads/ci/lernplan-probe"], [self.b])):
            with self.subTest(zweige=zweige), self.assertRaises(ValueError):
                einzelprobe.pruefen(*daten, zweige, vergleich)
        for vergleich in ([beispiel(b.KERN, "c" * 40)], [alt.replace(b"echo ", b"echo anders ")]):
            self.assertEqual(einzelprobe.pruefen(*daten, [], vergleich), P)

    def test_einzelprobe_ohne_ausgabe_bei_umbenanntem_schritt(self):
        import einzelprobe
        with TemporaryDirectory() as ordner:
            neu, alt, liste = [Path(ordner) / n for n in ("neu.yml", "alt.yml", "liste")]
            daten = b.lesen(self.a)
            daten["jobs"] = {"inventar": daten["jobs"]["inventar"]}
            neu.write_bytes(yaml.safe_dump(daten, sort_keys=False).encode())
            liste.write_text("")
            alt.write_bytes(self.a.replace(b"Beide XML-Berichte", b"Andere Beschriftung"))
            cmd = [sys.executable, "-B", einzelprobe.__file__, neu, "--geprueft",
                   eingabe(neu.read_bytes())[1], "--laufstand", freier_stand(liste.parent), "--zweige", liste, "--vorher", alt]
            ergebnis = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(ergebnis.returncode, 0)
            self.assertEqual(ergebnis.stdout, b"")
            self.assertIn(b"bereits", ergebnis.stderr)
            alt.write_bytes(beispiel(b.KERN, "c" * 40))
            ergebnis = subprocess.run(cmd, check=True, capture_output=True)
            self.assertEqual(ergebnis.stdout, ("EINZELPROBE-V1 " + P + "\n").encode())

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
                   eingabe(self.a)[1], eingabe(self.b)[1], "--laufstand", freier_stand(liste.parent), "--zweige", liste]
            aus = subprocess.run(cmd, check=True, capture_output=True)
            zweig, = b.lesen(aus.stdout)["on"]["push"]["branches"]
            liste.write_text(zweig + "\n")
            neu = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(neu.returncode, 0)
            self.assertEqual(neu.stdout, b"")
            self.assertIn(b"bereits", neu.stderr)


if __name__ == "__main__":
    unittest.main()
