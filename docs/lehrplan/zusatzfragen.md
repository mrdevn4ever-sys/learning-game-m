# Zusatzfragen zu allen 147 Übungszielen

Unter **Lernreise → Meine Übungswege** ein Ziel und eine Aufgabe öffnen. Nach einer bestätigten Antwort zeigt Chnobel die ursprüngliche Frage, den Vergleich und die Erklärung. Im Abschnitt **Deine Zusatzfragen** kann das Kind eine kurze Frage wählen. Es darf beim ursprünglichen Lernweg bleiben, eine andere Frage wählen oder pausieren.

## Ein Beispiel aus der 1. Klasse

Bei den zwei Häusern mit je drei Fenstern gibt ein Kind 9 ein. Die App kennt den eingegebenen Wert nur bis zum Vergleich. Im Heft bleibt die Information, dass die Zahl von beiden Vergleichswerten abweicht.

| Mögliche nächste Frage | Was sie unterscheidet |
|---|---|
| Was ist beim Verdoppeln von drei Sternen zu zeichnen? | Zu jedem Stern gehört ein weiterer. Einfach immer zwei dazuzuzeichnen ist eine andere Anweisung. |
| Links liegen sechs Nüsse, rechts gleich viele. Wie viele liegen rechts? | Das Kind unterscheidet die Grösse einer Gruppe von der Gesamtzahl. |
| Drei kurze und zwei lange Töne erklingen. Ein Echo wiederholt alle einmal. Wie viele Töne sind es insgesamt? | Ein anderes Beispiel verbindet das Zusammenzählen und Verdoppeln. Das Ergebnis lässt den eigenen Weg offen. |

Vor der ersten Zusatzfrage kann das Kind freiwillig angeben, ob es etwas anderes eingeben wollte, den Auftrag anders verstanden hat, einen Schritt üben möchte oder noch unsicher ist. Die Angabe muss bestätigt werden. Sie steht als eigene Angabe im Reisebuch. Die ursprüngliche Antwort wird weder gelöscht noch umgedeutet.

Ein anderer Zahlenwert führt bevorzugt zu einem einzelnen Schritt. Bei der hinterlegten Gegenantwort geht es zuerst um den Auftrag. Nach einer Antwort ohne geöffnete Hilfe, die zum Vergleich passt, steht eine neue Situation an erster Stelle. Die Empfehlung bezieht auch den Wunsch des Kindes und den letzten Vergleich ein. Sie ermittelt keine Fehlerursache. Die Reihenfolge ist frei wählbar. Der erste Tipp ist auf jeder neuen Frage wieder geschlossen.

## Wiederaufnahme und Auswertung

- Jede der drei Fragen kann einmal pro bestätigtem Versuch geöffnet werden. Bei einer späteren Begegnung bleibt erkennbar, dass die Frage schon gezeigt wurde. Die Wahlpositionen wechseln. Ein erneutes Öffnen allein zählt nicht als richtige Antwort.
- Bei unbekanntem Wortlaut erfolgt keine Bewertung. Bei den 95 Fragen mit zwei ganzzahligen Antworten akzeptiert die App eindeutige ganze Zahlen und korrekt gruppierte Tausender. Innere Zeilenwechsel, Tabulatoren und gemischte Angaben bleiben offen.
- Das Kind kann von der Tastatur zur Wahl und zurück wechseln. Eine angetippte Option ist keine Abgabe. Eine Rückkehr zur Eingabe wird als Unterstützung vermerkt. Die frühere Anzeige lässt sich durch einen Neustart nicht entfernen.
- **Zum Ziel** und **Schliessen** unterbrechen die Arbeit. Textentwürfe, eine noch nicht bestätigte Wahl und Skizzen bleiben flüchtig. Die begonnene Zusatzfrage, der geöffnete Tipp, der Vorlesewunsch und die gewählte Eingabeart lassen sich im selben Bildprofil wieder aufrufen. **Frage ohne Antwort auslassen** braucht eine Bestätigung und erzeugt keine Auswertung.
- Die letzte zugehörige Hauptantwort pro Kanton und Teil bleibt auffindbar. Eine offene Zusatzfrage in Luzern geht beim Bearbeiten desselben Ziels in Bern nicht verloren. Die Empfehlung zur jüngsten Aufgabe wird nicht neben einer älteren Antwort als Rückmeldung ausgegeben.
- Für den [Übungsabstand](uebungswege.md) zählt die letzte Übung, Anwendung oder Wiederholung. Bei einer eigenen Angabe, Hilfe oder abweichenden Antwort zu dieser Aufgabe verkürzt sich die Frist auf einen Tag ab der ursprünglichen Abgabe. Eine bereits fällige Wiederholung bleibt fällig. Eine Zusatzfrage allein verlängert die Frist nie. Der Einstieg und Rückfragen zu überholten Versuchen verändern diesen Termin nicht. Ein Termin jenseits des unterstützten Zeitbereichs bleibt offen.

## Umfang und Entwicklungsprüfung

Die Zusatzfragen verwenden die bestehenden Abschnittskennungen. Sie vermehren die Lehrplanstufen nicht. Für die beiden Profile gelten 142 und 143 Ziele. Die Auswahl der Fremdsprachen richtet sich nach Klasse und Kanton.

| Inhalt | Ziele | Zusatzfragen |
|---|---:|---:|
| [Mathematik und Sprachen](../../produkt/inhalte/lernreise/zielprobe-sprachezahl-v1.json) | 48 | 144 |
| [Natur, Medien und Zusammenleben](../../produkt/inhalte/lernreise/zielprobe-welt-v1.json) | 43 | 129 |
| [Musik, Gestalten, Technik und Bewegung](../../produkt/inhalte/lernreise/zielprobe-praxis-v1.json) | 56 | 168 |
| **Gesamt** | **147** | **441** |

Der [Generator](../../produkt/werkzeuge/lernreise/zielproben.py) prüft Aufbau, Kennungen, Wortlaut, Antworten und Übereinstimmung mit dem eingebetteten Stand. Keine Frage hat den gleichen normalisierten Wortlaut wie eine der 588 bisherigen Übungen oder 294 Modulfragen.

Die [separaten Antworten](../../steuerung/werkzeuge/lernreise/zielprobe-zweitantworten.json) wurden ohne Lösungsschlüssel anhand von Frage und beiden Optionen ermittelt. Nach der ersten Übereinstimmung wurden 20 Fragen sprachlich oder inhaltlich präzisiert und erneut separat gelöst. Beispielsweise war bei der Frage zu den Lautstärken eine weitere ganze Zahl zulässig. Die neue Aufgabe lässt nur noch eine ganze Stufe zwischen 3 und 5 zu. Die [Gegenprobe](../../steuerung/werkzeuge/lernreise/zielprobevergleich.py) erkennt alle 441 einzeln vertauschten Schlüssel.

Der [gesonderte Swift-Lauf](../../steuerung/werkzeuge/lernreise/Zielprobenlauf.swift) nutzt die Zweitantworten als Erwartungswerte. Für die 855 Vorkommen in beiden Profilen vergleicht er Texteingabe und Wahl getrennt.

| Geprüfte Fälle | Abweichungen |
|---|---:|
| Passende Antworten ohne Bestätigung | 0 von 1’710 |
| Abweichende Antworten mit unberechtigter Bestätigung | 0 von 1’710 |
| Unklare Eingaben mit einer Bewertung | 0 von 3’420 |

Das sind offene, synthetische Fälle. Die Zahlen erlauben keine Aussage über beliebige Formulierungen, Fehler bei echten Kindern oder die Wirkung des Unterrichts. Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/ZielprobeTests.swift) spielen auch veraltete Aktionen, Kantonwechsel, Gerätezeiten und Neustarts durch. Zwei [iPad-Tests](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen den Eingabewechsel vor einem Neustart sowie den Rückblick auf einen früheren Versuch. Die Ausführung auf der Apple-Plattform und die unabhängige fachliche Prüfung sind getrennt nachzuweisen.
