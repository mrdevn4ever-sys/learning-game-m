"""Lokale Vorprobe der 48 Sprachlektionen in LesestueckTests, ohne Swift-Lauf."""
import argparse
from hashlib import sha256
import json
import os
import subprocess
from pathlib import Path
import re
import sys
import unicodedata


FELDER = "wissen beispiel versuchen tipp schritt lösung anwenden vergleich".split()
SPRACHEN = ("englisch", "franzoesisch")
# Je Feld eine Prüfsumme der Fremdzitate mit ihrer aktiven Lektionskennung.
# Bei einer redaktionellen Änderung zuerst die betroffenen Zitate kontrollieren.
BELEGE = {
    "englisch": [
        "9e6ed87fe984b9de", "b7d231451046268c", "5d0bd51e444b1a12", "b13df23cfbf38909",
        "aef79db19627d2be", "942d0bb3d4c108da", "faed3ebf1a81358c", "a43fb6603ab57930"],
    "franzoesisch": [
        "aa7407a7a0a8b5c3", "d70daeb8ca2b123c", "f59d4710f9be9212", "d2a313aabe5128bf",
        "8e51c4bb0a43280f", "f10294c6805d462e", "3ddc58f38245b979", "70f94544a62f34bd"],
}


def einzeln(muster, text, fehler):
    treffer = re.findall(muster, text, re.S | re.M)
    if len(treffer) != 1:
        raise ValueError(fehler)
    return treffer[0]


def fremdtexte(text, deutsch):
    """Wie Lesestück.aufteilen. Satzzeichen bleiben beim vorangehenden Teil."""
    if not any(c.isalnum() for c in text) or re.search("[«»]", re.sub("«[^«»]*»", "", text)):
        return []
    teile = []

    def ergänzen(stück, fremd):
        if not stück:
            return
        if not any(c.isalnum() for c in stück):
            fremd = teile[-1][0] if teile else True
        if teile and teile[-1][0] == fremd:
            teile[-1][1] += stück
        else:
            teile.append([fremd, stück])

    anfang = 0
    for zitat in re.finditer("«([^«»]*)»", text):
        if zitat[1] in deutsch or not any(c.isalpha() for c in zitat[1]):
            continue
        ergänzen(text[anfang:zitat.start()], False)
        ergänzen(zitat[0], True)
        anfang = zitat.end()
    ergänzen(text[anfang:], False)
    return [teil for fremd, teil in teile if fremd]


def aktiv(lesen):
    material = lesen("Lernmaterial")
    katalog = {}
    for name in re.findall(r"\((Lerntexte\w+)\.zeilen\b", material):
        for zeile in lesen(name).splitlines():
            f = [s.strip() for s in zeile.split("|")]
            if not f[0].startswith(("englisch-", "franzoesisch-")):
                continue
            if len(f) != 11 or not all(f) or f[0] in katalog or f[0].split("-")[1] != f[1]:
                raise ValueError("Ungültige oder doppelte Sprachlektion")
            if f[1] in ("3", "4", "5", "6"):
                katalog[f[0]] = f[3:]
    # Nur die aktive Lektion eines ersetzten Vorgängers zählt.
    for teil in re.split(r"Paar\(\s*vorgänger:\s*", lesen("Fachaufgaben"))[1:]:
        alt = re.match(r'"([^"]+)"', teil)
        if alt and alt[1] in katalog:
            lektion = teil.partition("lektion: Lernlektion(")[2]
            def wert(name):
                return einzeln(r'\b' + name + r':\s*"([^"]+)"', lektion, "Ersatzlektion unvollständig")
            neu = wert("id")
            del katalog[alt[1]]
            if neu in katalog:
                raise ValueError("Doppelte aktive Sprachlektion")
            katalog[neu] = [wert(name) for name in FELDER]
    return katalog


def auswertung(katalog, deutsch):
    werte, belege, zitate = {}, {}, {}
    for sprache in SPRACHEN:
        ids = sorted(k for k in katalog if k.startswith(sprache + "-"))
        if len(ids) != 24:
            raise ValueError(sprache + " erwartet 24 aktive Lektionen")
        werte[sprache], belege[sprache] = [], []
        for i, feld in enumerate(FELDER):
            spalte = []
            for key in ids:
                teile = fremdtexte(katalog[key][i], deutsch)
                zitate[key, feld] = teile
                spalte.append((key, teile))
            werte[sprache].append(sum(t.count("«") for _, teile in spalte for t in teile))
            belege[sprache].append(sha256(json.dumps(spalte).encode()).hexdigest()[:16])
    return werte, belege, zitate


def vergleichen(test, werte, belege, zitate):
    block = einzeln(r"func alleSprachlektionenUndNurDieGeoeffnetenHilfen\b(.*?)^\s{4}\}",
                    test, "Sprachlektionstest fehlt")
    reihen = einzeln(r"let soll\s*=\s*fach\s*==\s*\.englisch\s*\?\s*(\[[\d,\s]+])\s*:\s*(\[[\d,\s]+])",
                     block, "Sollreihen fehlen")
    if re.findall(r"l\.(\w+)", einzeln(r"let texte\s*=\s*\[(.*?)\]", block, "Felder fehlen")) != FELDER:
        raise ValueError("Reihenfolge der Testfelder prüfen")
    for sprache, reihe in zip(SPRACHEN, reihen):
        soll = json.loads(reihe)
        if len(soll) != len(FELDER):
            raise ValueError(sprache + " erwartet acht Sollwerte")
        for i, feld in enumerate(FELDER):
            if werte[sprache][i] != soll[i]:
                raise ValueError(f"{sprache}.{feld} hat {werte[sprache][i]} Zitate, Test erwartet {soll[i]}")
            if belege[sprache][i] != BELEGE[sprache][i]:
                raise ValueError(f"{sprache}.{feld} hat geänderte Zitate oder Zuordnungen")
    ids = dict(re.findall(r'let (\w+) = liste.first\s*\{\s*\$0.id == "([^"]+)"', block))
    vorgaben = dict(re.findall(r"let (\w+)\s*=\s*(\[[^\]]*])", block))
    proben = re.findall(r'zitate\((\w+)\?\.(\w+)\s*\?\?\s*""\)\s*==\s*(\[[^\]]*]|\w+)', block)
    geprüft = set()
    for name, feld, wert in proben:
        key = (ids.get(name), feld)
        if key not in zitate or zitate[key] != json.loads(vorgaben.get(wert, wert)):
            raise ValueError("Fremdtexte weichen von der Zitatprobe ab")
        geprüft.add(key)
    if not {("englisch-3-farbe-v1", "beispiel"), ("franzoesisch-5-menge-v1", "wissen"),
            ("franzoesisch-5-menge-v1", "beispiel")} <= geprüft:
        raise ValueError("Zitatproben fehlen")


def prüfen(pfad, test=None, *, stand=None):
    """Im gebundenen Vergleich nur Blobs desselben Produkt-Commits lesen."""
    if stand is not None and (test is not None or not re.fullmatch("[a-f0-9]{40}", stand)):
        raise ValueError("Für den Quellenvergleich ist eine feste Produktkennung erforderlich")
    paket = (pfad if (pfad / "Packages").is_dir() else pfad / "produkt") / "Packages"

    def text(relativ):
        if stand is None:
            return (paket / relativ).read_text(encoding="utf-8")
        blob = f"{stand}:produkt/Packages/{relativ}"
        r = subprocess.run(["git", "--no-replace-objects", "-C", pfad, "cat-file", "blob", blob],
                           env={**os.environ, "GIT_NO_LAZY_FETCH": "1"}, capture_output=True)
        if r.returncode:
            raise ValueError("Die gebundene Sprachquelle fehlt im lokalen Projekt")
        return r.stdout.decode("utf-8")

    def lesen(name):
        return unicodedata.normalize("NFC", text(f"Sources/TaskEngine/{name}.swift"))

    liste = einzeln(r"let deutsch:\s*Set<String>\s*=\s*\[(.*?)\]", lesen("Lesestueck"),
                    "Deutsche Zitatliste fehlt")
    deutsch = set(re.findall(r'"([^"]*)"', liste))
    vorgabe = test.read_text(encoding="utf-8") if test else text("Tests/TaskEngineTests/LesestueckTests.swift")
    vergleichen(vorgabe, *auswertung(aktiv(lesen), deutsch))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pfad", type=Path, help="Projekt- oder Produktordner")
    parser.add_argument("--stand", help="Feste Produktkennung im lokalen Git-Projekt")
    parser.add_argument("--test", type=Path, help="Andere LesestueckTests.swift zum Vergleich")
    args = parser.parse_args(argv)
    try:
        prüfen(args.pfad, args.test, stand=args.stand)
    except (OSError, UnicodeError, json.JSONDecodeError):
        print("Lesestimmen · Quelle oder Testvorgabe nicht lesbar", file=sys.stderr)
        return 1
    except ValueError as exc:
        print("Lesestimmen ·", exc, file=sys.stderr)
        return 1
    print("Lesestimmen · 48 aktive Lektionen, 384 Felder und Zitatproben geprüft")
    return 0


if __name__ == "__main__":
    sys.exit(main())
