# Hier weitermachen

**Lernreise → Hier weitermachen** führt zur zuletzt bearbeiteten offenen Aufgabe im gewählten Bildprofil, Kanton und Schuljahr. Unter **Weitere offene Aufgaben** stehen die übrigen Unterbrüche. Ab sieben Einträgen lässt sich die Liste nach dem angezeigten Titel durchsuchen. Ein Wechsel der Klasse oder des Kantons ändert die Liste. Er löscht keine Arbeit. Die Schaltflächen für normale Fachstarts und die bisherigen Kartenpausen bleiben erhalten.

Über [Heute wiederholen](wiederblick.md) sind die fälligen Aufgaben der einzelnen Hefte erreichbar. Wer den ersten Satz eines Satzpaars schon verglichen hat, findet den zweiten dort unter «Weiter».

## Was nach dem Schliessen wieder erscheint

| Einstieg | Gespeicherter Stand | Was das Kind noch selbst macht |
|---|---|---|
| Karten, Vertiefung, Wiederholung und Modultest | Dieselbe Runde und Kartenreihenfolge mit Tipp, Wahl oder bereits bestätigter Antwort | Wahl bei Bedarf ändern und bestätigen oder nach einer Rückmeldung weitergehen |
| [Ausflug nach Luzern](luzernfahrt.md) | Reisemittel, Halt, Tipp, offene Wahl oder bestätigter Vergleich und vorbereitete Buchseite | Weiterfahren oder auf der Karte den Weg wechseln. Seite und Ort selbst auswählen und bestätigen. |
| Bilder entdecken | Bildaufgabe, Hilfe, Wahl und erster oder zweiter Durchgang | Punkte neu markieren, offene Wahl bestätigen |
| Tagesziel | Gewählter Auftrag mit bereits geöffnetem Beispielweg | Weiterarbeiten, einschätzen oder ohne Angabe beenden |
| Übungsweg | Genauer Teil und gegebenenfalls die offene Zusatzfrage, einschliesslich Hilfen | Zahl oder Text neu eingeben, alternativ die Wahl öffnen |
| Selbst antworten | Hilfestufe, bestätigter Befund, Klärungsfrage oder offener zweiter Vergleich | Entwurf neu schreiben, bei Bedarf vergleichen und freiwillig einschätzen |
| Jahresauftrag | Hilfen, Kontrollwahl, Vergleich, Pause oder zweiter Auftrag | Zeitpunkt des zweiten Versuchs selbst wählen |
| Lernstation | Auftrag, Kontrollfrage, [eigenes Blatt](stationsweg.md) mit Hilfen und gewählter Arbeitsform vor oder nach dem Vergleich, auch beim erneuten Abruf | Text oder Zeichnung bei Bedarf neu erstellen. Selbst vergleichen oder ohne Einschätzung abschliessen. |
| Medienlabor | Auftrag mit geöffneten Hilfen | Unbestätigte Wahl erneut treffen. Skizze und Übungsgerät bleiben flüchtig |

Ein unmittelbar laufender Karten- oder Plättchenversuch hat Vorrang vor der Auswahl. Ein abgeschlossener Bilddurchgang ist über das Bildspiel einsehbar. Bereits abgegebene Einzelbeobachtungen der Sprachkarten und Werkstatttermine sind keine unterbrochenen Aufgaben. Hausaufgabenblatt, Forscherheft und Schreibheft verwenden eigene Speicher. In der Liste stehen keine Texte oder Skizzen daraus.

Für die [Kurzaufgaben](freifragen.md) wird im Rückblick zwischen noch offener Korrektur und letzter abgeschlossener Aufgabe unterschieden. Nach dem Öffnen einer zweiten Lösung kann eine freiwillige Einschätzung noch ausstehen. Sie ist über den Rückblick erreichbar. Ein erneuter Start ist eine eigene Entscheidung. Der Wiederholungstermin im [Tagesziel](tagesziele.md) eröffnet keinen Versuch.

## Zuordnung und Grenzen

Der [Index](../../produkt/Packages/Sources/TaskEngine/Weiterlernen.swift) entsteht im Arbeitsspeicher aus angenommenen Schritten des bisherigen Journals. Seine Reihenfolge folgt der Speicherung, auch bei gleichen oder rückläufigen Uhrzeiten. Der Einstieg vergibt keine Punkte, ändert keinen Abgabetermin und erzeugt keine Antwort. Für eine Kartenpause gilt weiterhin die bestehende Aktion zum Fortsetzen. Alle anderen Schaltflächen zeigen vorhandene Blätter. Eine in einem anderen Kanton begonnene Hauptaufgabe im selben Übungsteil bleibt dort erreichbar. Die Teilwahl nennt den ursprünglichen Kanton. Auch wenn dort schon eine neue Hauptaufgabe läuft, bleibt die eigene Zusatzfrage erhalten.

- [Gemischte Hefte](../../produkt/Packages/Tests/TaskEngineTests/WeiterlernenTests.swift) prüfen die Ablage nach jedem Schritt, ein zweites Bildprofil, den Wechsel von Klasse und Kanton, doppelte und ältere Pausen, abgewiesene Schritte und eine zurückgestellte Uhr. Je vier Teile der 142 Luzerner und 143 Berner Ziele ergeben 1’140 Durchläufe mit Zusatzfragen. Die 64 verschiedenen Jahresaufträge ergeben 124 kantonale Fälle.
- [Stations- und Laborprüfung](../../produkt/Packages/Tests/TaskEngineTests/StationspauseTests.swift) durchläuft 1’281 Stationen je Kanton mit zweitem Vergleich und neuem Versuch, zusammen 1’405 verschiedene Codes. 21 Medienaufträge je Kanton prüfen identische Aufgabennummern in zwei getrennten Heften desselben Bildprofils. Ein langes Journal mit allen Stationen und Laboraufträgen wird erneut abgespielt.
- Fünf neue [iPad-Fälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen Bildwahl, ältere Modulrunde, Kantonswechsel, Zusatzfrage und Medienlabor. Noch ausstehend sind die native Ausführung, die unabhängige Sichtprüfung und die Bedienung mit VoiceOver und grossen Schriftgrössen. Die lokalen Ablaufprüfungen belegen keine Lernwirkung.
