"""Unabhängige Sollwerte für die Kontrollfragen aus Heften und Stufenregistern."""

import re
from collections import Counter, defaultdict
from pathlib import Path


_KANTONE = ("LU", "BE")
_FÄCHER = {
    "MA": "Mathematik", "D": "Deutsch", "BG": "Bildnerisches Gestalten",
    "BS": "Bewegung und Sport", "MI": "Medien und Informatik", "MU": "Musik",
    "NMG": "Natur, Mensch, Gesellschaft", "TTG": "Textiles und Technisches Gestalten",
    "FS1E": "Englisch · Luzern", "FS2F": "Französisch · Luzern",
    "FS1F": "Französisch · Bern (deutschsprachig)",
    "FS2E": "Englisch · Bern (deutschsprachig)",
}
_SPRACHEN = {"FS1E": "LU", "FS2F": "LU", "FS1F": "BE", "FS2E": "BE"}
_SPALTEN = (
    "Kanton Stufencode Zyklen Aufbau Zuordnung Ausgabe Quelle PDF-Blatt Grundregister "
    "Vorschlag Werkstatt Kapitel Medienlabor Station Stationsklasse Stationstitel"
).split()


def _prüfe(gilt, ort, grund):
    if not gilt:
        raise ValueError(f"{ort} · {grund}")


def _inhalt(pfad):
    if not pfad.is_file():
        raise ValueError(f"{pfad} fehlt")
    return pfad.read_text(encoding="utf-8")


def _quelle(kanton, code, url):
    """Die Quelle muss zum kantonalen Fach oder Kompetenzbereich gehören."""
    fach, bereich, kompetenz, *_ = code.split(".")
    basis = f"https://{kanton.lower()}.lehrplan.ch/"
    if fach == "NMG" or fach in ("FS1F", "FS2E"):
        fach_id = {"NMG": "1&fb_id=6", "FS1F": "23&fb_id=1", "FS2E": "34&fb_id=1"}[fach]
        druck = f"{basis}lehrplan_printout.php?f_id={fach_id}"
        return url == f"{druck}&k=1&kb_id={bereich}" or (
            fach == "NMG" and url == f"{druck}&ha_id=0&k=1&k_id={kompetenz}&kb_id={bereich}"
        )
    gruppe = {"D": "SPR", "FS1E": "SPR", "FS2F": "SPR", "TTG": "GES", "BG": "GES"}.get(fach, fach)
    pdf = "Modul_MI" if fach == "MI" else f"Fachbereich_{gruppe}"
    return url == f"{basis}container/{kanton}_DE_{pdf}.pdf"


def _register(ordner):
    """Je Code ein Eintrag je zulässigem Kanton, unabhängig von der Hefttabelle."""
    register = defaultdict(dict)
    for kanton in _KANTONE:
        pfad = ordner / f"stufen-{kanton}.tsv"
        zeilen = _inhalt(pfad).splitlines()
        _prüfe(zeilen and zeilen[0].split("\t") == _SPALTEN, pfad, "Falsche Registerspalten")
        for nr, zeile in enumerate(zeilen[1:], 2):
            ort = f"{pfad.name} Zeile {nr}"
            teile = zeile.split("\t")
            _prüfe(len(teile) == len(_SPALTEN), ort, "Unvollständige Registerzeile")
            eintrag = dict(zip(_SPALTEN, teile))
            code = eintrag["Stufencode"]
            fach = code.partition(".")[0]
            _prüfe(fach in _FÄCHER and re.fullmatch(r"[A-Z0-9]+(?:\.[A-Za-z0-9]+){2,}", code),
                   ort, f"Unbekannter Stufencode {code}")
            _prüfe(eintrag["Kanton"] == kanton and _SPRACHEN.get(fach, kanton) == kanton,
                   ort, f"Falscher Kanton für {code}")
            _prüfe(kanton not in register[code], ort, f"Doppelter Eintrag für {code}")
            _prüfe(eintrag["Station"] == f"station-{code}-v1" and eintrag["Stationstitel"].strip(),
                   ort, f"Station passt nicht zu {code}")
            _prüfe(re.fullmatch(r"[1-6]", eintrag["Stationsklasse"]), ort, "Ungültige Klasse")
            _prüfe(_quelle(kanton, code, eintrag["Quelle"]) and
                   re.fullmatch(r"[1-9][0-9]*( [1-9][0-9]*)*", eintrag["PDF-Blatt"]),
                   ort, f"Ungültige Quelle oder Seiten für {code}")
            register[code][kanton] = eintrag
        _prüfe(len(zeilen) == 1282, pfad, "Erwartet sind 1281 Stufen")
    return register


def _hefte():
    for fach, titel in _FÄCHER.items():
        if fach in _SPRACHEN:
            reihe, link = "sprachfragen", "Alle Sprachhefte"
        elif fach in ("MA", "D"):
            reihe = "mathefragen" if fach == "MA" else "deutschfragen"
            link = "Alle sechs Hefte"
        else:
            reihe, link = "fachfragen", "Alle Fächer"
        zusatz = "" if fach in ("MA", "D") else f"-{fach.lower()}"
        beginn = 3 if fach.startswith("FS1") else 5 if fach.startswith("FS2") else 1
        for klasse in range(beginn, 7):
            datei = f"{reihe}{zusatz}-{klasse}.md"
            yield (fach, klasse), (datei, f"# {titel} · {klasse}. Klasse", f"[{link}]({reihe}.md)")


def _link(eintrag):
    seiten = eintrag["PDF-Blatt"].split()
    return f"[{eintrag['Kanton']} {', '.join(seiten)}]({eintrag['Quelle']}#page={seiten[0]})"


def _lesen_heft(pfad, titel, link, fach, klasse, codes, register):
    """Die Nummern aller Abschnitte gegen dieselbe geordnete Stationsliste prüfen."""
    heft = f"docs/lehrplan/{pfad.name}"
    absätze = iter(_inhalt(pfad).rstrip("\n").split("\n\n"))
    ort = heft

    def text(feld, anfang=""):
        absatz = next(absätze, "")
        wert = absatz.removeprefix(anfang)
        _prüfe(absatz.startswith(anfang) and "\n" not in absatz and wert == wert.strip()
               and wert.replace("<br>", "").strip(), ort, f"{feld} fehlt oder ist falsch formatiert")
        return wert.replace("<br>", "\n")

    def erwarte(zeile):
        _prüfe(next(absätze, None) == zeile, ort, f"Erwartet wurde {zeile}")

    erwarte(titel)
    erwarte(f"**{len(codes)} Fragen** · {link}")
    text("Einführung")
    text("Anleitung")
    erwarte("## Aufgaben")
    daten = []
    tabelle = []
    kantone = (_SPRACHEN[fach],) if fach in _SPRACHEN else _KANTONE
    for nummer, code in enumerate(codes, 1):
        nr = f"{nummer:02}"
        ort = f"{heft} Nr. {nr} · {code}"
        station = register[code]
        name = station[kantone[0]]["Stationstitel"]
        if fach == "MA":
            erwarte(f"### {nr} · {name}")
            kennung = code
        else:
            erwarte(f"### Aufgabe {nr}")
            kennung = f"{code} · {name}"
        frage = text("Frage")
        antworten = [text(f"Antwort {a}", f"**{a}**  ") for a in "AB"]
        _prüfe(antworten[0] != antworten[1], ort, "Antworten sind identisch")
        daten.append(dict(code=code, klasse=klasse, frage=frage, antworten=antworten,
                          heft=heft, nummer=nummer))
        links = [_link(station[k]) for k in kantone]
        tabelle.append("| " + " | ".join([nr, kennung, *links]) + " |")

    for abschnitt, feld in (("Tipps", "impuls"), ("Schritt für Schritt", "schritt")):
        ort = heft
        erwarte("## " + abschnitt)
        for datenpunkt in daten:
            nr = f"{datenpunkt['nummer']:02}"
            ort = f"{heft} · {abschnitt} Nr. {nr}"
            datenpunkt[feld] = text(abschnitt, f"**{nr}**  ")

    ort = heft
    erwarte("## Lösungen zum Vergleichen")
    text("Einleitung zu den Lösungen")
    for datenpunkt in daten:
        nr = f"{datenpunkt['nummer']:02}"
        ort = f"{heft} · Lösung Nr. {nr}"
        lösung = text("Lösung", f"**{nr} · ")
        treffer = [i for i, a in enumerate("AB")
                   if lösung == f"{a}**  {datenpunkt['antworten'][i]}"]
        _prüfe(len(treffer) == 1, ort, "Schlüssel und Lösungswortlaut passen nicht zur Aufgabe")
        datenpunkt["richtig"] = treffer[0]
        datenpunkt["grund"] = text("Erklärung")

    ort = heft
    erwarte("## Für Erwachsene")
    version = text("Heftquelle")
    _prüfe(re.fullmatch(r"\[Chnobel ([0-9a-f]{7})\]\(https://github\.com/mrdevn4ever-sys/"
                        r"learning-game-m/commit/\1[0-9a-f]{33}\) · .+", version),
           ort, "Fehlende oder ungültige Heftquelle")
    spalten = "Lehrplan · PDF-Seite" if fach in _SPRACHEN else "Luzern · PDF-Seite | Bern · PDF-Seite"
    kopf = [f"| Nr. | Station | {spalten} |", "|---|---|" + "---|" * len(kantone)]
    zeilen = next(absätze, "").splitlines()
    _prüfe(zeilen[:2] == kopf and len(zeilen) == len(tabelle) + 2 and next(absätze, None) is None,
           ort, "Register fehlt oder hat falsche Spalten oder Zeilenzahl")
    for ist, soll, zeile in zip(zeilen[2:], tabelle, daten, strict=True):
        _prüfe(ist == soll, ort, f"Nummer, Station oder Quellenlink weicht ab bei {zeile['code']}")
        for kanton in kantone:
            yield {**zeile, "kanton": kanton, "antworten": zeile["antworten"].copy()}


def lesen(wurzel: Path) -> list[dict]:
    """Lies die Hefte ab Projektwurzel. Bei Widersprüchen keine Teildaten liefern."""
    ordner = wurzel / "docs" / "lehrplan"
    hefte = dict(_hefte())
    erwartet = {h[0] for h in hefte.values()}
    vorhanden = {p.name for reihe in ("mathefragen", "deutschfragen", "fachfragen", "sprachfragen")
                 for p in ordner.glob(f"{reihe}-*.md")}
    _prüfe(vorhanden == erwartet, ordner, f"Heftbestand weicht ab {sorted(vorhanden ^ erwartet)}")
    register = _register(ordner)
    zuordnung = defaultdict(list)
    for code, station in sorted(register.items()):
        fach = code.partition(".")[0]
        kantone = {_SPRACHEN[fach]} if fach in _SPRACHEN else set(_KANTONE)
        _prüfe(set(station) == kantone, code, "Falscher Profilbezug")
        angaben = {(int(s["Stationsklasse"]), s["Stationstitel"]) for s in station.values()}
        _prüfe(len(angaben) == 1, code, "Klasse oder Titel der Profile widersprechen sich")
        klasse, _ = angaben.pop()
        zuordnung[fach, klasse].append(code)
    _prüfe(zuordnung.keys() == hefte.keys(), ordner, "Fach oder Klasse passt nicht zum Heftbestand")
    ergebnis = []
    for (fach, klasse), (datei, titel, link) in hefte.items():
        ergebnis.extend(_lesen_heft(ordner / datei, titel, link, fach, klasse,
                                    zuordnung[fach, klasse], register))
    _prüfe(len({d["frage"] for d in ergebnis}) == len(register) == 1405, ordner,
           "Erwartet sind 1405 verschiedene Fragen")
    _prüfe(Counter(d["kanton"] for d in ergebnis) == {"LU": 1281, "BE": 1281}, ordner,
           "Erwartet sind 1281 Aufgaben je Profil")
    return sorted(ergebnis, key=lambda d: (d["kanton"], d["code"]))
