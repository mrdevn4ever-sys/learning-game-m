# Datenfluss der Lernreise

Stand 27. Dezember 2026. Dieser Entwicklungsstand ist für synthetische Bildprofile vorgesehen. Die technische Bestandsaufnahme umfasst die Lernreise. Die Gesamtprüfung von App, Betriebssystem, TestFlight und Kinderbereich steht aus.

## Was wird gespeichert?

| Daten | Ort | Zweck und Grenzen |
|---|---|---|
| Aktives Bildprofil, letzte Station, Reisemittel, Schutz beim Wechsel, Revisionskennung und gegebenenfalls ein unterbrochener Löschauftrag | Bestehendes lokales Lesezeichen | Rückkehr in das Heft, Konflikterkennung und sichere Fortsetzung nach Abbruch. |
| Kanton, Klasse, Runden, Auswahl einschliesslich später geänderter Zwischenwahlen, Tipps, Vorlesewunsch, Abgaben und Gerätezeit jedes Schritts | Im lokalen Anwendungsordner unter `Lernreise/<Bildprofil>.json` | Offene Runden wiederherstellen und bestätigte Antworten anzeigen. Drei feste Bildkennungen, keine Klarnamen. |
| Einstellung zur Handschrift, gewähltes Zeitlimit, bei aktiver Begrenzung auch Schweizer Kalendertag und verbrauchte Sekunden | Im geschützten Lesezeichen je Bildprofil | Tageslimit beim Neustart erhalten. Keine Standortabfrage. Rückbuchung des unverbrauchten Anteils beim Pausieren. |
| Handschrift und erkannte Zeichen | Zeichnungen und Lesarten im Arbeitsspeicher des Ziffernblatts | Beim Schliessen wird das Blatt verworfen. Für Spielkarten erhält die Lernreise nur auf Wunsch die Position einer der angebotenen Antworten. Für den freien Rechenweg kann das Kind eine bestätigte Zahl mit Angabe zur Übernahme ins Eingabefeld kopieren. |
| Dein Rechenweg in Klasse 1 | Aktive Aufgabe und lokale Schritte einschliesslich der Ausgangsmengen, Bereitstellung, Verschiebungen, Hilfeanforderungen, Vorlesewunsch, Abgabe, Schliessen und Wiederholung im Journal | Das Heft rekonstruiert beim Öffnen die letzte Anordnung. Beim Schliessen ohne Abgabe bleiben die Materialschritte und angeforderten Hilfen im Journal. Die unbestätigte Zahl im Eingabefeld bleibt flüchtig. |
| Abgabe auf dem freien Rechenweg | Nur bestätigte Zahl oder Bild ohne Zahl mit Art der Eingabe, Kanton, Gerätezeit und Aufgabenkontext | Getrennte Kennzeichnung für Eingabefeld, Blatt, angenommene oder korrigierte Vorschläge sowie eine Bearbeitung nach dem Übernehmen. Der verworfene Erkennungsvorschlag wird nicht gespeichert. Bei einer gemischten Eingabe hat die Korrektur Vorrang. |
| Lernziele und Quellen im Reisebuch | Fest eingebautes Register ohne Angaben zum Kind | Filterung nach Kanton, Klasse und Fach. Die Quellen sind reine Textangaben ohne Aufruf eines fremden Dienstes. |
| Fragehilfe, Wortkarten und Rechenhilfe | Flüchtige Eingabe und ausgewählte Lernseite | Keine Speicherung durch Chnobel, keine Übermittlung, keine Verwendung im Reisebuch. Beim Hintergrundwechsel leert die Fragehilfe die aktuelle Frage. Systemtastatur und Diktat gehören zum Betriebssystem. |
| Jahresweg, Bruchwerkstatt und Matheatelier | Einstiegsantwort, Häkchen, Rechenwerte, aufgedeckte Musterwege und lokale Entwürfe | Freiwillige Angaben ohne Eintrag im Reisejournal oder Export. Bei Rückkehr zur Fach- oder Serienauswahl werden diese Ansichten verlassen. |
| Offene Anwendung, Werkstatt und Plättchen auf der Lernseite | Zeichnungen, Zahlen, Entwürfe, sichtbare Anordnungen und persönliche Überlegungen in der Ansicht | Das Aufgabenblatt selbst wird nicht wiederhergestellt. Nur im Kapiteltest des Prüfhefts gibt es eine getrennte Möglichkeit zum Eintragen. |
| Freiwillige Kapitelangabe | Nach «Angabe eintragen und schliessen» im Journal der Lernreise | Aufgabenkennung, eine von vier Angaben, geöffneter Tipp, Beispiel und Lesefassung sowie Gerätezeit. Das Journal liefert den Kanton. Titel, Klasse und Fach kommen aus dem Aufgabenkatalog. Keine automatische Bewertung des Werks. |
| Modultest | Kennungen der gezogenen Fragen, Aktionen einschliesslich einer begonnenen Wahl, Tipp, Tonwunsch, Überspringen und Bestätigung im Journal | Die reine Abgabe und der Verlauf der Bedienung sind getrennt. Eine übersprungene Aufgabe fehlt bei den bestätigten Antworten, kann mit Zwischenwahlen und Tipp im Journal stehen. |
| Schreibproben und offene Anschlussaufträge | Texte, Zeichnungen, Vorschläge und gewählter Anlass wie «Ich habe mich vertippt» nur im geöffneten Blatt | Keine Weitergabe an den Bericht oder die Jahresbilanz. Die Vorleseanweisung stammt aus einem festen Katalog. Der Systemtastatur oder dem Diktat übergebene Texte unterliegen den Geräteeinstellungen. |
| Bibliothek, Lektion und Entwürfe | Klassenwahl im Katalog, Leseabstand, Text, Zeichnung, Punkte und Bruchstreifen im Zustand der Ansicht | Kein Speichern dieser Eingaben durch die Lernreise. Seitenwechsel verwirft den Entwurf. Die Wahl einer anderen Klasse im Katalog lässt das Spielprofil unverändert. |
| Hilfe aus der Spielkarte | Vor einer Abgabe wird die vorhandene Tippaktion gespeichert, wenn noch kein Tipp offen ist. | Die Lektion erfährt weder die Auswahl noch die Bewertung. Keine einzelnen Öffnungen von Teilschritten, Klangspuren oder Vergleichen im Bericht. Nachträgliches Nachschlagen ändert die Abgabe nicht. |
| Musik und Fremdsprachen | Lokale Tonsynthese und installierte Systemstimmen | Nur die festen Vorlagen werden wiedergegeben. Die Entwürfe werden weder vorgelesen noch als Aufnahme gespeichert. Keine automatische Aussprachebewertung. |
| Anweisungen und vorgelesene Texte | Installierte Systemstimme, soweit verfügbar | Die App verarbeitet eine kurze synthetische Tonspur im Speicher und verwirft sie beim Stoppen. Sie schreibt keine Tondateien und benötigt keinen Mikrofonzugriff. |
| Bericht | Bewusst gewählter Speicherort über den Systemdialog | Text mit Fragen, bestätigten Antworten, Erklärungen, sekundengenauen UTC-Zeitstempeln, Klasse, Kanton, Kartenkennung und gewählten Hilfen. Getrennt davon alle ausdrücklich eingetragenen Kapitelangaben und alle bestätigten Rechenwege, mit Zeitpunkt, Eingabeart, Beschreibung der Anordnung und Angaben zur Hilfe. Keine offenen Entwürfe, Profil- oder Kindernamen, Rohhandschrift oder Tondateien. Aufgabentexte enthalten erfundene Namen. |

Das Journal wird nach jedem angenommenen Schritt in einer gemeinsamen Warteschlange gespeichert. Der iOS-Pfad verlangt vollständigen Dateischutz und schliesst den Ordner vom Backup aus. Vor der Auswertung werden Profil, Format, Prüfsumme und die Folge der Aktionen geprüft. Die Prüfsumme dient der Erkennung beschädigter Daten. Ein widersprüchlicher Stand blockiert die Fortsetzung, bis der Nutzer erneut lädt oder das betroffene Journal ausdrücklich löscht.

Die Lernseiten halten Mitmachtext und eigene Lösung während der geöffneten Lektion getrennt vor. Wird die Szene inaktiv, liegt eine deckende Fläche über der Lernmaterialansicht. Ob die Systemvorschau bei jedem Wechsel tatsächlich frei von privaten Eingaben bleibt, gehört zur Geräteprüfung.

## Zugriff und Löschung

Das Bildprofil ist eine Auswahlhilfe. Zu Beginn ist der Wechsel zwischen Figuren frei. Erwachsene können den Wechsel für alle Figuren mit dem Gerätecode schützen. Bei einem aktiven Zeitlimit eines beliebigen Bildprofils greift dieser Schutz automatisch. Das zuletzt aktive Bildprofil öffnet sich beim Start. Jede Person mit Zugriff auf dieses Profil sieht den Lernkompass und die zum Lernen nötigen Rückmeldungen.

Der Lernkompass berechnet die Vorschläge aus dem lokalen Journal. Er trennt die aktuelle Klasse und den Kanton sowie gleiche und unterschiedliche Fragen. Eine neue Zahlenfolge ist kein Beleg für einen eigenständigen Lösungsweg. Bei erkannten Zeitproblemen unterbleibt der betroffene Zeitvergleich. Die App führt dafür keine zweite Verlaufsdatei.

Wer das Bildprofil geöffnet hat, sieht in der Jahresbilanz die bestätigten Modulwahlen der aktuellen Klasse und des Kantons in zusammengefasster Form sowie je Kapitelaufgabe die letzte eigene Angabe. Wird ein identischer Modulabschnitt auch im anderen Kanton angeboten, erscheinen dessen letzte Frage, Datum und Tippstatus separat. Diese frühere Wahl kann die Auswahl der nächsten Variante beeinflussen. Die Jahresbilanz lässt sich ohne Freigabe des Erwachsenenbereichs öffnen.

Die freie Rechenaufgabe bleibt im Bildprofil bis zum Schliessen sichtbar. Dazu gehört bei einer bestätigten Abgabe auch der Eintrag zum jeweiligen Versuch. Für einen neuen Versuch berücksichtigt die Angabe zu früheren Hilfen an derselben Aufgabe auch einen Wechsel zwischen Kantonen im selben Bildprofil. Der zeitliche Übungsvorschlag wertet nur Abgaben des gewählten Kantons aus.

Das Reisebuch mit den letzten 20 Auswahlantworten, den letzten 20 Rechenwegen, den letzten 20 Kapitelangaben, der letzten Wahl ohne geöffneten Kartentipp je aktuellem Thema, Hilfen und Übungen für zu Hause erfordert den Gerätecode. Andere Hilfen können unbekannt sein. Vor dem Anzeigen wird der gespeicherte Stand erneut geprüft. Die Ansicht schliesst nach einer Minute, beim Verlassen oder wenn die App inaktiv wird. Die Anzeigegrenze kürzt weder das Journal noch den Bericht.

Export und Löschen lösen eine eigene Systemabfrage aus. Chnobel verarbeitet den Gerätecode selbst nicht. Wer ihn kennt, kann die Freigabe erteilen. Insbesondere bei gemeinsam bekanntem Code ist keine Trennung zwischen Kind und Erwachsenen gewährleistet. Bei Abbruch, fehlendem Gerätecode oder Hintergrundwechsel gilt die Anfrage als nicht bestätigt. Das Verhalten des Systemdialogs und der Übergabe an den Dateidialog auf dem Gerät ist noch zu prüfen.

Das Zurücksetzen im Reisebuch betrifft nur die Lernreise des Bildprofils einschliesslich Pausen und früherer Klassen. Die [profilweite Löschung](heftseiten.md) in den Einstellungen erfasst auch die anderen Heftseiten und die eigenen Lesezeicheneinträge. Exportierte Berichte bleiben an ihrem Speicherort und müssen dort separat gelöscht werden. Ein gewählter Cloudspeicher kann eine externe Kopie enthalten. Der Textbericht kann nicht wieder als Spielstand eingelesen werden.

## Einstellungen für Erwachsene

Die Einstellungen verlangen den Gerätecode. Die Sitzung endet im Hintergrund oder nach einer Minute. Das freiwillige Zeitlimit gilt pro Bildprofil einschliesslich der Startseite. Unbegrenzte Profile erfassen keine weitere Nutzungszeit. Die App verbucht höchstens fünf Sekunden im Voraus. Ein erzwungenes Ende kann diesen Rest kosten. Bei einem regulären Wechsel in den Hintergrund oder zu einem anderen Profil rechnet die App den ungenutzten Anteil zurück. Der Tageswechsel richtet sich nach der Schweizer Zeit. Zurückstellen der Uhr erzeugt kein zusätzliches Zeitbudget. Eine vorgestellte Uhr oder die Kenntnis des Gerätecodes begrenzen den Schutz. Gleichzeitige Fenster und die Dateisperre des Geräts sind separat zu prüfen.

## Versionswechsel

Das Journal rekonstruiert die sichtbare Auswahl aus Aktionsfolge, Kartennummer und Index. Ändern sich Reihenfolge, Lösung, Texte oder der Algorithmus für eine vorhandene Kennung, kann eine alte Auswahl ihre Bedeutung verlieren. Deshalb brauchen solche Änderungen eine neue Version und einen expliziten Übergang. Die alte Mathematikaktion bleibt für wiederhergestellte Runden verfügbar. Neue Runden verwenden die Klassenauswahl. Die Zusatzrunden haben eine eigene Aktion. Die bisherigen Karten, Antwortpositionen und Pausen behalten ihre Bedeutung. Die Einstellungen und Zeitangaben sind ein optionaler Teil des Lesezeichens. Alte Bildprofile beginnen ohne Limit und mit eingeschalteter Vorschau.

## Vor Freigabe zu prüfen

- Wiederherstellung älterer App-Daten, gesperrtes Gerät, Gerätecode deaktiviert, Dialogabbruch und App-Wechsel während der Abfrage.
- Backup-Ausschluss, lokale Dateirechte, Vorschauen, Diagnoseprotokolle, Testberichte und auf dem Gerät vorhandene Sprachressourcen bei ausgeschaltetem Netz.
- Profilweite Löschung mit realem Schlüsselbund, alten Pfadankern und allen Heftseiten unter iOS. Schutz der Berichte und der Zeitlimiten für den Erwachsenenbereich.
- Gesamte Datenschutz- und Rechteprüfung vor dem internen Build. Die vorliegende Liste enthält keine Rechtsfreigabe.
