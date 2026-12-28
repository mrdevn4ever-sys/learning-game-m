# Tagesziel wählen, pausieren und wiederholen

Stand 28. Dezember 2026 · [Zuordnung je Kanton, Klasse und Abschnitt](tageswege.tsv)

## Im Reiseheft

**Lernreise → Mein Tagesziel** öffnet einen Vorschlag mit Begründung. Über die Fachwahl oder die Themenliste können Kinder selbst entscheiden. Der Einstieg und die Knacknuss sind bei jedem Thema wählbar. Kinder können ihren Weg laut erklären, aufschreiben oder zeichnen. Erst beim eigenen Vergleich erscheint ein möglicher Weg. Gerade bei offenen Fragen kann eine andere Lösung ebenfalls passen.

Zum Beispiel soll in Klasse 1 für jede Puppe ein Bett gefunden werden. In der Knacknuss passen je zwei Häschen unter einen Schirm. Ein fünftes kommt dazu. Die Zeichnung hilft zu erklären, warum die zwei Schirme dann nicht ausreichen. Die [Kurzaufgabe](freifragen.md) über Billette und die verknüpfte Lernstation bleiben eigene Aufgaben mit eigenen Einträgen.

**Pause** bewahrt den Auftrag und den Zustand des Beispielvergleichs im Bildprofil. Ein Entwurf verschwindet. Ein Datumssprung beendet die Aufgabe nicht. Beim Wechsel der Klasse oder des Kantons bleibt das bisherige Blatt im ursprünglichen Angebot offen. **Ohne Angabe beenden** verwirft die laufende Arbeit nach Bestätigung. Eine frühere Wiederholung bleibt dabei erhalten.

## Wie der Vorschlag entsteht

Die [Auswertung](../../produkt/Packages/Sources/TaskEngine/Tagesidee.swift) folgt den bestätigten Einträgen in ihrer tatsächlichen Reihenfolge. Sie vergleicht Ereignisse der gleichen Klasse im gleichen Kanton des Bildprofils. Der letzte passende Eintrag zu einem Ziel bestimmt den angezeigten Grund. Eine nicht bestätigte Wahl löst keine neue Empfehlung aus.

| Letzte Beobachtung | Vorschlag |
|---|---|
| Übungsweg | Eine abweichende Antwort oder eine geöffnete Hilfe führt zum Einstieg. Nach passender Wahl oder Eingabe ohne diese Signale ist eine Knacknuss möglich. |
| Zusatzfragen zum Übungsweg | Eine eigene Angabe oder bestätigte Antwort kann den Vorschlag ändern. Bei einer abweichenden Zusatzantwort leitet die App zum Auftrag, zum einzelnen Schritt oder zum Vergleich der Situationen zurück. |
| Erste Kurzantwort wich ab, es gab eine Hilfe, einen Vorlesewunsch, einen eigenen Vergleich oder angegebene Unsicherheit | Mit dem Einstieg arbeiten. Auch nach Korrektur bleibt der erste Versuch erkennbar. |
| Erste Kurzantwort passte ohne diese Signale | Knacknuss wählen und den Weg erklären. |
| Modulantwort mit geöffnetem Kartentipp oder unpassende Wahl | Einstieg mit einem anderen Beispiel. |
| Passende Modulwahl ohne Kartentipp | Eine eigene Anwendung versuchen. |
| Kontrollfrage der verbundenen Station | Bei Abweichung, Hilfe, angegebener Unsicherheit oder Übungsbedarf Einstieg. Sonst Knacknuss. |
| Eigene Angabe zum Tagesziel | Nach «Ich konnte meinen Weg erklären» nach drei Tagen wiederholen. Bei Übungswunsch oder Unsicherheit nach einem Tag. |

Fällige Tagesziele stehen zuerst, in der Reihenfolge der Termine. Danach kommen empfohlene Einstiege, schwierigere Anwendungen, weitere Themen und bereits bearbeitete Tagesaufträge. Eine bekannte Frage kann nochmals erscheinen. Das Heft weist auf einen bereits geöffneten Tagesauftrag hin. Neue Aufgaben können jederzeit frei gewählt werden. Die Frist beginnt mit der freiwilligen Angabe. Sie ist ein Übungsvorschlag auf Basis der Geräteuhr. Bei einem Rücklauf oder fehlender Zeit wird kein zuverlässiger Abstand behauptet. Die Abstände [im Modultest](modultransfer.md) und [in den Stationen](stationsweg.md) bleiben eigenständig.

## Zwischen den Aufgaben wechseln

«Zum Übungsweg mit vier Aufgaben» öffnet direkt denselben Abschnitt, ohne eine Abgabe auszulösen. «Was ich schon probiert habe» zeigt den [gemeinsamen Rückblick](familienziele.md). Wer vom Übungsweg, von der Kurzaufgabe oder von der Station zurückkommt, kann beim gewählten Thema bleiben, auch wenn eine Antwort die Sortierung ändert.

Bei den Tagesideen gelten nur die Bestätigungen des gewählten Kantons. Beim eigenen Vorschlag im Übungsweg wird die letzte Modulantwort ebenfalls zuerst nach Kanton gefiltert. Eine neuere Modulwahl in Bern kann damit die frühere Wahl in Luzern weder verdecken noch ersetzen. Ein bereits begonnenes Übungsblatt bleibt beim Wechsel weiterhin erreichbar. Für gleichlautende Übungsaufgaben weist die Detailansicht auf eine letzte Abgabe im anderen Kanton hin.

## Abgleich der Lernangebote

Die [155 Paare](../../produkt/inhalte/lernreise/tageswege-v1.json) enthalten 310 verschiedene Aufgaben, ebenso viele Beispielwege und 155 Erklärungen für die Verknüpfung. Sie decken 147 Abschnitte der Lernreise ab. Für die acht fremdsprachigen Abschnitte, die in beiden Profilen angeboten werden, unterscheiden sich erste und zweite Fremdsprache. Jeder dieser Abschnitte hat zwei eigene Paare. In den Klassen 3 und 4 ist nur die jeweils erste Fremdsprache im Angebot.

| Profil | Abschnitte | Erste Fremdsprache | Zweite Fremdsprache |
|---|---:|---|---|
| Luzern | 142 | Englisch | Französisch |
| Deutschsprachiges Bern | 143 | Französisch | Englisch |

Die [Tabelle](tageswege.tsv) weist für jede Verbindung die Station, ihren Stufencode und die Fundstelle im kantonalen Register aus. Die Klasse bezieht sich auf die Platzierung in Chnobel. Manche Verbindungen wechseln bewusst die Tätigkeit. Für Zusammenleben und Umwelt führen sie in eine passende NMG- oder Medienstation. Der Code beschreibt den Teilbezug der Station. Er bescheinigt keine vollständige Bearbeitung der Kompetenz durch das Tagesziel. Die unabhängige inhaltliche Beurteilung der Verbindungen steht aus.

## Gegenproben und Korrekturen

- [Katalogprüfung](../../produkt/werkzeuge/lernreise/tageswege.py) und [Negativtests](../../produkt/werkzeuge/lernreise/test_tageswege.py) gleichen beide Sprachfolgen, Klassen, Texte, Quellen und das Swift-Paket ab.
- Die [Ablaufproben](../../produkt/Packages/Tests/TaskEngineTests/TageswegTests.swift) öffnen in jedem der beiden Angebote nach beiden Aufträgen die zugeordnete Station. Die [Speicherproben](../../produkt/Packages/Tests/TaskEngineTests/TagesheftTests.swift) prüfen auch nach einem Neustart die Trennung der Bildprofile und alte Journalformen.
- Die [fünf Stationsproben](../../produkt/Packages/Tests/TaskEngineTests/StationswechselTests.swift) betreffen Bündel mit 45 Heften, eine neue Kartenrunde mit 26 Karten, eine vollständige Wochenliste, den gemeinsamen Schlusston und die Dauer einer Achteltriole. Die bisherigen Vergleichsschlüssel und Kontrollfragen blieben erhalten. Die Wortwahl «Viertelschlag» wird im Lerntext als ein ganzer Schlag von der Länge einer Viertelnote erklärt.
- Die beiden [Bildschirmfälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen den Wiederanlauf bis zur Station sowie den Wechsel von einer Kurzantwort zu einer frei gewählten Schwierigkeit. Zur Abnahme sind die Ausführung auf dem Apple-Runner und die Zugänglichkeitsprüfung erforderlich.
