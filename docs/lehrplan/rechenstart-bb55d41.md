# Rechnen vom Startblatt bis zur Zugaufgabe

[Produkt bb55d41](https://github.com/mrdevn4ever-sys/learning-game-m/commit/bb55d4176ee76b7115a055bcf7b7fd3322b1db19) · [Werkzeuge 751035f](https://github.com/mrdevn4ever-sys/learning-game-m/commit/751035f2fa46b58f5d2e4d9c6069955aa8390793) · [Prüfergebnisse](rechenstart-bb55d41.json) · [Prüfplan](ipadfolgen-bb55d41.json)

## Was ein Kind in der ersten Klasse tun kann

Wer 8 + 7 noch einmal ausprobieren möchte, kann die beiden Mengen mit Kreisen und Vierecken legen. Nach einer passenden Antwort oder einem gezeigten Weg kann das Kind 9 + 6 wählen. Ein abweichendes Ergebnis hat Vorrang vor einem vorgemachten Weg. Das Kind bestätigt den Wechsel oder wählt etwas anderes. Bei einer offenen Runde bleibt der bisherige Versuch erhalten.

Auf dem neuen Blatt lässt sich zum Beispiel ein Kreis nach unten und ein weiterer zur Seite schieben. So entstehen 7 + 7 + 1. Die App unterscheidet ein passendes Bild ohne Zahl, eine Zahl ohne Bild und eine Zahl, die dem Bild widerspricht. Bei 14 fragt sie gezielt nach dem sichtbaren Weg. Ein vorgemachtes Beispiel und die blosse Wahl einer weiteren Aufgabe belegen keine selbstständige Leistung.

Die spätere Zugaufgabe mit 8 + 5 verwendet einen anderen Kontext. Fehlt im Reiseheft ein Eintrag zu 8 + 7, beginnt die Frist erst mit dem bestätigten Versuch zu 9 + 6. Ein erneuter Mengenfehler ohne Zahl öffnet die Wiedervorlage wieder. Die unveränderte passende Ausgangslage allein verschiebt sie nicht. Der Abstand von 86’400 Sekunden beruht auf der Geräteuhr. Bei widersprüchlicher Zeit darf die App keine absolvierte Pause ausweisen.

## Was geprüft wurde

| Prüfung | Ergebnis am festgehaltenen Produktstand |
| --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52632794786/job/162875100130) | 2’110 Tests in 198 Testsammlungen bestanden. Acht neue Fälle betreffen die Rechenwahl, Fehlerbilder, Profile und Termine. |
| [Inhalt und Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52633381963/job/162877044361) | 71 Tests der iPad-Werkzeuge bestanden. Elf Gruppen decken 54 native und 248 Oberflächenfälle ab. Die beiden zusätzlichen Bedienfälle liegen in den Gruppen 10 und 11. |
| [Vergleich mit der festgelegten Basis](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52633381963/job/162877043814) | 2’427 abweichende Pfade, davon 21 geändert und 2’406 neu. 63 Gegenproben bestanden. [Bereiche](spannen-bb55d41.json) und [Swift-Texte](swifttexte-bb55d41.json). |
| Vorlagen für die Apple-Plattform | YAML und 60 Shell-Abschnitte syntaktisch geprüft. Die beiden Vorlagen wurden nicht gestartet. |

Der [Zwischenstand mit 2’108 Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52632408098/job/162873849239) zählt getrennt. Bei der Prüfung der Zuordnung wurden Xcode-Antworten nachgebildet. Die echte iPad-Ausführung und die [Prüfung am Gerät](geraetecheck.md) stehen aus.

## Drei frühere iPad-Fehler

Der [Lauf für f0a13e1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52255214833/job/161595582543) meldete drei Fehler. Alle drei Prüfungen bleiben erforderlich.

| Beobachtung am älteren Stand | Was am neuen Stand zu prüfen ist |
| --- | --- |
| Beim Fortsetzen einer Textaufgabe war der Zustand der Weiter-Taste nicht abrufbar. | Nach Übernahme und Hilfe muss die Taste sichtbar, erreichbar und bedienbar sein. Der Code scrollt nun zum Ziel und prüft die Erreichbarkeit. |
| Die Skizze wurde über den Text nicht gefunden. | Die Schaltfläche über die Kennung `haus-skizze` finden, den zugänglichen Namen prüfen und eine Zeichnung anlegen und löschen. |
| Die Auswahl „Für mich wirkt es ruhig.“ wurde nach Änderung von A1 nicht bestätigt. | Die aktuelle Auswahl muss zum bearbeiteten Bild gehören, als ausgewählt gemeldet werden und bei einem anderen Bild ungültig werden. |

Geänderte Fundstellen allein bestätigen keine Fehlerbehebung. Die unabhängigen Prüfungen, der Abgleich aller 13 Kriterien am selben Stand und der Nachweis eines verarbeiteten, signierten internen TestFlight-Builds fehlen. Keine Integration, keine externe Testgruppe und keine Veröffentlichung.
