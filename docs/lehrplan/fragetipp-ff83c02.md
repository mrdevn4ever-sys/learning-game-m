# Fragen als Hilfe und Fehler bei den Prüfungen

[App ff83c02](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ff83c02e9643466557d54f520b2db58af57e8142) · [Prüfplan](https://github.com/mrdevn4ever-sys/learning-game-m/commit/cee23f27f087bd64539a54a29f93146711cd8173) · [Gerätecheck](geraetecheck.md) · [13 Kriterien](abnahme.md)

## Wieso so viele Fehlermeldungen ankamen

Am 29. Dezember nach Schweizer Zeit endeten [145 eigene Starts mit Fehlern](startbefund-d8ce758.md). 33 stammten vom Vortag. Alle 145 gehörten zu verschiedenen Diagnosezweigen. Als das erste Ergebnis zum Ausgangsstand eingetroffen war, war noch keiner der 83 weiteren Starts mit demselben Befund ausgelöst worden. Bei 84 traf der gleiche Befund zum eingefrorenen Ausgangsstand und der Beschreibung der Änderungen zu. 38 betrafen iPad-Aufträge, davon vier ohne Runner. Die übrigen 23 verteilen sich auf Prüfprogramme, Testbestand, Inhalte und Swift. Der [Fall auf dem Mailbild](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) gehört zur iPad-Gruppe. Auf einem [Zwischenstand](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886/job/163062571400) gelangen beide damals beanstandeten Eingabeproben. Eine Aussage zum heutigen Produkt erfordert eine neue Messung auf diesem Stand.

Die [Linux-Prüfung für ec94a0d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52792358129/job/163408599169) endete am 30. Dezember um 16.45 Uhr UTC erfolgreich. Im Bericht stehen 2’471 Swift-Tests aus 198 Gruppen. Das Inventar entsprach `6a05ba7168cbc32ab39a93b3ea9ddb0f0f85f585218ed3d33bc1f8b47823638a`. Der Erfolg bezieht sich auf ec94a0d. Für ff83c02 wurde kein GitHub-Lauf gestartet. Vor einem weiteren Auftrag die vorhandenen Ergebnisse und laufenden Prüfungen vergleichen. Die [lokale Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) setzt den Vergleich der Zweige, Vorlagen und des Testbestands voraus.

## Was Kinder ausprobieren können

- Bei 64 Aufgaben erscheint auf Wunsch eine einzelne Frage zum ersten Schritt. Für «Haus» wird das Kind etwa gefragt, was nach dem Weglassen des ersten Geräuschs zu hören ist. Die Frage ist vor jeder Selbsteinschätzung erreichbar. Beim Schliessen geht der Fokus zur Taste zurück. Die zweite Aufgabe, ihre drei Hilfestufen und das Beispiel bleiben getrennt.
- Bei den drei Deutsch-Aufgaben D.4.A.1.c, D.4.F.1.b und D.5.E.1.b verrät die neue Fassung das gesuchte Wort vor der Antwort nicht. Eine wieder aufgenommene frühere Frage behält ihren Wortlaut. Bei D.5.C.1.b und D.5.E.1.d wurden Beispiele zu Wortgrenzen und verwandten Wörtern korrigiert. Für die 199 Parallelaufgaben blieb die Prüfsumme der Antworten gleich. Der Vergleich der Aufgaben wurde nach der Prüfung der geänderten Impulse aktualisiert.
- Bei 248 englischen und französischen Stationen wurde der zweite Satz kontrolliert. In sechs Fällen lieferten die beiden Hilfen zusammen zuvor alle Wörter. In 51 Fällen wiederholte die zweite Hilfe nur den bekannten Anfang. Die zweite Hilfe gibt nun einen kürzeren Anfang oder eine andere Spur. Der lokale Wortvergleich fand nach der Korrektur in beiden Gruppen keinen weiteren Treffer. Er misst keine Lernwirkung.
- Auch mit ae, oe oder ue kann eine indirekt formulierte Quellenfrage eine Rückfrage auslösen. Das Kind muss die gemeinte Frage bestätigen. Die Lesekarte bleibt die Grundlage der Antwort. Bei «Das Lied ___ weiter» erhalten «spielt weiter», «läuft weiter» und «laeuft weiter» einen Formhinweis zum doppelten Wort. Die Bewertung der Antworten bleibt gleich.

## Prüfungen auf ff83c02

| Prüfung | Beobachtung |
| --- | --- |
| Verifizierter Teilauszug aus Git | 351 lokale Tests bestanden. 289 zu Lerninhalten und 62 zu Ausgabe, Sprache und Gerätewerkzeugen. |
| Prüfplan mit nachgebildeten Rückgaben | 138 lokale Tests bestanden. In zwölf Gruppen sind je einmal alle 266 UI-Kennungen und 57 SwiftData-Kennungen enthalten. |
| Vorlagen, frühere Prüfstände und Sperren | 118 lokale Tests bestanden. Zehn Shellabschnitte im Linux-Auftrag und 63 im gemeinsamen iPad-Auftrag bestanden die Syntaxprüfung. |
| Abgleich zweier lokaler Zählungen | 2’484 Pakettests, 57 SwiftData-Tests und 266 UI-Tests. 13 neue Pakettests, fünf geänderte und eine erweiterte UI-Probe gegenüber ec94a0d. Keine frühere Kennung entfernt. |
| Quellen und Antworten | 199 von 199 Kontrollfragen stimmten überein. Alle 199 einzeln vertauschten Antwortschlüssel fielen auf. |

Das lokale Modell für indirekte Fragen umfasste 212 Fragen auf 99 Karten. Bei 9’560 Schreibweisen gab es genau einen Bestätigungsvorschlag. 19’120 abgeänderte Fälle mit Zusatz oder Verneinung blieben ohne Vorschlag. Diese Modellprüfung ist von der Swift-Ausführung getrennt. Die statische Prüfung der Lernstationen ordnete allen 1’405 Fragen die 2’810 Hinweise zu.

Die lokale Einteilung lehnte zwei Testnamen mit Umlaut auf [ea50db1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ea50db1918f002219dd6930b705acbdd7c731c81) ab. Die Korrektur betrifft nur die beiden Methodennamen. Bei passenden Anzahlen, aber unzulässigem Namen bricht auch [bestand.py](../../steuerung/werkzeuge/lernreise/sammelprobe/bestand.py) jetzt vor der Ergebnismeldung mit Datei und Kennung ab. Das frühere Inventar wurde als Gegenprobe abgewiesen. Das korrigierte Inventar mit der Summe `487ffb7a4fc22a368a13345796f9140b140f246cea1e75471319eeaf58a25bb9` wurde für die [inaktive Linux-Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/vorlagen/lernheft-ff83c02.yml) angenommen.

## iPad und Abnahme

[iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) · Der Simulatorbuild gelang. Beim Schritt mit neun Bedienproben meldete GitHub einen Fehler. Die Release-Einstellungen bestanden. Am 30. Dezember um 17.00 Uhr UTC war der unsignierte Gerätebuild weiterhin als laufend verzeichnet. Die Einzelbefunde waren noch nicht abrufbar.

Der Gerätebuild startete laut GitHub um 16.03.44 Uhr UTC und hat in der Vorlage ein Limit von 55 Minuten. Aus der Statusanzeige allein lässt sich die Ursache der Verzögerung nicht ableiten. Acht der neun Testmethoden haben in 3a9e342 und ff83c02 denselben Wortlaut. Eine zusätzliche Kontrolle in der Skizzenprobe prüft die Strichzahl und den Zustand der beiden Korrekturtasten nach dem Wiederöffnen. Der Methodenvergleich sagt nichts über eine unveränderte App oder einen erfolgreichen Test aus.

Auf ff83c02 stehen die echte Swift-Ausführung, alle Apple-Tests und die Prüfungen mit Kindern und Fachpersonen aus. Der verfügbare Zugang kann in beide Projekte schreiben. Die unabhängige Abnahme, Apple-Signierung, Zuordnung in App Store Connect und Verarbeitung eines signierten internen TestFlight-Builds sind offen. Eine Veröffentlichung ist nicht vorgesehen.
