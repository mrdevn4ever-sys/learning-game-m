# Zwei Rückfragen vor der Korrektur

Stand 28. Dezember 2026

Sechs Kinder möchten in den Zoo. Fünf Billette sind da. Wer «5» einträgt, erhält eine Rückmeldung zur gesuchten Anzahl. Das Kind kann direkt korrigieren oder «Wo hakt es?» öffnen. Die erste Rückfrage prüft, welche Kinder zu zählen sind. Die zweite nutzt eine kleinere Gruppe. Nach der Wahl ist noch ein eigener Tastendruck nötig. Erst dann zeigt Chnobel die passende Antwort und den Grund.

Solange eine Rückfrage offen ist, bleibt der automatische Hinweis zur ersten Abgabe verdeckt. Beim Billettbeispiel könnte er sonst die gesuchte Gruppe nennen. Ein vorher gesehener Hinweis kann die Wahl trotzdem beeinflussen. Der Rückblick kennzeichnet diese Grenze. Eine gelungene Korrektur ändert die erste Abgabe nicht.

## Geltungsbereich

Die [294 Rückfragen](../../produkt/inhalte/lernreise/klaerungen-v1.json) beziehen sich paarweise auf die [147 Kurzaufgaben](freifragen.md). Die konkrete Aufgabenstellung entscheidet über den Inhalt. Ein Abschnittstitel allein reicht dafür nicht. Dieselbe Aufgabe kann in beiden Kantonen auftreten. 285 Wege in den Klassen 1 bis 6 führen zu diesen 147 Aufgaben.

| Situation | Reaktion |
|---|---|
| Unbekanntes Wort oder ungültiges Eingabeformat | Keine Wertung, keine Rückfrage aufgrund eines vermuteten Fehlers. |
| Erste bestätigte, abweichende Kurzantwort | Kurzer Prüfschritt. Der optionale Tipp und das Beispiel bleiben getrennt. Eine Korrektur ist ohne Zusatzfragen möglich. |
| Eigene Angabe vor der ersten Rückfrage | Das Kind kann eine andere Eingabeabsicht, ein anderes Verständnis, den Wunsch nach einem kleinen Schritt oder Unsicherheit angeben. Die Angabe bleibt als solche erkennbar. |
| Frage geöffnet | Eine vorläufige Wahl lässt sich ändern. Die Taste «Wahl prüfen» bestätigt. Der Vorlesewunsch für die deutsche Fassung bleibt getrennt. |
| Geöffnete Frage im Prüfheft schliessen | Die Aufgabe bleibt offen. Beim erneuten Öffnen fehlt eine unbestätigte Wahl. Im Hausaufgabenbereich wird die gesamte Übung beim Verlassen verworfen. |
| Ohne Antwort zurück zur Kurzaufgabe | Diese Frage gilt als ausgelassen. Die andere bleibt erreichbar. Eine ausgelassene Frage erhält keine Bewertung. |
| Korrektur oder eigener Lösungsvergleich | Der erste Versuch bleibt erhalten. Für eine weitere Korrektur wird ein neuer Versuch eröffnet. Die Reihenfolge der beiden Möglichkeiten wechselt beim nächsten Versuch. |

Die [Tagesempfehlung](tagesziele.md) kann an eine bestätigte abweichende Wahl zum Auftrag oder zur Grundlage anknüpfen. Eine eigene Angabe bleibt von der beobachteten Wahl getrennt. Eine nur geöffnete Wiederholung löscht den bisherigen Befund nicht. Blättern, Vorlesen oder Auslassen allein verdrängen keine jüngere Antwort aus der Station. Selbst zwei passende Wahlen belegen keine Ursache des ersten Fehlers. Es gibt keine Note oder dauerhafte Einstufung.

## Lesefenster

Über «In kleinen Teilen lesen» lässt sich der schon angezeigte Text stückweise lesen. Die Taste steht bei Lektionen, Spielkarten, Stationsauftrag und Stationsfrage, Übungsweg und Zielprobe, Tagesziel, Kurzaufgabe und Rückfrage bereit. Im Lernmaterial übernimmt sie nur den jeweils freigegebenen Lesestoff. Die Einstellungen für grössere Schrift, Wort- und Zeilenabstand sind einzeln schaltbar. Das Fenster nimmt keine Eingaben zur Lösung entgegen und verbucht keinen Versuch.

Der [Textteiler](../../produkt/Packages/Sources/TaskEngine/Lesestreifen.swift) erhält den Quelltext samt Leerzeichen und Umbrüchen. Er bevorzugt Satzgrenzen und schützt unter anderem Zahl mit Einheit sowie zusammengehörige Rechenausdrücke. Der zusätzliche Abstand gilt nur für die sichtbare Fassung. Für VoiceOver wird der Teil ohne zusätzliche Leerzeichen über die bestehende Sprechfassung ausgegeben. Die Position ist über die Bedienungshilfe verstellbar. Die Trennung ist regelbasiert. Die Verständlichkeit der Abschnitte muss mit Kindern geprüft werden.

## Überprüfung

- [Katalogabgleich](../../produkt/werkzeuge/lernreise/klaerungen.py) mit [separaten Wahlen](../../steuerung/werkzeuge/lernreise/klaerantworten-v1.json) aus dem Fragetext und zwei in wechselnder Reihenfolge vorgelegten Möglichkeiten. Nach Korrektur mehrdeutiger Stellen stimmen 294 Wahlen überein. Die [Gegenproben](../../produkt/werkzeuge/lernreise/test_klaerungen.py) verändern 1’323 Paardaten und 5’880 Fragefelder oder Zuordnungen.
- [Beide Versuche und Antwortpositionen](../../produkt/Packages/Tests/TaskEngineTests/KlaerungTests.swift), [Speichern, Konflikte und Profilwechsel](../../produkt/Packages/Tests/TaskEngineTests/KlaerjournalTests.swift), [Reihenfolge der Empfehlungen](../../produkt/Packages/Tests/TaskEngineTests/TagesfolgeTests.swift) und [Texttreue](../../produkt/Packages/Tests/TaskEngineTests/LesestreifenTests.swift).
- [Oberflächenfälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für Neustart mit vorläufiger Wahl, Auslassen, Korrigieren, Lesefenster und Trennung des Zahlenhinweises vom Tipp. Die Geräteprüfung einschliesslich grösster Schrift, Tastatur, Schaltersteuerung und VoiceOver steht noch aus.

Die technischen Gegenproben ersetzen keine unabhängige Fachprüfung. Sie belegen weder die Diagnose eines Fehlertyps noch den Lernerfolg. Die Zuordnung zum Lehrplan bleibt ein Teilbezug.
