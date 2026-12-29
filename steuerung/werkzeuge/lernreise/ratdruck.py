"""Vergleich von Aufgaben, Hilfen und Navigation der sechs Klassenratshefte."""

from html.parser import HTMLParser
import json
from pathlib import Path
import sys


def prüfe(ok, grund):
    if not ok:
        raise ValueError(grund)


class Heft(HTMLParser):
    def __init__(self):
        super().__init__()
        self.offen = []
        self.ziele = set()
        self.intern = []
        self.extern = []

    def handle_starttag(self, tag, attrs):
        prüfe(tag in ("html head meta title style body header p h1 nav a strong "
                      "span small main article div h2 h3 section footer br").split(), tag)
        if tag not in ("br", "meta"):
            self.offen.append(tag)
        for name, wert in attrs:
            prüfe(name in "id class href lang charset name content aria-label tabindex".split(), name)
            if name == "id":
                prüfe(wert and wert not in self.ziele, wert)
                self.ziele.add(wert)
            if name == "href":
                if wert.startswith("#"):
                    self.intern.append(wert[1:])
                else:
                    self.extern.append(wert)

    def handle_endtag(self, tag):
        prüfe(self.offen and self.offen.pop() == tag, tag)


def stimmt(a, b, r, t, i, matrix):
    return (
        all(f"<h2>{r[2]}</h2>" in s for s in (a, b))
        and all(f"<p>{r[n]}</p>" in a for n in (3, 4, 6, 10, 14))
        and f"<span>□ A</span> {t[1]}</p>" in a
        and f"<span>□ B</span> {t[2]}</p>" in a
        and t[0] == f"rat-{r[0]}-{r[1]}" and t[3] in ("A", "B")
        and t[1:3] == ([r[11], r[12]] if t[3] == "A" else [r[12], r[11]])
        and f"Sachantwort · {t[3]}</h3><p><strong>{r[11]}</strong>" in b
        and all(r[n] not in a and f"<p>{r[n]}</p>" in b for n in (5, 7, 8, 9, 13, 15))
        and all(f'href="{matrix[n]["url"]}"' in b for n in (i, i + 7))
        and matrix[i]["thema"] in b
        and f'href="#blatt-{8+i}"' in a and f'href="#blatt-{1+i}"' in b
    )


def lauf(basis):
    pfad = basis / "docs/lehrplan"
    quelle = (basis / "produkt/Packages/Sources/TaskEngine/Klassenrat.swift").read_text(encoding="utf-8")
    raw = quelle.split('static let daten = #"""\n', 1)[1].split('\n    """#', 1)[0]
    fragen = [zeile.strip().split("|") for zeile in raw.splitlines()]
    daten = (pfad / "klassenrat-antworten.tsv").read_text(encoding="utf-8")
    vergleich = [zeile.split("\t") for zeile in daten.splitlines()[1:]]
    matrix = json.loads((pfad / "primarstufe/bne_matrix.json").read_text(encoding="utf-8"))["eintraege"]
    prüfe(len(fragen) == len(vergleich) == 42 and len(matrix) == 14, "Anzahl")
    störungen = intern = extern = seiten = 0
    for k in range(1, 7):
        html = (pfad / f"klassenrat-{k}.html").read_text(encoding="utf-8")
        h = Heft()
        h.feed(html)
        h.close()
        prüfe(not h.offen and "url(" not in html and "@import" not in html, k)
        prüfe(h.ziele == {"start"} | {f"blatt-{n}" for n in range(1, 15)}, k)
        prüfe(len(h.intern) == 48 and set(h.intern) == h.ziele, k)
        prüfe(h.extern == [matrix[n]["url"] for i in range(7) for n in (i, i+7)], k)
        intern += len(h.intern)
        extern += len(h.extern)
        blätter = [x.split("</article>", 1)[0] for x in html.split("<article ")[1:]]
        prüfe(len(blätter) == 14, k)
        seiten += len(blätter)
        for i in range(7):
            j = (k-1)*7 + i
            a, b = blätter[i], blätter[i+7]
            r, t = fragen[j], vergleich[j]
            prüfe(r[0] == str(k) and stimmt(a, b, r, t, i, matrix), r[2])
            for teil, spalten in [(0, (2, 3, 4, 6, 10, 11, 12, 14)), (1, (2, 5, 7, 8, 9, 11, 13, 15))]:
                for n in spalten:
                    paar = [a, b]
                    paar[teil] = paar[teil].replace(r[n], "")
                    prüfe(not stimmt(*paar, r, t, i, matrix), (r[2], teil, n))
                    störungen += 1
    prüfe((seiten, intern, extern, störungen) == (84, 288, 84, 672), "Gesamt")
    print("RATDRUCK-V1", seiten, intern, extern, störungen)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
