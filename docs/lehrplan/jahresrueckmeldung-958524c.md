# Fragen zum Text klären und eigene Erklärungen üben

[Produkt 958524c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/958524c65a301ca3d6368dc76a0aa25eae0d0587) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b67edde550b422ccff710a01fb00d9951e13f4ac) · [Testinventar](erhaltung-958524c.json) · [Ergebnisse](jahresrueckmeldung-958524c.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52722141389) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52722537394) bestanden im ersten Versuch. Darin enthalten sind [2’367 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52722141389/job/163170300908) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52722537394/job/163171630570).

## Wo steht das?

Ein Kind liest den Text über den Mars und fragt «Ist das belegt?». Solange offen ist, welche Aussage gemeint ist, zeigt Chnobel die drei Fragen zu dieser Quelle. Das Kind kann zur ursprünglichen Lesestelle zurückkehren. Erst eine bestätigte Frage öffnet die zugehörige Antwort. Fehlt im Text die Reisezeit, bleibt diese Angabe offen. Bei einer schon gewählten Frage führt die Rückfrage direkt zur Erläuterung.

Unter «Fragen entdecken» kann das Kind «Kurze Antwort zuerst» einschalten. «Warum?» öffnet die ausführliche Erklärung derselben Karte. Der Bereich und die zuletzt geöffnete Karte bleiben beim Zurückkehren wieder erreichbar. Bei mehreren Bedeutungen von «Teilen» und bei den Fragen unter einer Wissenskarte kann das Kind die Auswahl vorlesen lassen.

Die [Tests der Fragehilfe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/958524c65a301ca3d6368dc76a0aa25eae0d0587/produkt/Packages/Tests/TaskEngineTests/FragefadenTests.swift) prüfen bei allen 120 Karten beide Leselängen, die Wahl von 360 Fragen und die Ablehnung derselben 360 Vorschläge in einem anderen Profil. Einzelne Gegenproben trennen ausserdem Kanton und Klassenstufe. Eine schutzbedürftige Eingabe darf den bisherigen Lesekontext nicht weiterreichen.

## Erklären üben

Nach der Übung zu einer Wissenskarte kann ein Kind den Unterschied zwischen zwei Antworten laut oder leise erklären. Beim Mondbeispiel geht es darum, weshalb die schmale Sichel keinen Beweis für einen schmalen beleuchteten Streifen liefert. Ein Tipp lenkt die Aufmerksamkeit auf die helle Hälfte. Bei Bedarf folgen eine andere Darstellung, ein Vergleich und der Lesetext zum Thema. Das Kind kann danach erneut ohne die eingeblendete Hilfe erklären. Der Versuch auf der Karte bleibt unverändert.

Bei jeder der 120 Karten wurden beide Antwortreihenfolgen und je drei Wege geprüft. Das sind eine passende Wahl, eine Korrektur und das Aufdecken zum Vergleichen. In 720 Durchläufen der [Erklärhilfe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/958524c65a301ca3d6368dc76a0aa25eae0d0587/produkt/Packages/Sources/TaskEngine/Wissensprobe.swift) blieben die Hinweise, der Quellentext und die Rückkehr zum freien Erklären an die jeweilige Karte gebunden. Die App zeichnet dabei keine Kinderstimme auf und vergibt keine Bewertung für die Erklärung.

## Zahlen in einer Geschichte

Eine Geschichte nennt 32 Fenster pro Haus und 18 Häuser. In den Feldern wird zuerst nach der Zahl der Häuser gefragt. Bei vertauschten Angaben erklärt Chnobel, warum das Ergebnis gleich bleibt, obwohl die Mengen verschiedene Rollen haben. Ein passender Eintrag im ersten Feld führt zu einer anderen Rückfrage als zwei gleiche Zahlen. Beim Zusammenzählen bleiben beide Reihenfolgen erlaubt.

Die [Tests zu 48 Geschichten](https://github.com/mrdevn4ever-sys/learning-game-m/blob/958524c65a301ca3d6368dc76a0aa25eae0d0587/produkt/Packages/Tests/TaskEngineTests/SachwegTests.swift) umfassen 42 feste Zuordnungen, darunter zehn Gruppenaufgaben mit eigenen Rollenfragen, und sechs Aufgaben mit freier Reihenfolge. In 378 Fällen wurden der Hinweis, der gespeicherte Zwischenstand und die anschliessende Korrektur geprüft. Vor dem Schritt zur Wahl des Rechenzeichens blieb die Lösung verborgen.

## Termine im Rückblick

Bei einer zurückgestellten oder fehlenden Gerätezeit soll ein Werkstatttermin im Elternbericht genauso offen bleiben wie in der Übungsübersicht. Erreicht die Uhr den vorigen Stand wieder, kann die bisherige Frist wieder gelten. Nach einem ausdrücklich gewählten Neustart der Fristen muss der betroffene Termin neu gewählt werden.

Die [Prüfung der Werkstatttermine](https://github.com/mrdevn4ever-sys/learning-game-m/blob/958524c65a301ca3d6368dc76a0aa25eae0d0587/produkt/Packages/Tests/TaskEngineTests/WerkstattplanTests.swift) umfasst Luzern und Bern, drei Fristen und zwei Zeitfehler. Für alle zwölf Kombinationen wurden Speichern, Neuladen, zeitliche Erholung und die erneute Wahl kontrolliert. Ein Termin ist kein Beleg dafür, dass ein Kind die Aufgabe ausgeführt hat.

## Was noch offen ist

Die [Bedienprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/958524c65a301ca3d6368dc76a0aa25eae0d0587/produkt/App/ChnobelUITests/LernmaterialUITests.swift) enthalten 16 zusätzliche Prüfzeilen. Die bisherigen 2’563 Zeilen mit diesen Prüfbedingungen und sechs Prüfungen zur Barrierefreiheit blieben erhalten. Die [Geräteanleitung](geraetecheck.md) beschreibt die ausstehenden Versuche mit Ton, Fokus und grosser Schrift. Die [Messungen zu den Jahresberichten](jahresbelege-958524c.json) kontrollieren zwei Aussagen zur bestätigten Wahl. Die 38 lokalen TestFlight-Prüfungen verwenden künstliche Antworten und Testdaten.

Die [lokale Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) hat vor der zweiten Gruppe 70 Swift-Dateien des Produktstands mit der Vorlage abgeglichen. Sie ermittelte 942 Ansichten und erkannte den absichtlich nachgebildeten Fehler in Zeile 99. Vier abweichende Vorlagen wurden ohne Ausgabe abgewiesen. Die gültige Ausgabe war bytegleich. 43 lokale Prüfungen der Werkzeuge bestanden. Die bisherigen [Fehlerläufe](startbefund-d8ce758.md) und die neueren Fälle bleiben von den Produktprüfungen getrennt.

Der [Mac-Auftrag für 378f42d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) bestand die Bau- und Paketprüfung mit 2’069 Tests in 196 Testsammlungen. Am 30. Dezember um 09:36:32 UTC war dieser ältere Auftrag noch offen. Für 958524c wurde kein zweiter Mac-Auftrag eingereiht. Die 54 nativen Speicherfälle und 264 Bedienfälle auf dem aktuellen Produkt stehen aus. Die gemeinsame Schreibberechtigung für Entwicklung und Prüfbereich besteht weiter. Der Zugriff auf Signierung und App Store Connect ist unbestätigt. Die unabhängigen fachlichen und technischen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
