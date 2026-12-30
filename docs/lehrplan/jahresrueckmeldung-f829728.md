# Offene Antworten, zweite Vergleiche und Neustarts

[Produkt f829728](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f829728fb694be15a6850332557081714458d700) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/95f8a2dfaf8993a96d2032ddc3ed6cd7e90d54d2) · [Testinventar](erhaltung-f829728.json) · [Messwerte](jahresrueckmeldung-f829728.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52711878013) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52712206394) bestanden im ersten Versuch. Darin enthalten sind [2’353 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52711878013/job/163135880801) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52712206394/job/163136994184).

## Offenlassen ist keine gewählte Antwort

In «Noch einmal anders» zählte die Übersicht früher auch ausdrücklich offengelassene Aufgaben als bestätigte Wahlen. Die Kurzansicht und der Export zeigen jetzt getrennt, wie oft eine Antwort gewählt und wie oft die Aufgabe offengelassen wurde. Ein geöffneter Tipp allein erzeugt keinen Eintrag.

Die [Tests zum Denkbuch](https://github.com/mrdevn4ever-sys/learning-game-m/blob/f829728fb694be15a6850332557081714458d700/produkt/Packages/Tests/TaskEngineTests/DenkspurTests.swift) kombinieren Luzern und das deutschsprachige Bern mit den Klassen 1 bis 6, sieben Aufgabenbereichen und vier Hilfeständen. Für jede Kombination gibt es zwei Einschätzungen zur Sicherheit sowie eine passende, eine abweichende oder eine ausdrücklich offene Antwort.

| Beobachtung | Fälle | Erwartung |
| --- | ---: | --- |
| Vor der Abgabe, mit oder ohne Hilfe | 336 | Kein Eintrag und kein Berichtsteil zu dieser Aufgabe |
| Offengelassen | 672 | Ein Eintrag ohne Antwort und ohne Wertung |
| Passende oder abweichende Antwort | 1’344 | Ein Eintrag mit Antwort |

In einer weiteren Reihe mit 21 Einträgen enthielt die Vorschau die letzten 20. Darin waren sechs offene Einträge sichtbar. Die Gesamtzahlen umfassten alle sieben offenen und 14 beantworteten Fälle. Auch nach dem erneuten Abspielen der gespeicherten Schritte stimmten Vollbericht und gewählter Berichtsteil mit den jeweiligen Originalen überein.

## Was nach der Pause sichtbar bleibt

Im Verlauf einer Station blieb nach einer späteren Selbsteinschätzung die frühere Angabe allein stehen. Jetzt erscheinen der erste Vergleich und die Wiederholung getrennt. Das Datum gehört zur Kontrollfrage. Deren Ergebnis bleibt beim Öffnen einer Hilfe, bei einem Vergleich und bei einer Selbsteinschätzung unverändert.

Der [Test zum Stationsverlauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/f829728fb694be15a6850332557081714458d700/produkt/Packages/Tests/TaskEngineTests/TagesimpulsTests.swift) verwendet die Aufgabe «mathematik-1-paare-zusatz». Beim ersten Vergleich lautet die Angabe «Ich möchte das noch einmal üben.» Nach der Pause kann «Mein Weg passt für mich.» hinzukommen. Auch ein Abschluss ohne Angabe ist möglich. Die praktische Ausführung bleibt ungeprüft.

In acht Verläufen wurden 40 Zwischenstände und 16 Abschlüsse mit und ohne Einschätzung überprüft. Nach acht Rückstellungen der Geräteuhr blieb die Wiederholung gesperrt. Das Datum der Kontrollfrage blieb erhalten. Diese Ergebnisse gelten für den geprüften Lernweg.

## iPad-Start

Bei 52 Aufrufen folgte die Suche nach der Station unmittelbar auf den Start. Die [Bedienprobe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/f829728fb694be15a6850332557081714458d700/produkt/App/ChnobelUITests/LernmaterialUITests.swift) verwendet jetzt an 54 Stellen dieselbe Startfunktion. Die zwei weiteren Stellen sind der reguläre Einstieg und der Neustart im Test der gespeicherten Skizze. Bei einem Wiederaufruf bleiben die gewählte Testkennung und die Startoptionen erhalten. Die Funktion prüft Vordergrund, Profil, Ladezustand und die eindeutige antippbare Taste. Nur der erste Start mit leerem Heft verlangt anschliessend die Klassenauswahl. Bei einer Wiederaufnahme kann bereits eine offene Aufgabe zu sehen sein.

Der [Prüfer](../../steuerung/werkzeuge/lernreise/ipadfolgen/tippweg.py) ersetzt jede der 54 Stellen einzeln durch einen ungesicherten Aufruf. Zusätzlich verändert er die gemeinsame Funktion auf vier Arten. Er erkannte alle 58 Veränderungen. In der geänderten Datei blieben die 216 Testmethodenköpfe, die 2’497 Zeilen mit XCTest-Zusicherungen und die sechs Aufrufe zur Prüfung der Barrierefreiheit in Inhalt und Reihenfolge gleich. Das ist eine Quellprüfung. Sie misst keine Reaktionszeit und keine Sichtbarkeit auf einem Gerät.

In [neun Gruppen des älteren Laufs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) für 3a5cb7c bestanden 21 von 216 Bedienfällen. 175 der 195 Fehler traten beim Öffnen der Lernreise auf. 174 davon zeigten auf den damaligen Einstieg in Zeile 4222. Einer zeigte auf Zeile 5028 im Test der Rückfrage ohne Handschrifterkennung. Auch bei diesem Test fehlte bisher die gemeinsame Prüfung der Startbereitschaft. Die damaligen Protokolle belegen die Abbruchstelle. Ob die Änderung die Ausfälle behebt, bleibt auf dem iPad zu prüfen.

[Gruppe 10](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163124384231) endete mit 23 Fehlern beim Öffnen der Lernreise und einem beim Aufruf des Profilwechsels mit grosser Schrift. [Gruppe 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719653) wurde ohne zugewiesenen Runner und ohne Schritte abgebrochen. Der [Schlussjob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163139028850) wies die unvollständige Reihe zurück. Die neun ausgeführten Gruppen und der Schlussjob gehören zu einem einzigen GitHub-Lauf.

Die lokale Nachbildung der 216 protokollierten Fallgrenzen ordnete 195 Fehler zu und gab bei 21 bestandenen Fällen keinen Fehlerhinweis aus. Die Startschritte waren damals noch nicht verfügbar. Das Nachspielen der Testgrenzen führt keine App aus.

## Laufbegrenzung und Abnahme

Die [Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wies drei Wiederholungen unter den ursprünglichen Namen und drei weitere mit veränderten Namen zurück. Auch die [gebündelte iPad-Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) blieb bei offenen Aufträgen gesperrt. Für diese sieben Gegenproben entstand keine Workflowausgabe. Die Sperre wirkt im lokalen Werkzeug. Der [Befund zum 29. Dezember](startbefund-d8ce758.md) zählt getrennte GitHub-Läufe.

Die unabhängige fachliche Beurteilung bleibt auch nach den [5’952 Berichtszuständen und 1’488 Zeitverläufen für die Jahresaufträge](jahresbelege-f829728.json) offen.

Für f829728 fehlen die 54 nativen Speicherfälle und 264 Bedienfälle auf der Apple-Plattform. Am 30. Dezember um 08:35:03 UTC waren 3 ältere iPad-Aufträge offen. Für diesen Stand wurde kein weiterer eingereiht. Die unabhängige Prüfung und die Trennung der Berechtigungen stehen aus. Der Zugriff für Signierung und Upload zu App Store Connect ist nicht bestätigt. Der verarbeitete interne TestFlight-Build fehlt. Die vier vorgeschriebenen Prüfungen des Hauptzweigs bleiben bestehen.
