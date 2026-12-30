# Spätere Rückmeldungen, offene Aufgabenteile und Eingabehilfen

[Produkt e0dc341](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e0dc341dde5a4b6aecb4639babb84c641d55d6c3) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/0b0a52ada1fb35b6f7fa5764907b80c1ff40f29b) · [Messwerte](jahresrueckmeldung-e0dc341.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52733049769) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52733381674) bestanden für diesen Stand. Darin enthalten sind [2’385 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52733049769/job/163207160100) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52733381674/job/163208273208).

## Rückkehr zu einer früheren Aufgabe

Ein Kind übt zuerst, löst anschliessend eine Anwendung und kehrt zur ersten Aufgabe zurück. Wenn es dort «noch unsicher» angibt oder eine Zusatzfrage abweichend beantwortet, empfiehlt die App wieder einen leichteren Einstieg. Ein geöffneter Tipp allein verdrängt den bisherigen Tagesvorschlag in diesem Ablauf nicht.

Die [zwölf Verläufe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e0dc341dde5a4b6aecb4639babb84c641d55d6c3/produkt/Packages/Tests/TaskEngineTests/TagesfolgeTests.swift) wurden in Luzern und Bern mit früheren, fortgesetzten und aktuellen Heften geprüft. Nach jedem Schritt wurde der Stand gespeichert und wieder geladen. Bei 48 Zwischenständen blieb der Vorschlag gleich. Sechs Angaben und sechs Zusatzantworten änderten ihn. Die offene Wiederholungsfrist blieb auch dann bestehen, wenn ein früher begonnenes Blatt erst am Fälligkeitstag abgegeben wurde.

## Hilfe beim Eingeben

Bei «6 Fenster» in einem Feld für ganze Zahlen hilft die App, die Einheit wegzulassen. Bei mehreren Zahlen fordert sie dazu auf, ein Ergebnis einzutragen. Eine freie Formulierung, die der Vergleich nicht erkennt, bleibt offen. Sichtbare Hinweise und Hinweise für VoiceOver verwenden die gleiche Eingaberegel. Die Vorlesefassung enthält die Regel, solange die eigene Eingabe aktiv ist.

Der [Test der Eingabehilfe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e0dc341dde5a4b6aecb4639babb84c641d55d6c3/produkt/Packages/Tests/TaskEngineTests/ZielwegTests.swift) verglich die Eingaberegeln mit 588 Hauptfragen und 441 Zusatzfragen zu 147 verschiedenen Zielen. Davon verlangen 176 Fragen ganze Zahlen. Die Regeln wurden bei keiner Frage als Antwort erkannt. Zehn Beispiele für nicht eindeutig bewertbare Eingaben blieben ohne Wertung. Eine unbekannte Formulierung kann fachlich zutreffen.

## Offene Teile finden

Bei «Weiterlernen» unterscheidet die Titelansage bis zu vier gleichzeitig offene Teile desselben Ziels. Die Suche findet auch «Schritt für Schritt». Der Arbeitsstand nennt eine Vorleseanfrage und den Wechsel zwischen Auswahl und eigener Eingabe getrennt. Bei einer Vorübung lässt er erkennen, ob eine Wahl schon bestätigt wurde.

Der [Test zur Wiederaufnahme](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e0dc341dde5a4b6aecb4639babb84c641d55d6c3/produkt/Packages/Tests/TaskEngineTests/WeiterlernenTests.swift) deckte 285 Zuordnungen von Zielen zu Klassen und Kantonen ab. Pro Zuordnung wurden vier Hauptaufgaben und vier Zusatzfragen geprüft, insgesamt je 1’140. In beiden Kantonen wurden Vorübung, Auswahl, Rückkehr zur eigenen Eingabe und Auslassen nach erneutem Laden geprüft. Die Tests kontrollierten die Texte. Aussprache und Bedienung auf einem iPad sind noch offen.

## Ein geschütztes Heft erneut öffnen

Beim erneuten Abgleich des Reisehefts unterscheidet die App zwischen Problemen mit dem Speicherort, einem unlesbaren Lesezeichen und einem abweichenden Speicherstand. Die [Prüfung der drei Profile](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e0dc341dde5a4b6aecb4639babb84c641d55d6c3/produkt/Packages/Tests/TaskEngineTests/ProfilverwaltungTests.swift) umfasst je drei Fälle für die drei Fehlerarten und sechs passende Stände. Eine alte Freigabe des Reisebuchs wurde nach einer neuen Dateiversion abgelehnt. Beim Fortsetzen einer Löschung blieben alte Schreibsitzungen gesperrt.

## iPad und Betrieb

Für den [älteren iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) wurden fünf vollständig protokollierte Gruppen anhand der [damaligen Wahl der Startansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/378f42d42b452b196ede0d025714183cbf7c5cb7/produkt/App/Chnobel/ChnobelApp.swift) verglichen. Alle 104 Fälle mit Reiseheft scheiterten. Alle 16 Fälle mit anderen Startansichten bestanden. 92 Meldungen zeigten direkt auf den Aufruf der Lernreise, sieben auf das Warten auf die Profiltaste, eine auf die Bereitschaft des Reisehefts und vier auf eine gemeinsame Tastenprüfung. Die vier lassen sich keiner einzelnen Taste zuordnen. Eine technische Ursache lässt sich daraus nicht ableiten.

| Gruppe | Geprüft | Bestanden | Fehlgeschlagen |
| --- | ---: | ---: | ---: |
| [1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794) | 24 | 2 | 22 |
| [2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) | 24 | 1 | 23 |
| [4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163189702991) | 24 | 10 | 14 |
| [5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163186764136) | 24 | 0 | 24 |
| [6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163177521723) | 24 | 3 | 21 |

Alle 59 lokalen Tests der Werkzeuge für die Prüfplanung bestanden. Die Vorprüfung der historischen Heftmethoden hielt die frühere fehlerhafte Zwischenfassung vor der Ausgabe an. Auch vier geänderte Angaben zur Zahl der Dateien, Ansichten und zur Prüfzeile führten zu keiner Vorlage.

Am 30. Dezember um 10:44:37 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für e0dc341 wurde kein weiterer Mac-Lauf gestartet. Die Ausführung aller 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand ist offen. Entwicklung und unabhängiger Prüfbereich teilen einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs gelten weiterhin.

[Elf Testgruppen](ipadfolgen-e0dc341.json) · [Prüfung des Jahresplans](jahresbelege-e0dc341.json) · [Fehlgeschlagene Läufe vom 29. Dezember](startbefund-d8ce758.md)
