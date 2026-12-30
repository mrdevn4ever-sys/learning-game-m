# Wiederholte Prüfungen, Fachtermine und Zeitlimit

[App 7610d7e](https://github.com/mrdevn4ever-sys/learning-game-m/commit/7610d7e2839b3d7a0bc7f4016914075b2f26d7e6) · [Testplanung 834fd47](https://github.com/mrdevn4ever-sys/learning-game-m/commit/834fd47191bc3d7dd46ad531d7cc37f91bbf2570) · [Zahlen und Git-Stände](fachwahl-7610d7e.json) · [13 offene Kriterien](abnahme.md)

## Warum es am 29. Dezember so viele Fehlermeldungen gab

Alle [145 fehlgeschlagenen Läufe](laeufe-2026-12-29.json) wurden nochmals mit GitHub abgeglichen. Nummer, Start, letzte Aktualisierung, Commit, Zweig, Ereignis und Versuchsnummer stimmen überein. Für alle 145 nennt GitHub das Projektkonto mrdevn4ever-sys als auslösendes Konto. Die Diagnosen wurden für einzelne Entwicklungsstände auf getrennten Zweigen gestartet. GitHub protokolliert jeweils den ersten Versuch nach einem Push. Die Laufdaten geben keine Auskunft über die Anzahl zugestellter E-Mails.

| Gruppe nach [dokumentierter Zuordnung](startbefund-d8ce758.md) | Läufe |
| --- | ---: |
| Vergleich mit dem eingefrorenen App-Stand | 84 |
| iPad und macOS | 38 |
| Prüfprogramme, Inventar, Inhalte und Swift | 23 |
| **Gesamt** | **145** |

Die Zeitgrenze richtet sich nach der letzten Aktualisierung des abgeschlossenen Laufs in der Schweiz. 33 davon begannen schon am Vortag. Beim [Lauf e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) waren die erwartete Themenauswahl und die Skizzenfläche nicht erreichbar. Die beiden Fälle bestanden [auf dem Zwischenstand 8429028](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886/job/163062571400). Für 7610d7e steht der Nachweis noch aus.

## Welche Wiederholungen die lokale Kontrolle abfängt

Die [Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/buendeln.py) hat alle 84 bekannten Abweichungen zwischen dem historischen und dem jeweiligen App- und Paketbaum wieder erkannt. Die Differenz blieb auch bei neuen Zwischenständen bestehen. Weitere Starts mit derselben Voraussetzung waren vermeidbar.

Zwei zusätzliche Gegenproben betreffen die Vorbereitung neuer Diagnosen. Eine zuvor gebündelte Inventarprüfung liess sich nochmals als Einzelauftrag vorbereiten. Eine Matrix konnte die eigentlich einzelne Ausführung vervielfachen. Die [Tests](../../steuerung/werkzeuge/lernreise/sammelprobe/test_buendeln.py) zeigten vor der Änderung fünf fehlgeschlagene Teilfälle. Die lokale Prüfung lehnt nun beide Konstellationen ab. Diese zwei Lücken sind keine nachgewiesene Ursache der 145 Meldungen.

Für den neuen Stand wurden 635 Linux- und 149 iPad-Zweignamen aus einer Stichprobe der 800 jüngsten Läufe betrachtet. Die eigene Vorlage als Vorgänger unterbindet die erneute Ausgabe. Mit der Nummer des [offenen iPad-Auftrags](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965) blockiert auch die iPad-Ausgabe. Die [Kontrolle](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) braucht passende frühere Vorlagen und aktuelle Laufdaten. Direkte Pushes und zeitgleiche Starts ausserhalb des Programms bleiben möglich. Keine Änderung an den aktiven Workflows oder Freigabeanforderungen.

## Was sich in der App ändert

- [Heute wiederholen](../../produkt/App/Chnobel/Views/LernreiseView.swift) führt auch Fächer mit ausschliesslich künftigen Terminen im Menü. Ist Deutsch morgen und Musik in drei Tagen fällig, kann das Kind beide Termine einzeln anzeigen und anhören. «Alle Fächer» führt zum nächsten Termin zurück. Der [Wiederblick](../../produkt/Packages/Sources/TaskEngine/Wiederblick.swift) bestimmt die gemeinsame Leeranzeige für Sprache und Text.
- Die [Lernzeit](../../produkt/Packages/Sources/TaskEngine/Reisezeit.swift) wird weiterhin in Abschnitten von höchstens fünf Sekunden vorausgebucht. Bei acht verbleibenden Sekunden und einem erst nach neun Sekunden ausgeführten Wechsel blieben bisher drei Sekunden verfügbar. Der [Zeitgeber](../../produkt/App/Chnobel/Views/ReiseheftView.swift) berücksichtigt die aktive Dauer bis zur Tagesgrenze, speichert auch ohne folgende Buchung und hält im Geräteruhezustand an. Die Abgrenzung bei Gerätesperre und Tageswechsel ist am Gerät zu prüfen.

## Umfang seit dem 27. Dezember

Am [letzten Stand vor dem 27. Dezember](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ebc4019c29bfb94fe2917785cf70d4398e988b3c) enthielt das Produktverzeichnis 335 Dateien, jetzt sind es 976. Von den damaligen Dateien änderten sich 44, weitere 641 kamen hinzu. Gegenüber [Ende des 27. Dezember](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d25e5843238f162e13f030818de6802713773a61) kamen 303 Dateien hinzu und 188 änderten sich. Der Vergleich zählt Pfade und Dateiinhalte einschliesslich Tests und Hilfsprogrammen. Eine Aussage über die Lerntiefe oder einen Fertigstellungsgrad lässt sich daraus nicht ableiten.

## Prüfgrenzen

98 lokale Inhalts- und Strukturtests, 138 Prüfungen der Einteilung mit lokal vorgezähltem Inventar und nachgebildeten Geräteergebnissen sowie 110 Tests der Startwerkzeuge bestanden. Zwei lokale Zählverfahren im Entwicklungssystem ergaben 2’460 Paket-, 57 Speicher- und 266 UI-Definitionen. Sechs Pakettests kamen hinzu. Der UI-Test zum Anhören von Wiederholungen prüft zusätzlich den Wechsel von Deutsch zu Musik und zurück. Alle bisherigen Kennungen bleiben erhalten.

Die Vorlagen sind inaktiv. Es wurde hierfür kein GitHub-Lauf gestartet. Für 7610d7e fehlen die offizielle Swift-Erfassung und Ausführung, die Apple-Prüfungen, getrennte unabhängige Abnahmen und der von Apple verarbeitete signierte interne Build.
