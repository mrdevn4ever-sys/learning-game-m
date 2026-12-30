# Welcher Punkt hat noch kein Bild?

[Produkt 350fcba](https://github.com/mrdevn4ever-sys/learning-game-m/commit/350fcbae1007ca2203aa36702b1cfc3559a42e21) · [Prüfwerkzeuge 2e090be](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2e090be4ccac61f95bfd1439636332cf93dff48a) · [Ergebnisse](zaehlbilder-350fcba.json) · [Geräteplan](ipadfolgen-350fcba.json)

## Die Wahl des Kindes sichtbar machen

Im Bildspiel kann ein Kind seine Wahl beliebig ändern. Erst mit «Meine Wahl prüfen» sieht es, wo ein Bild fehlt oder übrig bleibt. Für vier Punkte gibt es drei mögliche Rückmeldungen.

| Wahl | Zuordnung nach der Abgabe | Anregung |
| --- | --- | --- |
| Drei Bilder | In der vierten Reihe fehlt das Bild | Gib jedem Punkt genau ein Bild. |
| Vier Bilder | Alle vier Paare sind vollständig | Vergleiche beide Gruppen. |
| Fünf Bilder | Ein Bild hat keinen Punkt | Lege die Bilder ohne Punkt zur Seite. |

Die Tastaturziffern 1 bis 3 bezeichnen die Position der Auswahl. Die Reihe mit der Lücke lässt sich auch über ihre Nummer und Beschreibung finden. Die Wiederholung nach einer Fehlwahl verwendet ein anderes Motiv. Die erste Antwort bleibt im Bericht erhalten. Bei Wortaufgaben stehen das gesuchte Wort und bei einer Fehlwahl das Wort zum gewählten Bild getrennt zum Anhören bereit. Ob das Kind zugehört hat, ist offen.

## Acht Plätze im Zug

Zu Beginn sind alle acht Plätze frei. Das Kind markiert für jedes der fünf Kinder einen Platz. Es sieht dann «5 besetzt · 3 frei». Wenn es einen Platz freigibt, sieht es «4 besetzt · 4 frei». Diese Anzeige richtet sich ausschliesslich nach den eigenen Markierungen. Sie übernimmt keine Antwort. Wählt das Kind fünf, kann es seine Wahl vor dem Prüfen ändern. Nach der Abgabe erklärt die Aufgabe, was die fünf zählt.

Die ursprüngliche Aufgabe kann beim Halt und später im Reisebuch mit leerem Material erneut durchgespielt werden. Die neue Aufgabe mit zehn Plätzen bleibt eine eigene Übung. Das erneute Legen oder Einstellen einer Uhr überschreibt weder die erste Antwort noch die Rückmeldung.

## Was geprüft wurde

| Prüfung | Nachweis | Grenze |
| --- | --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52641491831/job/162904155815) | 2’140 Tests in 198 Testsammlungen | Ausführung unter Linux |
| Mengenvergleich | 8’640 Wahlen, davon 5’760 abweichend. Jede der 18 Kombinationen kam 480-mal vor. | Beobachtet Zuordnungen und Texte, keine Zählstrategie |
| Fahrt | Alle 5’968 Markierungsmengen der sechs Wegnahmebilder, 18 weitere Bilder und 48 Uhren | Prüft auch die Ansagetexte, keine akustische Messung |
| [App-Sitzung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52641491831/job/162904155462) | Startaufgabe mit Zahlenwahl, Berichtigung und drei Speicherfehlern | Speicherdoppel, keine iPad-Ablage |
| [Lerninhalte und Zuordnung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52641849367/job/162905328046) | 85 Werkzeugtests, 29 nachgebildete Läufe zur Diagnose, elf Gruppen mit 54 nativen und 254 Bedienfällen | Keine Apple-Abnahme |
| [Änderungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52641849367/job/162905327557) | 63 Gegenproben und 21 geänderte Bestandspfade | Keine Freigabe zum Zusammenführen |

Der [Abgleich](auftragsabgleich-350fcba.json) erfasst elf Lernbereiche und 64 verschiedene Aufträge. Die dritte und vierte Klasse haben im Luzerner Profil Englisch und im deutschsprachigen Berner Profil Französisch. Je Kanton sind 62 Aufträge sowie 25 Nachfolgekarten zugeordnet. Der Praxisauftrag zur nachhaltigen Entwicklung besitzt einen Themenverweis ohne eigenen Stufencode. Die fachliche Prüfung der Zuordnungen und der inhaltlichen Tiefe bleibt offen.

## Offene Nachweise

Im [früheren iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162804055498) bestanden laut Konsole 17 Fälle. Zwei scheiterten beim Bildhinweis oder nach «Wahl prüfen». Die frühere gemeinsame Fehlerzeile verrät den Halt nicht. Heute überprüft jeder Halt eine eigene Textstelle. Die [Fehlermail](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) betraf separat das erneute Öffnen einer Deutschaufgabe, die Skizzenfläche und Warnungen zur Laufzeit. Die Zuordnung der Teststellen belegt keine Fehlerursache auf dem Gerät.

Im [neunten Teil desselben früheren Stands](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162854931168) meldete die Konsole 18 bestandene und zwei fehlgeschlagene Fälle. Der erste scheiterte beim erneuten Aufruf der Deutschaufgabe nach «Fisch». Er nutzte noch die erste Taste der Navigationsleiste. Heute prüft der Test die Rückkehr über «frei-themen», das Verschwinden des alten Vergleichs und die Verfügbarkeit der Aufgabenkennung einzeln. Der zweite erreichte nach dem Umschalten auf Wiederholungen den erwarteten Leerstand nicht. Heute prüft der Test zusätzlich die Filterwahl und den Text der leeren Liste. Beide gehören zur vollständigen Geräteprüfung.

Die [Einzelprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52642970362) ist angemeldet. Bei der letzten Prüfung lag noch kein Ergebnis vor. Die [Geräteanleitung](geraetecheck.md) enthält auch den Sprachwechsel, die Tastatur, die Vorlesefunktion und die Wiederaufnahme. Die beiden Vorlagen wurden als YAML eingelesen. 60 Shell-Schritte wurden syntaktisch geprüft. Der vollständige Apple-Lauf steht aus. Für die [13 Kriterien](abnahme.md) fehlen unter anderem unabhängige Prüfungen und die Verarbeitung eines signierten internen TestFlight-Builds am selben Stand.
