# Was die Wahl im Jahresbericht belegt

[Produkt a874b24](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a874b24a480240c66e7642f5851dc43c31ca9e4a) · [Swift-Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52740670981/job/163232834987) · [Messwerte](jahresbelege-a874b24.json) · [Textstellen und Prüfsummen](wahltexte-a874b24.json)

Bei der Kontrollfrage zum Jahresauftrag «Post in zwei Farben» stehen drei Karten neben dem gefüllten Zehnerfach. Solange das Kind die Wahl noch ändern kann, bleibt das Urteil offen. Hat das Kind «3 Karten» bestätigt, steht diese Antwort im Bericht mit dem Satz «Die Wahl passt.» Ein späteres «Das möchte ich nochmals üben.» ändert die bestätigte Wahl nicht. Ob das Kind den Arbeitsauftrag praktisch ausgeführt hat, ist eine eigene Frage.

## Welche Sätze wurden geprüft?

Der [Bericht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/Packages/Sources/TaskEngine/Jahresmappe.swift#L194-L260) enthält vier hier zugeordnete Texte. Der [öffentliche Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift#L756-L887) verwendet 64 vorgegebene Lösungstexte. Er bestimmt die erwartete Antwort anhand des Wortlauts, unabhängig von der Position auf dem Bildschirm.

| Text | Bedingung im geprüften Verlauf | Berichtsstände mit erwartetem Text |
| --- | --- | ---: |
| Noch keine bestätigte Wahl zur Kontrollfrage. | Vor Bestätigung als einzige Ergebniszeile. Die Auswahl darf sich ändern. | 2’976 |
| Die Wahl passt. | Nur nach Bestätigung der vorgesehenen Lösung. Der Bericht nennt auch die gewählte Antwort. | 1’488 |
| Die Wahl passt noch nicht. | Nur nach Bestätigung der anderen Antwort. | 1’488 |
| Die praktische Arbeit und ihre Ausführung bleiben ungeprüft. Weitere Hilfen sind unbekannt. | In allen sechs Phasen als letzte Zeile. | 5’952 |

Für jedes der beiden Wahlurteile prüft der Test, ob ein verlangter Satz fehlt oder ein unerlaubter Satz vorkommt. Bei 2’976 verlangten und 8’928 verbotenen Ausgaben traten beide Fehlerarten jeweils nullmal auf. Das gilt für genau diese zwei Sätze in den kontrollierten Zuständen. Für die offene Wahl und die Schlusszeile gelten die jeweils eigenen Textprüfungen.

## Wie zählen die Ergebnisse?

Luzern und Bern liefern je 62 zulässige Zuordnungen von Kanton und Jahresauftrag. Vier Hilfestufen und zwei Endwahlen ergeben acht künstliche Verläufe je Zuordnung. In jedem Verlauf prüft der Test den Bericht nach der Planung, der vorläufigen Wahl, der Umwahl, der Bestätigung, der eigenen Einschätzung und dem zweiten Vergleich mit Rückblick. Die Angabe des Kindes widerspricht bewusst der Bewertung seiner Wahl. Insgesamt sind das 992 Verläufe mit 5’952 Berichtsständen. Es wurden keine Kinder untersucht.

Vier Sätze mal 124 Zuordnungen ergeben 496 Belegstatus-Einträge zum erzeugten Bericht. Jeder Eintrag zählt acht Verläufe. Die vier Sätze beziehen sich auf dieselben Verläufe. Der Befund für eine fehlende Bestätigung gilt als bestanden, wenn das Ergebnis offen bleibt. Die 12 weiteren Einträge lassen die Anzeige auf dem iPad, die Sprachausgabe und die PDF-Darstellung für jeden der vier Sätze offen.

Der [Elternbereich](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/App/Chnobel/Views/LernreiseView.swift#L1265-L1267) verweist auf die [letzten 20 Versuche](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/App/Chnobel/Views/PruefheftView.swift#L462-L475). Ein weiterer Aufruf liegt [beim fertigen Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/App/Chnobel/Views/PruefheftView.swift#L1058). Die Prüfung eines erzeugten Berichts belegt weder die Darstellung in diesen Ansichten noch den Inhalt eines gesprochenen Satzes. Das [offene Textinventar](swifttexte-a874b24.json) bleibt unverändert. Eine Zeichenkette kann an einer anderen Stelle oder in einem anderen Zusammenhang vorkommen.

## Nachprüfung

Das [Werkzeug](../../steuerung/werkzeuge/lernreise/berichtstexte/wahl.py) verwendet Python ab 3.10 und jsonschema ab Version 4. Es prüft die neun festgelegten Dateien auf die Git-Objekte des [gebundenen Stands](../../steuerung/werkzeuge/lernreise/berichtstexte/stand-a874b24.json). Die Produktdateien gehören zu a874b24. Die Auswertungen liegen in [80d6147](https://github.com/mrdevn4ever-sys/learning-game-m/commit/80d6147db98270b9d94056f89136b1731bd4b778). Bei Änderungen am Arbeitsbaum kann ein unverändert ausgechecktes Verzeichnis von 80d6147 mit `--wurzel` angegeben werden. Für einen geänderten Kandidaten braucht es eine eigene Prüfung.

```bash
werk=steuerung/werkzeuge/lernreise/berichtstexte
python3 -IB -m unittest discover -v -s "$werk"
python3 -IB "$werk/wahl.py"
python3 -IB "$werk/wahl.py" --zeilen | sha256sum
```

Die letzte Zeile ergibt `13ba16648c317d5ca046e5abeca65cf05d1b122c9e18af5451e368468769c2ed`. Alle 508 Zeilen entsprechen dem [Schema v1](../../produkt/vertraege/v1/belegstatus.schema.json). Die Ortsangaben verwenden die UTF-8-Positionen des Swift-Inventars. Die Laufkennung entsteht als UUIDv5 aus der URL des tatsächlichen Paketjobs und dem Zusatz `#attempt-1`. Die Prüfsummen beziehen sich auf die Datei der Testmethoden, die sortierten Regeln als kompaktes UTF-8-JSON, den Messbericht und die Quelldatei der Jahresmappe.

Die hier gespeicherte Auswertung wurde zusätzlich mit den Jobmetadaten und dem vollständigen, unveränderten öffentlichen GitHub-Protokoll verglichen. Zum Wiederholen mit diesen Dateien dient `python3 -IB "$werk/wahl.py" --job auftrag.json --protokoll roh.log`. Ohne die beiden Optionen steht `protokollErneutGeprüft` auf `false`. Die Belegstatus-Zeilen aus den gebundenen Dateien bleiben gleich. Die Wiederholung startet keine GitHub-Aktion.

Zehn lokale Tests bestanden. Der zusätzliche Vergleich akzeptierte das Original und wies neun veränderte Protokolle zurück. Dazu zählten eine fehlende und eine doppelte Zuordnung, je eine geänderte Fehlerzahl, Versions-, Bestands- und Ergebnisabweichungen sowie ein angehängter Zeilenumbruch. Das vollständige Protokoll wird hier nicht abgelegt.

Die Prüfung sagt nichts über Lernwirkung oder die fachliche Richtigkeit der vorgegebenen Lösungen aus. Die unabhängige Beurteilung und die Abnahme am Gerät stehen aus.
