"""Lokale, rein lesende Vorprüfung der neun ursprünglichen Reisehefttests."""
from hashlib import sha256
from pathlib import Path
import re
import sys


DATEI = Path("produkt/App/ChnobelUITests/ReiseheftUITests.swift")
GRENZE = 512 * 1024

# Von der Einrückung vor @MainActor bis einschliesslich LF nach der Klammer.
# SHA256 der unveränderten historischen Quelldatei:
# 9cbceca9f23b660e5cee92b13458e55e176f8f2bfa72e171e6eae94918502cdc
SOLL = {
    "testLuzernRouteBelongsToProfileAfterRestart":
        "7340ca9dce269d58736a29af1e26f07e6dd0fd0334d1fac8e1d3902c4095eb57",
    "testSwitchingLuzernRouteKeepsReadingHelpAndPage":
        "f1532f0a3df01bb63f4a8b14ba7b784e0adf2392d129419bd4578fca14b3e172",
    "testReadingHintCanBeRepeatedOrReadWithoutAVoice":
        "0b841231273cc129967f981a886829d0d0c92b8296ba985fc5c86b2afa79a80a",
    "testReadingBookmarkRestoresOwnPage":
        "9dfa916bbb4c8bb917dcf3641e4f3e69f1581de22b07f63771a390c472890527",
    "testSchreibblattChoiceAndCorrection":
        "4ea6f93d1eac0c8f1b4818ca6411933071bc59f640ed59fd9394c9a6e7e585c4",
    "testFingerStrokeStaysUnconfirmedAndCanBeCorrected":
        "dfa8751210afdc1ebe1866b657879074dc48cb5c9eff6b00621eb5b9ba5dfc68",
    "testSchreibblattTwoDigitsNeedSeparateConfirmationAndStayInOrder":
        "99ae1c134f95d9a65647f3102f2b8ea3d7c68d590abde71e3c8a7bb782d15989",
    "testIndependentProfileDrafts":
        "962f8bcd1e02ee3450fd9925db9c43cdd96290787c7a9844556dfaeacbde300b",
    "testFinishBerggrussWithoutNote":
        "4259c34fb61d6e9537cfae327cafdb5b3efbfbacaabf9e41adf006261279ec43",
}

KLASSEN = ("final class ReiseheftUITests: XCTestCase {", "final class BetriebUITests: XCTestCase {")
TEST = re.compile(r"    @MainActor func (test[A-Za-z0-9_]+)\(\) \{")
HELFER = re.compile(r"    (?:@MainActor )?private func (\w+)\([\w :,\[\]]*\)(?: -> [\w\[\]?]+)? \{")
TEXT = re.compile(r'"(?:[^"\\]|\\.)*"')


def verlange(ok):
    if not ok:
        raise ValueError("Unbekannte Form oder abweichender Bestand")


def pruefen(daten):
    """Erkennt nur die hier benutzten Deklarationen und ihre Einrückung."""
    verlange(0 < len(daten) <= GRENZE and daten.endswith(b"\n"))
    text = daten.decode("utf-8")
    verlange(all(c == "\n" or c.isprintable() for c in text))
    verlange(not any(s in text for s in ('"""', "/*", "*/", "\x60")))
    verlange(all(text.count(name) == 1 for name in SOLL))
    zeilen = text.split("\n")
    verlange(zeilen[0] in {"import CoreGraphics", "import UIKit"} and zeilen[1:3] == ["import XCTest", ""])
    gefunden = {}
    klassen = 0
    offen = False
    i = 3
    while i < len(zeilen):
        z = zeilen[i]
        anfang = i
        i += 1
        if not z.strip() or z.lstrip().startswith("//"):
            continue
        if not offen:
            verlange(klassen < len(KLASSEN) and z == KLASSEN[klassen])
            klassen += 1
            offen = True
            continue
        if z == "}":
            offen = False
            continue
        # Nur private Hilfsfunktionen haben in der bekannten Datei eine
        # zweite Signaturzeile. Keine weiteren Attribute vor einem Test.
        if z.endswith(",") and i < len(zeilen) and zeilen[i].startswith("        "):
            z += zeilen[i]
            i += 1
        test = TEST.fullmatch(z)
        kopf = test or HELFER.fullmatch(z)
        verlange(kopf is not None)
        name = kopf[1]
        tiefe = 1
        while i < len(zeilen) and tiefe:
            z = zeilen[i]
            i += 1
            if not z.strip() or z.lstrip().startswith("//"):
                continue
            verlange(z.startswith("        ") or z == "    }")
            if "#" in z:
                verlange(klassen == 2 and z.strip() in {"#if targetEnvironment(simulator)", "#else", "#endif"})
            code = TEXT.sub("", z)
            verlange('"' not in code and "//" not in z and not re.search(r"\b(func|extension|class)\b", code))
            for c in code:
                if c in "{}":
                    verlange(tiefe > 0)
                    tiefe += 1 if c == "{" else -1
            verlange((tiefe == 0) == (z == "    }"))
        verlange(tiefe == 0)
        if name in SOLL:
            verlange(klassen == 1 and test is not None and name not in gefunden)
            block = "\n".join(zeilen[anfang:i]) + "\n"
            gefunden[name] = sha256(block.encode("utf-8")).hexdigest()
    verlange(not offen and len(gefunden) == 9 and gefunden == SOLL)
    return len(gefunden)


def lesen(wurzel):
    pfad = Path(wurzel)
    for teil in DATEI.parts:
        pfad = pfad / teil
        verlange(not pfad.is_symlink())
    verlange(pfad.is_file())
    with pfad.open("rb") as datei:
        return pruefen(datei.read(GRENZE + 1))


def main(argumente):
    if len(argumente) != 1:
        print("HEFTSTAND-V1 AUFRUF", file=sys.stderr)
        return 2
    try:
        anzahl = lesen(argumente[0])
    except (OSError, ValueError):
        print("HEFTSTAND-V1 ABGELEHNT", file=sys.stderr)
        return 1
    print("HEFTSTAND-V1", anzahl)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
