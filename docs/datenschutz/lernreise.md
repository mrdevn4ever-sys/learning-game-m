# Datenfluss der Lernreise

Stand 23. Dezember 2026. Dieser Entwicklungsstand ist für synthetische Bildprofile vorgesehen. Die technische Bestandsaufnahme umfasst die Lernreise. Die Gesamtprüfung von App, Betriebssystem, TestFlight und Kinderbereich steht aus.

## Was wird gespeichert?

| Daten | Ort | Zweck und Grenzen |
|---|---|---|
| Aktives Bildprofil, letzte Station und Reisemittel | Bestehendes lokales Lesezeichen | Rückkehr in das Heft. Die Station Lernreise hat eine eigene Kennung. |
| Kanton, Klasse, Runden, Auswahl einschliesslich später geänderter Zwischenwahlen, Tipps, Vorlesewunsch, Abgaben und Gerätezeit jedes Schritts | Im lokalen Anwendungsordner unter `Lernreise/<Bildprofil>.json` | Offene Runden wiederherstellen und bestätigte Antworten anzeigen. Drei feste Bildkennungen, keine Klarnamen. |
| Einstellung zur Handschrift, gewähltes Zeitlimit, bei aktiver Begrenzung auch Schweizer Kalendertag und verbrauchte Sekunden | Im geschützten Lesezeichen je Bildprofil | Tageslimit beim Neustart erhalten. Keine Standortabfrage. Rückbuchung des unverbrauchten Anteils beim Pausieren. |
| Handschrift und erkannte Zeichen | Zeichnungen, Vorschläge und bestätigte Zeichen im Arbeitsspeicher der Blattansicht | Beim Schliessen wird das Blatt verworfen. Die Lernreise erhält nur auf Wunsch die Position einer der angebotenen Antworten. Das Journal unterscheidet daher keine Eingabemethoden. |
| Bibliothek, Lektion und Entwürfe | Klassenwahl im Katalog, Leseabstand, Text, Zeichnung, Punkte und Bruchstreifen im Zustand der Ansicht | Kein Speichern dieser Eingaben durch die Lernreise. Seitenwechsel verwirft den Entwurf. Die Wahl einer anderen Klasse im Katalog lässt das Spielprofil unverändert. |
| Hilfe aus der Spielkarte | Vor einer Abgabe wird die vorhandene Tippaktion gespeichert, wenn noch kein Tipp offen ist. | Die Lektion erfährt weder die Auswahl noch die Bewertung. Keine einzelnen Öffnungen von Teilschritten, Klangspuren oder Vergleichen im Bericht. Nachträgliches Nachschlagen ändert die Abgabe nicht. |
| Musik und Fremdsprachen | Lokale Tonsynthese und installierte Systemstimmen | Nur die festen Vorlagen werden wiedergegeben. Die Entwürfe werden weder vorgelesen noch als Aufnahme gespeichert. Keine automatische Aussprachebewertung. |
| Anweisungen und vorgelesene Texte | Installierte Systemstimme, soweit verfügbar | Die App verarbeitet eine kurze synthetische Tonspur im Speicher und verwirft sie beim Stoppen. Sie schreibt keine Tondateien und benötigt keinen Mikrofonzugriff. |
| Bericht | Bewusst gewählter Speicherort über den Systemdialog | Text mit Fragen, bestätigten Antworten, Erklärungen, sekundengenauen UTC-Zeitstempeln, Klasse, Kanton, Kartenkennung und gewählten Hilfen. Keine offenen Entwürfe, Profil- oder Kindernamen, Rohhandschrift oder Tondateien. Aufgabentexte enthalten erfundene Namen. |

Das Journal wird nach jedem angenommenen Schritt in einer gemeinsamen Warteschlange gespeichert. Der iOS-Pfad verlangt vollständigen Dateischutz und schliesst den Ordner vom Backup aus. Vor der Auswertung werden Profil, Format, Prüfsumme und die Folge der Aktionen geprüft. Die Prüfsumme dient der Erkennung beschädigter Daten. Ein widersprüchlicher Stand blockiert die Fortsetzung, bis der Nutzer erneut lädt oder das betroffene Journal ausdrücklich löscht.

## Zugriff und Löschung

Das Bildprofil ist eine Auswahlhilfe. Alle Nutzer desselben entsperrten iPads können die Profile wechseln und die letzten 20 Antworten ansehen. Die Anzeigebegrenzung kürzt weder das Journal noch den vollständigen Bericht. Für Löschen und Export ruft die App die Systemabfrage des Gerätecodes auf. Der Code selbst wird nicht von Chnobel verarbeitet. Ein gemeinsam bekannter Code unterscheidet Kinder und Erwachsene nicht. Ohne bestätigten Code gibt es keinen Export und keine Löschung über diese Funktionen.

Beim Verlassen der Lernreise oder beim Wechsel in den Hintergrund wird die laufende Codeabfrage verworfen. Der Export liest das Journal erneut und bricht ab, wenn sich der Stand inzwischen geändert hat. Die Übergabe an den Dateidialog und das Verhalten beim App-Wechsel sind auf dem Gerät noch zu prüfen.

Das Zurücksetzen betrifft nur die Lernreise des gewählten Bildprofils einschliesslich Pausen und früherer Klassen. Die eigenständigen Heftseiten, das allgemeine Lesezeichen sowie bereits exportierte Dateien sind davon getrennt. Wer einen Cloudspeicher im Dateidialog auswählt, kann damit den Bericht ausserhalb des Geräts ablegen. Der Dateidialog muss auf einem realen Gerät geprüft werden.

## Einstellungen für Erwachsene

Der Einstieg im Reiseheft prüft den Gerätecode. Die Sitzung für Einstellungen endet im Hintergrund oder nach einer Minute. Das freiwillige Zeitlimit gilt für das jeweils gewählte Bildprofil, einschliesslich der Startseite. Unbegrenzte Profile erfassen keine weitere Zeit. Die App verbucht höchstens fünf Sekunden im Voraus. Ein erzwungenes Ende kann diesen Rest kosten. Bei einem regulären Wechsel in den Hintergrund oder zu einem anderen Profil rechnet die App den ungenutzten Anteil zurück. Der Tageswechsel richtet sich nach der Schweizer Zeit. Zurückstellen der Uhr erzeugt kein zusätzliches Zeitbudget. Eine vorgestellte Uhr, die Wahl eines anderen Bildprofils oder die Kenntnis des Gerätecodes begrenzen den Schutz. Gleichzeitige Fenster und die Dateisperre des Geräts sind separat zu prüfen.

## Versionswechsel

Das Journal rekonstruiert die sichtbare Auswahl aus Aktionsfolge, Kartennummer und Index. Ändern sich Reihenfolge, Lösung, Texte oder der Algorithmus für eine vorhandene Kennung, kann eine alte Auswahl ihre Bedeutung verlieren. Deshalb brauchen solche Änderungen eine neue Version und einen expliziten Übergang. Die alte Mathematikaktion bleibt für wiederhergestellte Runden verfügbar. Neue Runden verwenden die Klassenauswahl. Die Zusatzrunden haben eine eigene Aktion. Die bisherigen Karten, Antwortpositionen und Pausen behalten ihre Bedeutung. Die Einstellungen und Zeitangaben sind ein optionaler Teil des Lesezeichens. Alte Bildprofile beginnen ohne Limit und mit eingeschalteter Vorschau.

## Vor Freigabe zu prüfen

- Wiederherstellung älterer App-Daten, gesperrtes Gerät, Gerätecode deaktiviert, Dialogabbruch und App-Wechsel während der Abfrage.
- Backup-Ausschluss, lokale Dateirechte, Vorschauen, Diagnoseprotokolle, Testberichte und auf dem Gerät vorhandene Sprachressourcen bei ausgeschaltetem Netz.
- Vollständige Löschfunktion für alle zu einem Profil gehörenden Daten, einschliesslich Schlüsselbund und aller getrennten Heftseiten. Schutz der Berichte und der Zeitlimiten für den Erwachsenenbereich.
- Gesamte Datenschutz- und Rechteprüfung vor dem internen Build. Die vorliegende Liste enthält keine Rechtsfreigabe.
