"""Nur synthetische Dateien und simulierte Werkzeugantworten. Keine Identität oder Signatur."""
from datetime import datetime, timedelta, timezone
import hashlib
import json
from pathlib import Path
import plistlib
from subprocess import CalledProcessError, TimeoutExpired
import unittest
from unittest.mock import patch
from zipfile import ZipFile, ZipInfo

if __package__:
    from . import signatur as s, test_paket
else:
    import signatur as s
    import test_paket


class Signatur(unittest.TestCase):
    def setUp(self):
        probe = test_paket.Paket()
        probe.setUp()
        self.addCleanup(probe.doCleanups)
        self.p = probe
        self.zeit = datetime.now(timezone.utc).replace(tzinfo=None, microsecond=0)
        self.rechte = {s.TEAM: probe.team, s.APP_ID: "PREFIX0001." + s.paket.BUNDLE,
                       "beta-reports-active": True, "get-task-allow": False}
        self.blatt = b"\x30\x06\x00\xffTEST"
        self.profil = {"DeveloperCertificates": [b"anderes", self.blatt],
                       "TeamIdentifier": [probe.team], "ApplicationIdentifierPrefix": ["PREFIX0001"],
                       "CreationDate": self.zeit - timedelta(days=1),
                       "ExpirationDate": self.zeit + timedelta(days=1),
                       "Entitlements": self.rechte.copy()}
        self.argumente = (probe.archiv, probe.ipa, probe.team, "1.2.3", "42")
        (probe.app / "Chnobel").write_bytes(test_paket.programm())
        self.schreiben()

    def schreiben(self, modus=0o755):
        with ZipFile(self.p.ipa, "w") as ziel:
            basis = "Payload/Chnobel.app/"
            eintrag = ZipInfo(basis + "Chnobel")
            eintrag.create_system = 3
            eintrag.external_attr = modus << 16
            ziel.writestr(eintrag, test_paket.programm())
            ziel.writestr(basis + "Info.plist", plistlib.dumps(self.p.innen))
            ziel.writestr(basis + s.PROFIL, b"Probe")
            ziel.writestr(basis + "_CodeSignature/CodeResources", b"Probe")

    def pruefen(self, **kwargs):
        return s.entitlements(kwargs.get("rechte", self.rechte), kwargs.get("profil", self.profil),
                              self.p.team, kwargs.get("jetzt", self.zeit.replace(tzinfo=timezone.utc)))

    def werkzeug(self, *args):
        if args[0] == "/usr/bin/security":
            return plistlib.dumps(self.profil)
        if args[1] == "--verify":
            return b""
        if args[1] == "--display":
            return plistlib.dumps(self.rechte)
        self.assertEqual(args[:2], ("/usr/bin/codesign", "-d"))
        self.assertTrue(args[2].startswith("--extract-certificates="))
        prefix = Path(args[2].split("=", 1)[1])
        self.assertTrue(prefix.is_absolute())
        self.assertEqual(prefix.parent.parent, args[-1].parent)
        self.assertNotEqual(prefix.parent, args[-1])
        self.assertEqual(prefix.parent.stat().st_mode & 0o077, 0)
        self.assertEqual(list(prefix.parent.iterdir()), [])
        Path(str(prefix) + "0").write_bytes(self.blatt)
        Path(str(prefix) + "1").write_bytes(b"Aussteller")
        return b""

    def test_kontrolle_bindet_signatur_und_raeumt_auf(self):
        with patch.object(s.sys, "platform", "darwin"), patch.object(s, "werkzeug", side_effect=self.werkzeug) as tool:
            ergebnis = s.pruefen(*self.argumente)
        pruefung, rechte, profil, blatt = [r.args for r in tool.call_args_list]
        self.assertEqual(pruefung[:5], ("/usr/bin/codesign", "--verify", "--strict", "--deep", "-R"))
        self.assertIn("anchor apple generic", pruefung[5])
        self.assertIn(self.p.team, pruefung[5])
        self.assertIn(s.paket.BUNDLE, pruefung[5])
        self.assertEqual(pruefung[-1], rechte[-1])
        self.assertEqual(profil[-1], rechte[-1] / s.PROFIL)
        self.assertEqual(blatt[-1], rechte[-1])
        self.assertFalse(Path(blatt[2].split("=", 1)[1]).parent.exists())
        self.assertEqual(ergebnis["signierzertifikat"], "im Profil enthalten")
        self.assertNotIn(self.blatt.hex(), json.dumps(ergebnis))
        self.assertFalse(rechte[-1].exists())
        self.assertIs(ergebnis["freigegeben"], False)
        self.assertNotIn(self.p.team, json.dumps(ergebnis))
        self.assertEqual(ergebnis["ipaSha256"], hashlib.sha256(self.p.ipa.read_bytes()).hexdigest())

    def test_profil_braucht_eine_liste_nichtleerer_binaerdaten(self):
        for wert in (None, [], self.blatt, self.blatt.hex(), {}, [self.blatt.hex()],
                     [self.blatt, b""], [self.blatt, 1], [bytearray(self.blatt)]):
            with self.subTest(typ=type(wert)), patch.object(s, "werkzeug") as tool:
                profil = {} if wert is None else {"DeveloperCertificates": wert}
                with self.assertRaises(s.paket.Abweichung):
                    s.signierzertifikat(self.p.app, profil)
                tool.assert_not_called()

    def test_nur_exaktes_blatt_zaehlt_kein_aussteller_oder_teiltreffer(self):
        for wert in (b"Aussteller", self.blatt[:-1], self.blatt + b"x", self.blatt[:-1] + b"X"):
            self.profil["DeveloperCertificates"] = [wert]
            with self.subTest(laenge=len(wert)), patch.object(s.sys, "platform", "darwin"), patch.object(
                    s, "werkzeug", side_effect=self.werkzeug) as tool:
                with self.assertRaisesRegex(s.paket.Abweichung, "Signierzertifikat"):
                    s.pruefen(*self.argumente)
                self.assertFalse(tool.call_args.args[-1].parent.exists())

    def test_kein_ersatz_fuer_fehlendes_leeres_oder_verlinktes_blatt(self):
        def extrahieren(*args):
            prefix = args[2].split("=", 1)[1]
            blatt = Path(prefix + "0")
            Path(prefix + "1").write_bytes(self.blatt)
            if fall == "leer":
                blatt.touch()
            elif fall == "verlinkt":
                blatt.symlink_to(prefix + "1")
            elif fall == "fehler":
                raise s.paket.Abweichung("Fehler beim Extrahieren")
            return self.blatt

        for fall in ("fehlt", "leer", "verlinkt", "fehler"):
            with self.subTest(fall=fall), patch.object(s, "werkzeug", side_effect=extrahieren) as tool:
                with self.assertRaises(s.paket.Abweichung):
                    s.signierzertifikat(self.p.app, self.profil)
                self.assertFalse(Path(tool.call_args.args[2].split("=", 1)[1]).parent.exists())

    def test_fremde_oder_entwicklungsrechte_sperren(self):
        for feld, wert in ((s.TEAM, "FALSCH0000"), (s.APP_ID, "PREFIX0001.*"),
                           (s.APP_ID, "TEAM000000.ch.chnobel.app"), ("get-task-allow", True),
                           ("get-task-allow", 0), ("beta-reports-active", 1), ("beta-reports-active", False)):
            falsch = self.rechte | {feld: wert}
            for variante in (dict(rechte=falsch), dict(profil=self.profil | {"Entitlements": falsch})):
                with self.subTest(feld=feld, wert=wert), self.assertRaises(s.paket.Abweichung):
                    self.pruefen(**variante)

    def test_zeitgrenzen_und_profiltyp(self):
        self.pruefen(jetzt=self.profil["CreationDate"].replace(tzinfo=timezone.utc))
        with self.assertRaises(s.paket.Abweichung):
            self.pruefen(jetzt=self.profil["ExpirationDate"].replace(tzinfo=timezone.utc))
        for feld, wert in (("CreationDate", self.zeit + timedelta(minutes=1)), ("ExpirationDate", "morgen"),
                           ("ProvisionedDevices", []), ("ProvisionsAllDevices", True),
                           ("TeamIdentifier", []), ("ApplicationIdentifierPrefix", ["A", "B"])):
            with self.subTest(feld=feld), self.assertRaises(s.paket.Abweichung):
                self.pruefen(profil=self.profil | {feld: wert})

    def test_keine_werkzeuge_bei_ungeeigneter_ipa(self):
        with patch.object(s.sys, "platform", "darwin"), patch.object(s, "werkzeug") as tool:
            self.schreiben(0o644)
            with self.assertRaises(s.paket.Abweichung):
                s.pruefen(*self.argumente)
            self.schreiben()
            with ZipFile(self.p.ipa, "a") as z:
                z.writestr("Payload/Chnobel.app/../anderer-pfad", b"Probe")
            with self.assertRaises(s.paket.Abweichung):
                s.pruefen(*self.argumente)
            tool.assert_not_called()

    def test_kein_erfolg_ohne_macos(self):
        with patch.object(s.sys, "platform", "linux"), patch.object(s, "werkzeug") as tool:
            with self.assertRaises(s.paket.Abweichung):
                s.pruefen(*self.argumente)
            tool.assert_not_called()

    def test_abgelehnte_signatur_stoppt_vor_berechtigungsabfrage(self):
        with patch.object(s.sys, "platform", "darwin"), patch.object(
                s, "werkzeug", side_effect=s.paket.Abweichung("ungültig")) as tool:
            with self.assertRaises(s.paket.Abweichung):
                s.pruefen(*self.argumente)
        self.assertEqual(tool.call_count, 1)
        self.assertFalse(tool.call_args.args[-1].exists())

    def test_werkzeugfehler_sperren_ohne_rohausgabe(self):
        for fehler in (TimeoutExpired("probe", 1), CalledProcessError(1, "probe"), OSError("probe")):
            with patch.object(s.subprocess, "run", side_effect=fehler), self.assertRaises(s.paket.Abweichung) as e:
                s.werkzeug("probe")
            self.assertNotIn("probe", str(e.exception))

    def test_dateiwechsel_sperrt(self):
        def wechseln(*args):
            if args[0] == "/usr/bin/security":
                self.p.ipa.write_bytes(b"ersetzt")
            return self.werkzeug(*args)
        with patch.object(s.sys, "platform", "darwin"), patch.object(s, "werkzeug", side_effect=wechseln):
            with self.assertRaisesRegex(s.paket.Abweichung, "IPA während Prüfung geändert"):
                s.pruefen(*self.argumente)
