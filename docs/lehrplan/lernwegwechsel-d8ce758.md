# Eine Rückfrage nur auf der passenden Lernseite zeigen

[Produkt d8ce758](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881) · [Prüfwerkzeuge f5a5f73](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f5a5f73d8f9411f1157f7f6552ab3e22b04d7e66) · [Prüfdaten und Einzelfälle](lernwegwechsel-d8ce758.json)

[2’343 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698642413/job/163092396603) und [118 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698872073/job/163093157013) bestanden. Für d8ce758 steht der iPad-Test aus. Beim Abruf um 07:00:12 UTC waren noch ältere Diagnosen offen. Es wurde kein zusätzlicher Apple-Lauf eingereiht. Die unabhängige Prüfung braucht getrennte Berechtigungen und einen erreichbaren Freigabedienst. Für d8ce758 fehlen die vollständige iPad-Prüfung, ein bestätigter Signierzugang und der Nachweis, dass Apple den signierten internen TestFlight-Build verarbeitet hat. Die Integrationssperre bleibt bestehen.

## Was lässt sich aus dem Verlauf schliessen?

Wer eine Antwort auswählt und erst danach den Tipp öffnet, hat beim Prüfen dieselben sichtbaren Hilfen wie ein Kind, das den Tipp zuerst geöffnet hat. In beiden Fällen lautet die Meldung «Deine Wahl passte. Beim Prüfen war der Tipp zur Karte offen.» Ob das Kind die Hilfe gelesen hat, bleibt unbekannt. Auch nach mehr als zwei Versuchen beziehen sich die Hinweise auf die letzten bestätigten Wahlen.

Eine passende Antwort ohne Kartentipp kann nach mindestens 86’400 Sekunden laut Geräteuhr zu einer weiteren Frage führen. Der Abstand reicht von der vorherigen Abgabe bis zur nächsten Anzeige derselben Karte. Eine Lektionsangabe kann kurz davor erfolgt sein. Deshalb lautet die Überschrift «Eine weitere Frage zur Karte». Bei einer unklaren Uhr bleibt die passende Wahl sichtbar. Ein beim offenen Blatt gemeldeter erheblicher Zeitwechsel blendet die zeitabhängige Frage aus. Beim erneuten Öffnen wird der Weg neu geprüft.

Der Einstieg in die Lernseite erhält nur den zum Profil und zum aktuellen Heft passenden Vorschlag. Der Wechsel zu einem anderen Abschnitt entfernt die Rückfrage aus dem sichtbaren und dem vorgelesenen Text. Nach dem Speichern einer neuen Angabe bleibt die bisherige Rückfrage auch beim Zurückblättern verborgen. Änderungen an der sichtbaren Hilfe stoppen die laufende Ausgabe und schliessen ein offenes Beispiel.

| Beobachtung | Meldung oder Reaktion | Grenze |
| --- | --- | --- |
| Eine unpassende Wahl zur Folge aus Sternen und Kreisen | Eine Frage zum gewählten Bild begleitet den Einstieg über «Mitmachen». | Eine spätere Änderung der Antwort vor dem Prüfen zählt nur einmal. |
| Nochmals dieselbe unpassende Wahl | «Verstehen» bietet eine andere Darstellung mit Handzeichen. | Stimmen Frage oder gewählter Wortlaut nicht überein, entfällt der Hinweis auf die gleiche Antwort. |
| Das Kind trägt «Schritt» im Heft ein | Beim Wiederöffnen führt die neue Angabe zur Lernseite. | Die frühere Kartenwahl taucht im offenen Blatt nicht wieder als aktueller Rat auf. |
| Die Gerätezeit liegt vor der letzten bestätigten Abgabe | Ohne belastbaren Abstand bleibt die Meldung zur passenden Wahl. | Die Zeitangabe belegt weder durchgehendes Üben noch eine Pause. |

## Nachweise und offene Fälle

Drei zusätzliche Swift-Tests behandeln in beiden Kantonen das Öffnen des Tipps vor und nach der Wahl, den Ersatz einer Rückfrage durch die neue Selbsteinschätzung sowie die Gültigkeit der Zusatzfrage beim Wechsel der Uhr. Die bestehende Bedienprobe `testKompassLektionscheckUndAbschnittBleibenGetrennt` enthält nun auch Schritte für das Lesefenster und die Rückkehr zum vorherigen Teil. Die Prüfung im Simulator, die Sprachausgabe und die Reaktion auf die Systemmeldung zum Uhrwechsel sind für d8ce758 offen.

Zwei Läufe prüfen d8ce758. Die [erste Gruppe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698642413) umfasst fünf Jobs für die Pakete, die Antwortfolgen, das Schreiben, die Heftprobe und die Gerätequellen. Die [zweite Gruppe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698872073) vergleicht die Textfragen, den Umfang der Änderungen und die Lerninhalte mit der gebundenen Testliste. Die acht Jobs liefen unter Linux. Die [lokale Zusammenführung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wurde separat geprüft.

Die [zusätzliche Prüfung im gebauten Lernkern](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698872073/job/163093156679) verteilte 21 Frageformen für je 203 Begriffe auf die zwölf Profile. Alle 4’263 Anfragen lieferten den erwarteten Kurztext und die Quelle. Bei 203 Nachfragen blieb das Thema erhalten. In 609 Gegenproben mit den Zusätzen «nicht», «kein» oder «kaum» blieb die Antwort offen.

Der [Gerätelauf zum Stand bff4d4d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52693335447) ist bei GitHub als fehlgeschlagen geführt. Für den einzigen Job ist kein Runner eingetragen. Er wurde ohne ausgeführten Schritt abgebrochen. Die genaue Ursache ist aus den Jobdaten nicht ersichtlich. In den [Prüfdaten](lernwegwechsel-d8ce758.json) stehen ausserdem die 38 iPad-Fehlerläufe mit Abschluss am 29. Dezember nach Schweizer Zeit. 33 weisen mindestens einen fehlgeschlagenen Schritt aus. Vier endeten ohne Zuteilung und ein weiterer nur mit Teilergebnissen. Die Zuordnung zählt den Status von Jobs. Sie kann weder den Inhalt eines Fehlers erklären noch eine Apple-Abnahme bestätigen.

## Umfang und Gerätestand

Der [Abgleich](auftragsabgleich-d8ce758.json) enthält beide Kantone, 11 Lernbereiche, je 60 Fach- und Klassenkombinationen und je 25 überarbeitete Karten. Bei den 64 Jahresaufträgen gibt es 63 Teilbezüge zu Kapiteln. «Die Karte mit der Papiereule» bleibt fächerübergreifend eingeordnet. Der Teilbezug TTG.3.B.1.a gilt für den zusätzlichen Mappenvergleich. Die Klassenzuordnung und fachliche Tiefe warten auf unabhängige Prüfung.

Im [gemeldeten Lauf e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) scheiterten das Öffnen der Deutschaufgabe in den Hausaufgaben und die Probe für freie Entwürfe und Skizzen. Die beiden Fälle stehen im [iPad-Lauf 8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) auf bestanden. Von neun Fällen bestanden dort acht. Das Berichtigen eines Schreibversuchs überschritt das Zeitlimit. Auf dem [Zwischenstand 8429028](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886) bestanden alle neun gezielten Tests im iPad-Simulator. Dazu gehören die beiden gemeldeten Fälle und die zuvor zu langsame Schreibkorrektur. Jeder dieser Befunde gehört nur zum genannten Produkt.

| Früheres Produkt und Lauf | Abruf UTC | Letzter gesicherter Stand |
| --- | --- | --- |
| [90e565d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) | 07:00:14 | cancelled |
| [90e565d · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) | 07:00:15 | failure |
| [8a86565 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) | 07:00:16 | failure |
| [8454ea7 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) | 07:00:17 | failure |
| [9e4e2c9 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858) | 07:00:18 | failure |
| [4fe2e74 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683928229) | 07:00:19 | Gerätebuild ohne Signatur für iPadOS prüfen |
| [ce2fbf6 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52686147396) | 07:00:20 | failure |
| [31a313e · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52688120859) | 07:00:21 | failure |
| [8429028 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886) | 07:00:22 | success |
| [039231c · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52690418829) | 07:00:23 | queued |
| [bff4d4d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52693335447) | 07:00:24 | cancelled |

[Alle Prüfgruppen](ipadfolgen-d8ce758.json) umfassen 54 Speicherfälle und 264 Bedienfälle. Der [Vergleich der Gerätevoraussetzungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698642413/job/163092396604) lief unter Linux. Der frühere Intel-Lauf [52672164253](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) überschritt zwei Bauzeiten und konnte einen älteren Git-Stand nicht lesen. Beim aktuellen Vergleich wurden drei frühere Stände im vollständigen Verlauf geprüft. Die Linux-Proben sagen nichts über die Laufzeit auf dem Mac aus.

Der gleiche technische Zugang hat weiterhin Administrationsrechte im Produkt und im privaten Prüfbereich. Die Prüfung erfasste nur Berechtigungen. Eine getrennte Prüfidentität, ein unabhängiges Freigabeurteil, die Apple-Verträge für die App und der Signierweg sind nicht bestätigt. 38 lokale Prüfungen verwendeten künstliche Apple-Antworten und Testdateien. Es fand kein Upload statt.

## Wiederholen

Der [Swift-Prüfer](../../steuerung/werkzeuge/lernreise/wortfragen/Wortfragen.swift) enthält die erwarteten Kennungen und Frageformen getrennt von der App. Der [ausgeführte Ablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/f2bd662c3dbe9ede0e012e13b775030ad7c2c1a9/.github/workflows/geraeteprobe.yml) baut das Paket für d8ce758, bindet seine öffentlichen Schnittstellen ein und vergleicht die Antworten ohne Netzverbindung im Testcontainer. Bei einer falschen Zuordnung oder einer fehlenden Probe bricht die Prüfung ab.
