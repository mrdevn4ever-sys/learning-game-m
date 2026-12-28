"""Ordnet JSON-Textstellen einem Git-Stand und eingebetteten Swift-Daten zu.

STDOUT enthält standardmässig eine Zusammenfassung. Mit --zeilen wird pro
nichtleerer Textstelle genau ein offener Belegstatus v1 ausgegeben.
Keine Freigabe und keine Ausführung von Produktcode.
"""
import argparse
from datetime import datetime
import hashlib
import json
import re
import subprocess
import sys


KATALOG = "produkt/inhalte/lernreise/"
PAKET = "produkt/Packages/Sources/TaskEngine/"
REGEL = "produkt/vertraege/v1/belegstatus.schema.json"


def git(*args):
    return subprocess.check_output(["git", *args])


def daten(x):
    return json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"),
                      allow_nan=False).encode()


def eindeutig(paare):
    ergebnis = {}
    for name, wert in paare:
        if name in ergebnis:
            raise ValueError("Doppelter JSON-Schlüssel")
        ergebnis[name] = wert
    return ergebnis


def texte(wert, zeiger=""):
    if isinstance(wert, str):
        if wert.strip():
            yield zeiger, wert
    elif isinstance(wert, list):
        for i, w in enumerate(wert):
            yield from texte(w, zeiger + "/" + str(i))
    elif isinstance(wert, dict):
        for k in sorted(wert):
            segment = k.replace("~", "~0").replace("/", "~1")
            yield from texte(wert[k], zeiger + "/" + segment)


def prüfen(obj, regel):
    # Exakt der offene Zweig von Belegstatus v1. Andere Ergebnisse brauchen
    # die vollständige, unabhängige Freigabeprüfung.
    if "const" in regel and obj != regel["const"]:
        raise ValueError("Falsche Schemafassung")
    if "enum" in regel and obj not in regel["enum"]:
        raise ValueError("Unbekannter Wert")
    if regel.get("type") == "string":
        if not isinstance(obj, str) or len(obj) < regel.get("minLength", 0):
            raise ValueError("Leere Textstelle")
        if "pattern" in regel and not re.search(regel["pattern"], obj):
            raise ValueError("Ungültiges Format")
        if regel.get("format") == "date-time":
            if datetime.fromisoformat(obj.replace("Z", "+00:00")).tzinfo is None:
                raise ValueError("Zeit ohne Zeitzone")
    if regel.get("type") == "object":
        if not isinstance(obj, dict) or not set(regel["required"]).issubset(obj):
            raise ValueError("Felder fehlen")
        for k, v in obj.items():
            prüfen(v, regel["properties"][k])


def offen(stand, zeit, stelle, wort):
    return dict(schemaVersion="1.0.0", claim=wort, verfahren="none", ergebnis="open",
                geltungsbereich=dict(kandidat=stand, ziel=stelle,
                                    ausfuehrungsort="keiner", population="keine"),
                herkunft=dict(zeitpunkt=zeit, pruefidentitaet="Chnobel · Textinventar, ohne Prüfvotum"),
                berichtstext="Quelltext erfasst. Verwendung, Anzeige, Ton, Export und fachliche Prüfung offen.")


def signatur(wert):
    return hashlib.sha256(daten(wert)).hexdigest()


def karten(quelle, katalog):
    muster = (r'\.init\(id: "([^"]+)", fach: \.(\w+), stufe: (\d),\s+'
              r'frage: "([^"]+)",\s+antworten: (\[[^\n]+?\]), richtig: (\d),\s+'
              r'tipp: "([^"]+)",\s+grund: "([^"]+)"\)')
    register = {}
    for key, fach, n, frage, wahl, index, tipp, grund in re.findall(muster, quelle):
        if key in register:
            raise ValueError("Doppelte Karte")
        register[key] = dict(id=key, fach=fach, stufe=int(n), frage=frage,
                             antworten=json.loads(wahl), richtig=int(index),
                             tipp=tipp, grund=grund)
    if not register or len(register) != quelle.count(".init(") or len(register) != len(katalog):
        raise ValueError("Kartenbestand weicht ab")
    for eintrag in katalog:
        aktuell = register.pop(eintrag["id"], None)
        if aktuell is None or not 0 <= aktuell["richtig"] < len(aktuell["antworten"]):
            raise ValueError("Kartenkennung oder Antwortindex ungültig")
        if (daten(aktuell) != daten({k: eintrag[k] for k in aktuell})
                or aktuell["antworten"][aktuell["richtig"]] != eintrag["richtigeWahl"]):
            raise ValueError("Inhalt der Karte weicht ab")
    return len(katalog)


def reihenbezug(name, inhalt, register):
    if name == "jahresaufgaben-v1.json":
        art, zeilen = "jahresauftrag", inhalt
    elif name in ("forschen-v1.json", "sprachmittlung-v1.json"):
        art, zeilen = "eintrag", inhalt["familien"]
    elif isinstance(inhalt, list):
        art, zeilen = "eintrag", inhalt
    else:
        return None
    orte = []
    for z in zeilen:
        treffer = register.get((art, signatur(z)), [])
        if len(treffer) != 1:
            raise ValueError(f"{name} Zeile {len(orte)} mit {len(treffer)} Fundstellen")
        orte.append(treffer[0])
    if not orte or len(set(orte)) != len(orte):
        raise ValueError("Keine eindeutigen Einträge für " + name)
    return dict(art=art, anzahl=len(orte), dateien=sorted({p.split("#")[0] for p in orte}),
                zuordnungSHA256=signatur(orte)), orte


def bindung(name, inhalt, orte, register, lesen):
    if "-quellen-" in name:
        return dict(art="quellenverzeichnis"), []
    if name == "karten-v1.json":
        n = karten(lesen(PAKET + "ReiseKarten.swift").decode(), inhalt["karten"])
        return dict(art="kartenfelder", anzahl=n, dateien=["ReiseKarten.swift"]), []
    if name == "mathe-v1.json":
        p = inhalt["produkt"]
        for feld, datei in (("generator", "ReiseMathe.swift"), ("leitfall", "TaskEngine.swift")):
            if p[feld] != PAKET + datei or hashlib.sha256(lesen(p[feld])).hexdigest() != p[feld + "Sha256"]:
                raise ValueError("Abweichung bei " + feld)
        return dict(art="quellhash", dateien=[p[k][len(PAKET):] for k in ("generator", "leitfall")]), []
    if len(orte) == 1:
        return dict(art="gesamt", dateien=[orte[0].split("#")[0]]), []
    treffer = reihenbezug(name, inhalt, register)
    if treffer is None:
        raise ValueError("Unerwartete Struktur " + name)
    return treffer


def blöcke(quelle):
    muster = r'^(?![ \t]*//)[^\n#/]*=[ \t]*#"""(.*?)"""#(?!#)'
    return re.findall(muster, quelle, re.S | re.M)


def prüfe_offen(b, regel):
    prüfen(b, regel)
    if (b["ergebnis"] != "open" or b["verfahren"] != "none"
            or b["geltungsbereich"]["ausfuehrungsort"] != "keiner"
            or b["geltungsbereich"]["population"] != "keine"):
        raise ValueError("Keine Prüfung in diesem Register")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stand")
    parser.add_argument("zeitpunkt")
    parser.add_argument("--zeilen", action="store_true")
    args = parser.parse_args()
    stand, zeit = args.stand, args.zeitpunkt
    if re.fullmatch("[a-f0-9]{40}", stand) is None:
        raise ValueError("Vollständige Commit-Kennung erforderlich")
    if git("rev-parse", "--verify", stand + "^{commit}").decode().strip() != stand:
        raise ValueError("Commit fehlt")
    index = {}
    for z in git("ls-tree", "-rz", stand, "--", KATALOG, PAKET, REGEL).split(b"\0"):
        if not z:
            continue
        meta, pfad = z.decode().split("\t", 1)
        modus, art, oid = meta.split()
        if art != "blob" or modus not in ("100644", "100755"):
            raise ValueError("Unerwarteter Dateityp")
        index[pfad] = oid

    def lesen(pfad):
        return git("cat-file", "blob", index[pfad])

    regel = json.loads(lesen(REGEL), object_pairs_hook=eindeutig)
    if regel["properties"]["schemaVersion"]["const"] != "1.0.0":
        raise ValueError("Vertrag geändert")
    eingebettet = {}
    quelltexte = set()
    register = {}
    belegt = set()
    for pfad in sorted(index):
        if not pfad.startswith(PAKET) or not pfad.endswith(".swift"):
            continue
        # Statischer Vergleich der üblichen mehrzeiligen Literale. Die
        # Ausführung und die Darstellung im Kindermodus sind separat zu prüfen.
        for nummer, block in enumerate(blöcke(lesen(pfad).decode())):
            try:
                inhalt = json.loads(block, object_pairs_hook=eindeutig)
            except json.JSONDecodeError:
                continue
            ziel = pfad[len(PAKET):] + "#" + str(nummer)
            eingebettet.setdefault(hashlib.sha256(daten(inhalt)).hexdigest(), []).append(ziel)
            for _, wort in texte(inhalt):
                quelltexte.add(wort)
            if isinstance(inhalt, list):
                for i, z in enumerate(inhalt):
                    ort = ziel + "/" + str(i)
                    register.setdefault(("eintrag", signatur(z)), []).append(ort)
                    if pfad == PAKET + "Jahresinhalt.swift":
                        if not {"fach", "stufe"}.issubset(z):
                            raise ValueError("Ergänzungen fehlen")
                        auszug = {a: b for a, b in z.items() if a not in ("fach", "stufe")}
                        register.setdefault(("jahresauftrag", signatur(auszug)), []).append(ort)

    reihen, gesamt, identisch, wortgleich = [], 0, 0, 0
    summe = hashlib.sha256()
    for pfad in sorted(index):
        if not pfad.startswith(KATALOG) or not pfad.endswith(".json"):
            continue
        inhalt = json.loads(lesen(pfad), object_pairs_hook=eindeutig)
        digest = hashlib.sha256(daten(inhalt)).hexdigest()
        orte = eingebettet.get(digest, [])
        bezug, treffer = bindung(pfad[len(KATALOG):], inhalt, orte, register, lesen)
        if belegt.intersection(treffer):
            raise ValueError("Swift-Eintrag doppelt zugeordnet")
        belegt.update(treffer)
        n = gleich = 0
        teil = hashlib.sha256()
        for pointer, wort in texte(inhalt):
            b = offen(stand, zeit, pfad + "#" + pointer, wort)
            prüfe_offen(b, regel)
            encoded = daten(b) + b"\n"
            if args.zeilen:
                sys.stdout.buffer.write(encoded)
            summe.update(encoded)
            teil.update(encoded)
            n += 1
            gleich += int(wort in quelltexte)
        reihen.append(dict(datei=pfad[len(KATALOG):], blob=index[pfad], stellen=n,
                            bezug=bezug, wortgleich=gleich, vollständig=orte, zeilenSHA256=teil.hexdigest()))
        gesamt += n
        identisch += bool(orte)
        wortgleich += gleich
    if not gesamt or not reihen:
        raise ValueError("Kein Inventar")
    info = dict(stand=stand, zeitpunkt=zeit, schema=index[REGEL], dateien=len(reihen),
                strukturidentisch=identisch, textstellen=gesamt, wortgleich=wortgleich,
                offen=gesamt, zeilenSHA256=summe.hexdigest())
    if not args.zeilen:
        for r in reihen:
            print("TEXTDATEI-V1", daten(r).decode())
        print("TEXTSTAND-V1", daten(info).decode())


if __name__ == "__main__":
    main()
