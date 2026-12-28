# Modultest mit drei Aufgaben je Abschnitt

Im Prüfheft ein Fach wählen. Vor dem Start nennt Chnobel den ersten Abschnitt und den Grund für die Empfehlung. In einem aufgeklappten Abschnitt lässt sich auch eine einzelne Frage beginnen. Eine offene Runde hat Vorrang.

## Ein Beispiel aus Mathematik 1

Sind schon drei von fünf Dosen zugedeckt, sucht das Kind die Anzahl fehlender Deckel. In der zweiten Frage sieht es vier von sieben Eiern und wählt die Rechnung für alle Eier. Der dritte Fall handelt von sieben Bechern, von denen vier schon einen Halm enthalten.

Wer im dritten Fall zwei Halme wählt, prüft, ob auch der siebte Becher einen bekommt. Wer vier wählt, prüft, ob für acht Halme genügend Becher da sind. Nach der Wahl kann das Kind seinen Weg mit sechs Hüten für acht Puppen erklären. Ein gelöstes Beispiel mit Pinseln hilft vor der Abgabe. Der Anlass für eine falsche Wahl bleibt offen.

## Auswahl und Wiederholung

| Situation | Verhalten |
|---|---|
| Neuer Abschnitt | Die erste noch nicht erreichte Frage kommt zuerst. Bei gleicher Priorität entscheidet die Reihenfolge im Lernpfad. |
| Zwei Fragen übersprungen | Die dritte Frage wird angeboten. Es gibt noch keine bestätigte Antwort. |
| Alle drei Fragen erreicht | Der nächste Versuch ist als Wiederholung gekennzeichnet. Die am längsten zurückliegende Variante kommt zuerst. |
| Pause oder Neustart | Die genaue Ziehung, die aktuelle Position und der Kartentipp bleiben erhalten. Eine noch nicht erreichte Folgekarte bleibt für die Auswahl neu. |
| Wechsel zwischen Luzern und dem deutschsprachigen Bern | Frühere Begegnungen im Bildprofil beeinflussen die Neuheit der identischen Aufgabe. Antworten, Auslassungen und Zeitplan bleiben beim jeweiligen Kanton. |
| Unpassende Antwort, Kartentipp oder Auslassung | Der Abschnitt kann sofort wieder bearbeitet werden und erhält Vorrang. Bei Gleichstand beginnt der am längsten unbearbeitete Abschnitt. |
| Passende Wahl ohne Kartentipp | Die erste Frist beträgt einen Tag. Nach einer neuen, erst nach Ablauf geöffneten und erneut passenden Frage steigt der Abstand auf drei und dann auf sieben Tage. Vorlesen allein verkürzt die Frist nicht. |
| Früher Versuch oder noch geöffnete Frage | Eine vor Fälligkeit geöffnete und anschliessend passend beantwortete Frage verschiebt den Termin nicht. Eine nach Fälligkeit neu gestartete bekannte Variante kann den bisherigen Abstand erneuern. |
| Fehlende oder zurückgestellte Gerätezeit | Für die betroffenen Antworten wird kein verlässlicher Zeitabstand ausgewiesen. Neue Zeitfolgen beginnen mit dem kürzesten Abstand. |

Die App arbeitet mit 86’400 Sekunden pro Tag. Die Fristen dienen als Übungsvorschläge. Sie belegen keine dauerhafte Beherrschung. Ausserhalb der App genutzte Hilfe ist unbekannt. Der [Datenfluss](../datenschutz/lernreise.md) bleibt lokal. Frühere Journale verwenden die bereits gezogenen Kennungen. Das Grundpaar A und B bleibt über die Vergleichsschnittstelle aufrufbar.

## Bestand und Kontrolle

Die [147 zusätzlichen Aufgaben](../../produkt/inhalte/lernreise/modultransfer-v1.json) bringen den Umfang auf [441 Modulfragen](pruefheft.md). Die neue Variante hat jeweils ein eigenes gelöstes Beispiel, einen Anschlussauftrag mit Vergleich und zwei wahlbezogene Prüfschritte. Die 294 Prüfschritte sind Hinweise innerhalb der 147 Fälle. Die ersten beiden Varianten behalten ihre bisherigen Erläuterungen und haben [588 weitere Prüfschritte](kartenstimme.md). Die ergänzenden Fälle üben Teilhandlungen der Lernseiten. Drei Fragen pro Abschnitt sind keine drei vollständigen Prüfungen jeder einzelnen Lektion.

Für die Gegenprobe erhielten getrennte Prüfagenten jeweils nur Fragen und zufällig angeordnete Optionen. 21 veränderte Fassungen wurden erneut vorgelegt, eine davon nach Präzisierung der Zeltbreite nochmals. Alle 147 finalen Wahlen stimmen mit dem hinterlegten Schlüssel überein. Der [offene Vergleichssatz](../../steuerung/werkzeuge/lernreise/modultransfer-antworten.json) enthält die tatsächlich vorgelegten Antwortfolgen und die gewählten Texte. Diese technische Kontrolle ersetzt weder eine unabhängige Fachprüfung noch eine Beobachtung mit Kindern. Für die frei formulierten Erklärungen gibt es keine automatische Bewertung.

- [Inhaltsprüfung](../../produkt/werkzeuge/lernreise/modultransfer.py) und [Veränderungstests](../../produkt/werkzeuge/lernreise/test_modultransfer.py) prüfen unter anderem 147 einzeln vertauschte Schlüssel, die Zuordnung zum Grundpaar und die generierte Swift-Datei.
- [Pakettests der Aufgaben](../../produkt/Packages/Tests/TaskEngineTests/ModultransferTests.swift) vergleichen alle 120 kantonalen Fachwege und spielen jede der drei Antworten aller neuen Fragen in gemischten Runden durch.
- [Pakettests des Zeitplans](../../produkt/Packages/Tests/TaskEngineTests/ModulplanTests.swift) prüfen unter anderem die Fristgrenzen, früh geöffnete Varianten, mehrfaches Auslassen, Kantonswechsel, den Neustart nach jedem Schritt und die Abgrenzung zwischen Antwort und Überspringen.
- [iPad-Bedienprobe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) durchläuft drei Runden mit Neustarts, prüft den konkreten Hinweis und die Kennzeichnung als Wiederholung. Der Ausführungsstand steht im [Abnahmeprotokoll](abnahme.md).

## Volle Pause nach freiwilligem Üben

Die [Zeitprobe](lektionschecks.md) misst von der letzten Bestätigung bis zur ersten Anzeige der Folgefrage. Der fällige Termin bleibt bei frühem Üben bestehen. Wer eine Sekunde vor dem Termin übt und am Termin eine neue Frage öffnet, hat den Termin erreicht. Diese Sekunde reicht für eine Verlängerung nicht aus. Auch das Pausieren einer bereits geöffneten Frage ersetzt keinen neuen Start. [Prüfungen für Grundpaar und Anwendung](../../produkt/Packages/Tests/TaskEngineTests/ModulabstandTests.swift).
