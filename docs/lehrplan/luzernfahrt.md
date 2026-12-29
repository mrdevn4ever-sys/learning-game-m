# Mit dem Zug oder dem Schiff nach Luzern

## Am gleichen Halt weiterüben

Drei Kinder sind im Zug. Zwei steigen ein. Wie viele sind es jetzt? Hast du nur die drei Kinder gezählt, die schon dort waren? Dann kannst du drei Bilder markieren und die zwei neuen dazunehmen. Zähle noch einmal. In der [zweiten Reiseaufgabe](reiseaufgaben.md) darfst du ganz neu versuchen. Dein Eintrag im Reisebuch bleibt gleich.

Öffne an einem Halt den Tipp. Über «Mit Bildern legen» kannst du Dinge markieren und wieder freigeben. Ab Klasse 3 steht «Mit der Uhr rechnen» bereit. Suche eine Zeit aus der Frage aus. Gehe eine Minute, fünf Minuten, zehn Minuten oder eine Stunde vor oder zurück. Am Abstand siehst du, wie weit du gegangen bist. Prüfe dabei, ob du vor der Abfahrt dort wärst.

Bestätige deine Antwort am Halt. «Eine neue Aufgabe lösen» öffnet eine weitere Geschichte zum gleichen Thema. Stimmt deine erste Wahl, kannst du den Lösungsweg direkt lesen. Sonst bekommst du einen passenden Hinweis. Prüfe noch einmal. Nun kannst du deinen Weg mit der Erklärung vergleichen. Du kannst auch von einer früheren Reiseseite aus neu üben.

Du kannst dir am Halt die Frage, eine einzelne Fahrplanzeile oder eine Antwort anhören. Ein Tipp muss zuerst geöffnet sein. Die Erklärung kannst du nach dem Prüfen hören. «Stopp» beendet das Vorlesen.

[Stand 638f449](https://github.com/mrdevn4ever-sys/learning-game-m/commit/638f4494d791df34169d780bf0fb44c47c634697) · [Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52562615373/job/162633526704) · [Vergleich mit dem Aufgabenheft](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52563030048/job/162634975120) · [Offene Geräteprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52564358311)

## Grundregeln und bisheriger Stand

[Entwicklungsstand ca10299](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ca10299af3fb08d078a3a271890c3bb161841e20) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52248201768/job/161573093534) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52249203870)

Im Reiseheft **Lernreise** öffnen, Kanton und Klasse wählen und auf **Mit Zug oder Schiff nach Luzern** tippen. Die Wahl im Startbild bestimmt, welcher Knopf zuerst erscheint. Sie setzt kein Ticket ins Buch. Beide Wege bleiben offen.

## Was das Kind tun kann

- Mit dem Zug geht es über Wolkenau und Fuchshalt, mit dem Schiff über Muschelbucht und Entensteg nach Luzern. Die Halte und die Fahrpläne gehören zum Spiel.
- Jede Fahrt hat drei Halte. Das Kind kann die Frage und alle Antworten lesen oder erneut vorlesen lassen. Nach der Wahl ist eine weitere Bestätigung nötig. Erst dann erscheint die Erklärung. Ein Tipp ist freiwillig. Die Auswahl lässt sich bis zur Abgabe ändern.
- **Zur Karte** lässt einen angefangenen Weg offen. Der zweite Weg kann sofort begonnen werden. Sind beide begonnen, werden beide vor der Buchwahl abgeschlossen. Wer nur einen anfängt, darf diesen direkt übernehmen.
- Das Kind wählt einen gefahrenen Weg und anschliessend die Kapellbrücke, das Seeufer oder den Wasserturm. Erst **Seite ins Reisebuch eintragen** speichert die Seite als fertigen Eintrag. Weder eine abweichende Wahl noch ein Tipp sperrt einen Ort.
- Unter **Meine Reiseseiten** ist der gewählte Weg mit seinen drei Halten, eigenen Antworten, geöffneten Tipps und Erklärungen wieder lesbar. Auch bei einem offenen neuen Ausflug sind ältere Seiten über die Karte erreichbar. **Pause** und **Hier weitermachen** führen zum letzten Schritt im gewählten Kanton und der gewählten Klasse.

## Woran beim Spielen gearbeitet wird

| Klasse | Beispiel mit dem Zug | Beispiel mit dem Schiff |
|---|---|---|
| 1 | Kinder am Fenster zählen, Wagen ordnen | Möwen zählen, kurze und lange Töne abwechseln |
| 2 | Freie Plätze berechnen, gerade Gleisnummern fortsetzen | Bojen rückwärts ordnen, Kinder auf zwei Decks zählen |
| 3 | Ziel und Abfahrtszeit prüfen | Fahrtdauer über die volle Stunde hinaus bestimmen |
| 4 | Früheste Ankunft und erreichbaren Anschluss finden | Kürzeste Überfahrt und gesamte Reisezeit vergleichen |
| 5 | Aufgeholte Minuten und verpassten Anschluss einrechnen | Abfahrt im Takt und Zeit bis zum Theater berechnen |
| 6 | Späteste Abfahrt und Reserve beim Umsteigen berechnen | Fahrzeit und Fussweg bis zum Fest zusammen vergleichen |

Für eine falsche Wahl steht ein eigener Hinweis bereit. Wer bei acht freien Plätzen und fünf neu sitzenden Kindern «13 Plätze» wählt, sieht, was die Summe bedeutet und warum Sitze besetzt werden. Die App kennt den gewählten Wert. Wie er zustande kam, bleibt offen. Die [36 Fragen](../../produkt/Packages/Sources/TaskEngine/Fahrplan.swift) sind zusätzliche Spielaufgaben. Sie erhöhen weder die Zahl der Unterrichtslektionen noch die Zahl der Lehrplanbezüge.

## Prüfung der Reise

Die [sieben Pakettests](../../produkt/Packages/Tests/TaskEngineTests/AusflugTests.swift) vergleichen die 36 Lösungen mit separat festgehaltenen Antworten. Für jeden der 108 möglichen Antwortknöpfe werden verdeckte Lösung, geöffneter Tipp, bestätigte Rückmeldung, Vorlesevorlage und Bericht verglichen. Bei 72 abweichenden Wahlen ist die Korrektur an die konkrete Option gebunden. Dies ist eine interne Text- und Ablaufprüfung. Sie belegt weder die Aussprache noch die Wirkung bei Kindern.

In zwölf Klassenprofilen wurden jeweils zwei Wege, mit und ohne Tipp, mit durchgehend passenden und durchgehend abweichenden Antworten durchgespielt. Das ergibt 96 Ankünfte. Von jeder Ankunft wurden drei Ortswahlen aus demselben Zustand ausprobiert. Alle 288 Einträge behielten den gewählten Weg und Ort. Weitere Proben wechseln die Reihenfolge beider Fahrten und wählen gezielt den ersten Weg.

Ein anderes Beispiel schreibt jeden Schritt in ein temporäres Profil, liest die Datei neu ein und vergleicht den ganzen Stand. Nach einem Sprung der Testuhr um sieben Tage bleibt Seite 1 im ersten Profil lesbar, Seite 2 ist noch offen. Eine andere Klasse, der andere Kanton und ein zweites Bildprofil übernehmen diese Wahl nicht. Nach der Löschung ist das Heft leer. Die Testuhr ersetzt keine echte Woche im Einsatz.

### Rechenprobe ohne Lösungsschlüssel

Für eine zweite, KI-gestützte Rechenprobe am 28. Dezember 2026 wurden ausschliesslich die nummerierten Fragen und jeweils drei Optionen übergeben. Weder Quelltext noch Lösung, Tipp oder Erklärung gehörten zur Eingabe. Die [Gegenprobe](../../steuerung/werkzeuge/lernreise/fahrplanprobe.py) erzeugt ohne Argumente genau diese Reihenfolge. Das Ergebnis wurde mit dem Quellstand verglichen. Der erste Eintrag hat den Index 0.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/fahrplanprobe.py --wahl 120201201012021102210021102210012120
```

Alle 36 Wahlen stimmten. Für jede einzelne Wahl wurden dann beide anderen Antworten separat eingesetzt. In 72 Läufen meldete die Prüfung jeweils genau die betroffene Karte. Auch eine zu kurze Antwortfolge wurde zurückgewiesen. Die Zeitaufgaben 25 und 28 setzen voraus, dass die erste Angabe jeweils die geplante Zeit bezeichnet. Bei Aufgabe 7 besetzt jedes Kind einen eigenen Platz. Das Verfahren bewertet die Übereinstimmung der Antworten. Es ersetzt keine unabhängige Prüfung von Sprache, Lernerfolg oder Lehrplan.

| Beispiel | Nachrechnung |
|---|---|
| 21 · Zug und Umstieg | Von 10:18 bis 11:17 vergeht eine Minute weniger als eine Stunde. Die sieben Minuten bis zur Weiterfahrt gehören dazu. |
| 26 · Anschluss | Um 15:23 ankommen und acht Minuten umsteigen ergibt 15:31. Die nächste Abfahrt im Zwölfminutentakt ab 15:18 ist um 15:42. |
| 33 · Ziel am Brunnen | Blitz kommt mit Fussweg um 17:10 an, Pfeil um 17:15. Trotz späterer Zugankunft spart Blitz fünf Minuten. |
| 36 · Ziel beim Fest | Schwan erreicht das Fest um 16:18 und Reiher um 16:21. Der kürzere Fussweg entscheidet. |

## Was der Lernkompass vorschlägt

Die Frist für eine neue Karte zählt ab der bestätigten Abgabe. Ob danach schon genug Zeit vergangen ist, richtet sich nach der **ersten Anzeige** der nächsten Karte. Eine lange geöffnete Karte, ein späterer Druck auf Prüfen oder das Wiederöffnen einer Pause genügen dafür nicht. Die Anzeige ergibt sich aus der bisher gespeicherten Folge, ohne zusätzliches Datumsfeld in der Datei. Freies frühes Üben mit passender Wahl ohne Tipp erhält den Termin. Ein neuer Tipp oder eine Abweichung setzt einen Tag an. Bei unbekannter Gerätezeit gibt es keinen fälligen Vorschlag.

Beispiel mit einer ersten Abgabe um 9 Uhr und einem Termin für den Folgetag um 9 Uhr. Wenn das Kind um 8.59 Uhr von sich aus übt, bleibt 9 Uhr als Termin erhalten. Eine dann neu geöffnete und passende Aufgabe kann den Termin abschliessen. Die eine Minute seit der letzten Abgabe reicht aber nicht für eine Verlängerung auf drei Tage. Das prüfen die [Grenzfälle zum Zeitabstand](../../produkt/Packages/Tests/TaskEngineTests/KompassabstandTests.swift).

Ein Abschnitt kann verschiedene offene Blätter haben. Wer in Luzern eine Einstiegsfrage offen lässt und in Bern mit einem Tipp übt, erhält im Berner Tagesvorschlag das Übungsblatt. In Luzern bleibt der Einstieg zugänglich. Eine offene eigene Zusatzfrage benennt das zugehörige Blatt. Der Termin im [Übungsziel](../../produkt/Packages/Tests/TaskEngineTests/ZielabstandTests.swift) bleibt an die letzte Übung, Anwendung oder Wiederholung gebunden.

### Vergleich zweier Programmstände

Der [getrennte Swift-Aufruf](../../steuerung/werkzeuge/lernreise/abstand.sh) übersetzt [dieselben 88 Folgen](../../steuerung/werkzeuge/lernreise/abstand/Probe.swift) gegen beide Pakete und bricht bei anderen Ergebnissen ab. Die [Protokolle](abstand-ca10299.json) sind dem [Ausführungslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52248214249/job/161573133966) zugeordnet.

| Beobachtung | Fälle | Abweichungen b3dab44 | Abweichungen ca10299 |
|---|---:|---:|---:|
| Erste Anzeige vor, bei und nach Erreichen des Termins, mit und ohne Pause | 40 | 24 | 0 |
| Zwei verschiedene angefangene Teile, beide Kantonsreihenfolgen, beide Wiedereinstiege | 48 | 24 | 0 |

Diese gezielten Gegenproben bewerten einzelne Zustände der Vorschlagslogik. Die Anteile gelten nur für diese Auswahl. Die iPad-Prüfung, das Beobachten des Vorlesens und die unabhängige Abnahme bleiben [gesonderte Schritte](geraetecheck.md).
