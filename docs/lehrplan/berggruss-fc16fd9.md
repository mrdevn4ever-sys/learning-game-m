# Den Berggruss mit Bildern üben

[Produkt fc16fd9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc16fd92dbe9fac6e8d86efe3935fdf86afe7b38) · [Prüfwerkzeuge d703cc7](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d703cc769743862c5b7310aa4cdb0ae2b01b18b5) · [Ergebnisse](berggruss-fc16fd9.json) · [Geräteplan](ipadfolgen-fc16fd9.json) · [13 Kriterien](abnahme.md)

## Was mache ich mit «Hand, Hand, Faust»?

Beim Berggruss sollen Anfang und Schluss gleich sein. Die Mitte soll anders sein. Wer in dieser Reihe nur die Faust durch eine Hand ersetzt, hat jetzt drei gleiche Zeichen. Der frühere Hinweis führte in eine zweite Sackgasse.

Chnobel erklärt jetzt, warum zwei Zeichen zurückgenommen werden müssen. Das Kind kann dann zum Beispiel «Hand, Faust, Hand» legen. Bei «Hand, Faust, Daumen» genügt weiterhin ein Schritt zurück. Die App erkennt alle sechs passenden Pläne.

## Erst sehen und hören, dann selbst legen

Über «Mit Bildern üben» lässt sich die Regel ausprobieren, ohne den angefangenen Gruss aufzugeben. Auf «Sonne, Mond, Sonne» folgt eine Reihe mit einer Sonne am Anfang. Auch ein Stern in der Mitte ist erlaubt. Der erste Tipp lenkt die Aufmerksamkeit auf die Anordnung. Der zweite wechselt das Bild und erzählt von einem Zug mit zwei roten Loks und einem Wagen.

Danach sind alle drei Plätze frei. Die Vorlage und die geöffneten Tipps der ersten Aufgabe verschwinden auch aus der Ansage. Das Kind kann eine eigene Reihe bilden, prüfen und berichtigen. Nimmt es nach einer passenden Reihe ein Bild zurück, muss es die neue Lösung nochmals prüfen. Über «Zu meinem Gruss» geht es zum eigenen Plan zurück.

Das Kind kann sich den Gruss vorstellen, ihn ausprobieren oder ohne Notiz aufhören. Die App prüft das Muster der gewählten Zeichen. Sie kann keine tatsächlich ausgeführte Bewegung beurteilen. Aus der Bilderreihe entsteht kein Eintrag im Lernstand.

## Ausgeführte Prüfungen

- Die [2’200 Swift-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52659892731/job/162965283459) in 198 Testsammlungen enthalten sieben zusätzliche Tests. Alle 27 Handpläne sind abgedeckt. Sechs haben zwei Fehler, drei bestehen aus gleichen Zeichen, zwölf weichen nur am Schluss ab und sechs passen.
- Die Tests der Bildübung prüfen 54 Ergänzungen, 324 Durchläufe mit eigener Reihe und 18 Rücknahmen. Die Durchläufe kombinieren Vorlagen und mögliche Antworten. Das sind keine Messungen an Kindern.
- Die [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52659892731/job/162965283036) mit Speicherdoppel und ihre Wiederholung im Paketlauf sind bestanden. SwiftData und PencilKit werden dabei nicht ausgeführt.
- Die [103 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52660142520/job/162966127556) prüfen unter anderem die Zuordnung der 54 nativen Fälle und 264 Bedienfälle. [63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52660142520/job/162966127925) kontrollieren die Abgrenzung der Änderungen. Alle drei Vorlagen für die Gerätetests wurden als YAML gelesen und ihre 65 Shell-Schritte mit bash -n geprüft.
- Der [Auftragsabgleich](auftragsabgleich-fc16fd9.json) führt für elf Lernbereiche 64 verschiedene Jahresaufgaben und je Kanton 25 Nachfolger, 60 Fach-Klassen-Bezüge und 62 Aufträge auf. Die Zuordnung allein belegt weder Lehrplantreue noch ausreichende Tiefe.
- Unter Linux bestanden 38 lokale Prüfungen der TestFlight-Werkzeuge, davon zwölf mit nachgebildeten Antworten zur Build-Verarbeitung. Dabei gab es weder eine Signatur noch einen Upload.

## Was ist schiefgegangen?

Der [erste Anlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52659051084/job/162962538302) veränderte eine geschützte Heftprüfung. Die ursprüngliche Datei wurde vollständig wiederhergestellt. Die Bedienfolge hängt jetzt als eigener Abschnitt mit neuem Profil an der Sportprobe. Der alte Dateihash wird geprüft. Im [zweiten Anlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52659319917/job/162963379839) blieb die Mehrdeutigkeit eines Vergleichs in einem neuen Swift-Test bestehen. Vier getrennte Vergleiche prüfen jetzt dieselben Erwartungen.

Auf dem älteren Stand 22a404f wurden [Gruppe 1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343327), [Gruppe 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343543), [Gruppe 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343252) und [Gruppe 5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162889135591) ausgewertet. Von 96 Fällen bestanden sechs aus den beiden Notizbuchklassen. Bei 76 der 90 Fehlschläge nannte Xcode dieselbe Zeile 4213 in LernmaterialUITests beim Zugang zur Lernreise. Die Stelle grenzt die Suche ein. Sie weist keine gemeinsame Ursache nach.

Auf [3fe424a](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112) endeten sechs Gruppen mit insgesamt 109 bestandenen und sechs fehlgeschlagenen Bedienfällen. Drei andere Gruppen wurden abgebrochen. Der direkte Namensvergleich ergibt 56 gemeinsame Fälle. Davon bestanden 49 auf 3fe424a und scheiterten auf 22a404f. Ein gleicher Testname belegt keinen identischen Testinhalt, Geräteablauf oder Softwarestand. Beide Gesamtstände sind ohne Freigabe.

Der [frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540) mit neun Fällen für 8a79169 wartete auf einen freien Platz (30. Dezember, 02:11 UTC). Dazu gehören die beiden Ausfälle aus der [Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466). Für fc16fd9 sind die Gerätepläne vorbereitet. Die Apple-Tests für diesen Stand wurden noch nicht ausgeführt.

Der [Gerätecheck](geraetecheck.md) enthält die offenen Handgriffe. Ein unabhängiger Fach- und Gerätetest, die getrennten Freigaberechte und der verarbeitete interne TestFlight-Build zu diesem Stand sind ausstehend. Keine Freigabe.
