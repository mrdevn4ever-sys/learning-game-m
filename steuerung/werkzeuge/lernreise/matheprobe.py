"""Offene redaktionelle Rechenprobe für Lektionswahl. Keine Freigabe.

Je ID werden die Ziffern der beiden Aufgaben, die vollständige Sollwahl
und der Ergebnissatz der Folgeantwort geprüft. Das ist keine Bewertung
der gesamten Erklärung oder der fachlichen Eignung des Aufgabentextes.
"""
from pathlib import Path
import re
from statistics import median
import sys


def teile(a, b):
    q, r = divmod(a, b)
    if r:
        raise ValueError("Unerwarteter Rest")
    return q


def zahl(n):
    return format(n, ",").replace(",", "’")


def geld(rappen):
    return f"{rappen // 100} Franken {rappen % 100:02}"


def zeit(minuten):
    return f"Um {minuten // 60} Uhr {minuten % 60:02}"


def umfang(a, b):
    return 2 * (a + b)


def vorgaben():
    # Ziffern in Frage und Folgefrage, Sollwahl und erster Ergebnissatz.
    # Mengen in Worten sind Teil der hier unabhängig festgelegten Rechnung.
    return {
        'ma-1-differenz': ('8 3', '9', f'Auf Feld {8-3}', f'Auf der {9-4}'),
        'ma-1-enten': ('7 2', '8 3', f'{7-2} Vögel', f'{8-3} Boote'),
        'ma-1-ergänzen': ('9 6', '10 8', f'{9-6} Kreiden', f'{10-8} Plätze'),
        'ma-2-differenz': ('14 6', '17 9', f'{14-6} Becher', f'{17-9} Knöpfe'),
        'ma-2-doppelt': ('23', '16', f'{2*23} Karten', f'{2*16} Murmeln'),
        'ma-2-reihen': ('4 3', '3 5', f'{4*3} Birnen', f'{3*5} Bücher'),
        'ma-2-summe': ('28 7', '46 8', f'{28+7} Steine', f'{46+8} Bänder'),
        'ma-2-teilen': ('18 3', '20 4', f'{teile(18, 3)} Perlen', f'{teile(20, 4)} Karten'),
        'ma-3-differenz': ('246 98', '352 99', f'{246-98} Marken', f'{352-99} Marken'),
        'ma-3-ergänzen': ('367 500', '458 700', str(500-367), str(700-458)),
        'ma-3-geld': ('6 40', '8 75 10', geld(1000-640), geld(1000-875)),
        'ma-3-reihen': ('6 8', '7 6', f'{6*8} Stifte', f'{7*6} Bilder'),
        'ma-3-teilen': ('56 7', '48 6', f'{teile(56, 7)} Plättchen', f'{teile(48, 6)} Steine'),
        'ma-4-differenz': ('398 612', '597 841', str(612-398), str(841-597)),
        'ma-4-geld': ('3 80 2 45', '7 65 4 55', geld(380+245), geld(765+455)),
        'ma-4-reihen': ('9 24', '8 35', f'{9*24} Steine', str(8*35)),
        'ma-4-summe': ('975 68', '986 37', f'{zahl(975+68)} Karten', zahl(986+37)),
        'ma-4-teilen': ('324 6', '448 8', f'{teile(324, 6)} Bausteine', f'{teile(448, 8)} pro Schale'),
        'ma-5-anteil': ('36', '40', f'{teile(36*3, 4)} Felder', f'{teile(40*2, 5)} Marken'),
        'ma-5-fläche': ('8 5', '12 4', f'{8*5} cm²', f'{12*4} cm²'),
        'ma-5-geld': ('13 65 20', '50 36 80', geld(2000-1365), geld(5000-3680)),
        'ma-5-mittelwert': ('6 8 16', '4 7 9 12', f'{teile(6+8+16, 3)} Zapfen', f'{teile(4+7+9+12, 4)} Nüsse'),
        'ma-5-preise': ('6 15', '8 14', geld(teile(1500, 6)), geld(teile(1400, 8))),
        'ma-5-reihen': ('14 23', '16 32', f'{14*23} Äpfel', f'{16*32} Perlen'),
        'ma-5-teilen': ('756 9', '7 651', f'{teile(756, 9)} Seiten', f'{teile(651, 7)} Karten'),
        'ma-5-uhr': ('9 48 10 17', '13 35 48', f'{10*60+17-(9*60+48)} Minuten', zeit(13*60+35+48)),
        'ma-5-umfang': ('11 4', '18 12', f'{umfang(11, 4)} m', f'{umfang(18, 12)} cm'),
        'ma-6-anteil': ('1200', '900', f'{teile(1200*5, 8)} m', f'{900-teile(900*2, 3)} m'),
        'ma-6-ausgleich': ('28 17 32', '39 29 51', str(28+17-32), str(39+29-51)),
        'ma-6-fläche': ('25 36', '48 25', f'{25*36} m²', f'{zahl(48*25)} m²'),
        'ma-6-geld': ('100 28 45', '50 12 85', geld(10000-2845), geld(5000-1285)),
        'ma-6-mittelwert': ('48 51 50 55', '19 22 18 20 26', f'{teile(48+51+50+55, 4)} cm',
                            f'{teile(19+22+18+20+26, 5)} cm'),
        'ma-6-preise': ('4 18 6', '9 36 15', f'{teile(18*6, 4)} Franken', f'{teile(36*15, 9)} Franken'),
        'ma-6-reihen': ('19 42', '29 37', f'{19*42} Plätze', zahl(29*37)),
        'ma-6-teilen': ('1344 16', '24 1800', f'{teile(1344, 16)} Schrauben', f'{teile(1800, 24)} Karten'),
        'ma-6-uhr': ('2,4', '13 40 1,75', f'{teile(24*60, 10)} Minuten', zeit(13*60+40+teile(175*60, 100))),
        'ma-6-umfang': ('8 4 7 5', '6 6 9 4',
                        'Der Umfang' if umfang(8, 4) == umfang(7, 5) and 8*4 != 7*5 else None,
                        f'Die Fläche ist bei beiden {6*6} m². Die Ränder sind {umfang(6, 6)} m und {umfang(9, 4)} m lang'
                        if 6*6 == 9*4 else None),
        'mathematik-1-paare-zusatz': ('5 4', '3 4', 'Eine Maus' if 5-4 == 1 else None,
                                      f'Ein Fuss. Ich kann nur {min(3, 4)} Paare bilden' if 4-3 == 1 else None),
        'mathematik-1-zerlegen-zusatz': ('8 5', '6 2', f'{8-5} Nüsse', f'{6-2} Steine'),
        'mathematik-2-spiegel-zusatz': ('3', '2', f'{-(-3)} Kästchen nach rechts ab der Linie',
                                        f'Genau {-(-2)} Kästchen darunter'),
        'mathematik-2-zehner-zusatz': ('4 10 6', '72', f'{4*10+6} Karten',
                                      f'{72//10} Päckli und {72%10} einzelne Stäbe'),
        'mathematik-3-balken-zusatz': ('8 5', '9 4', f'{8-5} Kästchen', f'{9-4} Kästchen'),
        'mathematik-3-raster-zusatz': ('6', '4 2', f'{6-1} Schritte', f'{4+2+1} Punkte'),
        'mathematik-4-kombinieren-zusatz': ('3 4', '5 2', f'{3*4} Abdrücke', f'{5*2} Wimpel'),
        'mathematik-4-schaetzen-zusatz': ('198 304', '603 197 506', f'Etwa {round(198, -2)+round(304, -2)} Karten',
                                         f'{round(603, -2)} weniger {round(197, -2)} ergibt etwa {round(603, -2)-round(197, -2)}. Die genaue Rechnung gibt {603-197}'),
        'mathematik-5-streifen-zusatz': ('', '', {6: 'Sechs Achtel'}[teile(3*8, 4)],
                                         {8: 'Acht Zwölftel'}[teile(2*12, 3)]),
        'mathematik-6-daten-zusatz': ('4 20 6 3 7', '18 5 11 8 6', str(median([4, 20, 6, 3, 7])),
                                     str(median([18, 5, 11, 8, 6]))),
        'mathematik-6-plaene-zusatz': ('1 5000 7', '600', f'{teile(7*5000, 100)} m', f'{teile(600*100, 5000)} cm'),
    }


def ziffern(text):
    return ' '.join(re.findall(r'[0-9]+(?:,[0-9]+)?', text.replace('’', '')))


def passt(f, soll):
    a, b, wahl, folge = soll
    return (wahl and folge and ziffern(f[1]) == a and ziffern(f[6]) == b
            and f[2] == wahl and f[3] != wahl
            and (f[7] == folge + '.' or f[7].startswith(folge + '. ')))


def falsch(text):
    # Nur das Ergebnis verändern. Der übrige Erklärungstext bleibt erhalten.
    for alt, neu in [('Eine Maus', 'Zwei Mäuse'), ('Ein Fuss', 'Zwei Füsse'),
                     ('Der Umfang', 'Umfang und Fläche'), ('Sechs Achtel', 'Fünf Achtel'),
                     ('Acht Zwölftel', 'Sieben Zwölftel')]:
        if text.startswith(alt):
            return neu + text[len(alt):]
    if text.startswith("600 weniger 200 ergibt etwa "):
        return text.replace("ergibt etwa 400", "ergibt etwa 500", 1)
    return re.sub(r'[0-9]+(?:’[0-9]+)*', lambda m: zahl(int(m[0].replace('’', '')) + 1), text, count=1)


def pruefen(pfad):
    quelle = Path(pfad).read_text(encoding='utf-8')
    anfang = '    private static let inhalt = #"""\n'
    ende = '\n    """#'
    if quelle.count(anfang) != 1 or ende not in quelle.split(anfang)[1]:
        raise ValueError('Katalog nicht eindeutig')
    zeilen = quelle.split(anfang)[1].split(ende)[0].splitlines()
    soll = vorgaben()
    gesehen = set()
    gegenproben = 0
    for zeile in zeilen:
        f = zeile.removeprefix('    ').split('|')
        code = f[0]
        if not code.startswith(('ma-', 'mathematik-')):
            continue
        if (code not in soll or code in gesehen or len(f) != 8 or not all(f)
                or not passt(f, soll[code])):
            raise ValueError(f'Abweichende Rechenprobe {code}')
        gesehen.add(code)
        geaendert, vertauscht, folgefehler = f.copy(), f.copy(), f.copy()
        geaendert[2] = falsch(f[2])
        if geaendert[2] == f[3]:
            geaendert[2] = falsch(geaendert[2])
        vertauscht[2], vertauscht[3] = f[3], f[2]
        folgefehler[7] = falsch(f[7])
        for kopie in (geaendert, vertauscht, folgefehler):
            if passt(kopie, soll[code]):
                raise ValueError(f'Fehler blieb unerkannt {code}')
            gegenproben += 1
    if gesehen != set(soll) or len(soll) != 48 or gegenproben != 144:
        raise ValueError(f'Fehlende Rechenproben {sorted(set(soll) - gesehen)}')
    print(f'MATHEPROBE-V1 {len(gesehen)} {gegenproben}')


if __name__ == '__main__':
    pruefen(sys.argv[1])
