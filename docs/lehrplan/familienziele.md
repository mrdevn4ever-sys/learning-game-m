# Lernziele im Reisebuch

Auf der Startseite und in der Lernreise öffnet «Reisebuch für Erwachsene» nach bestätigtem Gerätecode eine eigene Ansicht. Auch nach Ablauf der Kinderzeit ist der Zugang über die Startseite erreichbar. Das Berichtsfeld lässt sich nach Kanton, Klasse und Fach filtern. «Nur Ziele mit Übungsantwort oder Modultest» blendet Ziele ohne diese beiden Arten von Einträgen aus. Eine offene Übung allein erscheint dort noch nicht. Die Auswahl im Bericht hat keinen Einfluss auf das Heft des Kindes.

## Was die Anzeige bedeutet

| Angabe | Grundlage und Grenze |
|---|---|
| Letzte Übungsantwort | Die letzte bestätigte Antwort in der Reihenfolge des Journals. Eine verstellte Geräteuhr sortiert die Antworten nicht um. Ein abweichender Startkanton steht bei der Antwort. |
| Zuletzt ohne geöffnete Hilfe eingetippt | Auch eine unpassende Antwort erscheint. Eine Auswahl zählt hier nie. Geöffnete Darstellung, Tipps, angefordertes Vorlesen oder die Rückkehr von der Auswahl zur Tastatur schliessen den Versuch aus. Hinweise von anderen Personen und früheres Lernen bleiben unbekannt. |
| Neue Situation | Der letzte bestätigte Versuch im Teil «In einer neuen Situation». Trifft dieselbe Beobachtung auch auf eine andere Zeile zu, wird sie einmal mit dem Aufgabentitel gezeigt. Ein weiterer Fall aus den Zusatzfragen bleibt davon getrennt. |
| Eigene Einschätzung | Die letzte Übungsabgabe mit einer freiwilligen Angabe. Das Datum gehört zur Abgabe. Der Zeitpunkt der Einschätzung wird hier nicht abgeleitet. Zu früheren Abgaben geäusserte Unsicherheit gilt nicht als Aussage über eine neue Antwort. |
| Zusatzfragen | Zur letzten Übungsantwort werden geöffnete Fragen mit Hilfe, Ergebnis, offener oder ausgelassener Bearbeitung gezeigt. Eine spätere passende Antwort ersetzt die erste Antwort nicht. |
| Modultest | Die letzte bestätigte Wahl zum selben Ziel und Kanton, mit Kartentipp und Vorlesewunsch. Kein Eintrag in den Übungsweg. |
| Fortschritt im Kinderheft | Anzahl unterschiedlicher ausprobierter Aufgabenteile mit bestätigter Antwort. Erneutes Lösen derselben Aufgabe zählt nicht doppelt. Es gibt keine Gesamtnote. |

Die [147 Aufgaben für zu Hause](../../produkt/inhalte/lernreise/daheim-v1.json) enthalten je eine eigene Idee und eine Beobachtungsfrage. In Luzern stehen 142, im deutschsprachigen Bern 143 davon zur Verfügung. Die Einträge beider Profile überschneiden sich. Jede Idee lässt sich bei verfügbarer Stimme vorlesen. Die ergänzende Gesprächshilfe richtet sich nach der letzten Übungsantwort und ihren Rückfragen. Für ein Ziel ohne Übungsantwort kann eine bereits bearbeitete Modulfrage den Gesprächseinstieg beeinflussen.

Beispiel aus der ersten Klasse im Ziel «ma-1-doppelt». Auf einem Schmetterlingsflügel sind vier Punkte. Die Familie malt auf dem zweiten Flügel gleich viele dazu. Sie bespricht, wie das Kind von einer Seite auf die Gesamtzahl kommt. Ob das Kind selbst verdoppelt oder alle Punkte einzeln zählt, können die Anwesenden beobachten. Die App leitet das aus der Zahl allein nicht ab.

## Nachvollziehen

- [Erzeugung](../../produkt/werkzeuge/lernreise/daheim.py) vergleicht die Zielkennungen und die Reihenfolge mit den drei Übungskatalogen und prüft den eingebetteten Swift-Stand. [Gegenproben](../../produkt/werkzeuge/lernreise/test_daheim.py) verändern Texte, Zuordnung, Umfang und Felder.
- [ZielblickTests](../../produkt/Packages/Tests/TaskEngineTests/ZielblickTests.swift) prüfen beide Kantone, die Klassen 1 bis 6, die Unterscheidung von Auswahl und Eingabe, einen früheren Fehler vor 21 neueren Antworten mit Hilfe, einen Kantonswechsel, offene und ausgelassene Zusatzfragen und eine alleinige Modulwahl.
- [BuchfreigabeTests](../../produkt/Packages/Tests/TaskEngineTests/BuchfreigabeTests.swift) prüfen die Freigabe einschliesslich verspäteter Antworten, Profilwechsel, Zeitende und Löschauftrag mit künstlichen Zuständen. Die Systemabfrage und die Darstellung auf dem iPad sind getrennt zu prüfen.

## Prüfungen am Gerät

| Ablauf | Erwartung |
|---|---|
| Kein Gerätecode, Abbruch oder App im Hintergrund während einer Abfrage | Der Bericht und die Dateiauswahl bleiben geschlossen. Ein später Erfolg einer abgebrochenen Anfrage gibt nichts frei. |
| Mit zwei Sekunden Restzeit das Reisebuch lesen, danach bei aufgebrauchter Zeit erneut öffnen | Das Lesen verbraucht keine weitere Lernzeit. Die Kindersperre bleibt nach dem Schliessen wirksam. |
| Aus der Lernreise öffnen, schliessen, ein Lernbeispiel öffnen und wieder schliessen | Ohne neuen Gerätecode sind keine Erwachsenenfelder oder Exporttasten sichtbar. Die Sitzung endet spätestens nach einer Minute. |
| Während einer angefangenen Runde ein anderes Schuljahr ansehen | Der Bericht öffnet über die Startseite. Die Filter ändern weder Klasse noch Runde des Kindes. |
| Beim zweiten Codedialog abbrechen, die App wechseln oder den Dateidialog abbrechen | Keine ungewollte Datei und keine erneute Anzeige eines bereits verdeckten Berichts. |
| Freigegebenes Zurücksetzen kurz vor Ende der Minute | Auch bei einer langen Speicheroperation erscheint keine veraltete Lernansicht unter dem Bericht. Danach den gespeicherten Stand erneut prüfen. |
| Erkennung ausschalten und eigene Skizze anzeigen | Das Zeichnen, die Tastatur und das Entfernen einer Skizze bleiben möglich. Nur die Erkennung ist gesperrt. |

Dies ist ein Prüfauftrag für reale Geräte. Die formalen Tests belegen weder die Wirksamkeit der Übungen noch eine unabhängige Freigabe. Wer den Gerätecode kennt, kann auch den Erwachsenenbereich öffnen.
