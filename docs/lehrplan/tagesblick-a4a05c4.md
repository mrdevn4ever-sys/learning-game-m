# Von der letzten Wahl zum nächsten Versuch

[App a4a05c4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a4a05c4dcfbadb4082e1a976669ef53439526d83) · [Prüfwerkzeuge def8e6c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/def8e6cac92837c39a734400013b76738a0b5f7b) · [Gerätecheck](geraetecheck.md) · [13 Kriterien](abnahme.md)

## Was das Kind sehen kann

Bei fünf Dosen und drei Deckeln hat ein Kind «3» gewählt. Nach Abschluss des Modultests kann es unter «Mein Tagesziel» die Frage und seine damalige Wahl nochmals ansehen. «Meine letzte Wahl prüfen» zeigt dazu die Aufforderung, auf drei der fünf Dosen einen Deckel zu malen und die offenen Dosen zu zählen. Bei «5» fragt der Hinweis, welche Dosen schon einen Deckel haben. Die Zuordnung folgt dem Antworttext, auch wenn die Tasten ihre Plätze tauschen.

Der Rückblick betrifft eine bestätigte Wahl zum aktuellen Thema in Klasse und Kanton. Er erscheint nur, solange diese Wahl den Vorschlag begründet. In einem laufenden Modultest und bei einer Pause im selben Fach bleibt er verborgen. Das Öffnen des Hinweises erzeugt keinen neuen Versuch. Eine passende Antwort bleibt als solche erkennbar, auch mit geöffnetem Tipp. Eine Vorleseanfrage belegt keine Wiedergabe und verändert allein die empfohlene Schwierigkeit nicht.

Beim Umrechnen von 2,5 Metern in Zentimeter unterscheidet die Hilfe drei Fälle. Bei «2,5 cm» ist die Zahl gleich geblieben. «25 cm» passt zahlenmässig zu Dezimetern, «2500 cm» zu Millimetern. Der Hinweis fragt, ob von der gesuchten Einheit mehr oder weniger nötig sind. «25 dm» bezeichnet dagegen die korrekte Länge in einer anderen Einheit. Nur exakte Verhältnisse zählen. Ein Wert knapp daneben erlaubt keinen Schluss auf die Rechenweise.

In der Offline-Suche kann nach «Hat die Schweiz 26 Kantone?» die Eingabe «Stimmt das? Wasser wird in der Erklärung gar nicht behandelt.» folgen. Zuerst erscheint die Frage zur Keimung. Erst nach Bestätigung wird der entsprechende Beleg gezeigt. Die 120 Karten behalten ihre 360 Fragen. Von den bisherigen Aussagen sind 151 unverändert für die direkte Suche hinterlegt. Für 209 gibt es eine ausführlichere Fassung. Bei 207 alten Kurzformen wird eine Rückfrage angeboten. Zwei alte Sätze zum Klavier und zur Gewaltenteilung lösen weiterhin die Schutzregeln aus. Die neuen Fassungen benennen das Thema ausdrücklich. Der Schutz bleibt vorrangig.

## Was überprüft wurde

| Gegenstand | Lokaler Befund |
| --- | --- |
| Antworttexte und Hinweise | 441 Karten aus 147 Themen in allen sechs Reihenfolgen. Von 7’938 Zuordnungen hatten 5’292 einen passenden Hinweis. Bei 2’646 passenden Antworten blieb er aus. |
| Einheiten | 233’699 Modellvergleiche in 44 Richtungen mit ganzen Millimetern, Milligramm und Millilitern. Null und Grenzwerte eingeschlossen. |
| Quellenfragen | 1’440 direkte und 627 getrennte kurze Suchformen im Datenvergleich. 10’335 Zusätze wurden im Vergleichsmodell zurückgewiesen. |
| Inhalte und Werkzeuge | 354 lokale Python-Tests im überprüften Teilauszug. 199 Kontrollfragen einschliesslich vertauschter Schlüssel. |
| Diagnosewerkzeuge | 138 Tests zur Verteilung mit nachgebildeten Ergebnissen und 128 zur Vorbereitung der Aufträge. Die frühere Anzahl und ein veralteter Inhalt bei unveränderter Anzahl wurden getrennt abgewiesen. |

Die Modelle vergleichen Daten und Regeln ausserhalb der App. Für die Ausführung vorgemerkt sind 2’494 Pakettests, 57 SwiftData-Tests und 266 UI-Tests. Zehn Pakettests kamen hinzu. Eine bestehende Paketprüfung sowie die beiden UI-Prüfungen für Modultest und Themenwechsel wurden erweitert. Prüfsumme des ermittelten Bestands in SHA-256 ist `52f2660c7acff68d0a2f9096b691368f224a2fd7feff78142f7045638806f6ce`.

## Doppelte Starts vermeiden

Nach [145 gemeldeten Fehlerläufen am 29. Dezember](startbefund-d8ce758.md) berücksichtigen die [lokalen Linux-Werkzeuge](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) zusätzlich die abgeschlossenen Zweignamen der jüngsten GitHub-Seite. Am 30. Dezember um 17.28 Uhr UTC enthielt sie 99 abgeschlossene Aufträge und einen laufenden iPad-Auftrag. Bei leerer Zweigliste verweigerte die lokale Einzelprüfung sowohl die Wiederholung des [erfolgreichen Auftrags](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52792358129) als auch des [fehlgeschlagenen Auftrags](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52788787469). Für die Sammelprüfung wurde das Verhalten mit Testdaten geprüft.

Der Schutz berücksichtigt die letzten 100 Einträge zusätzlich zur angegebenen Zweigliste und den Vergleichsvorlagen. Direkte Pushes ausserhalb dieser Werkzeuge bleiben möglich. Die [Linux-Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/vorlagen/lernheft-a4a05c4.yml) und die [iPad-Vorlagen](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) sind inaktiv. Kein neuer Prüflauf wurde für diese Änderungen ausgelöst.

## Offene Nachweise

Beim [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) gelang der Simulatorbuild. Der Schritt mit neun Proben schlug fehl. Um 17.31 Uhr UTC meldete GitHub den unsignierten Gerätebuild weiter als laufend. Welche Einzelproben betroffen waren, blieb offen. Für a4a05c4 fehlen echte Swift- und Apple-Ergebnisse, fachliche und unabhängige Prüfung, Signierung und die bestätigte interne Verarbeitung in App Store Connect. Alle 13 Kriterien bleiben offen.
