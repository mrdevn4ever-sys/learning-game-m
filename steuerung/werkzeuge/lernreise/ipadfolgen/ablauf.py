"""Knappe technische Beobachtungen, keine Testbewertung und keine Eingaben."""
import re

# Nur fest benannte Testschritte. Keine Übernahme von Labels oder Werten.
WEGE = {
    "testVomKurzterminZurAnderenAufgabeOhneVorweggenommeneAntwort":
        "tag-kurz-anders ziel-kurz-titel ziel-kurz-grund ziel-kurz-anders ziel-frage",
    "testTageszielEigeneAntwortUndFreiwilligeWiederholung":
        "tag-wiederholen tag-leer tag-frei tag-ziel",
    "testWissensbeispielMitTippUndKorrekturFuehrtZurEigenenProbe":
        "wissen-fall-start wissen-fall wissen-fall-quelle wissen-fall-hilfe wissen-fall-tipp",
    "testBruchwegSchreibblattTrenntBruchstrichUndDivision":
        "bruch-blatt-aufgabe bruch-blatt-schritt wert-ziel wert-zu-stift wert-schliessen wert-stift",
    "testWeiterBildwahlNurImPassendenKantonNachNeustart":
        "bildweg-hilfe bildweg-hinweis bildweg-wahl-1",
    "testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung":
        "haus-zeichnen haus-skizze haus-skizze-entfernen lernen-entwurf",
    "testSkizzeStrichRueckgaengigUndTextBisZumLeeren":
        "lernen-entwurf-oeffnen lernen-striche lernen-strich-zurueck lernen-strich-vor lernen-leeren",
    "testSkizzeNurMitTastaturOhneUebertragBeimAufgabenwechsel":
        "lernen-entwurf-oeffnen lernen-entwurf lernen-striche labor-schliessen lernen-leeren "
        "schreibheft-oeffnen schreibheft-schliessen schreibheft-laden",
    "testKurzaufgabeLetztenStrichNachVergleichWiederherstellen":
        "frei-selbst frei-loesung lernen-entwurf-oeffnen lernen-strich-zurueck lernen-strich-vor "
        "weiter-entwurf-oeffnen weiter-entwurf weiter-entwurf-fertig weiter-striche "
        "weiter-strich-vor weiter-strich-zurueck",
    "testFruehereWortkarteInSechsterKlasseUndVerdeckteRueckseite":
        "lernreise-klasse lernreise-sprachen lernreise-zu-faechern lernreise-fachbereich "
        "lernreise-englisch sprache-wortschatz",
    "testKurzantwortBleibtNachNeustartImRueckblickGetrennt":
        "lernreise-tagesziel tag-kurz frei-titel frei-einstieg frei-start frei-frage frei-antwort "
        "frei-schliessen frei-pruefen frei-stand frei-loesung frei-rueckkehr",
    "testWortrundeNurGefilterteKarteSchreibstelleUndRueckweg":
        "wort-suche wort-runde-start wort-runde-platz wort-termin wort-runde-weiter "
        "wort-runde-titel nachversuch-zurueck wort-runde-ende",
    "testFrueheWortwiederholungErhaeltTerminNachNeustart":
        "wort-aufdecken wort-vergleichen wort-termin wort-liste wort-suche",
    "testWortrundeBernFranzoesischOhneUebertragungZumZweitenWort":
        "lernreise-kanton lernreise-zu-faechern wort-runde-start wort-runde-platz "
        "wort-runde-weiter wort-vorn wort-eingabe wort-liste",
}
REIHEN = {name: frozenset(werte.split()) for name, werte in WEGE.items()}
ZEIT = re.compile(r'^\s*t =\s*([0-9]{1,6})(?:\.([0-9]{1,3}))?s\s+(.*)$')
SCHRITT = re.compile(r'^(Tap|Find the|Checking existence of) [\x60]?"([a-z0-9-]+)"(?= |[\x60]|$)')
FALL = re.compile(r"^Test Case '-\[(ChnobelUITests\.\w+) (\w+)\]' (started|passed|failed|skipped)\b")
KLASSE = "ChnobelUITests.LernmaterialUITests"


class Beobachtung:
    def __init__(self):
        self.fall = None
        self.neu()

    def neu(self):
        self.taste = self.suche = None
        self.zeit = self.beginn = None
        self.gesten = self.abfragen = 0

    def bericht(self):
        if not self.fall or self.taste is None and self.suche is None:
            return None
        return dict(methode=self.fall, taste=self.taste, letzteSuche=self.suche,
                    suchvorgänge=self.abfragen, wischversuche=self.gesten,
                    abstandMS=None if self.beginn is None else self.zeit - self.beginn)

    def lesen(self, text):
        m = FALL.match(text)
        if m:
            antwort = self.bericht() if (m[1] == KLASSE and m[2] == self.fall
                                        and m[3] == "failed") else None
            self.neu()
            self.fall = m[2] if m[1] == KLASSE and m[2] in REIHEN and m[3] == "started" else None
            return antwort
        if self.fall is None:
            return None
        m = ZEIT.match(text)
        if not m:
            return None
        zeit = int(m[1]) * 1000 + int((m[2] or "").ljust(3, "0"))
        if self.zeit is not None and zeit < self.zeit:
            self.neu()
        self.zeit = zeit
        meldung = m[3]
        if meldung.startswith("Press Target Application ") and ", then drag to " in meldung:
            self.gesten += 1
        aktion = SCHRITT.match(meldung)
        if meldung.startswith("Tap "):
            self.neu()
            if aktion and aktion[2] in REIHEN[self.fall]:
                self.taste = aktion[2]
                self.beginn = self.zeit = zeit
        elif aktion and aktion[2] in REIHEN[self.fall] and aktion[2] != self.taste:
            self.suche = aktion[2]
            self.abfragen += 1
        return None
