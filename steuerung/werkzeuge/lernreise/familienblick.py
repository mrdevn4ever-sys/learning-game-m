#!/usr/bin/env python3
"""Lokale Erwartungswerte für die Familienansicht, kein Swift-Lauf.

Aufruf: python3 -IB steuerung/werkzeuge/lernreise/familienblick.py produkt
Eingang sind Blattzustände nach gültigen Schritten. Es werden weder UI,
Erkennung, Journaldateien noch die Berechnung von Fristen simuliert.
"""
from dataclasses import dataclass
from itertools import product
from pathlib import Path
import json
import re
import sys

@dataclass(frozen=True)
class Kurz:
    # Befunde und bei der Abgabe beobachtete Hilfen. Kein Originaltext.
    antworten: tuple = ()
    vergleich: bool = False
    zweite: str = ""
    nachtrag: str = ""


@dataclass(frozen=True)
class Blatt:
    profil: tuple             # Kanton der Abgabe, Klasse, Ziel
    zeit: int                 # Anzeige, ausdrücklich kein Sortierschlüssel
    art: str
    wert: object
    hilfen: tuple = ()


def familienblick(chronik, profil):
    """Die zuletzt bestätigten Beobachtungen je Aufgabe und Eingabeart."""
    aktuell = frei = tag = zahl = tastatur = None
    for b in chronik:
        if b.profil != profil:
            continue
        if b.art == "kurz":
            if b.wert.antworten or b.wert.vergleich:
                aktuell = b
            if b.wert.antworten and not b.wert.antworten[0][1]:
                frei = b
        elif b.art == "tag" and b.wert in ("erklärt", "unsicher", "üben"):
            tag = b
        elif b.art == "schreibblatt" and not b.hilfen:
            zahl = b
        elif b.art == "tastatur" and not b.hilfen:
            tastatur = b
    return aktuell, frei, tag, zahl, tastatur


def gespräche(kurz, tag):
    """Welche eigenen Angaben zu welchen Aufträgen vorliegen."""
    hinweise = []
    if kurz and kurz.wert.zweite:
        hinweise.append(("kurz", kurz.wert.zweite))
    if tag:
        hinweise.append(("tag", tag.wert))
    return hinweise


def zahl(s):
    if re.fullmatch(r"[+−-]?(?:[0-9]+|[0-9]{1,3}(?:[’' \u202f\u00a0\u2009][0-9]{3})+)", s):
        return int(re.sub(r"[’' \u202f\u00a0\u2009]", "", s).replace("−", "-"))


def ganz(f):
    a, b = map(zahl, f[1:3])
    return a is not None and b is not None and a != b


def entwurf(f, schritte):
    """Nur Herkunft und enger Zahlenvergleich nach Zielentwurf, keine Originaleingabe."""
    text, blatt = "", False
    for quelle, neu in schritte:
        if quelle == "blatt" or text != neu:
            text, blatt = neu, quelle == "blatt"
    if blatt and not re.fullmatch(r"−?[0-9]{1,15}", text):
        return None
    n = zahl(text.strip())
    if not ganz(f) or n is None:
        return None
    wert = "ziel" if n == zahl(f[1]) else "alternative" if n == zahl(f[2]) else "andererWert"
    return ("schreibblatt" if blatt else "tastatur", wert)


def prüfe_entwurf(f):
    schritte = [("blatt", "006")]
    assert entwurf(f, schritte) == ("schreibblatt", "ziel")
    schritte.append(("taste", "006"))
    assert entwurf(f, schritte) == ("schreibblatt", "ziel")
    schritte.append(("taste", "−14"))
    assert entwurf(f, schritte) == ("tastatur", "andererWert")
    schritte.append(("taste", "006"))
    assert entwurf(f, schritte) == ("tastatur", "ziel")
    assert entwurf(f, schritte + [("blatt", "006")]) == ("schreibblatt", "ziel")
    assert entwurf(f, [("blatt", "5")]) == ("schreibblatt", "alternative")
    assert entwurf(f, [("blatt", "−6")]) == ("schreibblatt", "andererWert")
    for text in ("", " ", "-6", "+6", "6’000", "−", " sechs ", "06.0", "6 ", "６", "0000000000000006"):
        assert entwurf(f, [("blatt", text)]) is None


def katalog(pfad):
    def daten(name):
        swift = (pfad / "Packages/Sources/TaskEngine" / (name + ".swift")).read_text(encoding="utf-8")
        return json.loads(re.search(r'#"""(.*?)"""#', swift, re.S)[1])
    wege = {r["id"]: r["fragen"] for r in daten("Zielinhalt")}
    probe = {r["id"]: r["fragen"] for i in (1, 2, 3) for r in daten("ZielprobeInhalt" + str(i))}
    assert len(wege) == len(daten("Zielinhalt")) == 147 and wege.keys() == probe.keys()
    for datei, schlüssel, felder in (
        ("Freitextinhalt", "abschnitt", ("frage", "zeigen")),
        ("Tagesinhalt", "ziel", ("einstieg", "knacknuss")),
        ("Familienuebungen", "id", ("idee", "beobachten")),
    ):
        zeilen = daten(datei)
        assert set(wege) == {r[schlüssel] for r in zeilen}
        if datei == "Tagesinhalt":
            # Die beiden Sprachfolgen haben in Klasse 5 und 6 eigene Aufträge.
            assert len(zeilen) == 155
            for ziel in wege:
                fach, klasse, _ = ziel.split("-", 2)
                codes = [r["code"].split(".")[0] for r in zeilen if r["ziel"] == ziel]
                if fach in ("franzoesisch", "englisch"):
                    sprache = "F" if fach == "franzoesisch" else "E"
                    assert sorted(codes) == ["FS1" + sprache] + (["FS2" + sprache] if int(klasse) >= 5 else [])
                else:
                    assert len(codes) == 1
        else:
            assert len(zeilen) == len(wege)
        assert all(r[feld].strip() for r in zeilen for feld in felder)
    for ort in ("LU", "BE"):
        for ziel, fragen in wege.items():
            fach, klasse, _ = ziel.split("-", 2)
            zweite = "franzoesisch" if ort == "LU" else "englisch"
            if fach == zweite and int(klasse) < 5:
                continue
            assert len(fragen) == 4 and len(probe[ziel]) == 3
            yield (ort, int(klasse), ziel), fragen, probe[ziel]


def prüfe_anzeigen(profil):
    # Die erste Kurzantwort bleibt auch nach einer Hilfe zwischen den Abgaben erhalten.
    alt = Kurz(((True, ()),), zweite="unsicher")
    proben = (
        (Kurz(), False, False, True),
        (Kurz(nachtrag="Tipp"), False, False, True),
        (Kurz(vergleich=True), True, False, False),
        (Kurz(vergleich=True, zweite="unsicher"), True, False, True),
        (Kurz(((False, ()),), nachtrag="Vorlesen"), True, True, False),
        (Kurz(((False, ()), (True, ("Tipp",)))), True, True, False),
        (Kurz(((False, ()),), vergleich=True), True, True, False),
        (Kurz(((True, ()),), zweite="erklärt"), True, True, False),
        (Kurz(((True, ()),), zweite="versucht"), True, True, False),
        (Kurz(((True, ()),), zweite="unsicher"), True, True, True),
        *((Kurz(((True, (hilfe,)),)), True, False, False)
          for hilfe in ("Tipp", "Beispiel mit Tipp", "Vorlesen", "Formhinweis", "Formübung")),
    )
    tagesfälle = [("offen", False), ("verglichen", False), ("abgelegt", False),
                  ("erklärt", True), ("unsicher", True), ("üben", True)]
    anzahl = 0
    fremd = ("BE" if profil[0] == "LU" else "LU", *profil[1:])
    for (k, neu, ohne, wunsch), (t, angegeben), zeit in product(proben, tagesfälle, [50, 100, 150]):
        k1, k2 = Blatt(profil, 100, "kurz", alt), Blatt(profil, zeit, "kurz", k)
        t1, t2 = Blatt(profil, 100, "tag", "üben"), Blatt(profil, zeit, "tag", t)
        journal = [k1, t1, t2, k2, Blatt(fremd, 200, "tag", "unsicher"), Blatt(fremd, 200, "kurz", alt)]
        blick = familienblick(journal, profil)
        assert blick == (k2 if neu else k1, k2 if ohne else k1, t2 if angegeben else t1, None, None)
        rat = gespräche(blick[0], blick[2])
        assert (("kurz", "unsicher") in rat) == wunsch
        assert rat[-1] == ("tag", t if angegeben else "üben")
        zweite = k.zweite if neu else alt.zweite
        assert rat[:-1] == ([("kurz", zweite)] if zweite else [])
        assert gespräche(None, blick[2]) == rat[-1:]
        assert gespräche(blick[0], None) == rat[:-1]
        anzahl += 1
    return anzahl


def prüfe_blatt(profil, teil):
    fremd = ("BE" if profil[0] == "LU" else "LU", *profil[1:])
    davor = Blatt(profil, 100, "schreibblatt", (teil, "andererWert"))
    tastatur = Blatt(profil, 100, "tastatur", (teil, "ziel"))
    anzahl = 0
    # Zielweg.Versuch.hilfe. Ein Wechsel zur Auswahl und zurück zählt mit.
    merkmale = ("Darstellung", "Vorlesen", "Rückkehr aus Auswahl", "Vorübung")
    for tipps, flags, wert in product(range(4), product((False, True), repeat=4),
                                       ("ziel", "alternative", "andererWert")):
        hilfen = ("Tipp",) * tipps + tuple(h for h, aktiv in zip(merkmale, flags) if aktiv)
        neu = Blatt(profil, 10, "schreibblatt", (teil, wert), hilfen)
        journal = [davor, neu, Blatt(profil, 11, "zusatz", "ziel"), tastatur,
                   Blatt(profil, 102, "auswahl", "ziel"), Blatt(fremd, 500, "schreibblatt", "ziel")]
        erwartet = neu if tipps == 0 and not any(flags) else davor
        assert familienblick(journal, profil) == (None, None, None, erwartet, tastatur)
        anzahl += 1
    return anzahl


def main(pfad):
    profile = list(katalog(pfad))
    assert [sum(p[0] == k for p, _, _ in profile) for k in ("LU", "BE")] == [142, 143]
    prüfe_entwurf(next(f[1] for p, f, _ in profile if p[2] == "ma-1-doppelt"))
    assert familienblick([], profile[0][0]) == (None,) * 5
    assert not gespräche(None, None)
    kurz = blatt = möglich = zusätze = 0
    for p, fragen, probe in profile:
        kurz += prüfe_anzeigen(p)
        for i, f in enumerate(fragen):
            assert (entwurf(f, [("blatt", "93087")]) is not None) == ganz(f)
            if ganz(f):
                möglich += 1
                blatt += prüfe_blatt(p, i)
        for f in probe:
            if ganz(f):
                zusätze += 1
                assert familienblick([Blatt(p, 10, "zusatz", "ziel")], p)[3] is None
    assert (kurz, blatt) == (76_950, 30_720)
    assert (möglich, zusätze) == (160, 189)
    print("147 Ziele, 285 Zuordnungen, 142 Luzern, 143 Bern")
    print("18 Herkunfts- und Formproben, 1140 Hauptaufgaben auf Schreibblattzugang geprüft.")
    print(f"{kurz} Kombinationen von Kurzaufgabe, Tagesziel und Uhr")
    print(f"{blatt} Schreibblattfälle für {möglich} Hauptaufgaben. {zusätze} Zusatzfragen separat.")
    print("Nur Modellprüfung, keine Ausführung von Swift.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Bitte ohne -O starten.")
    if len(sys.argv) != 2:
        raise SystemExit("Pfad zum Produkt angeben.")
    main(Path(sys.argv[1]))
