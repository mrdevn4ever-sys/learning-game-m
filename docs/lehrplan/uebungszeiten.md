# Frühes Üben und der nächste Forscherauftrag

[Produkt 13b8aa2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/13b8aa23ba80c0f9e151262c40caf990eb659d24) · [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52340081290/job/161880862500) · [Beide Versionen im selben Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52340176601) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52341384424)

Wer am Montag eine Aufgabe mit Hilfe abgeschlossen hat, kann am selben Abend weiterüben. Bleibt die Wiederholung für Dienstag geplant, muss das Kind nach der zusätzlichen Übung keinen weiteren Tag warten. Ist eine lange Frist geplant und zeigt der zweite Versuch eine Schwierigkeit, kann die nächste Wiederholung vorgezogen werden.

## Was den nächsten Versuch bestimmt

| Lernweg | Beginn für die Terminregel | Wirkung |
|---|---|---|
| Forscherfall | Erstes bestätigtes Aufdecken der Spur | Ein Tag mit Hilfe, bei abweichender Wahl oder vorab gelesener Erklärung. Drei Tage bei passendem Erstvergleich und zweitem Fall ohne diese Hilfen. Die geplante Wiederholung bleibt bei frühem Beginn bestehen oder rückt vor. |
| Kurzaufgabe | Beginn des Blatts | Die abgeschlossene Antwort oder der geöffnete Selbstvergleich gibt den ersten Tagesabstand vor. Eine frühe Korrektur ersetzt ihn nicht. Nach einer Abgabe mit angefragter Formübung erhält die andere Aufgabe einen eigenen Termin. |
| Lernstation | Erste Öffnung der Station | Auch bei einem weiteren Fehler oder einer Hilfe gilt der frühere der beiden gültigen Termine. |
| Spielkarte | Erste Anzeige der Karte, auch vor einer Pause | Ein Tipp oder eine unpassende Wahl setzt die Intervallstufe auf einen Tag zurück. Ein näherer Termin bleibt bestehen. Ein früher Versuch zählt nicht als neuer Abstand. |

Ab dem Termin kann ein neu begonnener Versuch die Wiederholung ablösen. Für die kurzen Intervalle gelten 86’400 Sekunden pro Tag nach Geräteuhr. Das ist keine Kalendertagsgrenze. Offene Beiträge bleiben fortsetzbar. Ein Zeitrücksprung kann die Frist unklar machen. Manuell gesetzte Werkstatttermine und die gesonderten Regeln der Modultests bleiben unverändert.

## Zwei Termine im Tagesziel

Am Montag um 10.00 Uhr schliesst ein Kind die Kurzfrage ab. Eine Stunde danach bearbeitet es sie erneut und fordert dabei die Übung zur Antwortform an. Nach der bestätigten Abgabe um 11.00 Uhr bleibt die ursprüngliche Frage am Dienstag um 10.00 Uhr fällig. Die andere Aufgabe zur Anwendung nach der Formübung folgt um 11.00 Uhr. Wiederholte frühe Versuche verschieben keinen dieser Termine. Die Anfrage allein belegt keine Bearbeitung. Ein Wechsel direkt zum Selbstvergleich ohne Abgabe mit angefragter Formübung löst keine eigene Frist aus.

Der [erste integrierte Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52338573385/job/161875659083) hatte nur einen gemeinsamen Termin. Die unveränderte Prüfung [offeneAnfrageAendertLetztenAbschlussNicht](../../produkt/Packages/Tests/TaskEngineTests/FormheftTests.swift) erkannte diese Abweichung. Im korrigierten Stand prüfen zusätzliche Fälle beide Termine für 285 Zuordnungen und den Wechsel zwischen den Fristen.

## Einstieg in den nächsten Forscherfall

Beim Wiederöffnen desselben Falls im selben Kanton wählt das Heft einen Arbeitsauftrag. Es lässt die Antwortfelder leer. Die erste Vermutung und der erste Vergleich der früheren Runde bleiben im Reisebuch. Bei einer Abweichung zählt der erste Vergleich auch nach einer Korrektur.

| Bisherige Beobachtung | Nächste Tätigkeit |
|---|---|
| Nur die Idee passte | Mit «weil» begründen und auf die Textstelle zeigen |
| Nur der Grund passte | Vom Grund ausgehen und die Ideen nacheinander prüfen |
| Beides wich ab | Anfang und neue Beobachtung unterscheiden |
| Die Wahl im zweiten Fall wich ab oder die Erklärung dazu war offen | Vor der zweiten Wahl benennen, was gleich bleibt und was sich ändert |
| Vergleich mit Hilfe oder geöffneter Erklärung | Die eigene Idee zuerst in Worte fassen |
| Beide Teile passten ohne die genannten Hilfen | Eine veränderte Spur und eine dazu passende Idee erfinden |

Bei einem frühen passenden Durchgang bleibt der noch anstehende kurze Übungsauftrag erhalten. Eine neue Schwierigkeit kann den Auftrag ändern. Das Programm leitet die Hinweise beim Einlesen aus den bisherigen Schritten ab. Es speichert dafür weder weitere Antworten noch Personendaten. Die Vorlesetaste erscheint bei verfügbarer Stimme. Ein Auftrag belegt weder die Ursache eines Fehlers noch den tatsächlichen Lernerfolg.

## Vergleich mit 4’740 Zeitfolgen

Die [Swift-Probe](../../steuerung/werkzeuge/lernreise/uebungszeiten/Uebungszeiten.swift) wurde für beide Produktstände separat kompiliert und mit denselben Eingaben ausgeführt. Sie verwendet die öffentlichen Heftaktionen. Die erwarteten Zeiten im Prüfprogramm werden ohne die Terminberechnung der App bestimmt. Der Vergleich betrachtet frühes Üben, einen Beginn eine Sekunde vor der Frist mit Abgabe danach sowie einen Beginn genau am Termin und eine Sekunde danach.

| Geprüfte Abläufe | Anzahl | [Abweichungen auf b24720b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52340176601/job/161881184169) | [Abweichungen auf 13b8aa2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52340176601/job/161881184393) |
|---|---:|---:|---:|
| 108 Forscherfälle in beiden Kantonen, kurzer und langer Abstand in beiden Runden | 3’456 | 1’512 | 0 |
| 285 Kurzaufgaben-Zuordnungen im Tagesziel | 1’140 | 570 | 0 |
| Eine Rechenstation in beiden Kantonen mit Fehler, Tipp oder Material | 48 | 18 | 0 |
| Erste Deutschkarte je Klasse und Kanton mit Fehler oder Tipp | 96 | 48 | 0 |
| Zusammen | 4’740 | 2’148 | 0 |

Für die Forscherfälle prüft die Probe den Status unmittelbar vor dem erwarteten Termin, soweit dieser noch bevorsteht, und zum Termin oder nach der späteren Abgabe. Für die anderen drei Wege vergleicht sie die Zeitangabe direkt. Die Zahlen beschreiben künstliche Abläufe. Sie sind keine Fehlerquote bei Kindern.

[Acht zusätzliche Pakettests](../../produkt/Packages/Tests/TaskEngineTests/FruehesUebenTests.swift) und [fünf Forscherprüfungen](../../produkt/Packages/Tests/TaskEngineTests/ForscherfristTests.swift) betreffen unter anderem die Übernahme eines offenen Blatts, einen Wechsel zwischen Luzern und Bern, die Zeitgrenze und die sechs Arbeitsaufträge. Die [beiden zusätzlichen iPad-Tests](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen das Fortsetzen eines begründeten Vergleichs nach Neustart und den Auftrag vor der zweiten Wahl. Ihre Ausführung ist offen.

Die Prüfsumme der Swift-Probe ist in beiden Läufen gleich. SHA-256 `8318716e1128ff09be5ca1eb43050bb2e19cde69d92fcda7dcdb071e016a63b2`.
