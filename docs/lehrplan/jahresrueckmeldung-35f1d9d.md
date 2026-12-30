# Lernseiten nach ausgelassenen Fragen und freiwillige Zwischenschritte

[Produkt 35f1d9d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/35f1d9d04eacead7839d51073be0e43023eddd5a) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1a0fea56fe11a7fe40490693d846efdf8bc09dd6) · [Testinventar](erhaltung-35f1d9d.json) · [Messwerte](jahresrueckmeldung-35f1d9d.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52714512080) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52714985979) bestanden im ersten Versuch. Darin enthalten sind [2’357 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52714512080/job/163144651931) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52714985979/job/163146244525).

## Was nach dem Modultest passiert

Nach dem Modultest kann ein Kind zu jeder ausgelassenen Frage eine passende Lernseite öffnen. Wer zum Beispiel in Mathematik die Frage zum Unterschied zweier Mengen überspringt, gelangt zur Seite über Differenzen. Beim Schliessen soll die Übersicht mit den bisherigen Antworten erhalten bleiben. Der Weg gilt nur für die gerade abgeschlossene Runde.

Der [Test für die Lernseiten](https://github.com/mrdevn4ever-sys/learning-game-m/blob/35f1d9d04eacead7839d51073be0e43023eddd5a/produkt/Packages/Tests/TaskEngineTests/ModulrueckblickTests.swift) durchläuft alle 120 vorhandenen Kombinationen aus Fach, Klasse und Kanton für Luzern und das deutschsprachige Bern in den Klassen 1 bis 6. Er verwendet jeweils die Varianten A, B und C. Die 360 ganz ausgelassenen Runden enthalten auch Fälle, in denen vor dem Überspringen ein Tipp und eine Auswahl zu sehen waren. Es entstand keine bestätigte Antwort. Bei 720 teilweise übersprungenen Runden wechselten die Reihenfolge und die gewählten Antworten. Nur die 855 bestätigten Antworten stehen im Verlauf.

Bei 1’710 ausgelassenen Fragen stimmte das Ziel mit der jeweiligen Hilfeseite überein. Der Abruf liess den Lernstand unverändert. Nach dem Ende einer Runde war der alte Verweis ungültig, auch wenn dieselbe Aufgabe erneut aufgerufen wurde. Das Wiederabspielen der gespeicherten Schritte ergab vor dem Beenden dasselbe Angebot.

## Ein kleinerer Schritt zum gleichen Beispiel

In sieben Denkgebieten kann ein Kind beim zusätzlichen Beispiel eine kleinere Frage mit zwei Möglichkeiten ausprobieren. Die 14 Fragen haben je zwei unterschiedliche Rückmeldungen. Keine dieser Wahlen verändert das Ergebnis oder die Frist zur Wiederholung. Wenn das Kind eine Frage ausgelassen und bei einer anderen eine unpassende Antwort gewählt hat, spricht die Hilfe beides getrennt an.

Beim Vergleich von neun und vier Würfeln fragt der Zwischenschritt, ob ein zusätzlicher Würfel rechts genügt. Bei «Ja» regt die Hilfe an, vier und eins zusammenzuzählen. Bei «Nein» führt sie zum Weiterzählen bis neun. Wer zurückkehrt, kann anschliessend die eigentliche Frage lösen.

Die [Tests zu den Denkhilfen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/35f1d9d04eacead7839d51073be0e43023eddd5a/produkt/Packages/Tests/TaskEngineTests/DenkangebotTests.swift) prüfen pro Gebiet alle 27 Folgen aus passender, abweichender und offener Antwort. Von 189 Folgen enthielten 133 mindestens eine offene Antwort. In 84 dieser Fälle kam auch eine abweichende Wahl vor. In sieben Fällen blieben alle drei Antworten offen. Diese Prüfung belegt die Zuordnung der Hilfen. Eine Wirkung auf den Lernerfolg wurde damit nicht gemessen.

## Vorlesen und Bedienung

Bei den drei Lautaufgaben sind vor der Wahl die Buchstaben von «Schal», «Schumo» und «Fisch» einzeln im Ansagetext enthalten. Die Ansage erklärt, dass «Schumo» ein erfundenes Wort ist. Die Prüfung umfasst 84 Kombinationen aus Aufgabe und Hilfestand, davon zwölf mit Buchstabieren, sowie 168 Rückmeldungen nach Offenlassen und 504 nach Auswahl. Aussprache, Pausen und Lautstärke bleiben auf dem iPad zu prüfen.

[Ansagetests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/35f1d9d04eacead7839d51073be0e43023eddd5a/produkt/Packages/Tests/TaskEngineTests/DenkansageTests.swift) · [Bedienfälle](https://github.com/mrdevn4ever-sys/learning-game-m/blob/35f1d9d04eacead7839d51073be0e43023eddd5a/produkt/App/ChnobelUITests/LernmaterialUITests.swift)

In der geänderten Bedienprüfdatei sind alle 2’497 bisherigen Zeilen mit XCTest-Zusicherungen enthalten. 13 neue prüfen Elemente der Lernseiten und des Zwischenschritts. Die 216 Testmethoden und sechs Prüfaufrufe zur Barrierefreiheit blieben erhalten. Die 54 Aufrufe der gemeinsamen Startfunktion und die 58 absichtlichen Abweichungen wurden im Quelltext geprüft.

## GitHub-Meldungen vom 30. Dezember

Von Mitternacht bis 09.52 Uhr Schweizer Zeit am 30. Dezember erfasste ich in den letzten 200 fehlgeschlagenen GitHub-Läufen 42 Fehlerabschlüsse. Massgebend ist die letzte Aktualisierung. 34 Läufe starteten am 30. Dezember und acht am Vortag. 24 gehörten zur iPad-Prüfung, zehn zum Lernheft und acht zum Lernplan. Die Einzelbelege stehen unter «fehlermeldungenAm30Dezember» in den Messwerten.

Bei sieben dieser iPad-Läufe begann die eigentliche Prüfung nicht. Bei sechs fiel der einzige Job ohne zugeteilten Rechner aus. Beim [siebten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52602037803) wurde die [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52602037803/job/163139139333) ohne Rechner und ohne ausgeführte Schritte abgebrochen. Alle elf Gruppen wurden übersprungen. Nur der [Schlussabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52602037803/job/163146769117) lief und beanstandete die fehlenden Ergebnisse. Die Daten belegen keine Ursache für die ausbleibende Zuteilung. Bei den übrigen 17 iPad-Läufen gab es mindestens einen fehlgeschlagenen Schritt ausserhalb des Schlussabgleichs. Dazu gehören auch der Bau der App und die Einrichtung der Testumgebung.

Beim [früheren Lauf für 3a5cb7c](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) bestanden 21 von 216 gestarteten Bedienfällen. Bei 175 der 195 Fehler kam der Test bis zum Aufruf der Lernreise. Die zweite der zehn Gruppen erhielt keinen Rechner und wurde übersprungen. Die Ergebnisse betreffen einen älteren Stand. [Aufschlüsselung der Fehlermeldungen vom 29. Dezember](startbefund-d8ce758.md).

## Verbleibende Prüfungen

28 lokale Werkzeugtests bestanden. Eine zusätzliche Kontrolle sperrte auch die drei umbenannten Prüfgruppen und einen iPad-Start bei besetzter Warteschlange. Die 38 TestFlight-Werkzeugtests einschliesslich zwölf Tests zu Apple-Antworten verwendeten nachgebildete Daten.

Für 35f1d9d fehlen die 54 nativen Speicherfälle und 264 Bedienfälle auf der Apple-Plattform. Am 30. Dezember um 08:52:22 UTC waren 2 ältere iPad-Aufträge offen. Für diesen Stand wurde kein weiterer eingereiht. Die unabhängige Prüfung und die Trennung der Berechtigungen stehen aus. Der Zugriff für Signierung und Upload zu App Store Connect ist nicht bestätigt. Der verarbeitete interne TestFlight-Build fehlt. Die vier vorgeschriebenen Prüfungen des Hauptzweigs bleiben bestehen.
