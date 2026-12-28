"""Öffentliche künstliche Striche mit überlappenden Bewegungspulsen."""
from hashlib import sha256
from itertools import product
from math import erf, hypot, log, sin, cos, sqrt, ceil, isfinite
import json
from pathlib import Path

HIER = Path(__file__).resolve().parent
ZIFFERN = "0123456789"
OPERATOREN = "+−×=÷"
FOLGEN = ("15", "51", "01", "304", "8+7=15", "1+5=0")
GEGEN = ("gross_m", "gross_w", "gross_e", "doppelpfeil", "drei_senkrechte",
         "drei_waagerechte", "rechteckwelle", "stern")
STILE = ("geneigt", "gerade")
GERAETE = {"stift": (120, 0.18, 0.125), "finger": (60, 0.90, 0.5)}
GROESSEN = (48, 92, 160)
TEMPI = {"ruhig": 1.30, "rasch": 0.77}
TAKTE = ("durchgehend", "aussetzer")
PROFIL = tuple(product(STILE, GERAETE, GROESSEN, TEMPI, TAKTE))


def eindeutig(pairs):
    d = dict(pairs)
    if len(d) != len(pairs):
        raise ValueError("Doppelte Bezeichnung")
    return d


def laden(stil):
    if stil not in (*STILE, "gegen"):
        raise ValueError("Unbekannte Formengruppe")
    daten = json.loads((HIER / (stil + ".json")).read_bytes(), object_pairs_hook=eindeutig)
    erwartet = GEGEN if stil == "gegen" else tuple(ZIFFERN + OPERATOREN)
    if tuple(daten) != erwartet:
        raise ValueError(stil)
    for name, form in daten.items():
        if not 1 <= len(form) <= 3:
            raise ValueError(name)
        for spur in form:
            if not 1 <= len(spur) <= 28 or (len(spur) == 1 and name != "÷"):
                raise ValueError(name)
            if any(len(p) != 2 or any(type(x) is not int or not 0 <= x <= 100 for x in p) for p in spur):
                raise ValueError(name)
            if any(a == b for a, b in zip(spur, spur[1:])):
                raise ValueError(name)
    return daten


def fortschritt(zeit, dauer):
    # Integral eines logarithmisch normalverteilten Pulses. Mit dem
    # Endwert normieren, damit das Ende des letzten Strichs erreicht wird.
    if zeit <= 0:
        return 0.0
    if zeit >= dauer:
        return 1.0
    breite = 0.38 * sqrt(2.0)
    return (1 + erf(log(zeit / (0.44 * dauer)) / breite)) / (1 + erf(log(1 / 0.44) / breite))


def bewegung(spur, tempo):
    # Jede relative Teilbewegung hat eine eigene Dauer. Der folgende
    # Puls setzt vor dem Ende des vorigen ein. Keine Interpolation
    # entlang einer vorgegebenen gemeinsamen Bahn.
    start = 0.0
    pulse = []
    for a, b in zip(spur, spur[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        dauer = tempo * (0.052 + 0.036 * sqrt(hypot(dx, dy)))
        pulse.append((start, dauer, dx, dy))
        start += 0.54 * dauer
    ende = pulse[-1][0] + pulse[-1][1] if pulse else 0.0

    def position(t):
        x, y = spur[0]
        for von, dauer, dx, dy in pulse:
            if t <= von:
                break
            f = fortschritt(t - von, dauer)
            x += f * dx
            y += f * dy
        return x, y

    return ende, position


def messen(form, profil):
    stil, geraet, groesse, tempo, takt = profil
    hz, amplitude, raster = GERAETE[geraet]
    out = []
    for nummer, spur in enumerate(form):
        dauer, position = bewegung(spur, TEMPI[tempo])
        n = ceil(dauer * hz)
        messung = []
        phase = nummer * 1.31 + (0.8 if stil == "geneigt" else 0.25)
        for i in range(n + 1):
            if takt == "aussetzer" and 0 < i < n and i % 13 in (5, 6):
                continue
            t = dauer if i == n else i / hz
            x, y = position(t)
            u = 17 + x * groesse / 100 + amplitude * sin(38 * t + phase)
            v = 21 + y * groesse / 100 + amplitude * cos(43 * t + phase)
            messung.append([round(u / raster) * raster, round(v / raster) * raster, round(t, 7)])
        if any(not all(map(isfinite, p)) for p in messung) or any(
                b[2] <= a[2] for a, b in zip(messung, messung[1:])):
            raise ValueError("Zeit oder Messung")
        out.append(messung)
    if sum(map(len, out)) > 2048:
        raise ValueError("Zu viele Messpunkte")
    return out


def kennung(profil):
    return "/".join(map(str, profil))


def folge(text, felder):
    return [felder[z] for z in text]


def satz(profil, vorlage, gegen):
    felder = {z: messen(form, profil) for z, form in vorlage.items()}
    for z in ZIFFERN:
        yield "ziffer", z, z, True, [felder[z]]
    for z in ZIFFERN + OPERATOREN:
        yield "gemischt", z, z, False, [felder[z]]
    for z in OPERATOREN:
        yield "gesperrt", z, "_", True, [felder[z]]
    for name in GEGEN:
        yield "gegen", name, "_", False, [messen(gegen[name], profil)]
    for text in FOLGEN:
        yield "folge", text, text, text.isascii() and text.isdigit(), folge(text, felder)
    yield "leer", "feld", "_", True, [[]]
    yield "luecke", "mitte", "_", True, [felder["1"], [], felder["5"]]
    yield "luecke", "ende", "_", False, [felder["3"], []]
    for z in "25":
        spiegel = [[[100 - x, y] for x, y in spur] for spur in vorlage[z]]
        yield "spiegel", z, z, True, [messen(spiegel, profil)]
    # Der Aufgabenbezug existiert ausschliesslich hier. Der Adapter erhält
    # bei zwei unterschiedlichen Kontrollrechnungen dieselben Striche.
    for kontext in ("3x5", "3x17"):
        yield "kontext", kontext, "15", True, folge("15", felder)


def kodieren(daten):
    return json.dumps(daten, sort_keys=True, ensure_ascii=False, allow_nan=False, separators=(",", ":"))


def schreiben(datei):
    vorlagen = {stil: laden(stil) for stil in STILE}
    gegen = laden("gegen")
    pruefung = []
    digest = sha256()
    with datei.open("wb") as f:
        for profil in PROFIL:
            for gruppe, name, soll, ziffern, felder in satz(profil, vorlagen[profil[0]], gegen):
                zeile = (kodieren(dict(ziffern=ziffern, felder=felder)) + "\n").encode()
                digest.update(zeile)
                f.write(zeile)
                pruefung.append((kennung(profil), gruppe, name, soll))
    return pruefung, digest.hexdigest()
