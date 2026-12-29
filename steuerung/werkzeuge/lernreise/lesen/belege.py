"""Ordnet die öffentlichen Lesetexte und Aussagen ihren datierten Karten zu."""
import hashlib
import itertools
import json
from pathlib import Path
import sys
from urllib.parse import urlsplit


def erwarte(wert, hinweis):
    if not wert:
        raise ValueError(hinweis)


def lade(pfad):
    return json.loads(pfad.read_text(encoding="utf-8"))


def stand(eintrag):
    daten = json.dumps(eintrag, sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    return hashlib.sha256(daten.encode()).hexdigest()


def quellen(produkt):
    wurzel = produkt / "inhalte/lernreise"
    src = produkt / "Packages/Sources/TaskEngine"
    register = {}
    urls = set()
    for band, (titel, zahl) in enumerate([
        ("Wissensinhalt", 24), ("Wissensband", 36), ("WissenDrei", 60)
    ], start=1):
        karten = lade(wurzel / f"wissen-v{band}.json")
        belege = lade(wurzel / f"wissen-quellen-v{band}.json")
        swift = (src / f"{titel}.swift").read_text(encoding="utf-8")
        eingebettet = json.loads(swift.split('"""')[1])
        erwarte(eingebettet == karten and len(karten) == len(belege) == zahl, titel)
        for eintrag in karten:
            k = eintrag["karte"] if band == 3 else eintrag
            code = k["id"]
            erwarte(code not in register and code in belege, code)
            q = belege[code]
            erwarte(stand(eintrag) == q["sha256"], code)
            erwarte(all(k[key] == v for key, v in q.items() if key != "sha256"), code)
            adresse = urlsplit(k["url"])
            erwarte(adresse.scheme == "https" and adresse.hostname and k["url"] not in urls, code)
            urls.add(k["url"])
            register[code] = ([code, str(band), k["stand"], k["titel"], k["quelle"], k["url"], k["beleg"]], q["sha256"])
    erwarte(len(register) == 120, "Quellenanzahl")
    return register


def kontrolliere(zeilen, proben, register):
    erwarte(len(zeilen) == len(proben) == len(register), "Umfang")
    tab = {zeile[0]: zeile for zeile in proben}
    erwarte(tab.keys() == register.keys(), "Kennungen")
    texte, gesehen = set(), set()
    for z in zeilen:
        erwarte(len(z) == 6, "Spalten")
        code, wort, *texte_der_karte = z
        erwarte(code not in gesehen and code in register, code)
        gesehen.add(code)
        kopf, fassung = register[code]
        erwarte(wort in kopf[6] and len(wort) >= 8, code)
        for text in texte_der_karte:
            erwarte(text == text.strip() and 15 <= len(text) <= 115 and text not in texte, code)
            erwarte("://" not in text and "@" not in text and text.endswith("."), code)
            texte.add(text)
        erwarte(tab[code] == kopf + z[1:] + [fassung], code)
    erwarte(len(texte) == 480, "Wortlaute")


def main(root, tabelle):
    produkt = root / "produkt"
    register = quellen(produkt)
    quelle = (produkt / "Packages/Sources/TaskEngine/Quellenaussagen.swift").read_text(encoding="utf-8")
    zeilen = [z.split("|") for z in quelle.split('"""')[1].strip().splitlines()]
    kopf, *proben = [z.split("\t") for z in tabelle.read_text(encoding="utf-8").splitlines()]
    erwarte(len(kopf) == 13 and kopf[8:11] == ["Belegt", "Widerspricht", "Offen"], "Spaltennamen")
    kontrolliere(zeilen, proben, register)

    def ablehnen(test, tabelle):
        try:
            kontrolliere(test, tabelle, register)
        except ValueError:
            return
        raise RuntimeError("Geänderte Zuordnung akzeptiert")

    vertauscht = verweise = 0
    for i, zeile in enumerate(zeilen):
        for tausch in itertools.permutations(zeile[2:5]):
            if list(tausch) == zeile[2:5]:
                continue
            probe = zeilen.copy()
            probe[i] = zeile[:2] + list(tausch) + zeile[5:]
            ablehnen(probe, proben)
            vertauscht += 1
        for index in (4, 5, 6, 7, 11, 12):
            probe = proben.copy()
            probe[i] = proben[i].copy()
            probe[i][index] = proben[(i + 1) % len(proben)][index]
            if probe[i][index] == proben[i][index]:
                probe[i][index] += "?"
            ablehnen(zeilen, probe)
            verweise += 1
    ablehnen(zeilen[:-1], proben)
    ablehnen(zeilen[1:] + zeilen[1:2], proben)
    ablehnen(zeilen, proben[:-1])
    ablehnen(zeilen, proben[1:] + proben[1:2])
    print("LESETEXT-V1", len(zeilen), len(zeilen)*3, vertauscht, verweise, 4)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(__file__).resolve().parents[4] / "docs/lehrplan/quellenfragen.tsv")
