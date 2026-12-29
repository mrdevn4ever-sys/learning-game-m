"""Lies eine Swift-Journalhülle und bestimme die Aufrufe der Kontrollfragen.

Die Prüfsumme gilt für die gespeicherten Inhaltsbytes. Das fachliche Abspielen
der Aktionen und die Prüfung ihrer zulässigen Reihenfolge bleiben bei Swift.
"""

import base64
import binascii
import hashlib
import json
import math


_PROFILE = ("original", "hase", "vogel")
_FRAGEN = ("zurFrage", "zurFrageV2", "zurFrageV3")


def _objekt(paare):
    ergebnis = {}
    for name, wert in paare:
        if name in ergebnis:
            raise ValueError("Doppelter JSON-Schlüssel im Journal")
        ergebnis[name] = wert
    return ergebnis


def _gültige_werte(wert):
    # json.loads akzeptiert unter anderem NaN und einzelne UTF-16-Surrogate.
    if isinstance(wert, str):
        wert.encode("utf-8")
    elif isinstance(wert, float) and not math.isfinite(wert):
        raise ValueError("Ungültige Zahl im Journal")
    elif isinstance(wert, dict):
        for name, inhalt in wert.items():
            name.encode("utf-8")
            _gültige_werte(inhalt)
    elif isinstance(wert, list):
        for inhalt in wert:
            _gültige_werte(inhalt)


def _lesen(roh):
    try:
        objekt = json.loads(roh.decode("utf-8"), object_pairs_hook=_objekt)
        _gültige_werte(objekt)
        return objekt
    except (UnicodeError, json.JSONDecodeError, RecursionError) as fehler:
        raise ValueError("Ungültiges Journal-JSON") from fehler


def _felder(objekt, felder, ort):
    if type(objekt) is not dict or objekt.keys() != felder:
        raise ValueError(f"Falsche Felder in {ort}")


def _fall(objekt, ort):
    if type(objekt) is not dict or len(objekt) != 1:
        raise ValueError(f"Ein einzelner Fall fehlt in {ort}")
    name, inhalt = next(iter(objekt.items()))
    if type(name) is not str or not name.strip() or type(inhalt) is not dict:
        raise ValueError(f"Ungültiger Fall in {ort}")
    return name, inhalt


def fassungen(schritte: list[dict]) -> list[str]:
    """Gib die tatsächlich gespeicherten Frageaufrufe in Journalreihenfolge zurück."""
    if type(schritte) is not list:
        raise ValueError("Schrittliste fehlt")
    namen = []
    for nummer, schritt in enumerate(schritte, 1):
        ort = f"Schritt {nummer}"
        if type(schritt) is not dict or schritt.keys() not in (
            {"zeit", "aktion"}, {"zeit", "aktion", "karte"}
        ):
            raise ValueError(f"Falsche Felder in {ort}")
        zeit = schritt["zeit"]
        if type(zeit) is not int or not 0 <= zeit <= 253402300799:
            raise ValueError(f"Ungültige Zeit in {ort}")
        if schritt.get("karte") is not None and type(schritt["karte"]) is not str:
            raise ValueError(f"Ungültige Karte in {ort}")
        aktion, werte = _fall(schritt["aktion"], ort)
        if aktion != "stationV1":
            if aktion.startswith("stationV"):
                raise ValueError(f"Unbekannte Stationsversion in {ort}")
            continue
        _felder(werte, {"_0", "_1"}, ort)
        kennung = werte["_0"]
        _felder(kennung, {"kanton", "code", "nummer"}, ort)
        code, versuch = kennung["code"], kennung["nummer"]
        if (kennung["kanton"] not in ("Luzern", "Bern")
                or type(code) is not str or not code.strip() or len(code.encode("utf-8")) > 64
                or type(versuch) is not int or not 1 <= versuch < 2**63):
            raise ValueError(f"Ungültige Stationskennung in {ort}")
        ereignis, nutzlast = _fall(werte["_1"], ort)
        if ereignis.startswith("zurFrage"):
            if ereignis not in _FRAGEN or nutzlast:
                raise ValueError(f"Unbekannte oder fehlerhafte Fragefassung in {ort}")
            namen.append(ereignis)
    return namen


def prüfen(roh: bytes, profil: str) -> list[dict]:
    """Prüfe die gespeicherte Hülle. Fehler liefern ValueError statt Teildaten."""
    if type(roh) is not bytes or profil not in _PROFILE:
        raise ValueError("Journalbytes oder Profil ungültig")
    hülle = _lesen(roh)
    _felder(hülle, {"daten", "summe"}, "Journalhülle")
    if type(hülle["daten"]) is not str or type(hülle["summe"]) is not str:
        raise ValueError("Journalhülle erfordert Base64-Text")
    try:
        daten = base64.b64decode(hülle["daten"], validate=True)
    except (binascii.Error, ValueError) as fehler:
        raise ValueError("Ungültige Base64-Daten") from fehler
    if base64.b64encode(daten).decode("ascii") != hülle["daten"]:
        raise ValueError("Ungültige Base64-Füllzeichen")
    if base64.b64encode(hashlib.sha256(daten).digest()).decode("ascii") != hülle["summe"]:
        raise ValueError("Prüfsumme stimmt nicht")
    inhalt = _lesen(daten)
    _felder(inhalt, {"profil", "version", "schritte"}, "Journalinhalt")
    if inhalt["profil"] != profil or inhalt["version"] != "lernreise-v1":
        raise ValueError("Profil oder Journalversion stimmt nicht")
    if not inhalt["schritte"]:
        # Reisespeicher.kodieren schreibt bei leerem Verlauf keine Datei.
        raise ValueError("Leerer Verlauf in gespeicherter Lernreise")
    fassungen(inhalt["schritte"])
    return inhalt["schritte"]
