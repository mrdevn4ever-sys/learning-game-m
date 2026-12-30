# Lesefragen, Rückblick und Prüfung des iPad-Starts

[Produkt 97e38fa](https://github.com/mrdevn4ever-sys/learning-game-m/commit/97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/98f5d460b72e7363e6588d19ab32ee11062721a2) · [Messwerte](jahresrueckmeldung-97e38fa.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52735431799) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52735711193) bestanden für diesen Stand. Darin enthalten sind [2’390 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52735431799/job/163215213271) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52735711193/job/163216196167).

## Die Hilfsfrage zum Lesetext stellen

Ein Kind fragt, ob eine Reise zum Mars genau sieben Monate dauert. In der Erklärung steht «Welche Angabe fehlt?». Gibt es diese Hilfsfrage ein, öffnet Chnobel wieder die gewählte Aussage mit dem Lesetext und dem Prüfweg. Die Reisezeit bleibt offen. Erst die ausgewählte Aussage bestimmt, ob der Text etwas belegt, ihm widerspricht oder eine Angabe fehlt.

Die [vier neuen Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad/produkt/Packages/Tests/TaskEngineTests/FragefadenTests.swift) umfassen die drei angezeigten Hilfsfragen. Geprüft wurden 120 belegte Aussagen, 120 Widersprüche und 120 offene Fragen. In jedem der zwölf Profile waren es 30, verteilt auf die Klassen 1 bis 6 in Luzern und im deutschsprachigen Bern. Ohne ausgewählte Aussage bietet eine offene Wissenskarte ihre drei Fragen an. Nach einem Abbruch bleibt der Bezug verworfen. Freie Umformulierungen sind mit dieser Prüfung nicht abgedeckt.

## Zusatzfragen im Rückblick

Der Rückblick unterscheidet für jeden der vier Übungsteile Hauptaufgabe, eigene Angabe und Zusatzfragen. Er nennt Wahl oder Eingabe, offene und ausgelassene Aufgaben sowie angeforderte Hilfen. Der Hilfetext zeigt keine Lösungsoptionen. Für die Familienansicht zählt die Reihenfolge, in der die Angaben bestätigt wurden. So bleibt auch nach einer Änderung der Geräteuhr die letzte Angabe zum früheren Teil sichtbar.

Der [Verlaufstest](https://github.com/mrdevn4ever-sys/learning-game-m/blob/97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad/produkt/Packages/Tests/TaskEngineTests/ZielverlaufTests.swift) prüft nach Kantonswechsel, Speichern und erneuter Öffnung acht Teile mit insgesamt 24 Zusatzfragen. Pro Teil gab es eine Wahl, eine ausgelassene und eine offene Frage. Das Beginnen einer neuen Hauptaufgabe erhält den älteren Eintrag bis zur Abgabe. Beide Ersetzungen wurden geprüft.

## Die Startprüfung vor dem nächsten iPad-Lauf

In den vorbereiteten Vorlagen für 51538bc und e0dc341 brach der lokale Quellvergleich vor dem Build ab. Erwartet waren 84 verschobene Zeilen, vorhanden waren 88. Der Profilstart hatte vier zusätzliche Zeilen eingeführt. Die [gemeinsame Ausgabe](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) sperrt beide veralteten Vorlagen. Dieser Befund erklärt keinen der früheren GitHub-Läufe.

Die neuen Vorlagen für Start, Messung und Gerätevergleich verwenden dieselben lokal ausgeführten Prüfbefehle. Der Vergleich umfasst je 20 Stellen in der früheren Tonfassung und der Fassung mit Profilstart. Die temporär hergestellte Tonfassung stimmt byteweise mit dem Original überein. Fünf absichtlich falsche Varianten brachen ab. Die 62 lokalen Werkzeugtests bestanden. Bei offener Warteschlange erzeugte der Befehl keine Ausgabe. [Prüfwerte der Vorlagen](ipadfolgen-97e38fa.json).

## Frühere Fehlschläge

Die [Liste vom 29. Dezember](laeufe-2026-12-29.json) enthält 145 verschiedene Läufe auf 145 Diagnosezweigen. 33 liefen schon seit dem Vortag. 84 scheiterten am Vergleich mit dem eingefrorenen Ausgangsstand. Alle 83 weiteren Läufe dieser Gruppe wurden erst nach der [ersten Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52403669084/job/162098212664) gestartet. Das erklärt einen grossen Teil der vielen Benachrichtigungen. 38 Läufe gehörten zur iPad-Prüfung, 23 zu den übrigen Prüfungen.

Im [iPad-Protokoll zur Meldung um 19.50 Uhr Schweizer Zeit](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) öffnete der Test zunächst die freie Deutschaufgabe. Beim Zurückgehen fand er deren Schaltfläche nicht wieder. Auch eine Prüfung für freie Entwürfe und Skizzen scheiterte. Der Lauf für e82529b wurde am Vortag gestartet. Die vier als fehlgeschlagen protokollierten Schritte gehören zu einem einzigen Lauf. Beide betroffenen Tests bestanden auf dem [Zwischenstand 8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660/job/163022243137). Eine weitere Probe dieses Zwischenstands überschritt das Zeitlimit.

Für den [älteren iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) wurden fünf vollständig protokollierte Gruppen anhand der [damaligen Wahl der Startansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/378f42d42b452b196ede0d025714183cbf7c5cb7/produkt/App/Chnobel/ChnobelApp.swift) verglichen. Alle 104 Fälle mit Reiseheft scheiterten. Alle 16 Fälle mit anderen Startansichten bestanden. 92 Meldungen zeigten direkt auf den Aufruf der Lernreise, sieben auf das Warten auf die Profiltaste, eine auf die Bereitschaft des Reisehefts und vier auf eine gemeinsame Tastenprüfung. Die vier lassen sich keiner einzelnen Taste zuordnen. Eine technische Ursache lässt sich daraus nicht ableiten.

| Gruppe | Geprüft | Bestanden | Fehlgeschlagen |
| --- | ---: | ---: | ---: |
| [1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794) | 24 | 2 | 22 |
| [2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) | 24 | 1 | 23 |
| [4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163189702991) | 24 | 10 | 14 |
| [5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163186764136) | 24 | 0 | 24 |
| [6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163177521723) | 24 | 3 | 21 |

[Alle 145 am 29. Dezember als fehlgeschlagen erfassten Läufe](startbefund-d8ce758.md).

## Offene Nachweise

Am 30. Dezember um 11:05:01 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für 97e38fa wurde kein weiterer Mac-Lauf gestartet. Die Ausführung aller 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand ist offen. Entwicklung und unabhängiger Prüfbereich teilen einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs gelten weiterhin.
