"""Offene Diagnose für einen unsignierten iPad-Gerätebuild, keine Freigabe."""
import argparse
import json
from pathlib import Path
import plistlib
import re
import subprocess
import sys
from xml.parsers.expat import ExpatError


def erwarte(bedingung, hinweis):
    if not bedingung:
        raise ValueError(hinweis)


def datei(pfad):
    erwarte(pfad.is_file() and not pfad.is_symlink() and pfad.stat().st_size,
            f"{pfad.name} fehlt, ist leer oder verlinkt")
    return pfad


def plist(pfad):
    with datei(pfad).open("rb") as quelle:
        daten = plistlib.load(quelle)
    erwarte(isinstance(daten, dict), f"Ungültiges Wörterbuch in {pfad.name}")
    return daten


def werkzeug(*args):
    return subprocess.run(["/usr/bin/xcrun", *args], check=True, text=True,
                          capture_output=True, timeout=60).stdout


def binaer(pfad):
    erwarte(datei(pfad).stat().st_mode & 0o111, "Chnobel ist nicht ausführbar")
    erwarte(werkzeug("lipo", "-archs", pfad).split() == ["arm64"], "Erwartet wird nur arm64")
    build = werkzeug("vtool", "-show-build", pfad)
    for feld, wert in (("platform", "IOS"), ("minos", "18.0")):
        werte = re.findall(rf"(?mi)^[ \t]*{feld}[ \t]+(\S+)", build)
        erwarte([w.upper() for w in werte] == [wert], f"vtool erwartet {feld} {wert}")
    # Die Signatur liegt im Mach-O und kann auch ohne _CodeSignature vorhanden sein.
    befehle = re.findall(r"(?m)^[ \t]*cmd[ \t]+(\S+)", werkzeug("otool", "-l", pfad))
    erwarte(befehle.count("LC_BUILD_VERSION") == befehle.count("LC_MAIN") == 1,
            "Keine ausführbare iOS-App")
    erwarte("LC_CODE_SIGNATURE" not in befehle, "Signatur im Programm gefunden")


def icons(app, info):
    with datei(app / "Assets.car").open("rb") as katalog:
        erwarte(katalog.read(8) == b"BOMStore", "Ungültiger Assetkatalog")
    gruppe = info.get("CFBundleIcons~ipad", info.get("CFBundleIcons"))
    eintrag = gruppe.get("CFBundlePrimaryIcon") if isinstance(gruppe, dict) else None
    erwarte(isinstance(eintrag, dict) and eintrag.get("CFBundleIconName") == "AppIcon",
            "Primäres iPad-Icon AppIcon fehlt")
    namen = eintrag.get("CFBundleIconFiles", [])
    erwarte(isinstance(namen, list) and all(isinstance(n, str) and n for n in namen),
            "Ungültige Iconliste")
    if namen:
        for bild in app.glob("*.png"):
            basis = re.sub(r"(@[123]x)?(~ipad)?$", "", bild.stem)
            if not any(basis == n.removesuffix(".png") for n in namen):
                continue
            with datei(bild).open("rb") as quelle:
                erwarte(quelle.read(8) == b"\x89PNG\r\n\x1a\n", "Ungültiges App-Icon")
            return
        raise ValueError("Keine der angegebenen Icondateien ist vorhanden")
    # Neuere Kataloge können die Icons ausschliesslich in Assets.car enthalten.
    inhalt = json.loads(werkzeug("assetutil", "--info", app / "Assets.car"))
    erwarte(isinstance(inhalt, list) and any(
        isinstance(item, dict) and item.get("Name") == "AppIcon"
        and "icon" in str(item.get("AssetType", "")).lower() for item in inhalt
    ), "Kein AppIcon im Assetkatalog")


def pruefen(app, version="0.0.1", build="1"):
    app = Path(app).absolute()
    erwarte(app.parts[-2:] == ("Release-iphoneos", "Chnobel.app")
            and app.is_dir() and not app.is_symlink() and not app.parent.is_symlink()
            and list(app.parent.glob("*.app")) == [app], "Genau eine Release-iphoneos/Chnobel.app erwartet")
    erwarte(re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", version)
            and re.fullmatch(r"[1-9][0-9]{0,3}", build), "Ungültige Version oder Buildnummer")
    for pfad in app.rglob("*"):
        erwarte(not pfad.is_symlink() and pfad.name not in {"_CodeSignature", "embedded.mobileprovision"}
                and not pfad.name.endswith((".app", ".xctest", ".debug.dylib")),
                f"Unerwarteter Bestandteil {pfad.name}")
    info = plist(app / "Info.plist")
    erwartet = {
        "CFBundleIdentifier": "ch.chnobel.app", "CFBundlePackageType": "APPL",
        "CFBundleName": "Chnobel", "CFBundleDisplayName": "Chnobel", "CFBundleExecutable": "Chnobel",
        "CFBundleShortVersionString": version, "CFBundleVersion": build,
        "CFBundleSupportedPlatforms": ["iPhoneOS"], "DTPlatformName": "iphoneos",
        "UIDeviceFamily": [2], "MinimumOSVersion": "18.0",
    }
    for feld, wert in erwartet.items():
        erwarte(info.get(feld) == wert, f"Abweichung bei {feld}")
    richtungen = info.get("UISupportedInterfaceOrientations~ipad")
    erwarte(isinstance(richtungen, list) and len(richtungen) == 4 and all(
        "UIInterfaceOrientation" + r in richtungen
        for r in ("Portrait", "PortraitUpsideDown", "LandscapeLeft", "LandscapeRight")
    ), "Vier iPad-Ausrichtungen erforderlich")
    manifest = plist(app / "PrivacyInfo.xcprivacy")
    erwarte(manifest.get("NSPrivacyTracking") is False and manifest == {
        "NSPrivacyTracking": False, "NSPrivacyTrackingDomains": [],
        "NSPrivacyCollectedDataTypes": [], "NSPrivacyAccessedAPITypes": [],
    }, "Datenschutzmanifest weicht vom geprüften Umfang ab")
    icons(app, info)
    binaer(app / "Chnobel")
    return {"app": erwartet["CFBundleIdentifier"], "version": version, "build": build,
            "plattform": "iphoneos", "architektur": "arm64", "signiert": False, "freigegeben": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("--version", default="0.0.1")
    parser.add_argument("--build", default="1")
    args = parser.parse_args()
    try:
        print(json.dumps(pruefen(args.app, args.version, args.build), sort_keys=True))
    except (ValueError, OSError, ExpatError, plistlib.InvalidFileException, subprocess.SubprocessError) as exc:
        print(f"Geräteprüfung fehlgeschlagen. {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
