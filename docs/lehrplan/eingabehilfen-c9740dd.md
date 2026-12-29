# Eigene Antworten in Chnobel

[Quellstand c9740dd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9740dd423fecfce6c6b934bea26d0565969d21f) · [Messwerte](eingabehilfen-c9740dd.json) · [Lernstände](ablagewechsel-c9740dd.json) · [Offene Geräteschritte](geraetecheck.md)

In der [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52617773489/job/162824213607) bestanden 2’081 Tests. Bei [7’856 Eingaben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52617861188/job/162824526329) stimmen Entscheidung und Schreibhinweis mit den erwarteten Ergebnissen überein. Mit dem Paket c9b5925 gab es bei denselben Eingaben 78 abweichende Entscheidungen und 14 andere Schreibmeldungen. Beide Zählungen können dieselbe Eingabe betreffen. Der Vergleich umfasst auch 10’248 Versionswechsel und 5’124 fortgesetzte Pausen mit synthetischen Heften.

## Was sich für Kinder ändert

Bei einem unbekannten Eintrag bleibt der Versuch offen. Die Station zeigt einen von 17 Hinweisen. Der Hinweis wiederholt den Eintrag nicht. Das Kind kann ihn überarbeiten, erneut prüfen oder sich die Auswahl ansehen. Die Anzeige der Auswahl bleibt als Hilfe erkennbar. Das Verhalten der Tastatur und der Sprachausgabe muss noch am Gerät geprüft werden.

| Aufgabe | Beispiel | Erwartetes Verhalten |
|---|---|---|
| Sechs Reihen mit je fünf Stühlen | 6x5 oder 6×5 | Zum Ausrechnen auffordern. Die Frage bleibt offen. |
| Anteil des Rechtecks | 3/8, 6/16, ⅜, 0,375 oder drei Achtel | Die gleiche passende Antwort erkennen. |
| Anteil der ganzen Wand | 0,167 | Offen lassen. Der gerundete Wert ist kein exaktes Sechstel. |
| Verdopplung nach der Addition von sechs | 12 + 2x oder x + x + 12 | Gleichwertigen Term ohne Klammern erkennen. |
| Grösserer von zwei Anteilen | 5/0 | Erklären, wofür die untere Zahl steht. Keine Wertung. |
| Frage nach der Bezeichnung | Comment est-ce que ça s’appelle ? | Als passende französische Formulierung erkennen. |
| Wochentag im Kurzheft | am Mittwoch | Ohne zusätzlichen Schreibvergleich bestätigen. |
| Passweg im Sport | Feld Kiwi | Offen lassen. Auf Wunsch auf die Linie im Feld hinweisen. |

Die zusätzlichen mathematischen Schreibweisen gelten nur für die im [Quelltext](../../produkt/Packages/Sources/TaskEngine/Stationsantwort.swift) gebundenen Antwortpaare. Die App prüft keinen beliebigen algebraischen Beweis. Wörtliche, fremdsprachige und offene praktische Antworten haben unterschiedliche Regeln. Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/EingabehinweisTests.swift) prüfen unter anderem verneinte Antworten, Akzente, die Reihenfolge der Rechenzeichen und die erneute Zuordnung zum Heft.

## Vergleich der Fassungen

Zwei getrennte Swift-Prozesse erhalten dieselben Eingaben ohne Lösungsschlüssel. Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/ablagewechsel/eingaben.py) vergleicht die Ergebnisse erst danach. Es verwendet 60 Hefte und 170 gezielte Zusatzfälle. Die Spalten nennen das erwartete Urteil. Der letzte Wert zählt ausschliesslich die Abweichungen des [älteren Pakets](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9b592598ed822718c3f5cb14006d948d3906296).

| Quelle | Passend | Bekannte Abweichung | Offen | Früher nicht zugeordnet |
|---|---:|---:|---:|---:|
| Gedruckte Aufgaben beider Kantone | 2’562 | 2’562 | 2’562 | 0 |
| [17 Mathematikaufgaben](../../steuerung/werkzeuge/lernreise/ablagewechsel/mathe.tsv) | 42 | 25 | 25 | 63 |
| [8 Sprachaufgaben](../../steuerung/werkzeuge/lernreise/ablagewechsel/sprachen.tsv) | 9 | 8 | 16 | 10 |
| [9 Kurzaufgaben](../../steuerung/werkzeuge/lernreise/ablagewechsel/heft.tsv) | 24 | 9 | 12 | 5 |
| **Gesamt** | **2’637** | **2’604** | **2’615** | **78** |

Zuvor blieben 54 passende Antworten und 24 bekannte Gegenantworten offen. Im neuen Paket wurde keine der 2’604 Gegenantworten als passend gewertet, keine der 2’637 passenden Antworten abgewiesen und keine der 2’615 offenen Angaben entschieden. Bei den 2’603 offenen Stationseingaben lag ein Hinweis vor. Die übrigen zwölf offenen Einträge stammen aus dem Kurzheft mit eigenem Hilfeweg. Acht Einträge erhalten wie vorgesehen eine zusätzliche Schreibmeldung. Die 14 Abweichungen der früheren Schreibmeldungen sind getrennt gezählt.

Die beiden Kantone verwenden teilweise dieselben Aufgaben. Die gedruckten Beispiele stammen aus dem Projekt. Der dritte Eintrag kombiniert beide Antwortmöglichkeiten mit «oder». Die 170 zusätzlichen Fälle decken ausgewählte Schreibweisen ab. Das sind Entwicklungsprüfungen mit bekannten Erwartungen. Für allgemeine Fehlerquoten oder didaktische Eignung braucht es unabhängige Fälle und vorab festgelegte Grenzen.

## Ergebnis nachrechnen

Der [GitHub-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52617861188) prüft den [Produktstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9740dd423fecfce6c6b934bea26d0565969d21f) und [die Falllisten](https://github.com/mrdevn4ever-sys/learning-game-m/commit/5329026df4d2489dfe42f6bb17f5cece2b046668) zusammen mit dem früheren Stand. Alle 25 Prüfungen der damaligen Auswertung bestanden. Die lokale Wiederholung umfasst zusätzlich vier Tests des nachfolgenden Abgleichs. Dieser erzeugt aus den Heften und Beispielen die erwarteten vollständigen Ausgabezeilen und vergleicht deren Prüfsumme mit dem tatsächlichen Lauf. Für das ältere Paket prüft er die Gruppengrössen und Abweichungszahl. Ein erneuter Swift-Lauf ist für das Nachrechnen der erwarteten Werte nicht nötig.

```sh
python3 -B -W error -m unittest discover -s steuerung/werkzeuge/lernreise/ablagewechsel
python3 -B steuerung/werkzeuge/lernreise/ablagewechsel/eingabebeleg.py . docs/lehrplan/eingabehilfen-c9740dd.json
```

[Antwortfolgen und Erklärungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52617773489/job/162824213201) · [Katalog- und Zuordnungsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52618086462/job/162825255628) · [13 Kriterien](abnahme.md)

## iPad und Betrieb

Bei der Abfrage um 21:32 Uhr UTC waren 15 frühere iPad-Aufträge offen. 3 Mac-Jobs liefen, 15 warteten und 7 Aufträge hatten noch keine Jobs. Für c9740dd ist die gezielte [Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52619122815) mit zusätzlicher Zuordnung der fehlgeschlagenen Schritte eingereiht. Die elf Gruppen sind als Vorlage geprüft. Damit sich die offenen Aufträge nicht weiter häufen, wurde kein weiterer vollständiger iPad-Lauf gestartet.

Die [früheren Läufe](ipad-rueckblick-c9740dd.json) haben unterschiedliche Produktstände. In den drei ausgewerteten UI-Protokollen zu 101b und 103 gab es 19 Fehlermeldungen zu zwölf verschiedenen Methoden. 105b beendete alle fünf Jobs ohne vollständige Prüfung. In 107d gelang im Elternbericht keine der 64 gleichzeitigen Freigaben. Im aktuellen [Pakettest](../../produkt/Packages/Tests/TaskEngineTests/ElternberichtTests.swift) beginnt die Frist erst beim ersten Zugriff. Die Prüfung verlangt weiterhin genau eine Verwendung.

In der [Betriebsprobe für 3a5cb7c](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589571726/job/162727241949) scheiterten der Start bis zur Lernreise und der Speichervergleich beim Wechsel. Die Auswertung erhielt keine Startzeiten, keine Speicherspitze und keine Bereitschaftsmarke für den Wechsel. Die genaue Ursache lässt sich daraus nicht bestimmen. Die [ergänzte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3cb5d802ad9be1e1ab3ed54900e8d0efd0d90865) erkennt 20 Stellen in der gebundenen Testdatei. Nur bei eindeutiger Zuordnung meldet sie einen festgelegten Prüfschritt mit Zeilennummer. Freitext, Gerätekennungen und Pfade aus der Meldung werden nicht ausgegeben. Die Gegenproben verwenden synthetische Fehlermeldungen. Eine erkannte Stelle ändert kein Testergebnis und keine Messgrenze.

Die [drei Bindungsfehler](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) und die Integrationssperre bleiben offen. Erforderlich sind die externe Revisionsbindung, die vier geschützten Prüfungen, unabhängige Fach-, Geräte-, Datenschutz- und Rechteprüfungen sowie die bestätigte Signierung und die Verarbeitung des internen Builds in App Store Connect. Kein Upload oder Versand.
