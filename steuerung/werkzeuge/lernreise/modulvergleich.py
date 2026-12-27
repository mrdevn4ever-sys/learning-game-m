"""Offene Zweitlösungen gegen aktuelle Frage und Antwortoptionen prüfen.

Keine neue verdeckte Prüfung. Die früher abgegebenen Wahlen sind hier
einsehbar. Erklärungen und offene Arbeiten werden dabei nicht bewertet.
"""
from collections import Counter
from hashlib import sha256
from pathlib import Path

ORDNER = Path(__file__).resolve().parent
QUELLE = ORDNER.parents[2] / "produkt/Packages/Sources/TaskEngine"


def prüfen(karten, belege):
    if len(karten) != 294 or len(belege) != len(karten):
        raise ValueError("Unerwartete Zahl an Fragen oder Belegen")
    gesehen = set()
    gruppen = Counter()
    for zeile in belege:
        key, runde, reihenfolge, wahl, stand = zeile.split("|")
        if key in gesehen or key not in karten or runde not in ("1", "2"):
            raise ValueError("Unbekannte oder doppelte Zuordnung " + key)
        gesehen.add(key)
        gruppen[runde] += 1
        if sorted(reihenfolge) != list("123") or wahl not in ("A", "B", "C"):
            raise ValueError("Ungültige Darstellung " + key)
        text = karten[key]
        if sha256(text.encode()).hexdigest() != stand:
            raise ValueError("Frage oder Optionen verändert " + key)
        if reihenfolge["ABC".index(wahl)] != "1":
            raise ValueError("Abweichende Zweitlösung " + key)
    if gruppen != {"1": 274, "2": 20}:
        raise ValueError("Unerwartete Zuordnung der beiden Durchgänge")


def main():
    karten = {}
    for name in ("Praxis", "Welt", "SpracheZahl"):
        inhalt = (QUELLE / f"Modulfragen{name}.swift").read_text(encoding="utf-8")
        for zeile in inhalt.splitlines()[1:-1]:
            f = zeile.split("|")
            key = f"modul-v1-{f[1]}-{f[0]}"
            if len(f) != 9 or key in karten or len(set(f[3:6])) != 3:
                raise ValueError("Ungültige Quelle " + key)
            karten[key] = "|".join(f[2:6])
    belege = (ORDNER / "modulvergleich.txt").read_text(encoding="utf-8").splitlines()[1:]
    prüfen(karten, belege)
    k = next(iter(karten))
    a = belege[0].split("|")
    a[3] = "A" if a[3] == "B" else "B"
    for quelle, wahlen in [
        (karten, belege[:-1]),
        (karten, belege[1:] + belege[1:2]),
        (karten, ["|".join(a)] + belege[1:]),
        ({**karten, k: karten[k] + "?"}, belege),
    ]:
        try:
            prüfen(quelle, wahlen)
        except ValueError:
            continue
        raise ValueError("Verfälschung wurde übersehen")
    print("294 Auswahlfragen stimmen mit den offenen Zweitlösungen überein. Vier Gegenproben erkannt.")


if __name__ == "__main__":
    main()
