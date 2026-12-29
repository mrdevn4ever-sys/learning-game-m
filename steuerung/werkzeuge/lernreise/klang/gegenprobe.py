"""Klangprotokoll gegen beide Register und die Swift-Kataloge prüfen."""
import csv
import json
from pathlib import Path
import sys


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def katalog(quelle):
    basis = quelle / "produkt/Packages/Sources/TaskEngine"
    result = {}
    for name in ("Musikinhalt1", "Musikinhalt2", "Musikinhalt3", "Zusatzinhalt3", "Parallelangebot7"):
        raw = (basis / (name + ".swift")).read_text(encoding="utf-8")
        for line in raw.splitlines():
            if '"code":"MU.' not in line:
                continue
            eintrag = json.loads(line.strip().removesuffix(","))
            code = eintrag["code"]
            fordere(code not in result, "Doppelte Station")
            result[code] = eintrag
    fordere(len(result) == 128, "Katalogumfang")
    return result


def register(quelle, kanton, alle):
    datei = quelle / "docs/lehrplan" / f"stufen-{kanton}.tsv"
    fund = {}
    portal = f"https://{kanton.lower()}.lehrplan.ch/container/{kanton}_DE_Fachbereich_MU.pdf"
    with datei.open(encoding="utf-8", newline="") as dateiobjekt:
        for item in csv.DictReader(dateiobjekt, delimiter="\t"):
            code = item["Stufencode"]
            if not code.startswith("MU."):
                continue
            fordere(code in alle and code not in fund, "Code im Register")
            s = alle[code]
            fordere(item["Kanton"] == kanton and item["Quelle"] == portal, "Portal")
            fordere(0 < int(item["PDF-Blatt"]) and item["Zuordnung"] == "Teilbezug", "Bezug")
            fordere(item["Station"] == f"station-{code}-v1", "Stationskennung")
            fordere(item["Stationstitel"] == s["titel"] and int(item["Stationsklasse"]) == s["klasse"], "Station")
            fund[code] = item["PDF-Blatt"]
    fordere(fund.keys() == alle.keys(), "Registerumfang")
    return fund


def vergleich(original, zweite, stelle, tausch):
    fordere(len(zweite) == 4 and set(zweite) <= set("CDEFG-"), "Noten")
    diff = [i for i, (a, b) in enumerate(zip(original, zweite, strict=True)) if a != b]
    fordere(diff and stelle == str(diff[0] + 1), "Erster Unterschied")
    if tausch:
        i = diff[0]
        fordere(diff == [i, i + 1] and "-" in original[i:i + 2], "Pausenposition")
        fordere(zweite[i:i + 2] == original[i:i + 2][::-1], "Pausentausch")
    else:
        fordere(len(diff) == 1 and "-" not in (original[diff[0]], zweite[diff[0]]), "Tonwechsel")


def protokoll(zeilen, alle):
    gesehen = set()
    tauschzahl = 0
    negativ = 0
    for line in zeilen:
        if not line.startswith("KLANGZEILE-V1 "):
            continue
        _, code, motiv, a, b = line.split()
        fordere(code not in gesehen and code in alle and motiv == alle[code]["motiv"], "Motiv")
        gesehen.add(code)
        for teil, paar in enumerate((a, b)):
            original = motiv[teil * 4:teil * 4 + 4]
            zweite, stelle = paar.split(":")
            tausch = teil == 1 and "-" in original
            tauschzahl += int(tausch)
            vergleich(original, zweite, stelle, tausch)
            for falsch in ("1", "2", "3", "4", "0", "5"):
                if falsch == stelle:
                    continue
                try:
                    vergleich(original, zweite, falsch, tausch)
                except ValueError as exc:
                    fordere(str(exc) == "Erster Unterschied", "Fehlerursache")
                    negativ += 1
                else:
                    raise AssertionError((code, teil, falsch))
            for defekt in (original, zweite[:-1], "?" + zweite[1:]):
                try:
                    vergleich(original, defekt, stelle, tausch)
                except ValueError as exc:
                    fordere(str(exc) in ("Erster Unterschied", "Noten"), "Fehlerursache")
                    negativ += 1
                else:
                    raise AssertionError((code, teil, defekt))
    fordere(gesehen == alle.keys() and tauschzahl == 115 and negativ == 2048, "Umfang")
    return negativ


if __name__ == "__main__":
    pfad = Path(sys.argv[1])
    alle = katalog(pfad)
    lu = register(pfad, "LU", alle)
    be = register(pfad, "BE", alle)
    negativ = protokoll(Path(sys.argv[2]).read_text(encoding="utf-8").splitlines(), alle)
    print("KLANGREGISTER-V1", len(alle), len(lu), len(be), negativ)
