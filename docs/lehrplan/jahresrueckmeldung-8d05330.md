# Jahresrückblick und zwei Pläne für die Leihmappe

[Produkt 8d05330](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8d0533073fbc12de7238c032be29916b2d481e34) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/567fc51a528e418cd848d861868f9f998b37268f) · [Messwerte](jahresrueckmeldung-8d05330.json) · [13 Kriterien](abnahme.md)

Die [acht Linux-Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52738243987) liefen einmal gemeinsam. [2’394 Pakettests in 198 Sammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52738243987/job/163224670608) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52738243987/job/163224670443) bestanden. Die technische Prüfung kann keine unabhängige Beurteilung der Lerneignung ersetzen.

## Nach dem Wiederöffnen

Nach der Kontrollfrage bleibt sichtbar, ob die eigene Einschätzung zum ersten Auftrag noch aussteht. «Ich mache dazu keine Angabe» schliesst diesen Schritt ab. Im fertigen Rückblick stehen die erste Aufgabe, das Beispiel zur zweiten Aufgabe und die Prüfhilfe. Das Kind kann den zweiten Auftrag und die Hilfe erneut vorlesen lassen, wenn die Sprachausgabe verfügbar ist.

Der [Test zum Jahresrückblick](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8d0533073fbc12de7238c032be29916b2d481e34/produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) umfasst alle 64 Aufträge. Mit je 62 Aufträgen für Luzern und das deutschsprachige Bern ergeben sich 124 Zuordnungen. Pro Zuordnung gab es eine passende und eine abweichende Wahl. Bei 496 erneuten Lesevorgängen wurden der offene und der abgeschlossene Stand mit dem gespeicherten Verlauf und dem Bericht verglichen. Die Texte wurden für die Vorlesefunktion zusammengesetzt. Die Wiedergabe auf dem iPad bleibt zu prüfen.

## Ein anderer Weg für die Bilder

Für die Bilder im Nebenzimmer und die Papiereule im Rucksack stehen 3 Franken und eine Leihmappe zur Verfügung. Eine Hülle kostet 2 Franken und wird nach dem Weg weggeworfen. Wenn ihr die Mappe für die Eule nehmt und die Bilder in der Hülle tragt, bleibt 1 Franken. Tragt ihr die Bilder stattdessen in der Hand, bleiben 3 Franken und die Hülle entfällt. Habt ihr dafür die Hände frei?

Die [freiwillige Übung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8d0533073fbc12de7238c032be29916b2d481e34/produkt/Packages/Sources/TaskEngine/Jahresbezug.swift) schlägt nach der ersten machbaren Wahl einen anderen Weg vor. Wer eine Wahl ändert, sieht, wie viel Geld übrig bleibt und wie viele Hüllen im Abfall landen. Zwei Mappen oder zwei Hüllen sind unmöglich. Der letzte machbare Plan bleibt bei einem solchen Versuch erhalten. Der [Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8d0533073fbc12de7238c032be29916b2d481e34/produkt/Packages/Tests/TaskEngineTests/JahresbezugTests.swift) deckt 14 Gegenvorschläge, 40 direkte Änderungen und 16 Engpässe ab. Nach einem Engpass führten 48 Wechsel zu einem anderen und 16 zurück zum selben Plan.

## Lehrplanbezug

Die beiden kantonalen Lehrpläne führen TTG.3.B.1.a im zweiten Zyklus. Im Vordergrund stehen finanzielle, ökologische und soziale Gründe beim Kaufen und Verwenden von Produkten. Bei der Zusatzübung entsprechen dem das Restgeld, der Abfall und das rechtzeitige Zurückgeben der Mappe für die nächste Gruppe. Diese Zuordnung gilt nur für die freiwillige Übung. Die Papiereule im Jahresauftrag bleibt ein fächerübergreifendes Thema. Die Kontrollfrage betrifft die Wiederverwendung eines Rahmens.

Grundlagen sind das Fachbereichsheft Gestalten für [Luzern](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_GES.pdf#page=44) und das Fachbereichsheft Gestalten für [Bern](https://be.lehrplan.ch/container/BE_DE_Fachbereich_GES.pdf#page=44), jeweils PDF-Blatt 44. Abgleich am 30. Dezember 2026. Die Einordnung in Klasse 3 stammt aus der App. Die Aufgabe prüft keine umfassende Materialkunde und belegt keine praktische Einigung der Gruppen.

## Acht Prüfungen in einem Lauf

Für die [gemeinsame Prüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wurden die 214 Testdateien des vorangehenden Produkts über ihre Git-Objekte geprüft. Eine lokale Vorabschätzung der Definitionen ergab denselben Inventarwert wie beim letzten GitHub-Lauf. 2’708 bisherige Definitionen blieben erhalten, vier kamen hinzu. Die Projektprüfung hat den neuen Inventarwert aus der Swift-Grammatik auf GitHub erneut ermittelt. Der [Bereichsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52738243987/job/163224670207) und die unabhängig berechneten [Erhaltungsdaten](erhaltung-8d05330.json) stimmen byteweise überein. Der [lokale Abgleich](../../steuerung/werkzeuge/lernreise/sammelprobe/bestand.py) erkennt auch abweichende Definitionen bei gleicher Anzahl. Der unveränderte Ablauf bestand diesen Abgleich. Sieben veränderte Eingaben wurden ohne Ergebnisausgabe abgewiesen. Alle 67 lokalen Werkzeugtests bestanden.

## Start des Reisehefts

Der [ältere Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) für 378f42d enthält sechs hier vollständig ausgewertete Gruppen. Die 127 Fälle mit Reiseheft scheiterten. Die 17 Fälle mit anderen Startansichten bestanden. 113 Meldungen nennen das Öffnen der Lernreise, neun das Warten auf die Profiltaste, vier die gemeinsame Tastenprüfung und eine die Startbereitschaft. Die Ursache des Startproblems ist damit noch offen.

| Gruppe | Geprüft | Bestanden | Fehlgeschlagen |
| --- | ---: | ---: | ---: |
| [1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794) | 24 | 2 | 22 |
| [2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) | 24 | 1 | 23 |
| [4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163189702991) | 24 | 10 | 14 |
| [5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163186764136) | 24 | 0 | 24 |
| [6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163177521723) | 24 | 3 | 21 |
| [9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163199520880) | 24 | 1 | 23 |

Die [vorbereitete Startprobe](ipadfolgen-8d05330.json) gibt bei jedem zurückgekehrten Startversuch die gefilterten Startphasen vor der Auswertung des Ergebnisbündels aus. Im simulierten Durchlauf wurden neun Meldungen gezählt. Bei einem absichtlichen Abbruch der Auswertung blieben drei sichtbar. Wenn der Startaufruf selbst nicht zurückkehrt, fehlt die Meldung zu diesem Aufruf.

## Offene Nachweise

Am 30. Dezember um 11:17:19 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für 8d05330 wurde kein weiterer Mac-Lauf gestartet. Die Ausführung aller 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand ist offen. Entwicklung und unabhängiger Prüfbereich teilen einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs gelten weiterhin.
