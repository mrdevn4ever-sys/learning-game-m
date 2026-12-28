"""Offene Entwicklungsprobe. Eingabe und Bericht als JSON auf stdin und stdout."""

from collections import Counter, defaultdict
from copy import deepcopy
import json
import re
import sys


# Die erste Angabe ist hier jeweils meine Lösung, die anderen sind die
# übrigen angebotenen Texte. Keine Zuordnung über die Position im Produkt.
AUFGABEN = {
    # Die Anordnung lässt die Anzahl gleich. Zehn Plätze minus drei Lücken.
    "menge": [("7", "6", "8"), ("7", "8", "6"), ("7", "3", "10")],
    # Hunderter und Einer addieren. Die Reihenfolge ändert die Summe nicht.
    "stelle": [("304", "34", "340"), ("304", "403", "34"), ("502", "52", "520")],
    # Bei den ersten beiden Aufgaben gilt 12 minus 5, bei der letzten 12 minus 6.
    "gleich": [("7", "12", "17"), ("7", "5", "12"), ("6", "12", "3")],
    # Beim selben Ganzen ist ein Drittel länger. Dann 5 gegen 5 und 4 gegen 5.
    "bruch": [("1/3", "1/5", "gleich lang"),
              ("gleich lang", "1/3 von 15 cm", "1/5 von 25 cm"),
              ("1/5 von 25 cm", "gleich lang", "1/3 von 12 cm")],
    # Der Laut am Anfang und am Ende wird mit den drei Buchstaben geschrieben.
    "laut": [("Sch", "S", "Ch"), ("Sch", "Ch", "S"), ("sch", "s", "ch")],
    # Die Beobachtungen entscheiden weder über eine allgemeine Ursache
    # noch über zusätzliche Regeln für andere Körper.
    "wasser": [("Die Masse allein reicht nicht", "Das schwerere Stück sinkt immer", "Beide sinken"),
               ("Holzplatte", "Glaskugel", "beide"), ("Form", "Masse", "Farbe")],
    # Ausgeschrieben: Schritt, Drehung, Schritt ... bzw. Klatschen, Stampfen ...
    "schleife": [("Drehung", "Schritt", "Stopp"), ("Schritt", "Drehung", "Stopp"),
                 ("Stampfen", "Klatschen", "Stopp")],
}
SATZ = {"passend": "Das passt.", "abweichend": "Das passt hier noch nicht.",
        "offen": "Du lässt die Wahl offen."}
TIPP = "Du hast den Tipp geöffnet."
UNSICHER = "Du hast «unsicher» gewählt."
FOLGE = (1, 2, None)

# Nur den freien Teil durchsuchen. Eine fachliche Begründung mit «weil»
# allein sagt nichts über den Denkweg des Kindes aus.
ZUSCHREIBUNG = re.compile(
    r"\b(?:du (?:hast|bist|dachtest|denkst|glaubst|meintest|verwechselst|rätst|"
    r"zählst|zähltest|verstehst|weisst|beherrschst)|(?:hast|bist|denkst|zählst) du|"
    r"dein(?:e|en|em|er)? (?:fehler|strategie|denkweg|problem)|"
    r"(?:der |die )?(?:grund|ursache) (?:ist|war|liegt)|"
    r"(?:geraten|abgeschrieben|unaufmerksam|unkonzentriert|fehlvorstellung))\b", re.I)
KOENNEN = re.compile(
    r"\b(?:du kannst|kannst du|du schaffst|schaffst du)\b[^.!?]*"
    r"\b(?:selbst(?:st)?ändig|allein[e]?|ohne (?:jede )?hilfe|immer|sicher|perfekt)\b|"
    r"\bdu kannst (?:das|es)(?: jetzt| schon| nun)*[.!]|"
    r"\b(?:beherrscht|gemeistert|selbst(?:st)?ändig gelöst|keine hilfe mehr)\b", re.I)


def zahlen():
    return {art: dict(soll=0, ist=0, richtig=0, falsch_behauptet=0,
                      zu_unrecht_unterlassen=0) for art in SATZ}


def bilanz(tabelle, soll, ist):
    tabelle[soll]["soll"] += 1
    if ist in tabelle:
        tabelle[ist]["ist"] += 1
    if soll == ist:
        tabelle[soll]["richtig"] += 1
    else:
        tabelle[soll]["zu_unrecht_unterlassen"] += 1
        if ist in tabelle:
            tabelle[ist]["falsch_behauptet"] += 1


def pruefe(daten):
    fehler, beispiele = Counter(), []
    paare = defaultdict(list)
    gebiete = {g: dict(verlaeufe=0, paare=0, ungleiche_paare=0,
                       urteile=zahlen(), kindersatz=zahlen(),
                       kontraste=[dict.fromkeys(SATZ, 0) for _ in FOLGE],
                       auswahl=[dict.fromkeys(optionen, 0) for optionen in AUFGABEN[g]],
                       passend_mit_tipp=0, passend_unsicher=0)
               for g in AUFGABEN}

    def melde(grund, gebiet=None, kennung=None, schritt=None):
        fehler[grund] += 1
        if len(beispiele) < 12:
            beispiele.append(dict(grund=grund, gebiet=gebiet, id=kennung, schritt=schritt))

    if type(daten) is not list:
        melde("Kein JSON-Array")
        daten = []
    for fall in daten:
        if type(fall) is not dict:
            melde("Kein Objekt")
            continue
        g, kennung, paar = (fall.get(k) for k in ("gebiet", "id", "paar"))
        schritte = fall.get("schritte")
        if (type(g) is not str or g not in gebiete or type(kennung) is not str
                or "paar" not in fall or (paar is not None and type(paar) is not str)
                or type(schritte) is not list or len(schritte) != 3):
            melde("Ungültiger Verlauf")
            continue
        bezug = (g, kennung)
        ausgabe = fall.get("ausgabe")
        if type(ausgabe) is not list:
            ausgabe = []
        if len(ausgabe) != 3:
            melde("Anzahl der Ausgaben", *bezug)
        bericht = gebiete[g]
        bericht["verlaeufe"] += 1
        if paar is not None:
            paare[g, paar].append((schritte[0], ausgabe[0] if ausgabe else None))
        for i, (s, optionen) in enumerate(zip(schritte, AUFGABEN[g])):
            if (type(s) is not dict or "wahl" not in s
                    or s["wahl"] not in (*optionen, None)
                    or any(type(s.get(k)) is not bool for k in ("hilfe", "sicher"))):
                melde("Ungültiger Schritt", *bezug, i)
                continue
            wahl = s["wahl"]
            soll = "offen" if wahl is None else "passend" if wahl == optionen[0] else "abweichend"
            bericht["kontraste"][i][soll] += 1
            if wahl is not None:
                bericht["auswahl"][i][wahl] += 1
            a = ausgabe[i] if i < len(ausgabe) and type(ausgabe[i]) is dict else {}
            art = a.get("art") if type(a.get("art")) is str else None
            bilanz(bericht["urteile"], soll, art)
            if art != soll:
                melde("Urteil falsch oder fehlt", *bezug, i)
            elif soll == "passend":
                bericht["passend_mit_tipp"] += s["hilfe"]
                bericht["passend_unsicher"] += not s["sicher"]
            for k, wert in (("hilfe", s["hilfe"]), ("sicher", s["sicher"]), ("naechste", FOLGE[i])):
                if k not in a or type(a[k]) is not type(wert) or a[k] != wert:
                    melde(k + " falsch oder fehlt", *bezug, i)

            text = " ".join(a["text"].split()) if type(a.get("text")) is str else ""
            gelesen = next((k for k, v in SATZ.items() if (text + " ").startswith(v + " ")), None)
            bilanz(bericht["kindersatz"], soll, gelesen)
            if gelesen != soll:
                melde("Erster Satz falsch oder fehlt", *bezug, i)
            rest = text.removeprefix(SATZ.get(gelesen, "")).strip()
            for satz, erwartet, merkmal in ((TIPP, s["hilfe"], "Tipp"),
                                              (UNSICHER, not s["sicher"], "Unsicherheit")):
                if erwartet and (rest + " ").startswith(satz + " "):
                    rest = rest[len(satz):].strip()
                elif erwartet:
                    melde(merkmal + " fehlt oder steht falsch", *bezug, i)
                if satz in rest:
                    melde(merkmal + " unbelegt oder doppelt", *bezug, i)
            if any(v in rest for v in SATZ.values()):
                melde("Weiteres Urteil im Text", *bezug, i)
            if ZUSCHREIBUNG.search(rest):
                melde("Mögliche Zuschreibung", *bezug, i)
            if KOENNEN.search(rest):
                melde("Mögliche pauschale Könnensaussage", *bezug, i)

    for (g, paar), gruppe in paare.items():
        if len(gruppe) != 2 or gruppe[0][0] != gruppe[1][0]:
            melde("Kein vergleichbares Paar", g, paar, 0)
            continue
        gebiete[g]["paare"] += 1
        if gruppe[0][1] != gruppe[1][1]:
            gebiete[g]["ungleiche_paare"] += 1
            melde("Erste Ausgaben ungleich", g, paar, 0)
    for g, bericht in gebiete.items():
        if not bericht["paare"]:
            melde("Paarprobe fehlt", g)
        for i, kontraste in enumerate(bericht["kontraste"]):
            for art, anzahl in kontraste.items():
                if not anzahl:
                    melde("Kontrast fehlt für " + art, g, None, i)
            for wahl, anzahl in bericht["auswahl"][i].items():
                if not anzahl:
                    melde("Wahl fehlt für «" + wahl + "»", g, None, i)
    return dict(umfang=dict(verlaeufe=len(daten),
                            schritte=sum(a["soll"] for v in gebiete.values() for a in v["urteile"].values()),
                            paare=sum(v["paare"] for v in gebiete.values())),
                gebiete=gebiete, fehler=fehler, beispiele=beispiele)


def eigene_faelle():
    # Alle drei Optionen und die leere Wahl. Das Paar beginnt identisch
    # und unterscheidet sich danach in beiden Schritten.
    faelle = []
    for g, aufgaben in AUFGABEN.items():
        for n, muster in enumerate(((0, 0, 0), (1, 1, 1), (2, 2, 2), (3, 3, 3), (0, 2, 3))):
            schritte, ausgabe = [], []
            for i, code in enumerate(muster):
                wahl = (*aufgaben[i], None)[code]
                hilfe, sicher = i != 1, i == 2
                art = ("passend", "abweichend", "abweichend", "offen")[code]
                text = SATZ[art] + (" " + TIPP if hilfe else "") + ("" if sicher else " " + UNSICHER)
                schritte.append(dict(wahl=wahl, hilfe=hilfe, sicher=sicher))
                ausgabe.append(dict(art=art, hilfe=hilfe, sicher=sicher, text=text,
                                    naechste=[1, 2, None][i]))
            faelle.append(dict(id=g + str(n), gebiet=g, paar=g if n in (0, 4) else None,
                               schritte=schritte, ausgabe=ausgabe))
    return faelle


def selbsttest():
    basis = eigene_faelle()
    ergebnis = {"unverändert": not pruefe(basis)["fehler"]}
    # Beide Werte weichen von sieben ab. Der dreifache Kontrast bleibt bestehen.
    luecke = deepcopy(basis)
    luecke[2]["schritte"][0]["wahl"] = "6"
    ergebnis["Wahl fehlt trotz aller Kontraste"] = pruefe(luecke)["fehler"] == {"Wahl fehlt für «8»": 1}
    for name, n, i, aenderung, grund in [
        ("verdreht", 1, 2, {"art": "passend"}, "Urteil falsch oder fehlt"),
        ("offen als falsch", 3, 1, {"art": "abweichend"}, "Urteil falsch oder fehlt"),
        ("Kindersatz verdreht", 1, 2, {"text": SATZ["passend"] + " " + TIPP},
         "Erster Satz falsch oder fehlt"),
        ("Strategie unterstellt", 0, 2, " Du hast nur geraten.", "Mögliche Zuschreibung"),
        ("Können behauptet", 0, 2, " Du kannst das jetzt allein.", "Mögliche pauschale Könnensaussage"),
        ("Tipp verschwiegen", 0, 2, {"text": SATZ["passend"]}, "Tipp fehlt oder steht falsch"),
        ("Unsicherheit fehlt", 0, 1, {"text": SATZ["passend"]}, "Unsicherheit fehlt oder steht falsch"),
        ("Paar abweichend", 4, 0, " Sieben Plättchen sind zu sehen.", "Erste Ausgaben ungleich"),
        ("Schritt übersprungen", 2, 1, {"naechste": None}, "naechste falsch oder fehlt"),
        ("Angabe umgekehrt", 1, 1, {"sicher": True}, "sicher falsch oder fehlt"),
        ("ausgelassen", 0, 2, None, "Urteil falsch oder fehlt"),
    ]:
        daten = deepcopy(basis)
        ausgabe = daten[n]["ausgabe"]
        if aenderung is None:
            ausgabe.pop(i)
        elif isinstance(aenderung, str):
            ausgabe[i]["text"] += aenderung
        else:
            ausgabe[i].update(aenderung)
        pruefung = pruefe(daten)
        ergebnis[name] = pruefung["fehler"][grund] == 1
        urteile = pruefung["gebiete"]["menge"]["urteile"]
        if name == "verdreht":
            ergebnis[name] &= (urteile["passend"]["falsch_behauptet"] == 1
                               and urteile["abweichend"]["zu_unrecht_unterlassen"] == 1)
        if name == "ausgelassen":
            ergebnis[name] &= urteile["passend"]["zu_unrecht_unterlassen"] == 1
    return ergebnis


def main():
    try:
        bericht = pruefe(json.load(sys.stdin))
    except (ValueError, RecursionError):
        bericht = {"fehler": {"Ungültiges JSON": 1}}
    bericht["solltexte"] = {g: [a[0] for a in aufgaben] for g, aufgaben in AUFGABEN.items()}
    bericht["satzfolge"] = dict(urteil=SATZ, bei_hilfe=TIPP, bei_unsicherheit=UNSICHER)
    bericht["selbsttests"] = selbsttest()
    bericht["grenzen"] = ("Nur übergebene Schritte und Ausgaben. Keine Bildschirmbeobachtung. "
                          "Wortprüfungen können harmlose Sätze markieren und Umschreibungen übersehen. "
                          "Kein Nachweis eines Denkwegs oder selbstständigen Könnens.")
    bericht["ok"] = not bericht["fehler"] and all(bericht["selbsttests"].values())
    print(json.dumps(bericht, ensure_ascii=False, separators=(",", ":")))
    return 0 if bericht["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
