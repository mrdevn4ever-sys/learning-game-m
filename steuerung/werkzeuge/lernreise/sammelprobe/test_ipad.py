"""Gegenproben mit beiden originalen, fest gebundenen Vorlagen."""
from hashlib import sha256
import shutil
import sys
import tempfile
from pathlib import Path
import subprocess
import unittest

from copy import deepcopy
import yaml

import ipad
import json
from test_macstand import probe
from buendeln import lesen


ALT = b"""on:
  push:
    branches: [ci/ipad-alt]
jobs:
  anders:
    runs-on: macos-26
    steps:
      - run: probe
"""


class IPad(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.roh = [(ipad.ORDNER / f"{a}-{ipad.PRODUKT[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        cls.einzeln = [lesen(t.decode()) for t in cls.roh]
        cls.name, cls.text = ipad.verbinden(*cls.roh)
        cls.daten = lesen(cls.text)
        cls.jobs = cls.daten["jobs"]

    def test_originale_unveraendert(self):
        namen = []
        for datei in self.einzeln:
            for name, job in datei["jobs"].items():
                namen.append(name)
                self.assertEqual({k: v for k, v in self.jobs[name].items() if k not in {"if", "needs"}},
                                 {k: v for k, v in job.items() if k not in {"if", "needs"}})
        self.assertEqual(len(namen), 15)
        self.assertCountEqual(namen, self.jobs)
        self.assertEqual(self.daten["env"], self.einzeln[0]["env"])
        self.assertEqual(self.daten["permissions"], {"contents": "read"})
        self.assertEqual(self.daten["concurrency"], self.einzeln[1]["concurrency"])
        self.assertEqual(self.daten["on"], {"push": {"branches": [self.name]}})

    def test_keine_vertauschten_oder_geaenderten_eingaben(self):
        a, b = self.roh
        for paar in ((b, a), (a + b" ", b), (a, b.replace(b"read", b"write")),
                     (a, b.replace(ipad.PRODUKT.encode(), b"a" * 40)),
                     (a.replace(b"process.exitCode=1", b"process.exitCode=0"), b)):
            with self.assertRaisesRegex(ValueError, "Vorlage"):
                ipad.verbinden(*paar)

    def test_vor_der_ersten_folge(self):
        self.assertNotIn("needs", self.jobs["pakete"])
        self.assertNotIn("if", self.jobs["einstieg"])
        self.assertEqual(self.jobs["einstieg"]["needs"], ["pakete"])
        for i in range(1, 13):
            job = self.jobs[f"folge{i}"]
            self.assertEqual(job["needs"], ["pakete", "einstieg"] +
                             ([f"folge{i-3}"] if i > 3 else []))
            self.assertEqual(job["if"], "$" + "{{ !cancelled() && needs.pakete.result == 'success'"
                             " && needs.einstieg.result == 'success' }}")
            self.assertIn(f"/lauf.py {i}\n", next(s["run"] for s in job["steps"]
                                                   if s.get("id") == "abgleich"))

    def test_vereinigung_auch_nach_teilfehler(self):
        job = self.jobs["vereinigung"]
        self.assertEqual(job["needs"], [f"folge{i}" for i in range(1, 13)])
        self.assertEqual(job["if"], "$" + "{{ !cancelled() && (" + " || ".join(
            f"needs.folge{i}.result != 'skipped'" for i in range(1, 13)) + ") }}")
        self.assertEqual(job["steps"][-1]["env"]["FOLGENBELEGE"], "$" + "{{ toJSON(needs) }}")
        self.assertIn("/lauf.py 0\n", job["steps"][-1]["run"])

    def test_schreibpause_aendert_keine_fruehere_probe(self):
        alt = "a4a05c4dcfbadb4082e1a976669ef53439526d83"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-05127d86057c81955a77")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "def8e6cac92837c39a734400013b76738a0b5f7b")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2494, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("52f2660c7acff68d0a2f9096b691368f224a2fd7feff78142f7045638806f6ce"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_tagesblick_aendert_keine_fruehere_probe(self):
        alt = "6a7a9b2bfcaee02443d93c64890c402b5a0ff42e"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-0497c9004ffc2b04637f")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "aa23e8fbc8f73b7c4e0c5b0120259c7d597661d3")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2484, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("fdb87c13b9eb16d8c5d3d388973a8c8720853826002a8b872b8ccd378e1bd0ca"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_hoerauftrag_aendert_keine_fruehere_probe(self):
        alt = "ff83c02e9643466557d54f520b2db58af57e8142"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-0be18c637da30c02d1c8")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "cee23f27f087bd64539a54a29f93146711cd8173")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2484, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("487ffb7a4fc22a368a13345796f9140b140f246cea1e75471319eeaf58a25bb9"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_fragetipp_aendert_keine_fruehere_probe(self):
        alt = "ec94a0d78f21df294e9b8fac582a847878fe854d"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-071b860733ef602060f8")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "9ccfa05d29b99584cdbeec04859bf6193bd2d478")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2471, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("6a05ba7168cbc32ab39a93b3ea9ddb0f0f85f585218ed3d33bc1f8b47823638a"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_wechselhilfe_aendert_keine_fruehere_probe(self):
        alt = "e0ba6d643f552af67b3c7aea54792d052161cf4d"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-bddbae6512eeeff4e8bb")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "45320a493203257f2614ca4c2769f15d22cc713b")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2471, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("56400bf5c0070d4f846820cd651f398106f7ad45b3dc4d6ca81d0eefe27ad6af"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_lesefrage_aendert_keine_fruehere_probe(self):
        alt = "7610d7e2839b3d7a0bc7f4016914075b2f26d7e6"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertEqual(name, "ci/ipad-gemeinsam-99d4003c78b33596ddfa")
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "834fd47191bc3d7dd46ad531d7cc37f91bbf2570")
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2460, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("9e8454201cf091555ea21a140034693c97dfc99cc2b91599ef2dbbffbfebeb3d"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_fachwahl_aendert_keine_fruehere_probe(self):
        alt = "da9fc87832df9e042101024f0afab0e95f0d5dd5"
        roh = [(ipad.ORDNER / f"{a}-{alt[:7]}.yml").read_bytes() for a in ("start", "ipad")]
        name, text = ipad.verbinden(*roh, produkt=alt)
        self.assertNotEqual(self.name, name)
        self.assertIn('{"packages": 2454, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("06465b2f8cdcd73dac00dba9c44beddfd5410f882591ee119214949fae1296c1"), 4)
        self.assertNotIn(ipad.PRODUKT, text)
        self.assertNotIn(alt, self.text)

    def test_beide_produkte_getrennt_pruefen(self):
        alt = "d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881"
        ausgabe = ipad.ausgabe(["ci/ipad-alt"], "", alt, vorher=[ALT])
        self.assertEqual(lesen(ausgabe)["on"]["push"]["branches"], ["ci/ipad-gemeinsam-d05ca98975d6227439e2"])
        self.assertIn(alt, ausgabe)
        self.assertNotIn(ipad.PRODUKT, ausgabe)
        self.assertNotIn(alt, self.text)
        self.assertNotEqual(ausgabe, self.text)
        with self.assertRaisesRegex(ValueError, "Produktstand"):
            ipad.ausgabe(["ci/ipad-alt"], "", alt[:7])

    def test_keine_mischung_von_einstieg_und_gesamtlauf(self):
        vorher = [(ipad.ORDNER / f"{a}-d8ce758.yml").read_bytes() for a in ("start", "ipad")]
        for paar in ((vorher[0], self.roh[1]), (self.roh[0], vorher[1])):
            for stand in ipad.STÄNDE:
                with self.assertRaisesRegex(ValueError, "Vorlage"):
                    ipad.verbinden(*paar, produkt=stand)

    def test_jeder_stand_nur_mit_eigener_startprobe(self):
        paare = {}
        for stand in ipad.STÄNDE:
            paare[stand] = [(ipad.ORDNER / f"{art}-{stand[:7]}.yml").read_bytes()
                             for art in ("start", "ipad")]
        self.assertIn("7ad8d38ae41125924b357dac50f223d1d7aa9a64", paare)
        self.assertIn("b80cd9f348cbc4855338133341d3cdae556a2119", paare)
        self.assertIn("a3af9aa77acbf4d4545c7fb4367a96de6b8091ea", paare)
        self.assertIn("f829728fb694be15a6850332557081714458d700", paare)
        self.assertIn("35f1d9d04eacead7839d51073be0e43023eddd5a", paare)
        self.assertIn("bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5", paare)
        self.assertIn("b61f8d91ab356ec1375c4070b7b742a3a676863f", paare)
        self.assertIn("958524c65a301ca3d6368dc76a0aa25eae0d0587", paare)
        self.assertIn("63270eae79bf05c5ea47e69e6b8e82dd882e063b", paare)
        self.assertIn("291381d32ec0b656323e50484a0f35b21f28cbb9", paare)
        self.assertIn("51538bc9b1337143e885f8f3379b1afb3d393b9d", paare)
        self.assertIn("e0dc341dde5a4b6aecb4639babb84c641d55d6c3", paare)
        self.assertIn("97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad", paare)
        self.assertIn("8d0533073fbc12de7238c032be29916b2d481e34", paare)
        self.assertIn("a874b24a480240c66e7642f5851dc43c31ca9e4a", paare)
        self.assertIn("115e2a784cbeb16f86d7b022676115c851432b4b", paare)
        self.assertIn("49b8e9ad7fdf8870b08dda94dd4e370c667cd296", paare)
        self.assertIn("3a9e3426ba2f4af3a03652ac4696834cf18fb9dc", paare)
        self.assertIn("ba9ea062078e2a2f747af4a418a09e449751ac84", paare)
        self.assertIn("775827cc498714f7cfccf4585a687d1f4a9487e7", paare)
        self.assertIn("113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b", paare)
        self.assertIn("da9fc87832df9e042101024f0afab0e95f0d5dd5", paare)
        self.assertIn("7610d7e2839b3d7a0bc7f4016914075b2f26d7e6", paare)
        self.assertIn("e0ba6d643f552af67b3c7aea54792d052161cf4d", paare)
        self.assertIn("ec94a0d78f21df294e9b8fac582a847878fe854d", paare)
        self.assertIn("ff83c02e9643466557d54f520b2db58af57e8142", paare)
        self.assertIn("6a7a9b2bfcaee02443d93c64890c402b5a0ff42e", paare)
        self.assertIn("a4a05c4dcfbadb4082e1a976669ef53439526d83", paare)
        self.assertIn("14f3fe01fd894e8797cc76efba1abe430dce0cf3", paare)
        self.assertIn("a24b1c2d179085819a1e17ee888f0ed2bd4f1aea", paare)
        self.assertIn("062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0", paare)
        self.assertIn("254c649a70d28f296963037d9c9ab3a5fdc1f282", paare)
        self.assertIn("654fabcfe1433d42fabee1427918d070c854a54f", paare)
        self.assertIn("3045a903104035fa0c537d4d9ea5c8ef73ada206", paare)
        namen = set()
        for stand, (start, gesamt) in paare.items():
            name, ausgabe = ipad.verbinden(start, gesamt, produkt=stand)
            self.assertIn(stand, ausgabe)
            if stand in ipad.NUR_ARCHIV:
                with self.assertRaisesRegex(ValueError, "Archiv"):
                    ipad.ausgabe(["ci/ipad-alt"], "", stand, vorher=[ALT])
            else:
                self.assertEqual(ipad.ausgabe(["ci/ipad-alt"], "", stand, vorher=[ALT]), ausgabe)
            namen.add(name)
            for anderer, (fremdstart, fremdtest) in paare.items():
                if anderer == stand:
                    continue
                self.assertNotIn(anderer, ausgabe)
                for paar in ((fremdstart, gesamt), (start, fremdtest)):
                    with self.subTest(stand=stand, anderer=anderer):
                        with self.assertRaisesRegex(ValueError, "Vorlage"):
                            ipad.verbinden(*paar, produkt=stand)
        self.assertEqual(len(namen), len(paare))

    def test_archiv_mit_veraltetem_versatz_liefert_keine_ausgabe(self):
        self.assertEqual({s[:7] for s in ipad.NUR_ARCHIV}, {"51538bc", "e0dc341"})
        for stand in ipad.NUR_ARCHIV:
            roh = (ipad.ORDNER / f"start-{stand[:7]}.yml").read_text(encoding="utf-8")
            self.assertIn('"$datei" --tonanzeige', roh)
            with self.assertRaisesRegex(ValueError, "Archiv"):
                ipad.ausgabe(["ci/ipad-alt"], "", stand, vorher=[ALT])

    def test_tonstand_und_profilstart_sind_nicht_austauschbar(self):
        schritte = self.jobs["einstieg"]["steps"]
        ipad.startvergleich(schritte)
        for alt, neu in (("--profilstart", "--tonanzeige"), ("20 88", "20 84"),
                         ("2 3 4 9", "2 3 4 8"), ("14 2 2 13", "13 2 2 13"),
                         ("20 136", "20 88"), ("--schreibblatt", "--profilstart"),
                         ("5e7aabef", "0e7aabef"), ('"$historisch/ReiseheftUITests.swift"', '"$datei"'),
                         ("$RUNNER_TEMP/tonstand.swift", "$datei"), ("dad461", "bad461"),
                         ("set -euo pipefail", "set -eu"), ("tee ", "cat "),
                         ("--tonanzeige", "--profilstart")):
            with self.subTest(alt=alt):
                kopie = deepcopy(schritte)
                for s in kopie:
                    if "run" in s:
                        s["run"] = s["run"].replace(alt, neu)
                with self.assertRaisesRegex(ValueError, "Profilstart"):
                    ipad.startvergleich(kopie)

    def test_vergleich_nur_in_separater_datei_und_vor_profilstart(self):
        schritte = self.jobs["einstieg"]["steps"]
        for alt, neu in [(' > "$RUNNER_TEMP/tonstand.swift"', ' > "$datei"'),
                         ("LC_ALL=C sed", "sed"), ("shasum -a 256 -c -", "true"),
                         ("test_bildstellen.cjs", "test_bildstellen_alt.cjs")]:
            kopie = deepcopy(schritte)
            for s in kopie:
                if "run" in s:
                    s["run"] = s["run"].replace(alt, neu)
            with self.assertRaises(ValueError):
                ipad.startvergleich(kopie)

    def test_offene_auftraege(self):
        with self.assertRaisesRegex(ValueError, "offen"):
            ipad.ausgabe(["ci/ipad-alt"], "52589627008\n")

    def test_bereits_geplant_oder_gestartet(self):
        for alt in [self.name] + [d["on"]["push"]["branches"][0] for d in self.einzeln]:
            with self.subTest(zweig=alt), self.assertRaisesRegex(ValueError, "bereits"):
                ipad.ausgabe(["ci/ipad-alt", " refs/heads/" + alt], "")

    def test_zweignamen_und_unabhaengige_wiederholung(self):
        for fehler in ([], ["  "], ["main"], ["ci/ipad-?"]):
            with self.assertRaisesRegex(ValueError, "Liste"):
                ipad.ausgabe(fehler, "")
        wieder = ipad.ausgabe(["ci/ipad-alt"], "", vorher=[ALT])
        self.assertEqual(wieder, self.text)
        self.assertEqual(self.name, ipad.ZWEIG + sha256(
            wieder.replace(self.name, ipad.ZWEIG).encode()).hexdigest()[:20])

    def test_keine_teilausgabe_der_konsole(self):
        with tempfile.TemporaryDirectory() as verzeichnis:
            zweige = Path(verzeichnis, "zweige.txt")
            offen = Path(verzeichnis, "offen.txt")
            mac = Path(verzeichnis, "mac.json")
            mac.write_text(json.dumps(probe()), encoding="utf-8")
            befehl = [sys.executable, "-B", ipad.__file__, "--zweige", zweige, "--offen", offen, "--macjobs", mac]
            for namen, status in (("ci/ipad-alt", "52589627008"), (self.name, ""), ("", "")):
                zweige.write_text(namen, encoding="utf-8")
                offen.write_text(status, encoding="utf-8")
                antwort = subprocess.run(befehl, capture_output=True)
                self.assertNotEqual(antwort.returncode, 0)
                self.assertEqual(antwort.stdout, b"")
                self.assertTrue(antwort.stderr)


    def test_umbenannte_auftraege_und_einzelne_gruppen(self):
        alias = "ci/ipad-kopie"
        for alt in self.einzeln + [self.daten]:
            with self.subTest(alt=alt["name"]):
                neu = deepcopy(alt)
                neu["name"] = "Neue Beschriftung"
                neu["on"]["push"]["branches"] = [alias]
                neu["jobs"] = {"teil" + str(i): v for i, v in enumerate(neu["jobs"].values())}
                for job in neu["jobs"].values():
                    for i, schritt in enumerate(job["steps"]):
                        schritt["name"] = "Schritt " + str(i)
                with self.assertRaisesRegex(ValueError, "bereits"):
                    ipad.ausgabe([alias], "", vorher=[yaml.safe_dump(neu).encode()])
        for key, job in self.jobs.items():
            with self.subTest(teil=key), self.assertRaisesRegex(ValueError, "bereits"):
                alt = {"on": {"push": {"branches": [alias]}}, "jobs": {"einzeln": job}}
                ipad.ausgabe([alias], "", vorher=[yaml.safe_dump(alt).encode()])

    def test_luecken_und_fremde_zweige(self):
        for namen, daten in [(["ci/ipad-alt"], []),
                             (["ci/ipad-alt", "ci/ipad-fehlt"], [ALT]),
                             (["ci/ipad-fremd"], [ALT]), (["ci/ipad--"], [ALT]),
                             (["ci/ipad-alt"], [ALT.replace(b"jobs:", b"jobs: {}\njobs:")]),
                             (["ci/ipad-alt"], [ALT.replace(b"run: probe", b"name: leer")])]:
            with self.subTest(zweige=namen), self.assertRaises(ValueError):
                ipad.ausgabe(namen, "", vorher=daten)

    def test_alle_fassungen_desselben_zweigs(self):
        alt = self.text.replace(self.name, "ci/ipad-alt", 1).encode()
        for reihe in ([ALT, alt], [alt, ALT]):
            with self.assertRaisesRegex(ValueError, "bereits"):
                ipad.ausgabe(["refs/heads/ci/ipad-alt"], "", vorher=reihe)

    def test_mac_stoerung_bei_leerer_warteschlange_ohne_ausgabe(self):
        with tempfile.TemporaryDirectory() as tmp:
            basis = Path(tmp)
            ordner = basis / "vorlagen"
            ordner.mkdir()
            (ordner / "alt.yml").write_bytes(ALT)
            (basis / "zweige").write_text("ci/ipad-alt\n")
            (basis / "offen").write_text("")
            cmd = [sys.executable, "-B", ipad.__file__, "--zweige", basis / "zweige",
                   "--offen", basis / "offen", "--vorlagen", ordner]
            mac = basis / "mac.json"
            fehlt = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(fehlt.returncode, 0)
            self.assertEqual(fehlt.stdout, b"")
            alt = [dict(probe()[0], conclusion="cancelled", runner_id=0, steps=[])]
            for wert in ("[]", "{}", "x", json.dumps(alt),
                         json.dumps(probe()).replace('"id":', '"id": 1, "id":')):
                mac.write_text(wert, encoding="utf-8")
                fehler = subprocess.run(cmd + ["--macjobs", mac], capture_output=True)
                self.assertNotEqual(fehler.returncode, 0)
                self.assertTrue(fehler.stderr)
                self.assertEqual(fehler.stdout, b"")

    def test_konsole_liefert_erst_nach_vollstaendigem_vergleich(self):
        with tempfile.TemporaryDirectory() as verzeichnis:
            basis = Path(verzeichnis)
            ordner = basis / "vorlagen"
            ordner.mkdir()
            (basis / "zweige").write_text("ci/ipad-alt\n")
            (basis / "offen").write_text("")
            cmd = [sys.executable, "-B", ipad.__file__, "--zweige", basis / "zweige",
                   "--offen", basis / "offen"]
            mac = basis / "mac.json"
            mac.write_text(json.dumps(probe()), encoding="utf-8")
            cmd += ["--macjobs", mac]
            for zusatz in ([], ["--vorlagen", ordner]):
                ergebnis = subprocess.run(cmd + zusatz, capture_output=True)
                self.assertNotEqual(ergebnis.returncode, 0)
                self.assertEqual(ergebnis.stdout, b"")
            cmd += ["--vorlagen", ordner]
            (ordner / "andere.yml").write_bytes(ALT)
            ergebnis = subprocess.run(cmd, capture_output=True, check=True)
            self.assertEqual(ergebnis.stdout, self.text.encode())
            (ordner / "kopie.yaml").write_text(self.text.replace(self.name, "ci/ipad-alt", 1))
            ergebnis = subprocess.run(cmd, capture_output=True)
            self.assertNotEqual(ergebnis.returncode, 0)
            self.assertIn(b"bereits", ergebnis.stderr)
            self.assertEqual(ergebnis.stdout, b"")

    @unittest.skipUnless(shutil.which("bash"), "Bash erforderlich")
    def test_beide_swift_berichte_aus_demselben_bau(self):
        schritte = self.jobs["pakete"]["steps"]
        block, = [s["run"] for s in schritte if "paketlauf.sh" in s.get("run", "")]
        self.assertIn('{"packages": 2545, "swiftdata": 57, "ui": 266}', self.text)
        self.assertEqual(self.text.count("45e70cdabfd9fded4262262a7762c0cde1f788b810ab87f60b5c1273ff7a661f"), 4)
        self.assertIn('test "$(swift --version)" = "$(xcrun swift --version)"', block)
        self.assertEqual(block.count('bash "$skript" "$RUNNER_TEMP/Swiftberichte"'), 1)
        self.assertEqual(block.count('result = pakete(ordner / "gesamt.xml", '
                                     'ordner / "gesamt-swift-testing.xml", json.loads(raw)["packages"])'), 1)
        self.assertIn('ordner = temp / "Swiftberichte"', block)
        self.assertIn('hashlib.sha256(raw).hexdigest() != "45e70cdabfd9fded4262262a7762c0cde1f788b810ab87f60b5c1273ff7a661f"', block)
        self.assertNotIn("xcrun swift test", block)
        self.assertNotIn("--filter", block)

    def test_beide_swift_berichte_im_altstand(self):
        stand = "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc"
        start, voll = [(ipad.ORDNER / f"{art}-{stand[:7]}.yml").read_bytes() for art in ("start", "ipad")]
        _, text = ipad.verbinden(start, voll, produkt=stand)
        jobs = lesen(text)["jobs"]
        self.assertEqual(len(jobs), 14)
        self.assertEqual(jobs["vereinigung"]["needs"], [f"folge{i}" for i in range(1, 12)])
        self.assertEqual(sum("run" in s for j in jobs.values() for s in j["steps"]), 59)
        schritte = jobs["pakete"]["steps"]
        block, = [s["run"] for s in schritte if "paketlauf.sh" in s.get("run", "")]
        self.assertIn('{"packages": 2416, "swiftdata": 54, "ui": 264}', text)
        self.assertEqual(text.count("f917d975aa7ea24336372aba056bde70dbc1c3f5c409e2cb8998d565f1007bc8"), 4)
        self.assertIn('test "$(swift --version)" = "$(xcrun swift --version)"', block)
        self.assertEqual(block.count('bash "$skript" "$RUNNER_TEMP/Swiftberichte"'), 1)
        self.assertEqual(block.count('result = pakete(ordner / "gesamt.xml", '
                                     'ordner / "gesamt-swift-testing.xml", json.loads(raw)["packages"])'), 1)
        self.assertIn('ordner = temp / "Swiftberichte"', block)
        self.assertIn('hashlib.sha256(raw).hexdigest() != "f917d975aa7ea24336372aba056bde70dbc1c3f5c409e2cb8998d565f1007bc8"', block)
        self.assertNotIn("xcrun swift test", block)
        self.assertNotIn("--filter", block)

    def test_werkzeug_und_produkt_der_vier_abläufe(self):
        for art in ("start", "ipad", "mess", "geraet"):
            with self.subTest(art=art):
                roh = (ipad.ORDNER / f"{art}-3a9e342.yml").read_bytes()
                self.assertEqual(sha256(roh).hexdigest(), {
                    "geraet": "fc1bf2bf6dc2d5ee88e6d352495983070b96a0ff4ee95887643dd5f557976cda",
                    "ipad": "d7e82b9f62d857a32238c9d5830eab5b0cf666fd51db58ff4b88694d07097332",
                    "mess": "82147d0a86d55276990cea4b35c0f21e54259a55ffacb4fbb9e3bb8ff104ba27",
                    "start": "458ef3876b67cfa8690f3f2bfbc3fecde806b8f24bb99ebeba55491b739d0c30",
                }[art])
                d, _ = ipad.eingabe(art, roh, "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc") if art in ("start", "ipad") else (lesen(roh.decode()), "")
                self.assertEqual(d["permissions"], {"contents": "read"})
                # Der Intel-Lauf startete vor der strengeren Gerätezuordnung.
                quelle = "de3ff47057ba20a40df0300e2f5216a49d2d6e74" if art == "geraet" else "6f55b171c9f84064076873bd0ccea0be0baaef5d"
                self.assertEqual(d["env"]["WERKZEUG"], quelle)
                for marke in ("ZIELBINDUNG-TEST-V1 125 45", "ZIELBINDUNG-V1 5 600"):
                    self.assertEqual(roh.decode().count(marke), int(art in ("start", "mess")))
                self.assertIn("f917d975aa7ea24336372aba056bde70dbc1c3f5c409e2cb8998d565f1007bc8", roh.decode())
                for job in d["jobs"].values():
                    for s in job["steps"]:
                        if "run" in s:
                            subprocess.run(["bash", "-n"], input=s["run"].encode(), check=True)
                        elif s["uses"].startswith("actions/checkout@"):
                            args = s["with"]
                            quelle = args.get("path", "app")
                            self.assertEqual(args["persist-credentials"], "false")
                            self.assertEqual(args["ref"], {
                                "app": "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc",
                                "quelle": d["env"]["WERKZEUG"],
                                "vorher": "cb7fd963ae46824a182ebfef080c58561e84c9b0",
                            }[quelle])

    def test_erste_zwoelfergruppe_behaelt_ihren_altstand(self):
        alt = "ba9ea062078e2a2f747af4a418a09e449751ac84"
        start, tablet = [(ipad.ORDNER / f"{art}-{alt[:7]}.yml").read_bytes() for art in ("start", "ipad")]
        _, text = ipad.verbinden(start, tablet, produkt=alt)
        self.assertIn("Jede der 322 Identitäten", text)
        self.assertIn("test_registered_ui.py 265", text)
        self.assertIn('{"packages": 2424, "swiftdata": 57, "ui": 265}', text)
        self.assertEqual(text.count("cd723628d1af75bae88c4b03dc611812ef848a408a4944a97a2f29b7f1b1d94e"), 4)
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "a1f6c581d4b1619c41cbd10af622b0c527d630b7")

    def test_tagesziele_behalten_ihre_eigenen_pruefungen(self):
        alt = "775827cc498714f7cfccf4585a687d1f4a9487e7"
        start, tablet = [(ipad.ORDNER / f"{art}-{alt[:7]}.yml").read_bytes() for art in ("start", "ipad")]
        _, text = ipad.verbinden(start, tablet, produkt=alt)
        self.assertIn("Jede der 323 Identitäten", text)
        self.assertIn("test_registered_ui.py 266", text)
        self.assertIn('{"packages": 2430, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("9a323e4ab690936ba32456ed1b92d7245411bf236f1fdc3d635ac5edb276f893"), 4)
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "ddf976c0ba0f055d59d5e28de917fb1efb54280d")

    def test_sprachkarten_behalten_ihre_eigenen_pruefungen(self):
        alt = "113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b"
        start, tablet = [(ipad.ORDNER / f"{art}-{alt[:7]}.yml").read_bytes() for art in ("start", "ipad")]
        _, text = ipad.verbinden(start, tablet, produkt=alt)
        self.assertIn("Jede der 323 Identitäten", text)
        self.assertIn("test_registered_ui.py 266", text)
        self.assertIn('{"packages": 2439, "swiftdata": 57, "ui": 266}', text)
        self.assertEqual(text.count("b6e8e3312aaa2bac87c5ae7d5ecb9a3b19490892563de8768edbf44540164ad1"), 4)
        self.assertEqual(ipad.lesen(text)["env"]["WERKZEUG"], "729152813ee5a7414a6551e355c9b387d5bdec7d")

    def test_zwoelfte_folge_mit_eigener_kennung(self):
        self.assertEqual(ipad.PRODUKT, "3045a903104035fa0c537d4d9ea5c8ef73ada206")
        self.assertEqual(self.jobs["folge12"]["needs"], ["pakete", "einstieg", "folge9"])
        self.assertEqual(self.daten["env"]["WERKZEUG"], "784546246af132a04c1155abb8fa30e6316c82ca")
        self.assertIn("Jede der 323 Identitäten", self.text)
        self.assertIn("test_registered_ui.py 266", self.text)
        self.assertIn("test_jahresangaben.py -v", self.text)
        for a, b in [(b"folge12:", b"folge11:"), (b"lauf.py 12", b"lauf.py 11"),
                     (b"folge11, folge12]", b"folge11]"), (b"323 Identit", b"318 Identit"),
                     (b"323 Identit", b"322 Identit"), (b"registered_ui.py 266", b"registered_ui.py 265")]:
            self.assertIn(a, self.roh[1])
            with self.assertRaisesRegex(ValueError, "Vorlage"):
                ipad.verbinden(self.roh[0], self.roh[1].replace(a, b))

    def test_diagnose_meldet_nur_feste_kategorien_und_keine_zusatzlaeufe(self):
        # Der echte Zeitmesser der neuen Vorlage läuft lokal mit künstlichen
        # Eingaben. Kein Simulator, keine App und kein GitHub-Aufruf.
        programme = [s["run"] for s in self.jobs["einstieg"]["steps"]
                     if "zeitspur.cjs" in s.get("run", "")]
        self.assertEqual(len(programme), 1)
        js = programme[0].split("<<'JS'\n", 1)[1].split("\nJS\n", 1)[0]
        with tempfile.TemporaryDirectory() as ordner:
            datei = Path(ordner) / "zeitspur.cjs"
            datei.write_text(js, encoding="utf-8")
            bild = Path(ordner) / "bild.cjs"
            bild.write_text("""
const einstieg = Array.from({length:9}, (_,i) => 'Beispiel'+i);
module.exports = {einstieg};
""", encoding="utf-8")
            r = subprocess.run(["node", datei, bild, "--probe"], capture_output=True,
                               text=True, check=True, timeout=15)
            self.assertEqual(r.stdout.strip(), "ZEITSPUR-PROBE-V1 9 600000 900000")
            self.assertEqual(r.stderr, "")
            self.assertEqual(js.count("if (hinweis) writeSync(1,hinweis+"), 1)
            self.assertLess(js.index("abgrenzen(r,daten);"), js.index("const hinweis=kurzbericht(r,daten);"))
            self.assertLess(js.index("if (hinweis) writeSync"), js.index("protokoll('EINSTIEG-V1',r);"))
            self.assertIn("if (!r.bestanden) process.exitCode=1;", js)
            self.assertEqual(js.count("const r=einstiegsprobe("), 1)

    def test_syntax_aller_shellschritte(self):
        programme = [s["run"] for j in self.jobs.values() for s in j["steps"] if "run" in s]
        self.assertEqual(len(programme), 63)
        for p in programme:
            subprocess.run(["bash", "-n"], input=p, check=True, text=True)


if __name__ == "__main__":
    unittest.main()
