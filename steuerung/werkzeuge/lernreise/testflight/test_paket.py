"""Lokale, vollständig künstliche Paketmetadaten. Keine Apple-Zugänge erforderlich."""
import io
import json
from pathlib import Path
import plistlib
import stat
import struct
import tempfile
import unittest
from unittest.mock import patch
import warnings
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

if __package__:
    from . import binaer, paket
else:
    import binaer
    import paket


# Künstlicher Mach-O-Kopf. Kein ausführbarer Code, keine echten Kennungen.
UUID = struct.pack("<II16s", 0x1B, 24, bytes(range(16)))
BUILD = struct.pack("<8I", 0x32, 32, 2, 18 << 16, 26 << 16, 1, 3, 1)
MAIN = struct.pack("<IIQQ", 0x80000028, 24, 512, 0)
WEITERER = struct.pack("<II", 0x1E, 8)


def programm(*befehle, magic=0xFEEDFACF, cpu=0x100000C, subtyp=0, art=2, anzahl=None, umfang=None):
    teile = befehle or (UUID, BUILD, MAIN)
    daten = b"".join(teile)
    return (struct.pack("<8I", magic, cpu, subtyp, art,
                        len(teile) if anzahl is None else anzahl,
                        len(daten) if umfang is None else umfang, 0, 0)
            + daten).ljust(513, b"\0")


class Paket(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.ordner = Path(temp.name)
        self.archiv = self.ordner / "Probe.xcarchive"
        self.app = self.archiv / "Products/Applications/Chnobel.app"
        self.app.mkdir(parents=True)
        (self.app / "Chnobel").write_bytes(b"Probe")
        self.ipa = self.ordner / "Probe.ipa"
        self.team = "TESTTEAM01"
        basis = {"CFBundleIdentifier": "ch.chnobel.app", "CFBundleShortVersionString": "1.2.3",
                 "CFBundleVersion": "42"}
        self.aussen = {**basis, "Team": self.team, "ApplicationPath": "Applications/Chnobel.app"}
        self.innen = {**basis, "CFBundlePackageType": "APPL", "CFBundleExecutable": "Chnobel",
                      "CFBundleName": "Chnobel", "CFBundleDisplayName": "Chnobel",
                      "CFBundleSupportedPlatforms": ["iPhoneOS"], "DTPlatformName": "iphoneos",
                      "MinimumOSVersion": "18.0", "UIDeviceFamily": [2]}
        self.archiv_schreiben()
        self.ipa_schreiben()

    def archiv_schreiben(self, aussen=None, innen=None):
        meta = {"ApplicationProperties": self.aussen | (aussen or {})}
        (self.archiv / "Info.plist").write_bytes(plistlib.dumps(meta))
        (self.app / "Info.plist").write_bytes(plistlib.dumps(self.innen | (innen or {})))

    def ipa_schreiben(self, innen=None, extra=None, plist=None, programm=b"Probe"):
        roh = plistlib.dumps(self.innen | (innen or {}), fmt=plistlib.FMT_BINARY)
        with ZipFile(self.ipa, "w", ZIP_DEFLATED) as datei:
            datei.writestr("Payload/Chnobel.app/Chnobel", programm)
            datei.writestr("Payload/Chnobel.app/Info.plist", roh if plist is None else plist)
            if extra:
                datei.writestr(extra, b"zweiter Eintrag")

    def cli(self, team=None, version="1.2.3", build="42", start=paket.main):
        args = ["paket.py", str(self.archiv), str(self.ipa), "--team-id", team or self.team,
                "--version", version, "--build", build]
        with patch("sys.argv", args), patch("sys.stdout", io.StringIO()) as out, patch("sys.stderr", io.StringIO()) as err:
            status = start()
            self.assertNotIn(self.team, out.getvalue() + err.getvalue())
            self.assertEqual(bool(status), not out.getvalue())
            return status, out.getvalue()

    def test_nur_metadaten_kein_entpacken_keine_aenderung(self):
        def inhalte():
            return {p: p.read_bytes() for p in self.ordner.rglob("*") if p.is_file()}
        vorher = inhalte()
        with patch.object(ZipFile, "extract", side_effect=AssertionError), patch.object(ZipFile, "extractall", side_effect=AssertionError):
            status, meldung = self.cli()
        self.assertEqual(status, 0)
        self.assertEqual(json.loads(meldung), {
            "metadaten": "übereinstimmend", "bundle": "ch.chnobel.app", "version": "1.2.3",
            "build": "42", "teamImArchiv": "übereinstimmend", "teamInIPA": "ungeprüft"})
        self.assertEqual(inhalte(), vorher)

    def test_programmvergleich_liest_beide_koepfe_ohne_entpacken(self):
        (self.app / "Chnobel").write_bytes(programm())
        self.ipa_schreiben(programm=programm(WEITERER, MAIN, BUILD, UUID))
        with patch.object(ZipFile, "extract", side_effect=AssertionError), patch.object(ZipFile, "extractall", side_effect=AssertionError):
            status, meldung = self.cli(start=binaer.main)
        self.assertEqual(status, 0)
        bericht = json.loads(meldung)
        self.assertEqual(bericht["programmUUID"], "übereinstimmend")
        self.assertEqual(bericht["architektur"], "arm64")
        self.assertEqual(bericht["plattform"], "iphoneos")
        self.assertEqual(bericht["signatur"], "ungeprüft")
        self.assertIs(bericht["freigegeben"], False)
        self.assertNotIn(bytes(range(16)).hex(), meldung)
        self.assertEqual(self.cli(start=binaer.main, build="9")[0], 1)
        self.ipa_schreiben(innen={"CFBundleIdentifier": "andere.app"}, programm=programm())
        self.assertEqual(self.cli(start=binaer.main)[0], 1)

    def test_programmabweichung_in_jeweils_einem_paket(self):
        for falsch in (programm(UUID[:8] + b"x" * 16, BUILD, MAIN),
                       programm(UUID, BUILD[:16] + struct.pack("<I", 27 << 16) + BUILD[20:], MAIN),
                       programm(cpu=0x1000007), b"Probe", programm()[:-1]):
            for im_archiv in (True, False):
                with self.subTest(im_archiv=im_archiv, laenge=len(falsch)):
                    (self.app / "Chnobel").write_bytes(falsch if im_archiv else programm())
                    self.ipa_schreiben(programm=programm() if im_archiv else falsch)
                    self.assertEqual(self.cli(start=binaer.main)[0], 1)

    def test_ungueltige_koepfe_auch_bei_identischen_programmen(self):
        for name, falsch in {
            "Fat": programm(magic=0xBEBAFECA),
            "arm64e": programm(subtyp=2),
            "Bibliothek": programm(art=6),
            "Simulator": programm(UUID, BUILD[:8] + struct.pack("<I", 7) + BUILD[12:], MAIN),
            "Mindestversion": programm(UUID, BUILD[:12] + struct.pack("<I", 17 << 16) + BUILD[16:], MAIN),
            "SDK fehlt": programm(UUID, BUILD[:16] + bytes(4) + BUILD[20:], MAIN),
            "Werkzeugzahl": programm(UUID, BUILD[:20] + bytes(4) + BUILD[24:], MAIN),
            "UUID leer": programm(UUID[:8] + bytes(16), BUILD, MAIN),
            "UUID zu lang": programm(struct.pack("<II", 0x1B, 32) + bytes(24), BUILD, MAIN),
            "Einstieg im Kopf": programm(UUID, BUILD, MAIN[:8] + bytes(16)),
            "Weitere Plattform": programm(UUID, BUILD, MAIN, struct.pack("<4I", 0x25, 16, 0, 0)),
        }.items():
            with self.subTest(name=name):
                (self.app / "Chnobel").write_bytes(falsch)
                self.ipa_schreiben(programm=falsch)
                self.assertEqual(self.cli(start=binaer.main)[0], 1)

    def test_jeder_pflichtbefehl_genau_einmal(self):
        alle = (UUID, BUILD, MAIN, WEITERER)
        for wert in (UUID, BUILD, MAIN):
            for teile in (tuple(x for x in alle if x != wert), alle + (wert,)):
                with self.subTest(typ=wert[0], anzahl=len(teile)), self.assertRaises(paket.Abweichung):
                    daten = programm(*teile)
                    binaer.kennung(io.BytesIO(daten), len(daten))

    def test_fehlerhafte_laengen_und_abgeschnittene_befehle(self):
        for daten in (programm()[:31], programm()[:103], programm(anzahl=4), programm(umfang=88),
                      programm(umfang=8 * 1024 * 1024), programm(anzahl=0xFFFFFFFF),
                      programm(UUID, BUILD, MAIN, bytes(8)), programm(UUID, BUILD, MAIN, struct.pack("<II", 1, 9)),
                      programm(UUID, BUILD, MAIN, struct.pack("<II", 1, 0xFFFFFFF8)),
                      programm(UUID, BUILD, struct.pack("<II", 0x80000028, 8))):
            with self.subTest(laenge=len(daten)), self.assertRaises(paket.Abweichung):
                binaer.kennung(io.BytesIO(daten), 16 * 1024 * 1024)

    def test_vorgaben_weichen_ab(self):
        for feld, wert in (("team", "TESTTEAM02"), ("team", "kurz"), ("version", "1.2.4"),
                           ("version", "1.2.x"), ("build", "41"), ("build", "042")):
            with self.subTest(feld=feld, wert=wert):
                self.assertEqual(self.cli(**{feld: wert})[0], 1)

    def test_falsche_archiveigenschaften(self):
        for feld, wert in (("CFBundleIdentifier", "andere.app"), ("Team", ""),
                           ("CFBundleVersion", "43"), ("CFBundleShortVersionString", "1.2.4"),
                           ("ApplicationPath", "../Applications/Chnobel.app")):
            with self.subTest(feld=feld):
                self.archiv_schreiben(aussen={feld: wert})
                self.assertEqual(self.cli()[0], 1)

    def test_jede_app_wird_getrennt_geprueft(self):
        for feld, wert in {"CFBundleVersion": "43", "CFBundleShortVersionString": "1.2.4",
                           "CFBundleIdentifier": "ch.chnobel.app.tests", "UIDeviceFamily": [1, 2],
                           "CFBundleSupportedPlatforms": ["iPhoneSimulator"], "DTPlatformName": "iphonesimulator",
                           "MinimumOSVersion": "17.0", "CFBundleExecutable": "Andere",
                           "CFBundlePackageType": "FMWK", "CFBundleName": "Andere",
                           "CFBundleDisplayName": "Chnobel Entwicklung"}.items():
            for schreiben in (self.archiv_schreiben, self.ipa_schreiben):
                with self.subTest(feld=feld, ort=schreiben.__name__):
                    schreiben(innen={feld: wert})
                    self.assertEqual(self.cli()[0], 1)
                    schreiben()

    def test_zweite_app_im_archiv(self):
        (self.app / "Andere.app").mkdir()
        self.assertEqual(self.cli()[0], 1)

    def test_ipa_pfade_und_zweite_app(self):
        for extra in ["Payload/Zweite.app/Info.plist", "Payload/Chnobel.app/Weitere.app/",
                      "Payload/Chnobel.app/Info.plist", "Payload/Chnobel.app/info.plist",
                      "Payload//Chnobel.app/Info.plist", "../Info.plist", "/Info.plist",
                      "Payload/Chnobel.app/../Weitere/Info.plist", "Payload\\falsch"]:
            with self.subTest(extra=extra), warnings.catch_warnings():
                warnings.filterwarnings("ignore", "Duplicate name", UserWarning)
                self.ipa_schreiben(extra=extra)
                self.assertEqual(self.cli()[0], 1)

    def test_verlinkte_eintraege(self):
        link = ZipInfo("Payload/Chnobel.app/Link")
        link.external_attr = (stat.S_IFLNK | 0o777) << 16
        self.ipa_schreiben(extra=link)
        self.assertEqual(self.cli()[0], 1)
        self.ipa_schreiben()
        (self.app / "Link").symlink_to(self.ipa)
        self.assertEqual(self.cli()[0], 1)

    def test_fehlende_und_defekte_daten(self):
        for roh in (b"", b"keine plist", b"<plist><dict>", b"x" * (paket.LIMIT + 1), plistlib.dumps([]),
                    b"<plist><dict><key>x</key><true/><key>x</key><false/></dict></plist>"):
            with self.subTest(groesse=len(roh)):
                self.ipa_schreiben(plist=roh)
                self.assertEqual(self.cli()[0], 1)
        with ZipFile(self.ipa, "w") as datei:
            datei.writestr("Payload/Chnobel.app/Chnobel", b"Probe")
        self.assertEqual(self.cli()[0], 1)
        self.ipa.write_bytes(b"Kein ZIP")
        self.assertEqual(self.cli()[0], 1)


if __name__ == "__main__":
    unittest.main()
