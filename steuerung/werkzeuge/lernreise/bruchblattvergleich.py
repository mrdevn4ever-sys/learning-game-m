"""Getrennte Referenz für die Bruchwerkstatt, ohne Import der App-Inhalte."""
from fractions import Fraction
from math import lcm
from pathlib import Path
import subprocess
import sys


def zeigen(wert):
    return str(wert).replace("-", "−")


def plan(a, m, op, b, n):
    links, rechts = Fraction(a, m), Fraction(b, n)
    paare = []

    def zahl(i):
        paare.append([zeigen(i), zeigen(i + 1)])

    def bruch(wert):
        z, d = wert.numerator, wert.denominator
        paare.append([zeigen(wert), zeigen(wert + 1), f"{zeigen(2 * z)}/{2 * d}"])

    if op in "+−?":
        unten = lcm(m, n)
        zahl(unten)
        x, y = int(links * unten), int(rechts * unten)
        if m != unten:
            zahl(x)
        if n != unten:
            zahl(y)
        if op == "?":
            z = "<" if links < rechts else ">" if links > rechts else "="
            paare.append([z, "=" if z != "=" else ">"])
            return z, paare
        wert = links + rechts if op == "+" else links - rechts
        zahl(int(wert * unten))
    else:
        if op == "÷":
            wert = links / rechts
            faktor = 1 / rechts
            bruch(faktor)
            b, n = faktor.numerator, faktor.denominator
        else:
            wert = links * rechts
        unten = m * n
        zahl(unten)
        zahl(a * b)
    if wert.denominator != unten:
        bruch(wert)
    return zeigen(wert), paare


def probe(exe):
    fragen = []
    anzahl = kuerzen = 0
    for m in range(1, 25):
        for n in range(1, 25):
            for op in "+−×÷?":
                for a, b in [(1, 1), ((m * 19 + n * 7) % 100 - 50, -((n * 23 + m * 11) % 99 + 1))]:
                    aufgabe = f"{zeigen(a)}/{m}{op}({zeigen(b)}/{n})"
                    wert, schritte = plan(a, m, op, b, n)
                    anzahl += len(schritte)
                    kuerzen += sum(len(x) == 3 for x in schritte)
                    fragen.append("\t".join((aufgabe, wert, ",".join("|".join(x) for x in schritte))))
    erwartet = [5760, anzahl, anzahl, 2 * anzahl, kuerzen]
    ergebnis = subprocess.run([str(Path(exe).resolve())], check=True, text=True,
                              input="\n".join(fragen) + "\n", stdout=subprocess.PIPE)
    if list(map(int, ergebnis.stdout.split())) != erwartet:
        raise ValueError((ergebnis.stdout, erwartet))
    print(f"{len(fragen)} Bruchrechnungen · {anzahl} passende, {anzahl} abweichende, "
          f"{2 * anzahl} leere oder unklare Eingaben · {kuerzen} noch zu kürzende Werte")


if __name__ == "__main__":
    probe(sys.argv[1])
