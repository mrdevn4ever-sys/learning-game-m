# Was macht diese Taste?

[Produkt e823ddf](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e823ddf291b6cd7a433598bc924f45077ec034b2) · [Prüfwerte](bildanleitung-e823ddf.json) · [Geräteplan](ipadfolgen-e823ddf.json)

## Starten und wiederfinden

Auf der [Startseite](../../produkt/App/Chnobel/Views/ReiseheftView.swift) öffnet der Lautsprecher neben dem Tier die Bildanleitung. Der Pfeil im Kreis führt beim ersten Besuch zur Rechenaufgabe. Wer schon eine Seite geöffnet hat, hört stattdessen, dass sich dort die letzte Seite wieder öffnen lässt. Die weiteren Bilder zeigen die Verkehrsmittel, die Landkarte, die vier Stationen und den Profilwechsel. Bei geschütztem Wechsel verweist der letzte Satz auf eine erwachsene Person.

## Wie lege ich Plättchen?

Oben im [Rechenheft](../../produkt/App/Chnobel/Views/Phase0NotebookView.swift) steht derselbe Lautsprecher. Die Bildreihe mit Kreis, Finger und Häkchen zeigt die Auswahl. Die Schale trägt an allen drei Zielorten dasselbe Zeichen. Eine weitere Berührung des gewählten Plättchens hebt die Auswahl auf. Der gebogene Pfeil nimmt einen Zug zurück. Für die Zahleneingabe unterscheiden sich Löschen, Übernehmen und Abgeben durch eigene Symbole.

Die neun Bedienbilder erklären auch, was Glühbirne und Auge bedeuten. Ein Tipp oder eine Demonstration erfordert weiterhin die eigentliche Taste im Rechenheft. Die Bildanleitung hat keinen Zugriff auf die Sitzung. Sie spricht weder die Lösung noch die Eingabe eines Kindes aus. Chnobel wertet den Aufruf nicht als Leistung.

## Sprache und Stille

[Die Sätze und der Wiedergabezustand](../../produkt/Packages/Sources/TaskEngine/Lernansage.swift) liegen im Paket. Der Startbildschirm fordert keine Stimme auf Vorrat an. Nach dem Öffnen beginnt die erste Ansage, ausser VoiceOver ist aktiv. Jede Bildzeile kann nochmals gewählt werden. Ein Quadrat im Kreis stoppt den Ton, das Kreuz schliesst die Anleitung. Bei fehlender deutscher Systemstimme bleiben Bilder und Sätze verfügbar. Bei einem Abspielfehler ist ein neuer Versuch möglich.

Jeder Aufruf hat eine eigene Kennung. Verzögerte Rückrufe eines früheren Auftrags dürfen den nächsten nicht ändern, auch wenn dieselbe Bildzeile gewählt wurde. Bei Verlassen der Seite, inaktiver App oder gesperrtem Zugang endet die Anleitung. Ein Wechsel von VoiceOver stoppt die Wiedergabe.

## Geprüft und offen

- [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52627132715/job/162855986978) mit 2’101 Tests in 198 Suiten. Die [fünf ergänzten Tests](../../produkt/Packages/Tests/TaskEngineTests/LernansageTests.swift) prüfen die vier Kombinationen von Lesezeichen und Profilschutz, Bildzuordnung, neutrale Sätze, Wiederholung, fehlende Stimme, Abspielfehler und 81 Kombinationen alter und neuer Bildaufträge beim Rechnen.
- [Die erste Inhaltsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52627544905/job/162857402618) erwartete 900 SwiftUI-Deklarationen. Vier kamen im Reiseheft hinzu. Die zweite Probe erfasst 904 in denselben 70 Dateien und prüft die unveränderte negative Gegenprobe in NotebookView. Die [erneute Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52627710964/job/162857978366) bestand einschliesslich der 68 Prüfungen der iPad-Werkzeuge. Der [Auftragsabgleich](auftragsabgleich-e823ddf.json) umfasst 25 Kartenersetzungen und 64 Jahresaufgaben. Er vergleicht die internen Bezüge zu Luzern und Bern. Die unabhängige Prüfung der Lehrplanabdeckung bleibt offen.
- [Der Simulatorauftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52628292225) bindet dieselbe App an die Betriebsprobe und vier einzeln ausgewertete UI-Fälle. Zwei verwenden eine ausdrücklich simulierte fehlende Stimme. Zwei greifen die [Bedienfehler von 106c](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) auf. Xcode muss zusätzlich zum richtigen Einzelfall eine erfolgreiche Zusammenfassung ohne Auslassungen, Fehlschläge und Laufzeitwarnungen liefern. Der Auftrag liefert weder die Ergebnisse aller 300 Apple-Tests noch Hardwarebelege.
- In [einer älteren Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52601986825/job/162826003226) für c9b5925 scheiterten der Start und die Speichermessung beim Wegwechsel. Der Bericht enthält weder gültige Startzeiten noch einen Speicherwert. Die genaue Ursache ist offen. Die neue [Zuordnung von Fehlerzeilen](../../steuerung/werkzeuge/lernreise/betrieb/test_bildstellen.cjs) berücksichtigt 61 zusätzliche Zeilen vor den unveränderten Betriebstests. Lokal blieben 20 Zuordnungen erhalten. Geänderte oder gemischte Quellen ergeben keine vermutete Stelle.
- [Ein separater älterer Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162434114889) für 3fe424a scheiterte bei der Mondaufgabe in Zeile 650. Dort sucht der Test die Prüftaste und verlangt, dass sie vor der ersten Wahl inaktiv ist. Das Protokoll trennt eine erfolglose Suche nicht vom falschen Zustand. Im [heutigen Test](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) steht die entsprechende Prüfung in Zeile 1668. Eine erfolgreiche Wiederholung fehlt.
