"""Die sechs lesbaren Hefte unabhängig vom Erzeugen gegen beide Kataloge prüfen."""
from pathlib import Path
import re
import sys


FÄCHER = ("mathematik", "deutsch", "englisch", "franzoesisch", "nmg", "informatik",
          "bne", "musik", "gestalten", "technik", "sport")
ANZAHL = (55, 56, 68, 67, 72, 72)


def katalog(pfad, breite):
    s = pfad.read_text(encoding="utf-8")
    anfang = '    private static let inhalt = #"""\n'
    if s.count(anfang) != 1:
        raise ValueError(pfad)
    text, ende, _ = s.split(anfang)[1].partition('\n    """#')
    if not ende:
        raise ValueError(pfad)
    for zeile in text.splitlines():
        f = zeile.removeprefix("    ").split("|")
        if len(f) != breite or not all(f):
            raise ValueError(f[0])
        if breite == 13:
            if f[1] not in ("0", "1"):
                raise ValueError(f[0])
            ja, nein = "Stimmt.", "Stimmt nicht."
            yield f[0], (f[2], ja if f[1] == "1" else nein, nein if f[1] == "1" else ja, *f[3:7])
        else:
            yield f[0], tuple(f[1:])


def reihe(kennung):
    fach = kennung.split("-")[0]
    return FÄCHER.index("mathematik" if fach == "ma" else fach), kennung


def passt(teil, wert, klasse, nummer, aussage):
    frage, richtig, falsch, tipp, grund, nachfrage, beispiel = wert
    art = "Stimmt das?" if aussage else "Welche Idee passt?"
    if teil[0] != f"{nummer} · {art}" or teil[1] != frage:
        return False
    möglich = [f"- **A**  {richtig}\n- **B**  {falsch}", f"- **A**  {falsch}\n- **B**  {richtig}"]
    if teil[2] not in möglich:
        return False
    buchstabe = "AB"[möglich.index(teil[2])]
    return teil[3:16] == [
        "<details>\n<summary>Tipp</summary>", tipp, "</details>",
        "<details>\n<summary>Auflösung und Begründung</summary>",
        f"**{buchstabe}**  {richtig}", grund, "</details>", "**Jetzt du**", nachfrage,
        "<details>\n<summary>Mit einem Beispiel vergleichen</summary>", beispiel, "</details>",
        f"[Zur Fächerwahl](#faecher) · **Heft {klasse} Frage {nummer}**",
    ]


def prüfen(app, hefte):
    pfad = app / "produkt/Packages/Sources/TaskEngine"
    wahl = list(katalog(pfad / "Lektionswahl.swift", 8))
    aussagen = list(katalog(pfad / "Lektionsheft.swift", 13))
    alle = dict(wahl + aussagen)
    if (len(wahl), len(aussagen), len(alle)) != (340, 50, 390):
        raise ValueError("Katalogumfang")
    # Die Formulierungen auch im engen Eingabefeld beider Einstiege prüfen.
    # NFC-Text aus dem Katalog. Die endgültige Suche prüft Swift selbst.
    for kennung, (frage, *_) in alle.items():
        if len(frage) > 160 or len(frage.encode("utf-8")) > 600:
            raise ValueError(f"Frage zu lang für Fragehilfe und Hausblatt {kennung}")
    typen = set(dict(aussagen))
    geprüft = set()
    gegenproben = 0
    for klasse, anzahl in enumerate(ANZAHL, 1):
        text = (hefte / f"fragen-klasse-{klasse}.md").read_text(encoding="utf-8")
        abschnitte = re.split(r"^### ", text, flags=re.MULTILINE)[1:]
        ids = sorted((i for i in alle if int(i.split("-")[1]) == klasse), key=reihe)
        if (len(ids) != anzahl or len(abschnitte) != anzahl
                or text.count("<details>") != 3*anzahl or text.count("</details>") != 3*anzahl):
            raise ValueError(klasse)
        for nr, (kennung, block) in enumerate(zip(ids, abschnitte, strict=True), 1):
            teil = block.split("\n\n")
            vorgabe = (alle[kennung], klasse, nr, kennung in typen)
            if not passt(teil, *vorgabe):
                raise ValueError((klasse, nr, kennung))
            geprüft.add(kennung)
            for feld in (0, 1, 2, 4, 7, 8, 11, 13, 15):
                kopie = teil.copy()
                kopie[feld] += "?"
                if passt(kopie, *vorgabe):
                    raise ValueError((kennung, feld))
                gegenproben += 1
    if geprüft != set(alle) or gegenproben != 3510:
        raise ValueError("Unvollständiger Abgleich")
    print(f"HEFTPROBE-V1 {len(ANZAHL)} {len(geprüft)} {gegenproben}")


if __name__ == "__main__":
    prüfen(Path(sys.argv[1]), Path(sys.argv[2]))
