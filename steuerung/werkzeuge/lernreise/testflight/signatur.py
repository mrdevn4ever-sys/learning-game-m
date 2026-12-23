"""Lokale Prüfung des signierten Chnobel-Exports. Keine Signierung und kein Upload."""
from datetime import datetime, timezone
import hashlib
import io
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

if __package__:
    from . import binaer, paket
else:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import binaer
    import paket

verlange = paket.verlange
TEAM = "com.apple.developer.team-identifier"
APP_ID = "application-identifier"
PROFIL = "embedded.mobileprovision"
LIMIT = 1024 * 1024 * 1024


def entitlements(app, profil, team, jetzt):
    """Die App-ID kann einen älteren, von der Team-ID abweichenden Präfix haben."""
    verlange(profil.get("TeamIdentifier") == [team], "Anderes Profilteam")
    prefix = profil.get("ApplicationIdentifierPrefix")
    verlange(isinstance(prefix, list) and len(prefix) == 1 and isinstance(prefix[0], str)
             and re.fullmatch(r"[A-Z0-9]{10}", prefix[0]), "Uneindeutiger App-ID-Präfix")
    verlange("ProvisionedDevices" not in profil and "ProvisionsAllDevices" not in profil,
             "Gerätegebundenes oder unternehmensweites Profil")
    anfang, ende = profil.get("CreationDate"), profil.get("ExpirationDate")
    verlange(isinstance(anfang, datetime) and isinstance(ende, datetime)
             and anfang.tzinfo is None and ende.tzinfo is None
             and anfang.replace(tzinfo=timezone.utc) <= jetzt < ende.replace(tzinfo=timezone.utc),
             "Profil ausserhalb der Gültigkeit")
    for werte in (app, profil.get("Entitlements")):
        verlange(isinstance(werte, dict) and werte.get(TEAM) == team
                 and werte.get(APP_ID) == prefix[0] + "." + paket.BUNDLE,
                 "Signatur, App-ID oder Profilteam weichen ab")
        verlange(werte.get("get-task-allow", False) is False and werte.get("beta-reports-active") is True,
                 "Debugzugriff oder fehlende Beta-Berechtigung")


def auspacken(ipa, ordner):
    """Nur die App aus der bereits geprüften IPA in einem privaten Ordner materialisieren."""
    ziel = ordner / paket.APP
    prefix = "Payload/" + paket.APP + "/"
    summe = 0
    with ZipFile(ipa) as quelle:
        for eintrag in quelle.infolist():
            if not eintrag.filename.startswith(prefix) or eintrag.is_dir():
                continue
            name = eintrag.filename[len(prefix):]
            verlange(not {"", ".", ".."}.intersection(name.split("/")) and "\\" not in name,
                     "Ungültiger App-Pfad")
            datei = ziel / name
            summe += eintrag.file_size
            verlange(summe <= LIMIT, "Diagnosegrenze der App-Grösse überschritten")
            datei.parent.mkdir(parents=True, exist_ok=True)
            with quelle.open(eintrag) as eingang, datei.open("xb") as ausgang:
                while block := eingang.read(256 * 1024):
                    ausgang.write(block)
                verlange(ausgang.tell() == eintrag.file_size, "Unvollständiger Export")
            datei.chmod(0o700 if eintrag.external_attr >> 16 & 0o111 else 0o600)
    verlange(paket.datei(ziel / "Chnobel").stat().st_mode & 0o111, "Programm nicht ausführbar")
    paket.datei(ziel / PROFIL)
    paket.datei(ziel / "_CodeSignature/CodeResources")
    return ziel


def werkzeug(*argumente):
    try:
        return subprocess.run(argumente, stdin=subprocess.DEVNULL, capture_output=True,
                              timeout=90, check=True).stdout
    except (OSError, subprocess.SubprocessError):
        raise paket.Abweichung("Apple-Werkzeug meldet einen Fehler oder ist nicht verfügbar") from None


def signierzertifikat(app, profil):
    """Vergleicht nur das Blattzertifikat mit den Binärdaten der Profil-Plist."""
    erlaubt = profil.get("DeveloperCertificates")
    verlange(isinstance(erlaubt, list) and erlaubt
             and all(type(wert) is bytes and wert for wert in erlaubt),
             "Zertifikate im Profil fehlen oder sind keine Binärdaten")
    # TN3161: Index 0 ist das Blatt, höhere Indizes gehören zur Zertifikatskette.
    with TemporaryDirectory(prefix="zertifikate-", dir=app.parent) as tmp:
        prefix = Path(tmp) / "cert"
        werkzeug("/usr/bin/codesign", "-d", f"--extract-certificates={prefix}", app)
        blatt = paket.datei(prefix.with_name("cert0"))
        with blatt.open("rb") as quelle:
            daten = quelle.read(paket.LIMIT + 1)
        verlange(0 < len(daten) <= paket.LIMIT and daten in erlaubt,
                 "Signierzertifikat fehlt im Profil oder weicht ab")


def pruefen(archiv, ipa, team_id, version, build):
    verlange(sys.platform == "darwin", "macOS mit Apple-Werkzeugen erforderlich")
    ipa = paket.datei(Path(ipa))
    with ipa.open("rb") as datei:
        vorher = hashlib.file_digest(datei, "sha256").hexdigest()
    ergebnis = binaer.pruefen(archiv, ipa, team_id, version, build)
    with TemporaryDirectory(prefix="chnobel-export-") as tmp:
        app = auspacken(ipa, Path(tmp))
        bedingung = (f'=anchor apple generic and identifier "{paket.BUNDLE}" '
                     f'and certificate leaf[subject.OU] = "{team_id}"')
        werkzeug("/usr/bin/codesign", "--verify", "--strict", "--deep", "-R", bedingung, app)
        rechte = werkzeug("/usr/bin/codesign", "--display", "--entitlements", "-", "--xml", app)
        inhalt = werkzeug("/usr/bin/security", "cms", "-D", "-i", app / PROFIL)
        profil = paket.plist(io.BytesIO(inhalt))
        entitlements(paket.plist(io.BytesIO(rechte)), profil, team_id, datetime.now(timezone.utc))
        signierzertifikat(app, profil)
    with ipa.open("rb") as datei:
        verlange(vorher == hashlib.file_digest(datei, "sha256").hexdigest(), "IPA während Prüfung geändert")
    return ergebnis | {"signatur": "codesign geprüft", "teamInIPA": "übereinstimmend",
                       "profil": "ausgewählte Felder geprüft", "signierzertifikat": "im Profil enthalten",
                       "ipaSha256": vorher,
                       "freigegeben": False}


if __name__ == "__main__":
    sys.exit(paket.main(pruefung=pruefen, beschreibung=__doc__))
