"""75 frühere UI-Fälle und die separate Betriebsprobe von ff556d5 prüfen."""
from collections import Counter
import json
from pathlib import Path
from plan import inventory, verteilen, expected_rows, verlange


def lesen(pfad):
    return json.loads(pfad.read_text(encoding="utf-8"))


def prüfe():
    quelle = Path(__file__).resolve().parents[4]
    alt = lesen(quelle / "docs/lehrplan/ipad-bildhinweis-ff556d5.json")
    plan = lesen(quelle / "steuerung/werkzeuge/lernreise/betrieb/grenzen-v1.json")
    stand = "ff556d5a5cd9c0adf62a0ac41ed2255e833a4d8a"
    verlange(alt["produkt"] == stand and alt["ergebnis"] == "failure" and
             alt["lauf"].endswith("52239891565/job/161546726242"), "Zuordnung")
    betrieb = alt["betrieb"]
    m = betrieb["messung"]
    verlange(m["stand"] == stand and m["fassung"] == plan["fassung"] and m["plattform"] == "simulator"
             and not m["gerätefreigabe"] and not m["release"] and m["auffällig"]
             and not betrieb["freigabe"] and not betrieb["diagnoseOK"]
             and betrieb["arbeitsspeicher"] is None
             and betrieb["fehlgeschlagen"] == ["ChnobelUITests/BetriebUITests/testBetriebsprobeSpeicherBeimWegwechsel"],
             "Keine Freigabe")
    reihen = m["einträge"]
    verlange(set(reihen) == set(plan["reihen"]) and len(reihen) == 7, "Reihen")
    for art, reg in plan["reihen"].items():
        eintrag = reihen[art]
        werte = sorted(eintrag["messwerte"])
        n = len(werte)
        p = werte[(95 * n - 1) // 100] if "p95" in reg else None
        auffällig = max(werte) > reg["maximum"] or (p is not None and p > reg["p95"])
        verlange(all(type(w) is int and w > 0 for w in werte)
                 and reg["einheit"] == eintrag["einheit"] and n == reg["anzahl"] == eintrag["anzahl"]
                 and eintrag["maximum"] == max(werte) and p == eintrag["p95"]
                 and auffällig == eintrag["ausserhalb"] == (art == "start"), art)
    start = reihen["start"]["messwerte"]
    verlange(plan["reihen"]["start"]["maximum"] == 8_000_000
             and sum(w > 8_000_000 for w in start) == 4 and max(start) == 15_768_383, "Startzeiten")
    auszug = alt["einträge"]
    verlange(len(set(r["id"] for r in auszug)) == len(auszug) == 40 and
             Counter(r["ergebnis"] for r in auszug) == {"passed": 38, "failed": 2}, "UI-Lauf")
    teile = {r["id"]: nr for nr, teil in enumerate(verteilen(inventory()), 1)
             for r in expected_rows(teil["ui"])}
    verlange(all(r["id"] in teile and r["ms"] > 0 for r in auszug), "Testnamen")
    fehler = {r["id"]: r for r in auszug if r["ergebnis"] == "failed"}
    for name, zeile in [("WeiterBildwahlNurImPassendenKantonNachNeustart", 162),
                        ("BildspracheWechseltZwischenLuzernUndBern", 111)]:
        kennung = "ChnobelUITests.LernmaterialUITests.test" + name
        f = fehler[kennung]
        verlange(f["zeile"] == zeile and f["befund"] == "XCTAssertTrue failed - bildweg-hinweis", name)
        print("BILDHINWEIS-ALT " + json.dumps({"id": kennung, "zeile": zeile, "teil": teile[kennung]}))
    fach = lesen(quelle / "docs/lehrplan/ipad-fachproben-ff556d5.json")
    verlange(fach["produkt"] == stand and fach["ergebnis"] == "failure" and
             fach["lauf"].endswith("52239891565/job/161546726584") and
             fach["hinweiseZurLaufzeit"] == 2, "Fachlauf")
    gruppe = fach["einträge"]
    alle = auszug + gruppe
    verlange(len(set(r["id"] for r in alle)) == len(alle) == 75 and
             all(r["id"] in teile and r["ms"] > 0 for r in gruppe) and
             Counter(r["ergebnis"] for r in gruppe) == {"passed": 32, "failed": 3}, "Fachfälle")
    befunde = {r["id"]: r for r in gruppe if r["ergebnis"] == "failed"}
    for name, zeile, befund in [
        ("TextaufgabeNachUebernahmeMitRollenUndHilfeFortsetzen", 2035,
         "Kein Treffer für haus-sach-weiter in der Momentaufnahme"),
        ("FreieEntwuerfeUndSkizzenOhneHandschrifterkennung", 737, "XCTAssertTrue failed"),
        ("KontrastUrteilErstZumGeaendertenBild", 943, "XCTAssertTrue failed")
    ]:
        kennung = "ChnobelUITests.LernmaterialUITests.test" + name
        f = befunde[kennung]
        verlange(f["zeile"] == zeile and f["befund"] == befund, name)
        print("FACHPROBE-ALT " + json.dumps({"id": kennung, "zeile": zeile, "teil": teile[kennung]}))
    print("FACHPROBE-V1", len(gruppe), len(befunde), len(alle), len(fehler) + len(befunde))
    print("BILDHINWEIS-V1", len(auszug), len(fehler), len(reihen), max(start))


if __name__ == "__main__":
    prüfe()
