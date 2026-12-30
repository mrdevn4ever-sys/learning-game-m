# Was ändert sich am Sinn?

[Produkt 8054156](https://github.com/mrdevn4ever-sys/learning-game-m/commit/80541565c309a7cb17ef03c857562ed05491fb86) · [Prüfwerkzeuge 15ed619](https://github.com/mrdevn4ever-sys/learning-game-m/commit/15ed619e492ec0856e841bb1848eeb2d53c89e06) · [Ergebnisse](textpaare-8054156.json) · [Geräteplan](ipadfolgen-8054156.json) · [13 Kriterien](abnahme.md)

## «Nicht alle» und «keine»

«Im Spiel tragen alle Figuren Hüte.» Im zweiten Satz steht «Im Spiel tragen nicht alle Figuren Hüte.» Was weiss ich jetzt sicher?

Das Kind kann zwei Antworten vergleichen, zuerst einen Denkanstoss holen oder drei Figuren zeichnen und verschiedene Anzahlen von Hüten ausprobieren. Eine Figur ohne Hut reicht, damit der zweite Satz stimmt. Ob die anderen Figuren Hüte tragen, wissen wir noch nicht. Danach fragt Chnobel, für wen oder was die Verneinung im eigenen Text gilt.

Im Schreibheft und auf dem Hausaufgabenblatt führt «Änderungen ansehen» an einer geänderten Stelle zu «Selbst ausprobieren». Sieben Arten haben jeweils zwei Beispiele. In der ersten und zweiten Klasse beginnt die einfachere Fassung. Ab der dritten Klasse beginnt die anspruchsvollere. Ein Wechsel ist freiwillig und zeigt die Richtung an. Zwei Rückwege am Anfang und am Ende der Übung führen an dieselbe Textstelle. Die Hilfe liest nur die festen Inhalte der Übung vor.

## Wie weit der Vergleich reicht

Das Heft vergleicht Wortfolgen. Es kennzeichnet Ergänzungen, Auslassungen, Wortwechsel, Gross- und Kleinschreibung, Satzzeichen, mögliche Verneinungen sowie Zahlen und Zeichen. In «I do not swim» und «I don’t swim» ist das negative Signal gleich. Zwischen zwei Zahlen wird auch ein allein stehender Doppelpunkt als mögliches Rechenzeichen erkannt. Das ist eine Lesehilfe. Daraus lässt sich keine automatische Bewertung des Sinns eines eigenen Satzes ableiten.

Eine passende Auswahl, eine erneute Wahl und das Anzeigen der Lösung bleiben getrennt. Die freiwillige Probe setzt keine Note, ändert weder Blatt noch Lernstand und speichert keine Auswahl. Die Hilfe ersetzt keine Sprachprüfung. Insbesondere sind mehrdeutige Wörter und alle denkbaren Schreibweisen nicht vollständig erfasst.

## Prüfung im Entwicklungszweig

- Ein getrennter Löser erhielt 14 Ausgangspaare mit Antwortmöglichkeiten ohne den Schlüssel. Alle 14 Wahlen stimmten mit der vorgesehenen Antwort überein. Danach wurden unter anderem die Frosch-, Eis-, Fahrt- und Eierfragen präzisiert. Das ist eine Gegenprobe der Ausgangsfassung. Die pädagogische Abnahme der Endfassung steht aus.
- [Swift-Testlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657399902/job/162957062807) mit 2’193 bestandenen Fällen in 198 Testsuiten. Vier zusätzliche Tests betreffen die Merkmale, fünf die Beispiele, Stufen, Hilfen und den Schutz eigener Texte. Die [Sitzungsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657399902/job/162957063143) prüft die Zahlenfolge und die Berichtigung 16 auf 15 mit nachgebildetem Speicher.
- [Zusätzliche Gegenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657629481/job/162957814691) über 115’600 Paare kurzer Texte. Bei 115’260 Paaren liegt eine Änderung vor. Die Probe rekonstruiert beide Richtungen und vergleicht die Länge der unveränderten Teilfolge mit einer vollständigen Aufzählung. Die 14 inhaltlichen Beispiele ergeben mit zwei Reihenfolgen, drei Hilfeständen und drei Ausgängen 252 geprüfte Abläufe.
- Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657052603/job/162955935182) stoppte die Kontrolle bei 928 statt 927 SwiftUI-Deklarationen. Der Vergleich der beiden geänderten Ansichten ergibt im Schreibheft neun statt acht und auf dem Hausaufgabenblatt unverändert 30. Beim erneuten Lauf mussten sowohl die neue Deklaration für die Übung als auch die Gesamtzahl 928 in 70 Dateien und die bestehende Gegenprobe zu Zeile 99 stimmen.
- [Bereichsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657629481/job/162957814267) mit 2’533 Pfaden und 63 Gegenproben. Der [Abgleich](auftragsabgleich-8054156.json) umfasst elf Lernbereiche und 64 verschiedene Jahresaufträge. In beiden Profilen sind je 62 Aufträge in 60 Fach- und Klassenkombinationen und je 25 Nachfolgekarten vorhanden. Die Zuordnung bestätigt keine vollständige Lehrplanabdeckung.
- [Getrennte Prüfung einer Build-Antwort](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e6af0e6086fdde736fd532ee0fe04d5c7f63330c) mit zwölf neuen und 26 bestehenden lokalen Tests auf künstlichen Daten. Drei Gegenfälle mit widersprüchlichen Verweisen oder zu langem Zeitfenster wurden vor der Korrektur nachgestellt. Alle 38 Tests bestanden mit den gespeicherten Dateien. Die [Anleitung](../../steuerung/werkzeuge/lernreise/testflight/README.md) beschreibt die Grenzen. Keine echte Apple-Antwort, Signierung oder Übertragung.

## Geräte und offene Freigaben

Der [frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540) mit neun Fällen für 8a79169 wartete auf einen freien Platz (30. Dezember, 01:53 UTC). Dazu gehören die beiden Ausfälle aus der [Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466). Für 8054156 sind die Gerätepläne vorbereitet. Die Apple-Tests für diesen Stand wurden noch nicht ausgeführt.

Beim [Betriebslauf für 378f42d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614798113/job/162936275736) scheiterten das Öffnen der Lernreise und die Speicherprüfung beim Wechsel zwischen Zug und Schiff. Das Ergebnis enthält weder verwertbare Startzeiten noch Speicherwerte. Es belegt keine Ursache und keinen aktuellen Gerätefehler.

Für den neuen Stand sind weiterhin 54 native Tests und 264 Bedienfälle in elf Gruppen vorgesehen. Die Schreibheftprobe überprüft auch den sichtbaren Anfang nach dem Beispielwechsel, den Rückweg und den gespeicherten Originaltext nach einem Neustart. Die 103 Werkzeugtests und die Simulationen von Xcode-Ausgaben führen keine iPad-Gesten aus. Die unabhängigen Kontrollen, die getrennte Berechtigung für die Abnahme und ein passender signierter interner TestFlight-Build fehlen.
