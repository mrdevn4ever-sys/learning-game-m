# Was möchtest du heute lernen?

[Ursprünglicher Stand 1fc57b4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1fc57b42ed9740f8e78fffe844fe7ca24a419415) · [Startseite](../../produkt/App/Chnobel/Views/LernreiseView.swift) · [Regeln für die Auswahl](../../produkt/Packages/Sources/TaskEngine/Wiederblick.swift)

## Auf der Startseite

- **Stell eine Frage.** Gib zum Beispiel «Mond» ein. Lies die kurze Erklärung, schau dir die Quelle an und probiere die Aufgabe dazu. Die [Suche](fragehilfe.md) liest das lokale Wissensheft. Sie hat eine begrenzte Themenauswahl.
- **Hausaufgaben.** Öffne das [Hausaufgabenblatt](hausaufgaben.md) für eine eigene Frage oder Rechnung. Für den Bruchweg kannst du dir einen Tipp holen oder die Streifen anschauen.
- **Lernen mit Beispielen.** Wähle ein Fach und ein Thema. Du kannst erst ein Beispiel ansehen, dann einen Schritt mitmachen und selbst etwas probieren.
- **Fächer und Themen.** Der Kanton und die Klasse bestimmen die Auswahl. In der dritten Klasse erscheint in Luzern Englisch und in Bern Französisch. Über «Zusammenleben und Umwelt» findest du pro Klasse zwei [Geschichten](geschichten.md) mit unterschiedlichen Standpunkten.
- **Heute wiederholen.** Öffne die Liste, wenn du etwas nochmals ausprobieren möchtest. Die ersten Vorschläge wechseln das Fach, solange es weitere Fächer mit offenen Vorschlägen gibt. Mit «Mehr zeigen» kommen je Liste bis zu sechs weitere dazu. Über «Alle Fächer» kannst du ein Fach auswählen.

## Einen Termin wiederfinden

Mit dem [Übungsplan aus dem Matheatelier](uebungstermine.md) findest du nach der Pause eine ähnliche Frage mit anderen Zahlen. Dein eigenes Tagesziel kannst du hier fortsetzen oder zum gewählten Zeitpunkt neu öffnen. Nach einer Kurzaufgabe siehst du «Mit einer anderen Aufgabe ausprobieren» in einem eigenen Abschnitt. Dieser Zeitpunkt kann sich vom Termin der Kurzaufgabe unterscheiden. Hast du für dieselbe Kurzaufgabe noch eine Korrektur offen, kannst du zuerst dort weitermachen.

## Eine zusätzliche Übung fortsetzen

In [22 Lernstationen](anschluss.md) führt ein eigener Knopf bei Bedarf direkt zum Thema. Nach der ersten bestätigten Handlung steht der Weg unter «Weiterlernen». Hast du alle drei Antworten abgegeben, erscheint nach 24 Stunden Gerätezeit der Vorschlag zum Wiederholen. Bei einer zurückgestellten Uhr kann sich dieser Termin verschieben. Beim Einstieg kannst du zuerst selbst probieren oder die frühere Wahl ansehen. Dein Stationsversuch bleibt davon getrennt.

Die [freiwillige Zusatzfrage](weiterueben.md) am Ende wird beim Verlassen geschlossen. Dafür entsteht kein eigener Termin.

## Warum steht diese Aufgabe hier?

| Beispiel | Was dabei geschieht |
|---|---|
| Du hast einen Forscherfall mit Hilfe gelöst. | Beim [geprüften Beispiel](../../produkt/Packages/Tests/TaskEngineTests/WiederblickTests.swift) kannst du nach einem Tag die Spur noch einmal ansehen. Es beginnt ein neuer Versuch. Die frühere Wahl wird dabei nicht übernommen. |
| Du hast den ersten englischen Satz bereits gelegt und verglichen. | «Weiter» bringt dich nach einem Neustart zum zweiten Satz. Den schreibst du selbst. In der Übersicht steht kein Lösungswort. |
| Ein Wort fällt dir beim Schreiben schwerer als beim Lesen. | Das Heft führt Verstehen und Schreiben getrennt. Der Satz zu diesem Wort hat einen eigenen Verlauf. Wortkarten aus früheren Klassen können im bisherigen Vorrat derselben Sprache enthalten sein. |
| Du hast eine Modulfrage ohne Kartentipp passend beantwortet. | Wenn die Geräteuhr den Termin erreicht, öffnet «Modulfrage» einen einzelnen Fall zum selben Abschnitt. Vorher bleibt er im Prüfheft verfügbar. |
| Du hast einen Modultest unterbrochen. | «Weiter» bringt dich in die unterbrochene Runde. Bis zu ihrem Ende gibt es hier keine zweite Modulrunde für dasselbe Fach. Ein offener Tipp oder eine bereits bestätigte Wahl bleibt erhalten. |
| Du hast einen Übungsweg bearbeitet. | «Übungsweg» führt zum fälligen Lernziel. Begonnene Blätter und offene Rückfragen im aktuellen Kanton können über «Hier weitermachen» fortgesetzt werden. |
| Du hast eine Kartenrunde unterbrochen. | Die Pause hat Vorrang vor dem Start einer zweiten Wiederholungsrunde. Andere begonnene Arbeiten findest du auch über [Hier weitermachen](weiterlernen.md). |
| Du hast beim [Jahresauftrag](jahresaufgaben.md) die zweite Aufgabe vor dem Termin geöffnet. | Während du arbeitest, kannst du das offene Blatt fortsetzen. Nach deinem Rückblick erscheint der Auftrag zum fälligen Zeitpunkt wieder. Ein rechtzeitig begonnener zweiter Auftrag verbraucht die Erinnerung. |
| Ein selbst gewählter Termin ist erreicht. | Die Schaltfläche «Meine Werkstätten» öffnet die Liste. Der Termin ist ein Wunsch zum Üben. Er sagt nichts über eine richtige Lösung aus. |

## Was die Übersicht berücksichtigt

Die Hefte berechnen die Abstände für Lektionschecks, Spielkarten, Kurzaufgaben, Stationen, Mathematik- und Deutschpaare, Forscherfälle, Jahresaufträge sowie Wort- und Satzübungen. Die Übersicht liest diese Angaben. Bei geöffneter Liste wird die Uhrzeit jede Minute aktualisiert. Die App prüft ein ausgewähltes Einzelziel vor dem Öffnen erneut. Änderungen am Heft, ein Wechsel des Kantons oder eine andere Klasse können die Auswahl verändern.

Bei unklarer Zeit zeigt die App einen Hinweis. Nach einem Rücksprung der Uhr kann ein selbst gesetzter Werkstatttermin wieder gelten, sobald die Uhr den früheren Stand erreicht. Ein unsicherer Abstand im Stationsheft bleibt in diesem Fall offen. Wer die Werkstattzeit ausdrücklich zurücksetzt, entfernt die bisherigen Termine. Die Übersicht führt keine eigene Antwortdatei. Die [Datenflüsse](../datenschutz/lernreise.md) der einzelnen Hefte gelten auch beim Einstieg über die Liste.

## Was geprüft ist

[Zwölf Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52317693695/job/161804115086) decken unter anderem 120 Fach- und Klassenwege in beiden Profilen, alle 248 Einstiege zum zweiten Satz, beide Wortkartenrichtungen, einen Neustart, Zeitsprünge und den Wechsel des Kantons ab. Sie prüfen die Auswahl im Lernmodell. Die [vier neuen Prüfungen der Oberfläche](geraetecheck.md) und die Bedienung mit VoiceOver, grosser Schrift und Tastatur sind am iPad zu bestätigen. Die Auswahl eines Termins ist kein Nachweis für einen Lernerfolg.

[Erweiterung 9c62e00](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9c62e00584de418a39fae0d0fd03484315e19a24) · [Prüfung des Wiederaufrufs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52346097197/job/161901483807). Das Heft berücksichtigt zur Jahresaufgabe jeweils den letzten Versuch im gewählten Kanton und in der aktuellen Klasse. Ein zurückgestelltes Gerät kann die Terminangabe ungültig machen. Bei einem solchen Rücksprung werden frühere Angaben beibehalten, ohne einen sicheren Abstand auszuweisen.

## Plätze im Zug · a31833f

Nach einem passenden Start mit 8 + 7 erscheint die Geschichte zu 8 + 5 auch bei den Anwendungen, sobald die Voraussetzungen für die [Wiederholung](rechenweg.md) erfüllt sind. Ein früher eigener Versuch beginnt einen neuen Abstand von 86’400 Sekunden. Ein Versuch ab der Frist verbraucht den Termin für diesen Start. Die Geschichte bleibt über die freie Wahl erreichbar.

Öffnen und Schliessen sowie die blosse Abgabe der unveränderten Vorlage ohne Zahl verbrauchen den Termin nicht. Wenn sich im Heft etwas geändert hat, prüft die App das Angebot vor dem Einstieg nochmals. Ein Zeitrücksprung macht die Aussage über den Abstand unsicher. Das Heft trennt die beiden Kantone.

## Eine Wiederholung anhören

Die Übersicht nennt die Zahl der sichtbaren Angebote und unterscheidet Wiederholen und Fortsetzen. Bei einem unsicheren Zeitpunkt darf das Kind weiterlernen. Für einen Lektionsauftrag sind das Thema und die vorgeschlagene Tätigkeit wichtig. In der Liste lässt sich der einzelne Auftrag vor dem Öffnen anhören. Der Weg ins Lernheft bleibt getrennt.

Beispiel für die [Geräteprobe](geraetecheck.md) am [Stand 0f41d51](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Sources/TaskEngine/Wiederblick.swift) · Im ersten Schuljahr Deutsch einen Reim mit Hilfe bearbeiten und den eigenen Schritt eintragen. Im Rückblick den Eintrag anhören. Es darf kein zusätzlicher Versuch entstehen. Danach den Auftrag öffnen. Die alte Hilfe darf noch nicht sichtbar sein. Stimmenauswahl, Fokus und tatsächlich hörbarer Ton sind auf dem iPad zu prüfen.

## Geprüfte Uhr und früherer Termin · e939813

Die Seite zeigt bei einer zurückgestellten Uhr den Weg zu **Meine Werkstätten**. Nach Bestätigung der Gerätezeit bleiben die alten Wünsche erhalten. Für sie wird eine neue Frist angeboten. Fällige und geplante Termine mit gültigem Datum erscheinen vor diesen Wünschen. Auch wenn gerade keine Übung fällig ist, lässt sich die Werkstatt zum Neuwählen öffnen. Andere Bereiche können weiterhin unklare Zeitpunkte enthalten. Die Terminwahl in der Werkstatt beseitigt diese Hinweise nicht. [Prüfungen der Übersicht](../../produkt/Packages/Tests/TaskEngineTests/WiederblickTests.swift).
