"""Wählt aus der Ausgabe von simctl list devices available -j ein vorhandenes iPad."""
import json
import re
import sys

LAUFZEIT = re.compile(
    r"com\.apple\.CoreSimulator\.SimRuntime\.(iOS-[1-9][0-9]?(?:-(?:0|[1-9][0-9]?)){0,2})"
)
TYP = "com.apple.CoreSimulator.SimDeviceType."
MODELL = re.compile(
    r"iPad-(?:(?:mini|Air|Pro)-)?(?:(?:9-7|10-[259]|11|12-9|13)-inch-)?"
    r"(?:(?:[1-9]|1[0-9])(?:st|nd|rd|th)-generation|A[1-9][0-9](?:-Pro)?|M[1-9])"
    r"(?:-(?:8|12|16|24)GB)?"
)
UDID = re.compile(r"[a-fA-F0-9]{8}(?:-[a-fA-F0-9]{4}){3}-[a-fA-F0-9]{12}")


def eindeutig(paare):
    daten = dict(paare)
    if len(daten) != len(paare):
        raise ValueError
    return daten


def wählen(daten):
    if not isinstance(daten, dict) or not isinstance(daten.get("devices"), dict):
        raise ValueError
    gesehen = set()
    kandidaten = []
    for runtime, geräte in daten["devices"].items():
        treffer = LAUFZEIT.fullmatch(runtime)
        if not isinstance(geräte, list):
            raise ValueError
        for gerät in geräte:
            if not isinstance(gerät, dict) or type(gerät.get("isAvailable")) is not bool:
                raise ValueError
            if not gerät["isAvailable"]:
                continue
            # Die spätere Auswahl per ID muss auch über andere Plattformen eindeutig sein.
            kennung = gerät.get("udid")
            if not isinstance(kennung, str) or not UDID.fullmatch(kennung):
                raise ValueError
            kennung = kennung.upper()
            if kennung in gesehen or kennung == "00000000-0000-0000-0000-000000000000":
                raise ValueError
            gesehen.add(kennung)
            typ = gerät.get("deviceTypeIdentifier")
            if not isinstance(typ, str):
                raise ValueError
            if not treffer or not typ.startswith(TYP + "iPad-"):
                continue
            system = treffer[1]
            version = tuple(map(int, system[4:].split("-")))
            if version[0] < 18:
                continue
            modell = typ.removeprefix(TYP)
            # Ältere Kennungen enthalten doppelte Bindestriche an den Klammern.
            if len(modell) > 80 or not re.fullmatch(r"iPad-[a-zA-Z0-9-]+", modell):
                raise ValueError
            if not MODELL.fullmatch(re.sub("-+", "-", modell).rstrip("-")):
                raise ValueError
            kandidaten.append((version, modell, kennung, system))
    if not kandidaten:
        raise ValueError

    # Wie bisher die höchste numerische Version. Das Modell entscheidet vor der
    # zufälligen Geräte-ID. Diese trennt nur noch Instanzen desselben Typs.
    neueste = max(eintrag[0] for eintrag in kandidaten)
    _, modell, kennung, system = min(eintrag for eintrag in kandidaten if eintrag[0] == neueste)
    return kennung, system, modell


def main():
    try:
        kennung, system, modell = wählen(json.load(sys.stdin, object_pairs_hook=eindeutig))
    except (ValueError, OSError, RecursionError):
        print("Keine eindeutige Auswahl eines verfügbaren iPads ab iOS 18 möglich.", file=sys.stderr)
        return 1
    print("IPADMODELL-V1", system, modell, file=sys.stderr)
    print(kennung)
    return 0


if __name__ == "__main__":
    sys.exit(main())
