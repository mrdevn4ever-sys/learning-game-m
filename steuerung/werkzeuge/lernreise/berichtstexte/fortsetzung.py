"""Belegstellen der öffentlichen Swift-Tests zu Kurzaufgabe, Kapitel und Sprache.

Eine Zeile gilt nur für die geprüfte Zeichenfolge in der beschriebenen Situation.
Dasselbe Beispiel kann mehrere Stellen betreffen. Fallzahlen daher nicht addieren.
"""
from hashlib import sha1
from pathlib import Path
from uuid import NAMESPACE_URL, uuid5

import wahl as w
from wahl import daten, fordere, sha


FORM = "FreiheftTests.formhilfenZwischenAbgabenErstNachBestaetigungImExport"
VORSCHLAG = "KapitelschrittTests.vorschlagUnterscheidetOffeneUndWiederVerdeckteHilfen"
BESUCH = "KapitelschrittTests.nurHilfenDesBestaetigtenSeitenbesuchsImKapitelbericht"
RUNDE = "SprachjournalTests.wiederholungNachOeffnenOhneAbgabeBleibtImBerichtErkennbar"
ZUGANG = "SprachjournalTests.jedeNachrichtMitGetrenntemErstvergleichUndBeispiel"
FRIST = "SprachjournalTests.sprachfristenNachPauseFuerKarteNachrichtUndSatz"
UHR = "SprachjournalTests.sprachtageMitSommerzeitUndFrueherWiederholung"

# Ziel, Einheit und Grenze der jeweiligen synthetischen Probe.
PROBEN = {
    FORM: ("mathematik-1-paare-zusatz", "Ein geladener Verlauf mit zwei Fortsetzungen",
           "Luzern und Bern. Hinweis und Übung je vor der ersten Abgabe, danach oder nie "
           "angefragt. Geprüft ist das Vorkommen eines Satzteils, keine Häufigkeit."),
    VORSCHLAG: ("Kapitelvorschlag", "Eine Zuordnung von Kanton und Aufgabe",
                "Nach Öffnen beider Hilfen werden alle vier Sichtbarkeiten geprüft. "
                "Der Prüfpunkt stammt aus der Aufgabe. Seine fachliche Richtigkeit bleibt offen."),
    BESUCH: ("deutsch-1-praxis-v1", "Eine Folge mit drei Besuchen und zwei Bestätigungen",
             "Die beiden Hilfszeilen im Luzerner Kapitelauszug entsprechen genau den beiden "
             "bestätigten Einträgen. Der abgebrochene erste Besuch erzeugt keinen Eintrag."),
    RUNDE: ("Französisch 6, Luzern", "Eine Wiederholung mit zwei Nachrichten",
            "Nach dem Öffnen des ersten Beispiels ohne Abgabe und der Wiederholung wird "
            "der Bericht jedes der beiden neuen Einträge auf Teilzeichenfolgen geprüft."),
    ZUGANG: ("Sprachnachrichten", "Eine angebotene Serie in einem Kanton",
             "Englisch und Französisch, Klassen 3 bis 6. Geprüft ist das Vorkommen des "
             "Zugangstextes im gesamten Bericht, keine Häufigkeit und keine Tonwiedergabe."),
    FRIST: ("FS1E.1.A.1.a", "Eine Zeitabfrage für eine der drei Aufgabenarten",
            "UTC, Start um 16 Uhr. Bei Wortkarte, Nachricht und Satz wird jeweils nur "
            "ein Wort oder Satzteil in der berechneten Ansage gesucht."),
    UHR: ("FS1E.1.A.1.a", "Eine Wortkarte bei einer Zeitumstellung",
          "Kalender für Zürich, je ein Frühlings- und Herbstwechsel. Der zweite Eintrag "
          "erfolgt eine Sekunde nach dem ersten. Geprüft wird ein Teil der Ansage."),
}


def stellen():
    """Datei, Test, Zahl der Fälle, Teiltext, Prüfbedingung und ggf. eindeutiger Kontext."""
    f = "Freiheft.swift"
    for teil, artikel, art in [("Hinweis zur Antwortform angefragt.", "einen", "Hinweis"),
                               ("Übung zur Antwortform angefragt.", "die", "Übung")]:
        yield (f, FORM, 18, teil, "Erste Abgabe. Der Teiltext steht nur bei früherer "
               "Anfrage im Auszug. Eine spätere Anfrage ändert den gespeicherten Bericht "
               "beim Laden nicht.", '" ' + teil + '"')
        yield (f, FORM, 18, teil, "Selbstvergleich nach der ersten Abgabe. Der Teiltext "
               "ist bei Anfrage vor oder nach der Abgabe enthalten. Der Nachtrag betrifft "
               "nur die spätere Anfrage. Geprüft ist der gemeinsame Wortlaut für " + art + ".",
               '"Du hast ' + artikel + ' ' + teil + '"')
    yield (f, FORM, 18, "Nach der ersten Abgabe · ",
           "Im geladenen Blatttext nur bei mindestens einer nachträglichen Formhilfe. "
           "Geprüft wird der Blatttext, nicht dessen Darstellung.",
           'let wann = abgaben.isEmpty || selbstVerglichen ? "" : "Nach der ersten Abgabe · "')
    for text, art in [("Die Anfrage belegt kein Lesen.", "Hinweis"),
                      ("Die Anfrage zur Antwortform belegt keine Bearbeitung.", "Übung")]:
        yield (f, FORM, 18, text, art + " zur Antwortform. Bei der ersten Abgabe zählt nur "
               "eine frühere Anfrage. Nach Korrektur und nach Selbstvergleich zählt auch "
               "die spätere Anfrage. Der nachfolgende Satz zur Speicherung ist nicht geprüft.", None)

    k = "Kapitelschritt.swift"
    yield (k, VORSCHLAG, 124, "Zeig den entscheidenden Schritt noch einmal. ",
           "Mit Hilfe. Nach dem passenden Zudeckhinweis folgt dieser Satz mit dem Prüfpunkt.", None)
    for sichtbar, teil in [("Tipp", "Decke den Tipp zu. "), ("Beispiel", "Decke das Beispiel zu. "),
                           ("Tipp und Beispiel", "Decke den Tipp und das Beispiel zu. ")]:
        yield (k, VORSCHLAG, 124, teil, "Mit Hilfe. Sichtbar bleibt die Auswahl «" + sichtbar +
               "». Der Hinweis steht direkt vor der Aufforderung zum erneuten Zeigen.", '"' + teil + '"')
    for sichtbar, teil in [("keine Hilfe", "Lies noch einmal die Frage. Öffne den Tipp"),
                           ("Tipp", "Lies den Tipp noch einmal."),
                           ("Beispiel", "Suche im Beispiel den ersten Schritt."),
                           ("Tipp und Beispiel", "Decke das Beispiel zu. Probiere den ersten Schritt mit dem Tipp.")]:
        yield (k, VORSCHLAG, 124, teil, "Bei offener Einschätzung und der Auswahl «" + sichtbar +
               "» ist nur der Anfang des Vorschlags belegt. «Öffne den Tipp» tritt ausschliesslich "
               "ohne sichtbare Hilfe auf.", None)

    m = "Modulfrage.swift"
    for teil in ("Erste Aufgabe · Für diesen Eintrag ist kein Tipp, Beispiel oder Lesetext vermerkt.",
                 "Neue Frage · Geöffnet bis zur Stufe «"):
        yield (m, BESUCH, 1, teil, "Zweiter Besuch. Für die erste Aufgabe fehlt eine vermerkte "
               "Hilfe. Bei der neuen Frage ist die Stufe «Tipp» eingetragen.", None)
    yield (m, BESUCH, 1, "Auf dieser Seite geöffnet · ",
           "Dritter Besuch. Die vollständige Hilfszeile nennt Tipp und Beispiel der ersten Aufgabe.", None)

    j = "Sprachjournal.swift"
    yield (j, RUNDE, 1, "Erster Vergleich dieser Runde", "Teiltext in beiden Einträgen.", None)
    yield (j, RUNDE, 1, "Beispiel geöffnet.", "Teiltext nur im ersten der beiden Einträge.", None)
    yield ("Sprachmittlung.swift", ZUGANG, 12, "Ton gestartet, Lesefassung blieb zu",
           "Erste Nachricht. Der Test bestätigt den simulierten Tonstart vor dem Vergleich.", None)
    yield ("Sprachmittlung.swift", ZUGANG, 12, "Lesefassung geöffnet, kein Tonstart bestätigt",
           "Zweite Nachricht. Der Test öffnet die Lesefassung und ein Beispiel.", None)

    # Fünf Zeitpunkte bei zwei Fristen für drei Aufgabenarten ergeben 30 Einzelabfragen.
    yield (j, FRIST, 3, "morgen", "Am Start bei einer Frist von einem Tag.",
           'bald ? "Versuch es morgen wieder."')
    yield (j, FRIST, 3, "drei Tagen", "Am Start bei einer Frist von drei Tagen.", None)
    yield (j, FRIST, 3, "zwei Tagen", "Nach acht Stunden bei der längeren Frist.", None)
    yield (j, FRIST, 9, "heute", "Nach acht Stunden bei der kürzeren Frist und eine Sekunde "
           "vor beiden Terminen.", "Du kannst heute nochmals üben.")
    yield (j, FRIST, 12, "jetzt fällig", "Genau zum Termin und eine Sekunde danach bei beiden Fristen.", None)
    yield (j, UHR, 2, "Wiederholung bleibt", "Beim vorzeitigen zweiten Eintrag bleibt der "
           "ursprüngliche Termin erhalten. «morgen» fehlt in der Ansage.", None)


def fundstelle(stand, d, name, teil, kontext):
    import verlauf as v

    if kontext is None:
        return v.fundstelle(stand, d, name, teil)
    # Derselbe Teiltext kann mehrfach im Quelltext vorkommen. Nur das Intervall
    # des geprüften Teils markieren, auch wenn der Kontext länger ist.
    a, b = kontext.encode(), teil.encode()
    roh = d[name]
    fordere(roh.count(a) == a.count(b) == 1, "Uneindeutiger Kontext für " + teil)
    pfad, = [p for p in stand["quellen"] if Path(p).name == name]
    start = roh.index(a) + a.index(b)
    zeile = roh.count(b"\n", 0, start) + 1
    spalte = start - roh.rfind(b"\n", 0, start)
    return f"{pfad}#L{zeile}.C{spalte}.UTF8-{start}-{start + len(b)}"


def ergaenzen(stand, d):
    """Nur nach der Kandidaten- und Messprüfung im gebundenen Jahresbericht verwenden."""
    import verlauf as v

    fordere(daten(stand) == daten(v.aktuell()), "Fremder Stand der Belegstellen")
    job = stand["job"]
    lauf = str(uuid5(NAMESPACE_URL, job["html_url"] + "#attempt-" + str(job["run_attempt"])))
    regeln = list(stellen())
    dateien = {r[0] for r in regeln}
    for test in PROBEN:
        klasse, methode = test.split(".")
        name = klasse + ".swift"
        dateien.add(name)
        fordere(d[name].count(("@Test func " + methode + "() throws {").encode()) == 1,
                "Fehlender oder doppelter Prüfsatz " + test)
    for name in dateien:
        pfad, = [p for p in stand["quellen"] if Path(p).name == name]
        roh = d[name]
        fordere(sha1(f"blob {len(roh)}\0".encode() + roh).hexdigest() == stand["quellen"][pfad],
                "Geänderte Quelle " + name)
    einträge, orte = [], set()
    for name, test, anzahl, teil, regel, kontext in regeln:
        ort = fundstelle(stand, d, name, teil, kontext)
        fordere(ort not in orte, "Doppelte Belegstelle")
        orte.add(ort)
        ziel, einheit, grenzen = PROBEN[test]
        herkunft = dict(zeitpunkt=job["completed_at"], pruefidentitaet="GitHub Actions · " + job["html_url"],
                        laufId=lauf, digestPruefsatz=sha(d[test.split(".")[0] + ".swift"]),
                        digestRegeln=sha(daten([test, ort, teil, einheit, anzahl, grenzen, regel])),
                        digestBericht=stand["logSHA256"])
        umfang = dict(kandidat=stand["produkt"], ziel=ort + " · " + ziel,
                      ausfuehrungsort="adapter", population="synthetisch",
                      laufzeitversion="Swift 6.2.1 (swift-6.2.1-RELEASE)",
                      geraeteklasse="x86_64-unknown-linux-gnu", eingabeart="Ereignisfolge im Swift-Paket",
                      pruefsatz=test, auswertungseinheit=einheit, bedingungen=[grenzen, regel],
                      ausschluesse=w.AUSSCHLUSS, digestArtefakt=sha(d[name]))
        zahlen = dict(erwartet=anzahl, ausgefuehrt=anzahl, bestanden=anzahl, gescheitert=0,
                      unentschieden=0, uebersprungen=0)
        einträge.append(dict(schemaVersion="1.0.0", claim=teil, verfahren="regeltest", ergebnis="passed",
                            geltungsbereich=umfang, herkunft=herkunft, fallzahlen=zahlen,
                            berichtstext="Der angegebene Satzteil wurde im Swift-Paket unter den "
                                         "genannten Bedingungen geprüft. Die Geräteverwendung bleibt offen."))
        for ebene in v.VERWENDUNG:
            einträge.append(w.offen(stand, ort, teil, ebene))
    fordere(len(orte) == 28 and len(einträge) == 112, "Abweichende Zahl der Belegstellen")
    return einträge
