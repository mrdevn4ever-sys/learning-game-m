"""Liest die Metadaten eines Xcode-Archivs und einer IPA ohne Entpacken auf Platte."""
import argparse
import json
import os
from pathlib import Path
import plistlib
import re
import stat
import sys
from xml.parsers.expat import ExpatError
from zipfile import BadZipFile, ZipFile
from zlib import error as ZlibError

APP = "Chnobel.app"
BUNDLE = "ch.chnobel.app"
LIMIT = 2 * 1024 * 1024


class Abweichung(ValueError):
    pass


def verlange(ok, meldung):
    if not ok:
        raise Abweichung(meldung)


class Eindeutig(dict):
    def __setitem__(self, name, wert):
        verlange(name not in self, "Doppelter Plist-Schlüssel")
        super().__setitem__(name, wert)


def plist(quelle):
    daten = quelle.read(LIMIT + 1)
    verlange(0 < len(daten) <= LIMIT, "Plist fehlt oder ist zu gross")
    try:
        werte = plistlib.loads(daten, dict_type=Eindeutig)
    except (ValueError, TypeError, OverflowError, ExpatError, plistlib.InvalidFileException) as fehler:
        raise Abweichung("Ungültige Plist") from fehler
    verlange(isinstance(werte, dict), "Plist ohne Wörterbuch")
    return werte


def datei(pfad):
    verlange(not pfad.is_symlink() and pfad.is_file() and pfad.stat().st_size > 0,
             "Leere, fehlende oder verlinkte Datei")
    return pfad


def archivdaten(archiv):
    verlange(archiv.suffix == ".xcarchive" and not archiv.is_symlink() and archiv.is_dir(),
             "Xcode-Archiv erwartet")
    with datei(archiv / "Info.plist").open("rb") as quelle:
        eigenschaften = plist(quelle).get("ApplicationProperties")
    app = archiv / "Products" / "Applications" / APP
    verlange(isinstance(eigenschaften, dict) and eigenschaften.get("ApplicationPath") == "Applications/" + APP,
             "ApplicationPath im Xcode-Archiv stimmt nicht")

    def fehler(exc):
        raise exc

    apps = []
    for ort, ordner, dateien in os.walk(archiv, onerror=fehler):
        for name in ordner + dateien:
            pfad = Path(ort) / name
            verlange(not pfad.is_symlink(), "Verlinkter Archiveintrag")
            if name.casefold().endswith(".app"):
                apps.append(pfad)
    verlange(apps == [app] and app.is_dir(), "Genau eine Chnobel.app im Archiv erwartet")
    datei(app / "Chnobel")
    with datei(app / "Info.plist").open("rb") as quelle:
        return eigenschaften, plist(quelle)


def ipadaten(ipa):
    verlange(ipa.suffix == ".ipa", "IPA erwartet")
    app = "Payload/" + APP
    apps, namen = set(), set()
    with ZipFile(datei(ipa), "r") as paket:
        for eintrag in paket.infolist():
            name = eintrag.filename.removesuffix("/")
            teile = name.split("/")
            verlange(eintrag.orig_filename == eintrag.filename and "\\" not in name
                     and not {"", ".", ".."}.intersection(teile), "Mehrdeutiger IPA-Pfad")
            verlange(name.casefold() not in namen, "Doppelter IPA-Eintrag")
            namen.add(name.casefold())
            modus = stat.S_IFMT(eintrag.external_attr >> 16)
            verlange(modus in (0, stat.S_IFDIR if eintrag.is_dir() else stat.S_IFREG)
                     and (eintrag.flag_bits & 1) == 0, "Kein regulärer IPA-Eintrag")
            for index, teil in enumerate(teile):
                if teil.casefold().endswith(".app"):
                    apps.add("/".join(teile[:index + 1]))
        verlange(apps == {app}, "Genau eine Chnobel.app in der IPA erwartet")
        verlange(paket.getinfo(app + "/Chnobel").file_size > 0, "Leeres IPA-Programm")
        info = paket.getinfo(app + "/Info.plist")
        verlange(0 < info.file_size <= LIMIT, "Unzulässige Grösse der IPA-Plist")
        with paket.open(info) as quelle:
            return plist(quelle)


def pruefen(archiv, ipa, team_id, version, build):
    verlange(re.fullmatch(r"[A-Z0-9]{10}", team_id), "Ungültiges Team-ID-Format")
    verlange(re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", version), "Ungültige Versionsvorgabe")
    verlange(re.fullmatch(r"[1-9][0-9]{0,3}", build), "Ungültige Buildvorgabe")
    meta, original = archivdaten(Path(archiv))
    verlange(meta.get("Team") == team_id, "Team-ID im Archiv fehlt oder weicht ab")
    export = ipadaten(Path(ipa))
    gemeinsam = {"CFBundleIdentifier": BUNDLE, "CFBundleShortVersionString": version,
                 "CFBundleVersion": build}
    app = {**gemeinsam, "CFBundlePackageType": "APPL", "CFBundleExecutable": "Chnobel",
           "CFBundleName": "Chnobel", "CFBundleDisplayName": "Chnobel",
           "CFBundleSupportedPlatforms": ["iPhoneOS"], "DTPlatformName": "iphoneos",
           "MinimumOSVersion": "18.0", "UIDeviceFamily": [2]}
    for ort, daten, soll in (("Archiv", meta, gemeinsam), ("Archiv-App", original, app), ("IPA", export, app)):
        for feld, wert in soll.items():
            verlange(daten.get(feld) == wert, f"{ort} weicht bei {feld} ab")
    # Die App-Plist der IPA weist das tatsächlich signierende Team nicht nach.
    return {"metadaten": "übereinstimmend", "bundle": BUNDLE, "version": version, "build": build,
            "teamImArchiv": "übereinstimmend", "teamInIPA": "ungeprüft"}


def main(*, pruefung=pruefen, beschreibung=__doc__):
    parser = argparse.ArgumentParser(description=beschreibung)
    parser.add_argument("archiv", type=Path)
    parser.add_argument("ipa", type=Path)
    parser.add_argument("--team-id", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--build", required=True)
    args = parser.parse_args()
    try:
        ergebnis = pruefung(args.archiv, args.ipa, args.team_id, args.version, args.build)
    except Abweichung as fehler:
        print(f"Metadatenprüfung fehlgeschlagen. {fehler}", file=sys.stderr)
        return 1
    except (OSError, KeyError, BadZipFile, RuntimeError, EOFError, ZlibError, UnicodeError):
        print("Metadaten fehlen oder sind nicht lesbar.", file=sys.stderr)
        return 1
    print(json.dumps(ergebnis, ensure_ascii=False, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
