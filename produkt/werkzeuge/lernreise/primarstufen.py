"""Der Weg vom amtlichen Aufbau zur App. Keine Aussage über Leistungen von Kindern."""
import argparse
import hashlib
from pathlib import Path
from collections import Counter, defaultdict
from functools import lru_cache
import json
import re
import string

from heimregister import bauen, ZIEL
from lernziele import MATRIX, ROOT, lesen, eindeutig, fordere

ORDNER = MATRIX / "primarstufe"
ZIEL_SWIFT = ROOT / "produkt/Packages/Sources/TaskEngine/Primarstufenregister.swift"
OHNE = "fachlich_nicht_vorgesehen"
OFFEN = "quelle_fehlt"
PROFILE = ("LU", "BE")
BEREICHE = {"MI.1", "MI.2"} | {"NMG." + str(i) for i in range(1, 13)}
# Kompetenzcodes, Stränge, eindeutige Stufen, Zuordnungen in Z1 und Z2.
SOLL = {
    "MA": (26, 26, 181, 87, 115), "D": (28, 28, 148, 79, 86),
    "MI": (7, 7, 41, 13, 30), "BG": (12, 29, 78, 38, 49),
    "TTG": (16, 28, 64, 32, 37), "BS": (15, 38, 166, 94, 97),
    "MU": (17, 22, 128, 66, 71),
}


@lru_cache(maxsize=1)
def blätter():
    return lesen("primarstufe/quellenblaetter")


def quelle(z):
    k = z["kanton"]
    fordere(k in PROFILE and z["url"].startswith("https://" + k.lower() + ".lehrplan.ch/")
            and z["ausgabe"] == ("2016-02-29" if k == "LU" else
                                  "2022-08-01" if z.get("code", "").startswith("FS") else "2016-06-23")
            and z["thema"].strip() and "ß" not in z["thema"], "Ausgabe, Thema oder Kanton")
    if "ids" not in z:
        s = z["seiten"]
        fordere(s and len(set(s)) == len(s) and all(type(i) is int and i > 0 for i in s)
                and set(s) <= set(blätter().get(z["url"], [])), "Blattangaben")
    else:
        fordere(z["url"].endswith("/index.php?code=e%7C200%7C4"), "BNE-Quelle")


def laden(name):
    daten = lesen("primarstufe/" + name)
    fordere(daten["sprache"] == "de-CH" and daten["abruf"] == "2026-12-27", "Quellenstand")
    for zeile in daten["eintraege"]:
        quelle(zeile)
    return daten["eintraege"]


def buchstaben(z):
    erste, zweite = z["stufen1"], z["stufen2"]
    folge = sorted(set(erste + zweite))
    fordere(folge and folge == list(string.ascii_lowercase[:len(folge)]) and erste == folge[:len(erste)]
            and zweite == folge[len(folge)-len(zweite):], "Reihenfolge " + z["code"])
    for feld, erlaubt in (("grund1", erste), ("grund2", zweite), ("orientierung", zweite)):
        fordere(z[feld] in [OHNE, OFFEN, *erlaubt], feld + " " + z["code"])
    fordere(not z.get("strang") or re.fullmatch("[1-9]", z["strang"]), "Strang")
    return folge


def stufencode(z, buchstabe):
    return z["code"] + "." + z.get("strang", "") + buchstabe


def kontrolliere(zeilen, ort, soll):
    gruppen = defaultdict(list)
    index, codes = {}, set()
    for z in zeilen:
        code = z["code"]
        fordere(z["kanton"] == ort and re.fullmatch(r"(?:[A-Z]+|FS[12][EF])\.[1-9]\d*\.(?:[A-Z]\.)?[1-9]\d*", code),
                "Aufbau " + code)
        for b in buchstaben(z):
            key = stufencode(z, b)
            fordere(key not in index, "Doppelte Stufe " + key)
            index[key] = z
        gruppen[code.split(".")[0]].append(z)
        codes.add(code)
    fordere(set(gruppen) == set(soll), "Fachauswahl " + ort)
    for fach, gruppe in gruppen.items():
        masse = (len({x["code"] for x in gruppe}), len(gruppe), sum(len(buchstaben(x)) for x in gruppe),
                 sum(len(x["stufen1"]) for x in gruppe), sum(len(x["stufen2"]) for x in gruppe))
        fordere(masse == soll[fach], f"{ort} {fach} {masse}")
    return index, codes


def verweise(daten, ort, index, codes):
    # Offene, gröbere und thematische Anbindungen führen nie zu einem Stufentreffer.
    funde = defaultdict(list)
    klassen = {}
    fächer = {"ma": {"MA"}, "mathematik": {"MA"}, "atelier": {"MA"}, "nmg": {"NMG"},
              "deutsch": {"D"}, "englisch": {"FS1E" if ort == "LU" else "FS2E"},
              "franzoesisch": {"FS2F" if ort == "LU" else "FS1F"}, "technik": {"TTG"},
              "sport": {"BS"}, "gestalten": {"BG"}, "musik": {"MU"}, "informatik": {"MI"},
              "bne": {"MI", "NMG"}}
    for id_, z in daten.items():
        if ort not in z:
            continue
        klasse = int(id_.split("-")[1])
        fordere(1 <= klasse <= 6, "Klasse " + id_)
        klassen[id_] = klasse
        code = z[ort]["code"]
        if code is None:
            fordere(id_.startswith("bne-"), "Bezug fehlt " + id_)
            funde["thematisch"].append(id_)
            continue
        teile = code.split(" · ")
        fordere(len(teile) == len(set(teile)), "Doppelter Verweis " + id_)
        for teil in teile:
            if teil == "MA.3.A.3.h" and id_ == "atelier-6-0":
                funde["vorgriff"].append(id_)
                continue
            fordere(teil in index or teil in codes or teil in BEREICHE, f"Unbekannter Verweis {ort} {id_} {teil}")
            fordere(teil.split(".")[0] in fächer.get(id_.split("-")[0], set()), "Fachbezug " + id_)
            if teil in index:
                zyklus = "stufen1" if klasse <= 2 else "stufen2"
                fordere(teil[-1] in index[teil][zyklus], "Falscher Zyklus " + id_)
            funde[teil].append(id_)
    fordere(len(klassen) == 402 and funde["vorgriff"] == ["atelier-6-0"], "Katalog oder Vorgriff")
    return {key: sorted(ids) for key, ids in sorted(funde.items())}, klassen


def bne_und_medien(ort, klassen, index, bne, medien):
    ids = [i for z in bne for i in z["ids"]]
    bne_ids = {i for i in klassen if i.startswith("bne-")}
    fordere(len(bne) == len({z["thema"] for z in bne}) == 7 and all(z["grenze"] for z in bne)
            and sorted(z.get("geschichte", "") for z in bne if not z["ids"]) == ["rollen", "welt"]
            and len(ids) == len(set(ids)) == 40
            and set(ids) == bne_ids - {"bne-1-teilen-v1", "bne-4-wege-v1"}, "BNE " + ort)
    fordere(len(medien) == len({z["thema"] for z in medien}) == 10
            and sum(len(z["verweise"]) for z in medien) == 41, "Anwendungen " + ort)
    for z in medien:
        übergang = {"RZG.4.2.b", "RZG.4.3.b", "TTG.3.B.4.c", "WAH.1.1.b", "D.4.B.1.h"}
        fordere(z["zyklen"] in ([1], [2], [1, 2], [2, 3], [1, 2, 3])
                and z["bereich"] and z["verweise"] and len(z["verweise"]) == len(set(z["verweise"]))
                and all(v in index or (3 in z["zyklen"] and v in übergang) for v in z["verweise"]),
                "Anwendung " + z["thema"])

def sollwerte(ort):
    sprachen = ("FS1E", "FS2F") if ort == "LU" else ("FS1F", "FS2E")
    return {**SOLL, "NMG": (56, 58, 351, 146, 234),
            **{s: (31, 31, 62, 0, 62) for s in sprachen}}


def teilhandlungen(vorschläge, ort, klassen, index, daten):
    paare, auswahl = set(), defaultdict(list)
    for v in vorschläge:
        id_, stufe = v["id"], v["stufe"]
        fordere(v["kanton"] == ort and id_ in klassen and stufe in index
                and (id_, stufe) not in paare, "Fremde oder doppelte Teilhandlung " + id_)
        aufbau = index[stufe]
        vorher = daten[id_][ort]["code"]
        fordere(v["vorher"] == vorher and any(stufe.startswith(t + ".") for t in vorher.split(" · ")),
                "Geänderter Bezug " + id_)
        zyklus = "stufen1" if klassen[id_] <= 2 else "stufen2"
        fordere(stufe[-1] in aufbau[zyklus] and v["taetigkeit"].strip() and v["grenze"].strip()
                and v["taetigkeit"] != v["grenze"], "Zyklus oder Grenze " + id_)
        paare.add((id_, stufe))
        auswahl[stufe].append({key: v[key] for key in ("id", "taetigkeit", "grenze")})
    fordere(len(paare) == 187 and len(auswahl) == (113 if ort == "LU" else 115),
            "Teilhandlungen " + ort)
    return auswahl


def material():
    quelle = lesen("primarstufe/teilhandlungen")
    fordere(quelle["fachlichFreigegeben"] is False and quelle["abgleich"] == "redaktionell"
            and len(quelle["sha256"]) == 15 and len(quelle["beispiele"]) == 374, "Prüfstatus")
    for datei, soll in quelle["sha256"].items():
        fordere(Path(datei).name == datei and datei.endswith(".swift")
                and hashlib.sha256((ZIEL_SWIFT.parent / datei).read_bytes()).hexdigest() == soll,
                "Teilhandlungen mit dem geänderten Material vergleichen: " + datei)
    return quelle["beispiele"]


def profil(ort, zeilen, daten, bne, medien, beispiele):
    index, codes = kontrolliere(zeilen, ort, sollwerte(ort))
    funde, klassen = verweise(daten, ort, index, codes)
    bne_und_medien(ort, klassen, index, bne, medien)
    # Stränge bleiben eigene Datensätze. Die App baut ihre Auswahl ausschliesslich
    # aus dem eingebetteten Register auf, ohne persönliche Lernereignisse.
    return dict(zeilen=zeilen, bne=bne, anwendungen=medien, funde=funde,
                beispiele=teilhandlungen(beispiele, ort, klassen, index, daten))


def bericht(profile):
    zeilen = ["# Verweise vom Lehrplan zu Chnobel", "",
              "Luzern und deutschsprachiges Bern · Abruf 27. Dezember 2026 · Unterrichtssprache Deutsch", "",
              "Eine verknüpfte Stufe bezeichnet einen Teilbezug in mindestens einer der 402 registrierten "
              "Tätigkeiten des jeweiligen Profils. Weder die Breite des Unterrichts noch der Lernerfolg "
              "eines Kindes lassen sich daraus ableiten. Jede Stufe zählt pro Profil einmal, auch im "
              "Übergang zwischen den Zyklen. Zyklus 1 umfasst auch den Kindergarten.", "",
              "Die Spalte «Ergänzt» zählt ausschliesslich weitere Stufen, für die sich aus den Lernseiten "
              "oder Spielkarten ein engerer Teilbezug ergibt. Die [374 Zuordnungen](teilhandlungen.json) "
              "enthalten jeweils den Ausgangscode, eine konkrete Handlung und deren Grenzen. "
              "Sie sind redaktionelle Vorschläge ohne externe Fachfreigabe. Mehrere Verweise auf dieselbe "
              "Stufe vergrössern die Summe nicht. Auch ein präziser Auftrag zum Sprechen oder Bewegen "
              "belegt keine tatsächliche Ausführung.", "",
              "Die Spalte «Nur Code» zählt Kompetenzen mit einem allgemeinen Verweis und ohne "
              "genaueren Stufenverweis. «Offen» zählt Stufen ohne Verweis oder Vorschlag. Dazu können "
              "bereits verwandte Angebote vorliegen.", ""]
    for k, p in profile.items():
        zeilen += ["## " + ("Luzern" if k == "LU" else "Bern"), "",
                   "| Fach | Codes | Aufbauten | Stufen | Register | Ergänzt | Offen | Nur Code |",
                   "|---|---:|---:|---:|---:|---:|---:|---:|"]
        summen = Counter()
        for fach in sollwerte(k):
            gruppe = [z for z in p["zeilen"] if z["code"].split(".")[0] == fach]
            codes = {z["code"] for z in gruppe}
            aufbau = {stufencode(z, b): z["code"] for z in gruppe for b in buchstaben(z)}
            exakt = set(aufbau) & p["funde"].keys()
            zusätzlich = (set(aufbau) & p["beispiele"].keys()) - exakt
            nur = (codes & p["funde"].keys()) - {aufbau[e] for e in exakt | zusätzlich}
            zahlen = [len(codes), len(gruppe), len(aufbau), len(exakt), len(zusätzlich),
                      len(aufbau)-len(exakt)-len(zusätzlich), len(nur)]
            summen.update(dict(enumerate(zahlen)))
            zeilen.append("| " + fach + " | " + " | ".join(map(str, zahlen)) + " |")
        zeilen += ["| Gesamt | " + " | ".join(str(summen[i]) for i in range(7)) + " |", ""]
    zeilen += [
        "## Die Zuordnung lesen", "",
        "Als Quelle dienen die in den JSON-Dateien angegebenen kantonalen Veröffentlichungen. "
        "Seiten zählen ab dem ersten PDF-Blatt. Die Themen sind eigene Kurzbeschreibungen. "
        "Je Strang stehen die Buchstaben in der Reihenfolge der farbigen Zyklusbalken. "
        "Bei «BG.2.B.1» ergibt Strang 3 mit Buchstabe b den Verweis «BG.2.B.1.3b». "
        "Die graue Markierung bezeichnet den Grundanspruch. Für die Orientierung im zweiten Zyklus "
        "wird die Stufe vor der roten Linie angegeben. Die Einteilung in Schulklassen stammt von Chnobel.", "",
        "«fachlich_nicht_vorgesehen» bedeutet, dass für diesen Abschnitt keine Stufe markiert ist. "
        "Bei MI.2 ist am Orientierungspunkt ein Pfeil statt eines Buchstabens eingetragen. "
        "«quelle_fehlt» kennzeichnet eine ungeklärte Quellenlage. Die getrennten Listen für "
        "Medienanwendungen enthalten auch Querverweise aus Abschnitten bis Zyklus 3. Diese "
        "Querverweise erweitern den Nenner der Primarstufen nicht.", "",
        "BNE wird als eigenes Querschnittsthema geprüft. In der bisherigen Auswahl von 42 Tätigkeiten "
        "gibt es 40 thematische Anknüpfungen. Dazu kommen separat je sechs Entscheidungsgeschichten "
        "über Rollenbilder und weltweite Zusammenarbeit. Die Anzahl Äpfel bei bne-1-teilen-v1 und der Zählzeitraum "
        "bei bne-4-wege-v1 bleiben ohne spezifische Zuordnung. Das Atelier zum Massstab (MA.3.A.3.h) "
        "ist ein Vorgriff auf Zyklus 3. Auch Bereichsverweise wie MI.2 zählen nicht als Stufentreffer.", "",
        "## Prüfung im Projektverzeichnis", "",
        "Der [Blattindex](quellenblaetter.json) enthält die verwendeten PDF-Seiten je Ausgabe. "
        "Der automatische Lauf prüft interne Konsistenz und erkennt unbekannte Fundstellen. Die "
        "inhaltliche Richtigkeit muss zusätzlich im veröffentlichten Dokument geprüft werden.", "",
        "Die Option `--code` zeigt auf einer Zeile je Kanton den betreffenden Aufbau samt Seiten, "
        "Grundansprüchen, Orientierung und allen verknüpften Kennungen. Ohne Filter prüft das Werkzeug "
        "sämtliche Verweise und vergleicht die Ausgabedateien. Mit `--schreiben` werden sie neu erzeugt.", "",
        "```sh",
        "python3 -B produkt/werkzeuge/lernreise/primarstufen.py",
        "python3 -B produkt/werkzeuge/lernreise/primarstufen.py --code MA.1.A.3",
        "python3 -B -m unittest discover -s produkt/werkzeuge/lernreise -p 'test_primarstufen.py'",
        "```", ""]
    return "\n".join(zeilen)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    parser.add_argument("--code")
    args = parser.parse_args()
    text = bauen()
    fordere(text.encode("utf-8") == ZIEL.read_bytes(), "Das Lernzielregister ist veraltet")
    daten = json.loads(text.split('"""')[1], object_pairs_hook=eindeutig)["daten"]
    alle = [x for name in ("MA", "D", "MI", "gestalten", "sport", "musik", "FS", "NMG")
            for x in laden(name)]
    themen, quer, beispiele = laden("bne_matrix"), laden("MI_anwendungen"), material()
    profile = {}
    for k in PROFILE:
        def auswahl(eintraege):
            return [e for e in eintraege if e["kanton"] == k]
        profile[k] = profil(k, auswahl(alle), daten, auswahl(themen), auswahl(quer), auswahl(beispiele))
    roh = json.dumps(profile, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    fordere('"""' not in roh and "\\#" not in roh, "Unzulässige Markierung")
    swift = ('// Erzeugt mit produkt/werkzeuge/lernreise/primarstufen.py --schreiben\n'
             'extension Primarstufen {\n    static let register = #"""\n'
             + roh.replace('},{', '},\n{') + '\n"""#\n}\n')
    for pfad, inhalt in ((ZIEL_SWIFT, swift), (ORDNER / "README.md", bericht(profile))):
        if args.schreiben:
            pfad.write_bytes(inhalt.encode("utf-8"))
        fordere(pfad.read_bytes() == inhalt.encode("utf-8"), "Veraltet " + pfad.name)
    if not args.code:
        print("Beide Profile und 804 Tätigkeitszuordnungen intern konsistent.")
        return
    treffer = 0
    for k, p in profile.items():
        for z in p["zeilen"]:
            if z["code"] != args.code:
                continue
            keys = [z["code"]] + [stufencode(z, b) for b in buchstaben(z)]
            print(json.dumps(dict(z, treffer={key: p["funde"].get(key, []) for key in keys},
                                  ergänzungen={key: p["beispiele"][key] for key in keys if key in p["beispiele"]}),
                             ensure_ascii=False))
            treffer += 1
    if not treffer:
        parser.error("Kompetenzcode im Primarschulregister nicht vorhanden")


if __name__ == "__main__":
    main()

