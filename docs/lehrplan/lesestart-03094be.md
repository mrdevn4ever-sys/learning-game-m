# Die Lernreise öffnen und Gegenfragen beantworten

[Produkt 03094be](https://github.com/mrdevn4ever-sys/learning-game-m/commit/03094be92f2d3316354d1272897dc721daaccc1c) · [Werkzeuge a86014b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a86014bdbe65bd8e05e1009d5b1a50797c6fcaf3) · [Einzelnachweise](lesestart-03094be.json) · [iPad-Plan](ipadfolgen-03094be.json) · [13 Kriterien](abnahme.md)

## Welche Abstimmung kam zuerst?

Ein Kind fragt «Fand die erste eidgenössische Abstimmung zum Frauenstimmrecht 1929 statt?» Die bisherige Antwort verwarf die Jahreszahl, nannte aber nur die zweite Abstimmung. Jetzt liest das Kind «Nach der Petition von 1929 kam 1959 die erste Abstimmung auf Bundesebene.» Fragt es nach der zweiten, bleibt die Antwort 1971. Eine Frage zur Anzahl der Abstimmenden in einem Dorf bleibt offen. Dazu fehlt die lokale Ergebnistabelle.

Für zwölf Gegenfragen hat die kurze Berichtigung jetzt eine eigene Formulierung. Sie betrifft den Kleinen Fuchs, Lichtquellen, Rampen, Vulkane, das Frauenstimmrecht, Hochdruck, Trefferanteil, Mittelwert, Grimsel, Rigi, Bodensee und Xylophon. Der Vergleichstipp ist bei allen drei Antwortmöglichkeiten einer Karte derselbe. Beim Nachlesen und bei der praktischen Aufgabe bleibt der vollständige Lesetext sichtbar. Die Standorte der Quellen und die 120 Karten sind unverändert.

Die Tests vergleichen die Antworten zu den zwölf Karten für Luzern und Bern in je fünf Ansichten. Für alle 120 Karten muss die Auflösung des Widerspruchs in der Leseübung auch zur Auskunft passen. Die getrennten Tests prüfen die Abfolge «erste Abstimmung», «zweite Abstimmung» und «Angabe fehlt». Das ist ein Vergleich mit dem vorhandenen Kartenbestand. Eine externe Fachprüfung ist noch offen.

## Was das Reiseheft beim Öffnen schützt

Beim ersten Start entsteht die Navigation erst in der aktiven Szene. Nach der ersten Aktivierung bleibt sie einschliesslich der Entwürfe auch beim Verlassen der App bestehen. Die bestehende Abdeckung sperrt inaktive Ansichten weiterhin für Berührung und Bedienungshilfen.

Der Ordner des Reisehefts wird zum Öffnen der Lernreise und beim Sichern des Lesezeichens wiederverwendet. Die App ermittelt beim Tippen auf die Lernreise keinen zweiten Speicherpfad. Das Lesen ist an den sichtbaren Auftrag gebunden. Bei einem Wechsel aus der Ansicht oder beim Verlassen der aktiven Szene verliert der alte Leseauftrag seine Gültigkeit. Ein laufendes Speichern wird dadurch nicht abgebrochen.

Vor und nach dem Wiederaufbau des Journals werden die Profilwahl und ein möglicher Löschauftrag geprüft. Das Reisebuch für Erwachsene verlangt zusätzlich die passende, noch gültige Freigabe für genau diesen Lesezeichenstand. Vor der Rückgabe prüft der Speicher unter der Schreibsperre auch die Dateigeneration und vergleicht die gelesenen Bytes. Bei einem Wechsel ist ein neuer Zugriff nötig. Fremde Daten bleiben erhalten.

Sieben neue Modelltests behandeln alle neun Paare aus aktivem und verlangtem Bildprofil, einen zwischenzeitlichen Wechsel zurück zur selben Figur, die abgelaufene und die neue Freigabe, Abbruch vor und während des Lesens, Austausch der Datei, Löschauftrag, leeres Heft und fünf Arten einer unlesbaren oder nicht passenden Datei.

## Bisherige iPad-Befunde

Auf [22a404f](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835) wurden die ersten fünf Gruppen mit 120 Bedienfällen ausgewertet. Alle 16 Fälle der Notizbuch- und Phase-0-Klassen bestanden. Die 104 Fälle aus Lernmaterial, Lernreise, Betrieb und Reiseheft scheiterten. Davon nannten 89 dieselbe Zeile 4213 beim Antippen der Lernreise.

Auf [c9740dd](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52619122815/job/162954918901) scheiterten die beiden Betriebsproben bereits an der Bereitschaft der Starttaste in Zeile 598 und 621. Die Messung des Wegwechsels begann nicht. Es gibt keine Zahlen für Startzeit oder Speicher. Die bisherigen Befunde belegen keine gemeinsame Ursache.

Beide Bedienhelfer unterscheiden jetzt ein noch laufendes Laden der Lernreise, einen fehlgeschlagenen Zugriff und ein beschädigtes Heft. Beim Start unterscheiden sie auch, ob der Profilknopf fehlt, während bereits die Station, eine Ladeanzeige oder ein Fehler sichtbar ist. Ein für die vollständige Geräteprüfung vorbereiteter Test prüft zusätzlich vor der ersten Matheaufgabe den Wechsel zum Home-Bildschirm und zurück. Die früheren Prüfungen zum Erhalt einer Antwort nach einem Neustart bleiben bestehen.

Die Gerätewahl nimmt weiterhin die höchste verfügbare iOS-Version ab 18. Bei Gleichstand entscheidet zuerst die Modellkennung. Die zufällig vergebene Gerätekennung trennt erst zwei Instanzen desselben Modells. Das Protokoll der Auswahl nennt Systemversion und Modell ohne frei gewählte Gerätenamen oder Verzeichnisse. 15 synthetische Tests prüfen unter anderem gemischte Versionen, umgekehrte Reihenfolge und den Abbruch bei mehrdeutigen oder ungültigen Kennungen.

Der [ältere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540) zu 8a79169 lief noch (30. Dezember, 02:30 UTC). Die neun Fälle enthalten die Lautaufgabe und die Skizzenfläche aus der [Benachrichtigung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466). Der [neue Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52663310449) für 03094be hatte um 02:30 UTC den Status «pending». Beide sind von der vollständigen Geräteprüfung zu unterscheiden.

## Nachweise und Grenzen

- [2’210 Swift-Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52661978219/job/162972287119) und [Schreibprobe mit Speicherdoppel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52661978219/job/162972287214) unter Linux bestanden. Die Schreibprobe ersetzt SwiftData und PencilKit nicht.
- [118 Werkzeugtests und Quellenvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52662227084/job/162973116292) mit 54 nativen und 264 Bedienfällen im Geräteplan. Die 65 Shell-Schritte der drei Vorlagen wurden auf Syntax geprüft. In 13 iPad-Jobs kommt derselbe Befehl zur Gerätewahl vor. Vier lokale Durchläufe mit künstlichen Geräteverzeichnissen prüften, dass zwei Reihenfolgen dieselbe Wahl ergeben und dass weder eine reine iPhone-Liste noch doppelte Kennungen die Gerätevariable setzen. [63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52662227084/job/162973116752) zum Umfang der Änderungen.
- [64 verschiedene Jahresaufträge aus elf Lernbereichen](auftragsabgleich-03094be.json). Je Kanton 25 Nachfolger, 60 Fach-Klassen-Bezüge und 62 Aufträge. Materialtiefe, Zugänglichkeit und Anwendung im Unterricht sind weiterhin unabhängig zu prüfen.
- 38 lokale Prüfungen der TestFlight-Werkzeuge mit Testdaten, darunter zwölf zum Verarbeitungsstatus. Keine Apple-Bestätigung, kein Upload und keine Verteilung. Keine Freigabe.
