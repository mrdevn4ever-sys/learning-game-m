"""Lokale Gegenproben zum Jahresbericht. Kein Netz, keine Laufprotokolle auf der Platte.

Nur der Parser erhält ein künstliches Protokoll mit dazu passender Prüfsumme.
Mit der unveränderten öffentlichen Bindung muss dasselbe Doppel scheitern.
"""
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import unittest

from testquellen import kopie
from unittest.mock import patch

import verlauf as v


WURZEL = Path(__file__).resolve().parents[4]
PRODUKT = "49b8e9ad7fdf8870b08dda94dd4e370c667cd296"
SCHRITT = dict(name="Echte Swift-Pakete und beide XML-Berichte", number=11,
               status="completed", conclusion="success")


def doppel(stand, fälle):
    zeilen = [
        "QUELLINVENTAR-V1 " + PRODUKT + " " + stand["inventar"],
        "Swift version 6.2.1 (swift-6.2.1-RELEASE)",
        "Target: x86_64-unknown-linux-gnu",
        "✔ Test run with 2402 tests in 198 suites passed after 1.234 seconds.",
        "JAHRESRUECKBLICK-V1 124 248 248 496 4",
    ]
    zeilen.extend(f"JAHRESBELEG-V1 {k} 12 12 24 0 0" for k in fälle)
    zeilen.extend(f"JAHRESTERMIN-V1 {k} 4 4 4" for k in fälle)
    zeilen.extend(["JAHRESTON-V1 12 216 1728", "SWIFTPM-V1 2402 {'xctest': 0, 'swift-testing': 2402}"])
    return ("\n".join(zeilen) + "\n").encode()


class JahresverlaufTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = v.bindung(v.STAND.read_bytes())
        cls.wurzel = kopie(cls, WURZEL, cls.stand)
        bericht = json.loads((cls.wurzel / "docs/lehrplan/jahresbelege-49b8e9a.json").read_bytes())
        cls.fälle = {g["id"]: g for g in bericht["gruppen"]}
        cls.job = dict(cls.stand["job"], steps=[SCHRITT])
        cls.roh = doppel(cls.stand, cls.fälle)

    def test_lokaler_abgleich_ohne_freigabe(self):
        index, zeilen = v.prüfen(self.wurzel)
        self.assertEqual(index["produkt"], PRODUKT)
        for feld in ("unabhängig", "freigabe", "protokollErneutGeprüft"):
            self.assertIs(index[feld], False)
        self.assertIsInstance(zeilen, bytes)
        status = Counter()
        kontexte = set()
        for zeile in zeilen.splitlines():
            eintrag = json.loads(zeile)
            art = eintrag["ergebnis"]
            umfang = eintrag["geltungsbereich"]
            self.assertEqual(umfang["kandidat"], PRODUKT)
            self.assertEqual(eintrag["verfahren"], {"passed": "regeltest", "open": "none"}[art])
            kontext = (art, eintrag["claim"], umfang["ziel"])
            self.assertNotIn(kontext, kontexte)
            kontexte.add(kontext)
            status[art] += 1
        self.assertEqual(set(status), {"passed", "open"})
        self.assertEqual(index["belegstatus"], dict(status))

    def test_alle_textstellen_und_offenen_verwendungen(self):
        index, zeilen = v.prüfen(self.wurzel)
        self.assertEqual(index["belegstatus"], {"passed": 1832, "open": 838})
        self.assertEqual(index["zeilenSHA256"], sha256(zeilen).hexdigest())
        dateien = v.w.laden(self.wurzel, self.stand)
        stellen, offen = {}, Counter()
        for z in zeilen.splitlines():
            e = v.lesen(z)
            anker, ziel = e["geltungsbereich"]["ziel"].split(" · ", 1)
            name, position = anker.split("#L")
            pos, start, ende = position.split("-")
            zeile, spalte, art = pos.split(".")
            alt = stellen.setdefault(anker, e["claim"])
            self.assertEqual(alt, e["claim"])
            roh = dateien[Path(name).name]
            quelle = roh[int(start):int(ende)]
            self.assertTrue(quelle)
            self.assertTrue(v.daten(alt)[1:-1].endswith(quelle))
            self.assertRegex(spalte, r"^C[1-9][0-9]*$")
            self.assertEqual(art, "UTF8")
            if e["ergebnis"] == "open":
                offen[ziel] += 1
                self.assertNotIn("fallzahlen", e)
                self.assertEqual(1 + roh.count(b"\n", 0, int(start)), int(zeile))
                self.assertEqual(int(start) - roh.rfind(b"\n", 0, int(start)), int(spalte.removeprefix("C")))
            else:
                self.assertIn(ziel, self.fälle)
                self.assertEqual(e["geltungsbereich"]["digestArtefakt"], sha256(roh).hexdigest())
                self.assertNotIn(alt, v.HILFEN)
                if alt in v.LESEN or alt in v.STIMME:
                    self.assertIn(self.fälle[ziel]["fach"], ("englisch", "franzoesisch"))
                    self.assertEqual(e["fallzahlen"]["bestanden"], 18)
        self.assertEqual(len(stellen), 278)
        self.assertEqual(offen, Counter({"Anzeige auf dem iPad": 278, "Sprachausgabe": 278,
                                        "Darstellung im PDF": 278, "Hilfewortlaut im erzeugten Bericht": 4}))

    def test_fehlende_oder_mehrdeutige_textstelle(self):
        d = v.w.laden(self.wurzel, self.stand)
        wort = "Hinweis geöffnet."
        for text in (d[v.MAPPE].replace(wort.encode(), b""), d[v.MAPPE] + wort.encode()):
            with self.assertRaises(ValueError):
                v.fundstelle(self.stand, {**d, v.MAPPE: text}, v.MAPPE, wort)

    def test_keine_ersatzquelle_bei_fehlendem_git_objekt(self):
        import tempfile
        with tempfile.TemporaryDirectory() as ordner, self.assertRaisesRegex(ValueError, "Git-Objekt"):
            kopie(type(self), Path(ordner), {"quellen": {"alt.swift": "0" * 40}})

    def test_andere_standdatei_auch_bei_gleichem_json(self):
        roh = v.STAND.read_bytes()
        self.assertEqual(self.stand["produkt"], PRODUKT)
        for fremd in (roh + b" ", roh.replace(PRODUKT.encode(), b"0" * 40)):
            with self.assertRaises(ValueError):
                v.bindung(fremd)

    def test_jede_gebundene_quelle_ist_verbindlich(self):
        lesen = Path.read_bytes
        for pfad in self.stand["quellen"]:
            quelle = self.wurzel / pfad

            def verändert(p):
                original = lesen(p)
                return original + b"\n" if p == quelle else original

            with self.subTest(pfad=pfad), patch.object(Path, "read_bytes", verändert):
                with self.assertRaises(ValueError):
                    v.prüfen(self.wurzel)

    def test_unvollstaendiges_paar_oder_kuenstliches_protokoll(self):
        for job, log in [(self.job, None), (None, self.roh), (self.job, self.roh)]:
            with self.subTest(job=job is not None, log=log is not None):
                with self.assertRaises(ValueError):
                    v.prüfen(self.wurzel, job, log)

    def parser(self, roh, job):
        # Nur für die Syntaxprüfung. Der echte Prüfstand bleibt unverändert.
        kopie = dict(self.stand, logSHA256=sha256(roh).hexdigest())
        return v.messung(kopie, self.fälle, job, roh)

    def test_parserkontrolle_ist_kein_laufnachweis(self):
        self.assertIsNone(self.parser(self.roh, self.job))
        with self.assertRaises(ValueError):
            v.messung(self.stand, self.fälle, self.job, self.roh)

    def test_falscher_job_und_fehlender_oder_doppelter_schritt(self):
        for feld, wert in [("run_attempt", 2), ("head_sha", "0" * 40), ("conclusion", "failure"),
                           ("steps", []), ("steps", [SCHRITT, SCHRITT]),
                           ("steps", [dict(SCHRITT, conclusion="failure")])]:
            with self.subTest(feld=feld, wert=wert), self.assertRaises(ValueError):
                self.parser(self.roh, dict(self.job, **{feld: wert}))

    def test_fehlende_doppelte_vertauschte_oder_falsche_messzeilen(self):
        # Jede Gegenprobe bekommt die eigene Prüfsumme, damit die Messregel
        # selbst und nicht bloss der abschliessende Digest sie abweisen muss.
        zeilen = self.roh.splitlines(keepends=True)
        for art in (b"JAHRESBELEG-V1", b"JAHRESTERMIN-V1", b"JAHRESTON-V1", b"JAHRESRUECKBLICK-V1"):
            treffer = [z for z in zeilen if z.startswith(art + b" ")]
            eins = treffer[0]
            rest = self.roh.replace(eins, b"", 1)
            fälle = {
                "fehlt": rest,
                "doppelt": self.roh.replace(eins, eins * 2, 1),
                "anderer Wert": self.roh.replace(eins, eins.rsplit(b" ", 1)[0] + b" 9\n", 1),
                "vor dem Paket": eins + rest,
                "nach dem Paket": rest + eins,
            }
            if len(treffer) > 1:
                fälle["anderes Ziel bei gleicher Zeilenzahl"] = self.roh.replace(eins, treffer[1], 1)
            for name, roh in fälle.items():
                with self.subTest(art=art, fehler=name), self.assertRaises(ValueError):
                    self.parser(roh, self.job)

    def test_inventar_plattform_und_paketergebnis(self):
        for vorher, nachher in [(PRODUKT.encode(), b"0" * 40), (b"x86_64", b"arm64"),
                                (b"2402 tests", b"2399 tests"), (b"198 suites", b"197 suites"),
                                (b"SWIFTPM-V1 2402", b"SWIFTPM-V1 2399")]:
            with self.subTest(vorher=vorher), self.assertRaises(ValueError):
                self.parser(self.roh.replace(vorher, nachher, 1), self.job)


class BerichtNachHilfeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = v.bindung(v.NEU.read_bytes(), neu=True)
        # Beide Sätze von Belegen liegen vor. Nur der neue Swift-Code ist im Verzeichnis.
        alt = v.bindung(v.STAND.read_bytes())
        cls.wurzel = kopie(cls, WURZEL, {"quellen": alt["quellen"] | cls.stand["quellen"]})
        cls.index, ausgabe = v.prüfen(cls.wurzel, neu=True)
        cls.einträge = [v.lesen(s) for s in ausgabe.splitlines()]

    def test_hilfen_nur_im_geprüften_umfang(self):
        self.assertEqual(self.index["belegstatus"], {"passed": 2328, "open": 834})
        self.assertIsNone(self.index["swiftInventar"])
        self.assertFalse(self.index["freigabe"])
        self.assertFalse(self.index["unabhängig"])
        self.assertFalse(self.index["protokollErneutGeprüft"])
        self.assertEqual(self.index["hilfewortlautOffen"], [])
        ziele = set()
        for e in self.einträge:
            umfang = e["geltungsbereich"]
            self.assertEqual(umfang["kandidat"], self.stand["produkt"])
            ort, ziel = umfang["ziel"].split(" · ", 1)
            self.assertNotIn((ort, ziel), ziele)
            ziele.add((ort, ziel))
            if e["ergebnis"] == "open":
                self.assertIn(ziel, v.VERWENDUNG)
                self.assertNotIn("fallzahlen", e)
            if e["claim"] in v.HILFEN and e["ergebnis"] == "passed":
                self.assertEqual(e["fallzahlen"]["ausgefuehrt"], 1)
                self.assertTrue(umfang["pruefsatz"].endswith("jahreshilfenNachUnterbrechungUndVorBestaetigung"))

    def test_keine_luecke_und_keine_doppelzaehlung(self):
        gruppen = v.lesen((self.wurzel / "docs/lehrplan/jahresbelege-c67f555.json").read_bytes())["gruppen"]
        for satz in v.HILFEN:
            treffer = [e for e in self.einträge if e["claim"] == satz]
            self.assertEqual(len(treffer), 127)
            soll = {g["id"] for g in gruppen} | set(v.VERWENDUNG)
            self.assertEqual({e["geltungsbereich"]["ziel"].split(" · ", 1)[1] for e in treffer}, soll)

    def test_quellstand_und_messreihen_nicht_vertauschbar(self):
        with self.assertRaises(ValueError):
            v.bindung(v.NEU.read_bytes())
        with self.assertRaises(ValueError):
            v.bindung(v.STAND.read_bytes(), neu=True)
        with self.assertRaisesRegex(ValueError, "Anderer Stand von produkt/.*[.]swift"):
            v.prüfen(self.wurzel)
        stand = self.stand
        fälle = {g["id"]: g for g in v.lesen((self.wurzel / "docs/lehrplan/jahresbelege-c67f555.json").read_bytes())["gruppen"]}
        job = dict(stand["job"], steps=[SCHRITT])
        alt = doppel(stand, fälle)
        aufruf = alt.replace(PRODUKT.encode(), stand["produkt"].encode()).replace(b"2402", b"2406")
        zusatz = [b"JAHRESHILFEPAUSE-V1 64 124 496 992 496 496 2480",
                  b"BERICHTSUMFANG-V1 14 16384", b"SATZAUSZUG-V1 3"]
        voll = aufruf.replace(b"SWIFTPM-V1", b"\n".join(zusatz) + b"\nSWIFTPM-V1")

        def parser(roh):
            # Nur Formatkontrolle im Speicher. Der gebundene Log-Digest bleibt unverändert.
            return v.messung(dict(stand, logSHA256=sha256(roh).hexdigest()), fälle, job, roh)

        parser(voll)
        with self.assertRaises(ValueError):
            v.messung(stand, fälle, job, voll)
        for z in zusatz:
            for ersatz in (b"", z + b"\n" + z, z + b"0"):
                with self.subTest(zeile=z, ersatz=ersatz), self.assertRaises(ValueError):
                    parser(voll.replace(z, ersatz))


if __name__ == "__main__":
    unittest.main()
