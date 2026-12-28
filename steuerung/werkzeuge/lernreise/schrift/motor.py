"""Offene synthetische Schreibbewegungen für technische Entwicklungsproben.

Die beiden Handschriften sind frei entworfene Linien und kubische Bögen.
Alle Zeiten, Formen und Abweichungen sind gesetzte Modellannahmen. Es gibt
keine Messungen von Personen und keine Aussage über Erkennungsleistungen.

Eine Linie ist ein Zielpunkt (x, y). Bei einem Bogen stehen zwei Kontrollpunkte
vor dem Zielpunkt. Die erste Koordinate jedes Strichs ist der Aufsetzpunkt.
Die beiden Einträge je Zeichen stehen in der Reihenfolge Stil 0, Stil 1.
"""

from bisect import bisect_left
from math import cos, erf, hypot, log, pi, sin, sqrt
from random import Random


SYMBOLE = tuple('0123456789+−×=÷')

# Ein Strich pro Zeile, bei langen Bögen mehrere Zeilen. Nach unten wächst y.
_FORMEN = {
    '0': (
        (
            ((121, 31), (73, 13, 58, 95, 72, 144),
             (86, 195, 143, 168, 148, 104), (152, 57, 143, 32, 117, 29)),
        ),
        (
            ((88, 50), (114, 6, 156, 26, 145, 89),
             (138, 135, 116, 182, 88, 167), (63, 154, 68, 84, 91, 46)),
        ),
    ),
    '1': (
        (
            ((72, 66), (114, 29), (113, 171)),
        ),
        (
            ((114, 30), (109, 79, 104, 137, 105, 170)),
        ),
    ),
    '2': (
        (
            ((67, 64), (83, 9, 157, 15, 150, 65),
             (147, 94, 92, 136, 64, 166), (155, 166)),
        ),
        (
            ((75, 59), (100, 8, 167, 23, 142, 77),
             (125, 113, 64, 143, 65, 160), (67, 184, 109, 143, 85, 144),
             (74, 144, 76, 155, 98, 161), (117, 166, 137, 174, 152, 160)),
        ),
    ),
    '3': (
        (
            ((70, 51), (95, 13, 152, 24, 146, 59),
             (142, 83, 119, 94, 96, 96), (129, 90, 160, 104, 150, 139),
             (141, 176, 90, 187, 64, 149)),
        ),
        (
            ((74, 33), (151, 33), (96, 91),
             (159, 69, 167, 131, 130, 158), (105, 177, 77, 173, 65, 155)),
        ),
    ),
    '4': (
        (   # Offenes Dach, Querbalken vor dem senkrechten Strich.
            ((91, 31), (59, 120), (158, 119)),
            ((132, 53), (131, 172)),
        ),
        (   # Geschlossenes Dach, senkrechter Strich zuerst.
            ((139, 28), (132, 172)),
            ((139, 28), (58, 122), (161, 122)),
        ),
    ),
    '5': (
        (
            ((150, 33), (79, 33), (74, 92),
             (109, 68, 161, 86, 149, 135), (142, 172, 91, 188, 63, 151)),
        ),
        (
            ((93, 33), (75, 97), (132, 65, 160, 107, 135, 147),
             (119, 172, 84, 181, 61, 153)),
            ((90, 35), (115, 33, 138, 38, 156, 30)),
        ),
    ),
    '6': (
        (
            ((136, 29), (91, 47, 52, 112, 79, 153),
             (102, 188, 154, 164, 150, 122), (147, 88, 97, 76, 71, 118)),
        ),
        (
            ((146, 47), (139, 9, 83, 32, 70, 110),
             (56, 185, 136, 187, 147, 139), (159, 82, 89, 83, 71, 123)),
        ),
    ),
    '7': (
        (
            ((60, 34), (155, 33), (92, 172)),
        ),
        (
            ((72, 54), (72, 33), (154, 31), (126, 72, 98, 123, 93, 171)),
            ((83, 100), (141, 100)),
        ),
    ),
    '8': (
        (
            ((110, 94), (60, 71, 72, 27, 112, 29),
             (156, 31, 154, 71, 110, 94), (48, 126, 68, 170, 109, 170),
             (158, 170, 170, 126, 110, 94)),
        ),
        (
            ((114, 95), (156, 97, 159, 31, 119, 28),
             (77, 26, 69, 92, 114, 95)),
            ((112, 95), (62, 93, 49, 170, 102, 171),
             (156, 172, 169, 95, 112, 95)),
        ),
    ),
    '9': (
        (
            ((148, 68), (146, 14, 74, 15, 69, 70),
             (64, 122, 136, 122, 148, 68), (149, 122, 123, 163, 85, 173)),
        ),
        (
            ((144, 44), (105, 5, 56, 57, 77, 95),
             (105, 136, 161, 75, 144, 44)),
            ((150, 38), (124, 172)),
        ),
    ),
    '+': (
        (
            ((52, 101), (169, 101)),
            ((110, 42), (110, 158)),
        ),
        (
            ((119, 44), (105, 156)),
            ((54, 104), (91, 99, 139, 106, 167, 96)),
        ),
    ),
    '−': (
        (
            ((48, 102), (170, 99)),
        ),
        (
            ((167, 97), (137, 102, 88, 96, 53, 102)),
        ),
    ),
    '×': (
        (
            ((61, 49), (159, 151)),
            ((159, 49), (61, 150)),
        ),
        (
            ((58, 150), (160, 55)),
            ((71, 52), (96, 85, 121, 118, 146, 147)),
        ),
    ),
    '=': (
        (
            ((49, 75), (170, 75)),
            ((49, 124), (170, 124)),
        ),
        (
            ((52, 126), (99, 119, 137, 128, 164, 120)),
            ((57, 79), (167, 74)),
        ),
    ),
    '÷': (
        (
            ((48, 100), (172, 100)),
            ((109, 52), (111, 54)),
            ((109, 147), (111, 149)),
        ),
        (
            ((116, 53), (119, 51, 120, 57, 116, 56)),
            ((53, 103), (166, 97)),
            ((105, 144), (108, 142, 109, 149, 105, 147)),
        ),
    ),
}


def _abschnitte(strich):
    """An einer deutlichen Ecke beginnt ein neuer Impuls, ohne abzuheben."""
    punkte = [strich[0]]
    for ziel in strich[1:]:
        x, y = punkte[-1]
        if len(ziel) == 2:
            punkte.append(ziel)
            continue
        a, b, c, d, e, f = ziel
        for i in range(1, 41):
            t = i / 40
            u = 1 - t
            punkte.append((
                u**3*x + 3*u*u*t*a + 3*u*t*t*c + t**3*e,
                u**3*y + 3*u*u*t*b + 3*u*t*t*d + t**3*f,
            ))

    anfang = 0
    for i in range(1, len(punkte) - 1):
        x, y = punkte[i]
        ax, ay = x - punkte[i-1][0], y - punkte[i-1][1]
        bx, by = punkte[i+1][0] - x, punkte[i+1][1] - y
        if ax*bx + ay*by < 0.66 * hypot(ax, ay) * hypot(bx, by):
            yield punkte[anfang:i+1]
            anfang = i
    yield punkte[anfang:]


def _fortschritt(u, mitte, sigma):
    """Normierte Bogenlänge zum relativen Zeitpunkt u in [0, 1].

    Mit z = u + 0.16 und mu = log(mitte) ist die Geschwindigkeit proportional
    zu exp(-(log(z)-mu)**2 / (2*sigma**2)) / (z*sigma*sqrt(2*pi)).
    Die Differenz der Verteilungsfunktionen liefert den Weg. Die Normierung
    auf das Zeitfenster lässt jeden Impuls den genauen Endpunkt erreichen.
    """
    def integral(z):
        return erf(log(z / mitte) / (sqrt(2) * sigma))

    start = integral(0.16)
    return (integral(u + 0.16) - start) / (integral(1.16) - start)


def _bewegung(pfad, tempo, taktrate, zufall):
    """Zeit und Ort entlang eines Wegstücks mit ungleichmässiger Abtastung."""
    laengen = [0.0]
    for (x, y), (a, b) in zip(pfad, pfad[1:]):
        laengen.append(laengen[-1] + hypot(a - x, b - y))
    dauer = (0.066 + laengen[-1] / tempo) * zufall.uniform(0.92, 1.08)
    anzahl = max(5, round(dauer * taktrate))
    mitte = zufall.uniform(0.55, 0.66)
    sigma = zufall.uniform(0.33, 0.43)
    for i in range(anzahl + 1):
        u = i / anzahl if i in (0, anzahl) else (i + zufall.uniform(-0.14, 0.14)) / anzahl
        s = _fortschritt(u, mitte, sigma) * laengen[-1]
        j = max(1, min(len(pfad) - 1, bisect_left(laengen, s)))
        anteil = (s - laengen[j-1]) / (laengen[j] - laengen[j-1])
        x, y = pfad[j-1]
        a, b = pfad[j]
        yield x + anteil * (a - x), y + anteil * (b - y), u * dauer


def _luecke(spuren, variante):
    """Fehlende Messungen und bei genügend freien Strichen ein Abheben."""
    k = max(range(len(spuren)), key=lambda i: len(spuren[i]))
    spur = spuren[k]
    # In der Wegmitte fehlen je nach Variante unterschiedlich viele Punkte.
    wege = [0.0]
    for p, q in zip(spur, spur[1:]):
        wege.append(wege[-1] + hypot(q[0] - p[0], q[1] - p[1]))
    lage = (0.32, 0.61, 0.44, 0.56)[variante - 12]
    anteil = (0.025, 0.045, 0.022, 0.05)[variante - 12]
    beginn = max(3, min(len(spur) - 5, bisect_left(wege, lage * wege[-1])))
    ende = min(len(spur) - 3, max(beginn + 2, bisect_left(wege, (lage + anteil) * wege[-1])))
    if variante < 14 or len(spuren) == 3:
        del spur[beginn:ende]
    else:
        spuren[k:k+1] = [spur[:beginn], spur[ende:]]
        pause = 0.095 if variante == 14 else 0.175
        for rest in spuren[k+1:]:
            for punkt in rest:
                punkt[2] = round(punkt[2] + pause, 6)


def schreiben(zeichen: str, stil: int, geraet: str, variante: int) -> list[list[list[float]]]:
    """Liefert Striche aus [x, y, Sekunden] im Feld 220 mal 200.

    Der Nullpunkt liegt links oben. Die Uhr beginnt beim ersten Aufsetzen.
    Varianten 0 bis 11 variieren Tempo und Geometrie. Bei 12 bis 15 fehlen
    Abtastpunkte. Bei 14 und 15 kommen zwei Teilstriche mit einer Pause an
    die Stelle des längsten Strichs, sofern es vorher weniger als drei gab.
    """
    if zeichen not in SYMBOLE or geraet not in ('finger', 'stift'):
        raise ValueError('Unbekanntes Zeichen oder Gerät')
    if type(stil) is not int or stil not in (0, 1):
        raise ValueError('Der Stil muss 0 oder 1 sein')
    if type(variante) is not int or not 0 <= variante <= 15:
        raise ValueError('Die Variante muss zwischen 0 und 15 liegen')

    finger = geraet == 'finger'
    seed = ((SYMBOLE.index(zeichen) * 2 + stil) * 2 + int(finger)) * 16 + variante
    zufall = Random(seed + 417021)
    z = zufall.uniform
    tempo = (288 if finger else 365) * (0.87, 1, 1.16, 0.96)[variante // 4] * z(0.94, 1.06)
    taktrate = z(63, 83) if finger else z(97, 121)
    breite, hoehe = z(0.88, 1.10), z(0.87, 1.06)
    neigung, winkel = z(-0.095, 0.12), z(-0.065, 0.065)
    mx, my = 110 + z(-7, 7), 100 + z(-5, 5)
    streuung = z(1.3, 2.45) if finger else z(0.38, 0.94)
    spuren = []
    zeit = 0.0
    for strich in _FORMEN[zeichen][stil]:
        if spuren:
            zeit += z(0.072, 0.21) if finger else z(0.055, 0.16)
        spur = []
        phase_x, phase_y = z(0, 2*pi), z(0, 2*pi)
        dx = dy = 0.0
        for abschnitt in _abschnitte(strich):
            start = zeit
            for x, y, t in _bewegung(abschnitt, tempo, taktrate, zufall):
                if spur and t == 0:
                    continue
                zeit = start + t
                # Ein langsames Abschweifen und kurz korrelierte Abweichungen
                # bilden zwei unabhängig gesetzte Bewegungsskalen.
                dx = 0.76 * dx + z(-0.18, 0.18)
                dy = 0.76 * dy + z(-0.18, 0.18)
                a = (x - 110) * breite - neigung * (y - 100)
                b = (y - 100) * hoehe
                px = mx + cos(winkel)*a - sin(winkel)*b + streuung*(sin(13*zeit + phase_x) + dx)
                py = my + sin(winkel)*a + cos(winkel)*b + streuung*(cos(17*zeit + phase_y) + dy)
                spur.append([round(px, 4), round(py, 4), round(zeit, 6)])
        spuren.append(spur)
    if variante >= 12:
        _luecke(spuren, variante)
    return spuren
