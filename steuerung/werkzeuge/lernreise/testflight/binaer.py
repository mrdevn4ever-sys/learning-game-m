"""Vergleicht die App-Metadaten und die Mach-O-Köpfe im Xcode-Archiv und in der IPA."""
from pathlib import Path
import struct
import sys
from zipfile import ZipFile

if __package__:
    from . import paket
else:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import paket

# Nur die einzelne arm64-Gerätearchitektur des Chnobel-Projekts.
# Die Felder folgen mach-o/loader.h und mach/machine.h.
KOPF = struct.Struct("<8I")
MH_MAGIC_64 = 0xFEEDFACF
CPU_TYPE_ARM64 = 0x0100000C
MH_EXECUTE = 2
LC_UUID = 0x1B
LC_MAIN = 0x80000028
LC_BUILD_VERSION = 0x32
PLATFORM_IOS = 2
MINIMUM = 18 << 16
ALTE_VERSIONEN = {0x24, 0x25, 0x2F, 0x30}  # LC_VERSION_MIN_*
PFLICHT = {LC_UUID, LC_BUILD_VERSION, LC_MAIN}
MAX_BEFEHLSBYTES = 2 * 1024 * 1024


def kennung(quelle, laenge):
    """Liest höchstens den Kopf und die begrenzte Tabelle der Ladebefehle."""
    kopf = quelle.read(KOPF.size)
    paket.verlange(len(kopf) == KOPF.size, "Mach-O-Kopf unvollständig")
    magic, cpu, subtyp, art, anzahl, umfang, _, _ = KOPF.unpack(kopf)
    paket.verlange((magic, cpu, subtyp, art) == (MH_MAGIC_64, CPU_TYPE_ARM64, 0, MH_EXECUTE),
                   "Einzelnes arm64-Programm erwartet")
    paket.verlange(len(PFLICHT) <= anzahl <= umfang // 8 and umfang % 8 == 0
                   and umfang <= MAX_BEFEHLSBYTES and KOPF.size + umfang < laenge,
                   "Unzulässige Mach-O-Befehlsgrenzen")
    daten = quelle.read(umfang)
    paket.verlange(len(daten) == umfang, "Mach-O-Ladebefehle unvollständig")
    pos = 0
    gefunden = {}
    for _ in range(anzahl):
        paket.verlange(pos + 8 <= umfang, "Ladebefehl fehlt")
        typ, groesse = struct.unpack_from("<II", daten, pos)
        paket.verlange(8 <= groesse <= umfang - pos and groesse % 8 == 0,
                       "Ungültige Länge eines Ladebefehls")
        paket.verlange(typ not in ALTE_VERSIONEN, "Weitere Plattformangabe im Programm")
        if typ in PFLICHT:
            paket.verlange(typ not in gefunden and groesse >= 24, "Mehrdeutiger oder zu kurzer Pflichtbefehl")
            gefunden[typ] = daten[pos + 8:pos + groesse]
        pos += groesse
    paket.verlange(pos == umfang and gefunden.keys() == PFLICHT, "Befehlstabelle unvollständig")

    uuid = gefunden[LC_UUID]
    paket.verlange(len(uuid) == 16 and any(uuid), "Ungültige Programm-UUID")
    start = gefunden[LC_MAIN]
    paket.verlange(len(start) == 16 and KOPF.size + umfang <= struct.unpack_from("<Q", start)[0] < laenge,
                   "Ungültiger Programmeinstieg")
    build = gefunden[LC_BUILD_VERSION]
    plattform, minimum, sdk, werkzeuge = struct.unpack_from("<4I", build)
    paket.verlange(len(build) == 16 + 8 * werkzeuge, "Unvollständige Werkzeugliste")
    paket.verlange(plattform == PLATFORM_IOS and minimum == MINIMUM and sdk >= minimum,
                   "iOS-Geräteplattform mit Mindestversion 18.0 erwartet")
    return uuid, sdk


def pruefen(archiv, ipa, team_id, version, build):
    ergebnis = paket.pruefen(archiv, ipa, team_id, version, build)
    pfad = Path(archiv) / "Products" / "Applications" / paket.APP / "Chnobel"
    with paket.datei(pfad).open("rb") as quelle:
        original = kennung(quelle, pfad.stat().st_size)
    with ZipFile(paket.datei(Path(ipa))) as datei:
        programm = datei.getinfo("Payload/" + paket.APP + "/Chnobel")
        with datei.open(programm) as quelle:
            export = kennung(quelle, programm.file_size)
    paket.verlange(original == export, "Programm-UUID oder SDK weicht zwischen Archiv und IPA ab")
    return ergebnis | {"programmUUID": "übereinstimmend", "sdk": "übereinstimmend",
                       "architektur": "arm64", "plattform": "iphoneos", "minimum": "18.0",
                       "signatur": "ungeprüft", "freigegeben": False}


def main():
    return paket.main(pruefung=pruefen, beschreibung=__doc__)


if __name__ == "__main__":
    sys.exit(main())
