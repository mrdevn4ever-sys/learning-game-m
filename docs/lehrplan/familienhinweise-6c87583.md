# Welche Hilfe passt zur Aufgabe?

[App 6c87583](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6c87583b2d7e53b2782ed8a899c2b4c152af8781) · [Offene Abnahme](abnahme.md) · [Geräteproben](geraetecheck.md)

## Gespräch mit dem Kind

Bei einer richtigen ersten Antwort kann die zweite Aufgabe trotzdem schwierig sein. Bei der Liftaufgabe ist die 6 eine Antwort zur Fahrt nach unten. «Ich möchte noch einmal üben» gehört zur anschliessenden Fahrt nach oben. Im geschützten Reisebuch sind beide Aufträge zu sehen. Die Rückfrage beginnt bei dem Teil, den das Kind schon versteht. Das Tagesziel hat daneben seine eigene Angabe und einen eigenen Vorschlag. Je drei gewählte Angaben führen je Auftrag zu drei verschiedenen Gesprächsideen. Die Familie kann den Abschnitt einzeln vorlesen lassen.

Eine neue Kurzaufgabe ohne bestätigte Abgabe oder geöffneten Lösungsvergleich lässt die bisherige Beobachtung stehen. Ein neuer bestätigter Versuch übernimmt keinen alten Übungswunsch. Beim Tagesziel zählt die letzte abgegebene Einschätzung. Das Ablegen allein ersetzt sie nicht. Weder eine Selbstauskunft noch ein geöffneter Vergleich gilt als geprüfte eigene Lösung.

Die [Zuordnung](../../produkt/Packages/Sources/TaskEngine/Zielblick.swift) sucht zusätzlich im gesamten Verlauf des gewählten Kantons nach der letzten Hauptantwort vom Schreibblatt ohne vermerkte Hilfsanfrage. Auswahl und Tastatur bleiben getrennt. Vorlesen, Tipp, Darstellung, Vorübung oder die Rückkehr aus der Auswahl schliessen eine Zuordnung ohne Anfrage aus. Die [Familienansicht](../../produkt/App/Chnobel/Views/ZielwegeView.swift) vermeidet die doppelte Anzeige derselben Abgabe. Die Eingabemethode auf dem Blatt bleibt offen.

## Rechnen und Nachschlagen

Für 9’151 − 2’966 führt ein Sprung um 3’000 zunächst zu 6’151. Der Unterschied ist 34. Die Lösung ist 6’185. Die [Rechenhilfe](../../produkt/Packages/Sources/TaskEngine/Zahlenhilfe.swift) prüft mögliche Zusammenhänge an einer anderen Rechnung. Eine bestimmte Fehlerursache ist mit der eingegebenen Zahl allein nicht belegt.

| Eingabe | Möglicher Zusammenhang | Nächste Frage |
| --- | --- | --- |
| 6’151 | Zwischenhalt beim Runden | Um wie viel ist ein Sprung um 30 bei 73 − 28 zu lang? |
| 6’117 | 34 nochmals abgezogen | Wohin geht der Ausgleich nach dem Sprung von 73 auf 43? |
| 6’195, 6’285, 7’185 | Eine Stelle ist um eine Einheit zu gross | Wie viele grössere Einheiten bleiben nach dem Tausch einer davon in zehn kleinere? |

Für den Tausch muss beim Subtrahieren der Rest unterhalb der betreffenden Stelle zu klein sein. Auch die Nullen bei 3’000 − 2’966 gehören zum Testfall. Der direkte Weg, das Runden, das Zerlegen und ein eigener erster Sprung haben unterschiedliche Zwischenhalte.

Bei der [Offline-Suche](../../produkt/Packages/Sources/TaskEngine/Fragefaden.swift) führen zehn weitere Fragen zu Fakt und Meinung, sieben zum Bildausschnitt und sieben zu Klickködern. Das Kind wählt zunächst die hinterlegte Frage. Deren Erklärung und Quelle bleiben zusammen. Eine Umkehrung wie «Ist eine Meinung ein Beweis?» erhält kein automatisches Ja oder Nein. Der lokale Abgleich fand die 24 Formulierungen jeweils bei der erwarteten der sechs Antwortstellen. Der Vergleich mit den 120 Karten ergab nach Kleinschreibung und Entfernen des letzten Fragezeichens keine Überschneidung mit ihren Fragen, Irrtumsfragen oder Suchbegriffen. Weitere Formulierungen und die Bedienung sind damit nicht geprüft.

## Prüfgrenzen

Der lokale Git-Abgleich rekonstruierte den Produkt-Commit `6c87583b2d7e53b2782ed8a899c2b4c152af8781` mit allen Teilbaumkennungen und 966 ausgelesenen Dateien. 292 lokale Produkttests und 62 Werkzeugtests bestanden. 199 einzelne Vertauschungen der Kontrollantworten wurden erkannt. 48 aktive Sprachlektionen mit 384 Feldern wurden abgeglichen.

Die [Familienprobe](../../steuerung/werkzeuge/lernreise/familienblick.py) ist ein separates Modell der erwarteten Auswahl aus vorhandenen Blattständen. Aus dem Projektverzeichnis lässt sie sich ohne Netzwerk starten.

```sh
python3 -IB steuerung/werkzeuge/lernreise/familienblick.py produkt
```

Sie prüfte 147 Ziele, 155 Tagesaufträge mit den beiden Fremdsprachenfolgen und 285 Zuordnungen zu Klasse und Kanton. Sie verglich 76’950 Kombinationen aus Kurzaufgabe, Tagesziel und Gerätezeit sowie 30’720 Fälle für 160 numerische Hauptaufgaben. 189 numerische Zusatzfragen blieben getrennt. Fünf absichtlich veränderte lokale Kopien mit falscher Sprachfolge, leerem Tagesauftrag, doppeltem Familienziel, fehlendem zweiten Auftrag oder geändertem Zahlenwert wurden zurückgewiesen. Diese Modellprobe führt weder die App noch den Swift-Code aus.

Die beiden lokalen Bestandsprüfungen ergaben denselben SHA-256-Wert `83e3b92dad65e0dd890824698bfcf913bf9fc9f23488d8522996592f56766554`. Alle 2’500 bisherigen Pakettestdefinitionen blieben erhalten. Dazu kommen fünf [Familienfälle](../../produkt/Packages/Tests/TaskEngineTests/ZielblickTests.swift), zwei [Rechenfälle](../../produkt/Packages/Tests/TaskEngineTests/ZahlenhilfeTests.swift) und drei [Medienfälle](../../produkt/Packages/Tests/TaskEngineTests/IndirekteFragenTests.swift). Die 57 SwiftData- und 266 UI-Definitionen sind unverändert. Für diesen Stand fehlt die Ausführung aller drei Gruppen. Der [letzte erfolgreiche Linux-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52807841318/job/163461672221) betrifft 14f3fe0.

Die [145 am 29. Dezember abgeschlossenen Fehlerläufe](startbefund-d8ce758.md) wurden nach Laufkennung, Workflow-Commit und letzter Aktualisierung erneut mit GitHub verglichen. Alle 145 stimmen mit dem Verzeichnis überein. Dieses Paket verwendet keinen zusätzlichen Diagnosezweig. Die [Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) bleibt bestehen. Eine unabhängige Abnahme und der verarbeitete signierte interne TestFlight-Build fehlen.
