"""Offenes Fachmodell für synthetische Eingaben zu Chnobel.

Die drei Positionen stehen für Start, Gegenprobe und andere Darstellung.
Jeder Fachweg beschreibt eine mögliche Wahlfolge in diesen Situationen.
Auch verschiedene Überlegungen können zur selben sichtbaren Wahl führen.
Die Folge ist kein Lösungsschlüssel. Das Modell bewertet keine Eingabe.

Die Annahmen sind frei gesetzte Szenarien, keine Beobachtungen oder
Häufigkeitsaussagen. Tippnutzung, Sicherheit und Wechsel des Vorgehens
werden unabhängig gesetzt. Aus der zeitlichen Folge folgt keine Wirkung
eines Tipps. Nur die drei Schritte dienen als Eingaben. Die übrigen
Felder bleiben im Auswertungsprotokoll.

Aufruf: python3 -B fachmodell.py
"""

import json
from collections import Counter
from typing import NamedTuple


# Die Reihenfolge entspricht dem sichtbaren Angebot in jeder Darstellung.
OPTIONEN = {
    "menge": (("6", "7", "8"), ("8", "6", "7"), ("3", "7", "10")),
    "stelle": (("304", "34", "340"), ("403", "34", "304"), ("52", "520", "502")),
    "gleich": (("12", "7", "17"), ("5", "12", "7"), ("12", "6", "3")),
    "bruch": (("1/5", "1/3", "gleich lang"),
              ("gleich lang", "1/3 von 15 cm", "1/5 von 25 cm"),
              ("1/5 von 25 cm", "gleich lang", "1/3 von 12 cm")),
    "laut": (("S", "Sch", "Ch"), ("Ch", "S", "Sch"), ("sch", "s", "ch")),
    "wasser": (("Das schwerere Stück sinkt immer", "Die Masse allein reicht nicht", "Beide sinken"),
               ("Glaskugel", "Holzplatte", "beide"), ("Masse", "Farbe", "Form")),
    "schleife": (("Schritt", "Drehung", "Stopp"), ("Drehung", "Stopp", "Schritt"),
                 ("Stampfen", "Klatschen", "Stopp")),
}


class Weg(NamedTuple):
    gedanke: str
    wahlen: tuple


# Zwei fachliche Überlegungen je Gebiet. Die Texte erläutern, wie die
# Eingaben zustande kommen. Keine Ableitung der Annahme aus einer Antwort.
WEGE = {
    "menge": (
        Weg("Die Plättchen einzeln zählen, nach dem Umlegen erneut zählen und "
            "im Feld die Lücken von den zehn Plätzen abziehen.", ("7", "7", "7")),
        Weg("Die Menge nach dem Platzbedarf schätzen. Die Reihe wirkt umfangreicher "
            "als die Gruppe. Beim Feld zählt die ganze Ausdehnung.", ("8", "6", "10")),
    ),
    "stelle": (
        Weg("Hunderter, Zehner und Einer an ihre Stellen setzen und die leere "
            "Zehnerstelle mit einer Null besetzen.", ("304", "304", "502")),
        Weg("Nur die Anzahlen der vorhandenen Bündel und Einer nach ihrer Grösse "
            "hintereinander schreiben. Die leere Stelle entfällt.", ("34", "34", "52")),
    ),
    "gleich": (
        Weg("Beide Seiten ausgleichen. Vom Wert der vollständigen Seite den schon "
            "vorhandenen Teil der anderen Seite abziehen.", ("7", "7", "6")),
        Weg("Den Gesamtwert der vollständigen Seite direkt für das leere Feld "
            "übernehmen, auch bei der Waage.", ("12", "12", "12")),
    ),
    "bruch": (
        Weg("Für jedes Stück die Länge des ganzen Streifens durch die Zahl "
            "der gleichen Teile teilen und die Längen vergleichen.",
            ("1/3", "gleich lang", "1/5 von 25 cm")),
        Weg("Den grösseren Nenner als Zeichen für das grössere Stück lesen, "
            "unabhängig von der Länge des ganzen Streifens.", ("1/5", "1/5 von 25 cm", "1/5 von 25 cm")),
    ),
    "laut": (
        Weg("Die drei Buchstaben Sch für einen Laut zusammen lesen, auch am "
            "Wortende.", ("Sch", "Sch", "sch")),
        Weg("Sch in S und Ch zerlegen. Am Anfang das erste Teilstück wählen, "
            "am Ende das letzte.", ("S", "S", "ch")),
    ),
    "wasser": (
        Weg("Die beiden Beobachtungen mit der Massenregel vergleichen, im "
            "Protokoll den schwimmenden Gegenstand suchen und bei der Knete "
            "die Veränderung benennen.", ("Die Masse allein reicht nicht", "Holzplatte", "Form")),
        Weg("Allein von der Masse ausgehen. Leichtes müsste oben bleiben und "
            "bei verändertem Schwimmen müsste sich die Masse geändert haben.",
            ("Das schwerere Stück sinkt immer", "Glaskugel", "Masse")),
    ),
    "schleife": (
        Weg("Die ganze Befehlsfolge wiederholen und die ausgeführten Befehle "
            "der Reihe nach abzählen.", ("Drehung", "Schritt", "Stampfen")),
        Weg("Zuerst den ersten Befehl so oft wie angegeben wiederholen, dann "
            "den nächsten.", ("Schritt", "Schritt", "Klatschen")),
    ),
}


def faelle(gebiet):
    a, b = WEGE[gebiet]
    paar = gebiet + "-start"

    def folge(name, gedanke, wege, *, hilfe=(), unsicher=(), gepaart=False):
        schritte = []
        for nummer, weg in enumerate(wege, 1):
            # Nur eine übersprungene Eingabe wird als null ausgegeben.
            # Auch die unsichere Wahl «Beide sinken» bleibt sichtbar.
            wahl = None if weg is None else weg.wahlen[nummer - 1]
            schritte.append({"wahl": wahl, "hilfe": nummer in hilfe,
                             "sicher": wahl is not None and nummer not in unsicher})
        return {"id": gebiet + "-" + name, "gebiet": gebiet,
                "paar": paar if gepaart else None, "annahme": gedanke, "schritte": schritte}

    yield folge("durchgehend", a.gedanke, (a, a, a))
    # Beim Versehen ist nur die erste Auswahl vertauscht. Das ganze erste
    # Eingabeereignis ist mit dem des zweiten Falls identisch.
    yield folge("versehen", "Beim Start versehentlich eine andere Option berührt. "
                "Das beabsichtigte Vorgehen bleibt gleich. " + a.gedanke,
                (b, a, a), gepaart=True)
    yield folge("annahme", b.gedanke, (b, b, b), gepaart=True)
    yield folge("tipp", "Beim Start einen Tipp nutzen. " + a.gedanke,
                (a, a, a), hilfe=(1,))
    yield folge("unsicher", "Bei jeder Wahl unsicher bleiben. " + a.gedanke,
                (a, a, a), unsicher=(1, 2, 3))
    yield folge("ohne-wahl", "In allen drei Situationen die Auswahl auslassen.",
                (None, None, None))
    yield folge("luecke", "Bei der Gegenprobe keine Auswahl treffen. " + a.gedanke,
                (a, None, a))
    yield folge("wechsel", "Beim Start gilt folgende Überlegung. " + a.gedanke
                + " Ab der Gegenprobe wechselt das Vorgehen. " + b.gedanke, (a, b, b))
    yield folge("mit-tipp-wechseln", "Beim Start gilt folgende Überlegung. " + b.gedanke
                + " Bei der Gegenprobe einen Tipp nutzen und das Vorgehen wechseln. "
                + a.gedanke, (b, a, a), hilfe=(2,))
    yield folge("gemischt", "Zuerst unsicher wählen. " + b.gedanke
                + " Die Gegenprobe trotz Tipp offen lassen. Zuletzt anders vorgehen. "
                + a.gedanke, (b, None, a), hilfe=(2,), unsicher=(1,))
    if gebiet == "wasser":
        yield folge("beide-sinken", "Zunächst unsicher annehmen, dass beide Gegenstände "
                    "sinken. Danach die Beobachtungen im Protokoll und bei der Knete wiedergeben.",
                    (Weg("Beide Gegenstände sinken.", ("Beide sinken", None, None)), a, a),
                    unsicher=(1,))


def einzelwechsel(bisher):
    """Jeweils nur eine Wahl verändern, ohne Tipp oder Unsicherheit.

    Ausgangspunkt ist die durchgehende Anwendung des ersten Fachwegs.
    Einmaliges Vertippen kann jede andere angebotene Option treffen.
    Bereits vorhandene Eingabefolgen behalten ihre ursprüngliche Annahme.
    """
    zeitpunkte = ("Beim Start", "Bei der Gegenprobe", "In der anderen Darstellung")
    for gebiet, optionen in OPTIONEN.items():
        gruppe = [fall for fall in bisher if fall["gebiet"] == gebiet]
        basis = next(fall for fall in gruppe if fall["id"] == gebiet + "-durchgehend")
        for index, angebot in enumerate(optionen):
            for platz, wahl in enumerate(angebot, 1):
                schritte = [schritt.copy() for schritt in basis["schritte"]]
                schritte[index]["wahl"] = wahl
                if any(schritte == fall["schritte"] for fall in gruppe):
                    continue
                gedanke = (f"{zeitpunkte[index]} versehentlich «{wahl}» berührt. "
                           "Das beabsichtigte Vorgehen bleibt gleich. " + basis["annahme"])
                yield {"id": f"{gebiet}-wahl-{index + 1}-{platz}", "gebiet": gebiet,
                       "paar": None, "annahme": gedanke, "schritte": schritte}


def pruefen(daten):
    assert set(OPTIONEN) == set(WEGE) and len(WEGE) == 7
    assert len({fall["id"] for fall in daten}) == len(daten)
    paare = Counter(fall["paar"] for fall in daten if fall["paar"] is not None)
    assert len(paare) == len(WEGE) and set(paare.values()) == {2}
    for gebiet, optionen in OPTIONEN.items():
        gruppe = [fall for fall in daten if fall["gebiet"] == gebiet]
        links, rechts = [fall for fall in gruppe if fall["paar"] is not None]
        assert links["paar"] == rechts["paar"] and links["paar"].isascii()
        assert links["annahme"] != rechts["annahme"]
        assert links["schritte"][0] == rechts["schritte"][0]
        assert links["schritte"][0]["wahl"] is not None
        assert links["schritte"][0]["wahl"] != WEGE[gebiet][0].wahlen[0]
        # Bei der Schleife kann auch der dritte Befehl auf beiden Wegen
        # «Schritt» sein. Erst die andere Darstellung trennt diese Wege.
        assert any(l["wahl"] != r["wahl"] for l, r in
                   zip(links["schritte"][1:], rechts["schritte"][1:]))
        sichtbar = set()
        for fall in gruppe:
            assert fall["id"].isascii() and fall["annahme"].strip()
            assert len(fall["schritte"]) == len(optionen) == 3
            for schritt, angebot in zip(fall["schritte"], optionen):
                assert schritt["wahl"] is None or schritt["wahl"] in angebot
                assert isinstance(schritt["hilfe"], bool) and isinstance(schritt["sicher"], bool)
                assert schritt["wahl"] is not None or not schritt["sicher"]
            sichtbar.add(json.dumps(fall["schritte"], sort_keys=True))
        assert len(sichtbar) == len(gruppe)
        # Jede Option kommt auch bei unveränderten übrigen Eingaben vor.
        for index, angebot in enumerate(optionen):
            vergleich = {fall["schritte"][index]["wahl"] for fall in gruppe
                         if all(s["sicher"] and not s["hilfe"] and
                                (j == index or s["wahl"] == WEGE[gebiet][0].wahlen[j])
                                for j, s in enumerate(fall["schritte"]))}
            assert vergleich == set(angebot)
            assert any(fall["schritte"][index]["wahl"] is None for fall in gruppe)
        if gebiet == "wasser":
            start = {fall["id"]: fall["schritte"][0] for fall in gruppe}
            assert start["wasser-beide-sinken"]["wahl"] == "Beide sinken"
            assert start["wasser-ohne-wahl"]["wahl"] is None


if __name__ == "__main__":
    daten = [fall for gebiet in OPTIONEN for fall in faelle(gebiet)]
    daten += list(einzelwechsel(daten))
    pruefen(daten)
    print(json.dumps(daten, ensure_ascii=False, indent=2))
