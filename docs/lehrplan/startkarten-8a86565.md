# Die vier Startkarten öffnen und Textstellen prüfen

[Produkt 8a86565](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8a865651a524e8ba8eb185ade011ebae116255c7) · [Werkzeuge d4f23d0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d4f23d0d6deddc35ab92375f5c9e5e294fe18765) · [Einzelnachweise](startkarten-8a86565.json) · [iPad-Plan](ipadfolgen-8a86565.json) · [13 Kriterien](abnahme.md)

## Vom Start zum Schreibblatt

Die Lernreise hat eine eigene Taste. Unter «Etwas entdecken» folgen «8 + 7», «Laute und Lesen», «Berggruss» und «Schreibblatt». Das [Reiseheft](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/App/Chnobel/Views/ReiseheftView.swift) legt alle vier beim Aufbau des Rasters an. Zuvor konnte die letzte Karte erst beim Scrollen entstehen, während der Test bereits vor dem Scrollen nach ihr suchte.

Das [Raster](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/Packages/Sources/TaskEngine/Profilverwaltung.swift) misst die verfügbare Breite. Bei weniger als 488 Punkten steht jede Karte in einer eigenen Zeile. Ab 488 Punkten passen zwei nebeneinander, ab 994 vier. Im kompakten Modus oder bei grosser Schrift kann eine einzige Spalte Vorrang haben. Zwei neue Modelltests prüfen unter anderem 1’121 ganzzahlige Breiten. Sie messen weder die Schrift noch die sichtbaren Ziele auf dem Gerät.

Der Sichtschutz verdeckt die inaktive App weiterhin. Nur während der Abdeckung wird die ganze Ansicht vor Bedienungshilfen verborgen. Fehlt die Profiltaste im Test, prüft der [Starttest](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/App/ChnobelUITests/LernreiseUITests.swift) zuerst, ob die App noch läuft. Die weiteren Prüfstellen unterscheiden unter anderem ein fehlendes Fenster, einen Dialog und eine falsche Art des Bedienelements. Der [Skizzentest](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüft vor dem ersten Wischen, dass jede der vier Tasten genau einmal vorhanden und aktiviert ist. Anschliessend muss die Eingabe im Schreibblatt gelingen.

## Was sagt der Text wirklich?

Bei der Frage nach einem Teiler von 24 gibt der Text die 24 schon vor. Gesucht ist die Zahl, durch die geteilt werden soll. Das Kind kann eine positive ganze Zahl einsetzen und prüfen, ob ein Rest bleibt. Die Anleitung schliesst eine Division durch null ausdrücklich aus.

Eine Schattenzeichnung verrät ohne Massstab keine Länge in Metern. Bei weissen Klavierbeinen hilft ein Farbfoto bei der Farbfrage. Für das Material braucht das Kind zusätzlich eine Beschreibung. Diese Beispiele zeigen, wie die App bei einer offenen Frage einen nächsten Schritt anbietet.

Die [120 Karten](quellenfragen.tsv) enthalten je drei Fragen. 16 weitere Karten erhielten eine eigene Erklärung für einen Widerspruch, damit sind es 28. In den Texten wurden 23 Belegstellen präzisiert, 15 fehlende Angaben verständlicher erklärt und 16 Prüfaufträge überarbeitet. Die Gruppen überschneiden sich. Drei neue Swift-Tests prüfen die Änderungen an den Texten.

Beim Gegenlesen von 90e565d fielen vier Stellen auf. Für 8a86565 gelten folgende Präzisierungen in der [Fragentabelle](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/Packages/Sources/TaskEngine/Quellenfragen.swift) und in den [Erklärungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/Packages/Sources/TaskEngine/Quellenweg.swift).

| Beispiel | Was das Kind jetzt prüfen kann |
| --- | --- |
| Dreieck im Plan | Die Grundseite und die senkrechte Höhe werden zuerst mit dem Massstab in Meter umgerechnet. Bei 1 zu 100 entsprechen 4 cm und 2 cm auf dem Plan in Wirklichkeit 4 m und 2 m. Die Hälfte der Rechteckfläche beträgt 4 m². |
| Hundert Klicks | Die Aussage und die Frage betreffen einen einzelnen Tag. Das Kind sucht in der Tagesstatistik nach genau 100. Die Summe mehrerer Tage beantwortet die Frage nicht. |
| Frauenstimmrecht | Das Kind klärt, welches Dorf und welche der zwei Abstimmungen gemeint sind. Erst bei einzeln ausgewiesenem Dorf lässt sich die gesuchte Teilnehmerzahl ablesen. |
| Adjektiv | Die Karte erklärt die Verwendung mit «sein». «Der Drache ist müde» ist als Beispiel gekennzeichnet und bleibt vom Wortlaut des Lesetexts getrennt. |

Die [ergänzten Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8a865651a524e8ba8eb185ade011ebae116255c7/produkt/Packages/Tests/TaskEngineTests/QuellenfragenTests.swift) vergleichen auch den Wortlaut der offenen Klickfrage mit der zugehörigen Aussage. Die Prüfung der 120 Fundstellen hat 1’324 absichtlich veränderte Zuordnungen abgewiesen.

## Nachweise für denselben Produktstand

| Prüfung | Ergebnis und Grenze |
| --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52670644310/job/163000849693) | 2’227 Tests in 198 Gruppen bestanden. |
| Lesefragen | 360 Fragen, 1’060 geprüfte Wortpositionen ohne Mehrdeutigkeit in diesem Vergleich. Das Verfahren prüft mögliche Verwechslungen im vorhandenen Fragenbestand. |
| [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52670644310/job/163000849058) | 110 Zahlen und Berichtigung von 16 auf 15. Wechsel, Rücknahmen, Neustart, Abbruch und Speicherfehler mit nachgebildetem Speicher. |
| [Inhaltsprüfung und Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52670872951/job/163001604359) | 118 Werkzeugtests. Die [fachliche Zuordnung](auftragsabgleich-8a86565.json) enthält 64 unterschiedliche Aufträge in elf Gebieten. Pro Kanton sind 62 Aufträge, 60 Fach- und Klassenkombinationen sowie 25 Nachfolger verknüpft. Eine unabhängige Bewertung der Tiefe bleibt offen. |
| [Dateiabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52670872951/job/163001604634) | 2’594 Pfade, davon 21 geänderte bestehende und 2’573 neue. 63 Gegenproben bestanden. |
| Apple-Vorbereitung | 38 lokale Tests mit künstlichen Antworten. Die Zuordnung umfasst 54 Speicher- und 264 Bedienfälle. Der vollständige Durchlauf auf Apple-Geräten steht aus. |

Beim [ersten Lauf für die vier Präzisierungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52669426376/job/162996795782) schlug eine Prüfung fehl. In der Hilfe zur Abstimmung fehlte der konkrete Verweis auf die Ergebnistabelle. Die Korrektur ergänzt das Wort in der Lernhilfe. Sämtliche Prüfungen blieben unverändert.

## Ergebnisse der iPad-Proben

[Protokoll zu 90e565d](startkarten-90e565d.json) · [Vorheriger Prüfplan](ipadfolgen-90e565d.json) · [Paketlauf des Vorgängers](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52667916013/job/162991844691)

Die iPad-Prüfungen gelten für den [vorherigen Stand 90e565d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/90e565d09d9455c428196183e837accbb98e46ee). [Der Intel-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) lief im Schritt «Neun gezielte iPad-Proben zur Eingabe und zum Öffnen ohne Freigabe» (Abfrage um 03:35 UTC). Xcode baute das Testprojekt für den Simulator. [Der Lauf auf Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) endete ohne zugeteilten Mac und ohne ausgeführte Prüfschritte (Abfrage um 03:35 UTC). Für die Lernhilfen auf 8a86565 ist eine eigene Prüfung mit derselben Auswahl eingereiht. [Der Intel-Lauf für 8a86565](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) wartete hinter dem laufenden Auftrag derselben Gruppe (Abfrage um 03:35 UTC). Kein Ergebnis des Vorgängers wird auf diesen Stand übertragen.

Beim [gemeldeten Fehler](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) waren das Lautthema nach der Rückkehr und das Zeichenfeld betroffen. Auf [22a404f](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835) bestanden in acht ausgewerteten Gruppen 20 von 192 Bedienfällen. 150 der 172 Fehler traten beim Einstieg in die Lernreise auf. Auf [8a79169](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540) bestanden nur die zwei Fälle mit ungültigen Testkennungen. Sechs Tests scheiterten am Profilknopf und einer beim Öffnen des Schreibblatts. GitHub teilte dem [Lauf für 03094be](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52663310449) keinen Mac zu. Er endete ohne Testschritt. Keiner dieser Läufe prüfte 8a86565.

Die [vier früheren Betriebsproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52628292225/job/162970107182) lieferten keine brauchbaren Zeit- und Speicherwerte. Für dieses Produkt bleiben die Betriebsprüfung, die unabhängige Bewertung der Inhalte und das vollständige Apple-Inventar offen.

Für die unabhängige Prüfung fehlen getrennte Berechtigungen und der Freigabedienst. Der Signierzugang und ein von Apple verarbeiteter interner TestFlight-Build dieses Stands sind nicht nachgewiesen. Die Integrationssperre bleibt bestehen.
