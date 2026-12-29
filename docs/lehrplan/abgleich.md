# Was in den beiden Primarschulprofilen erreichbar ist

## Vom Lehrplaneintrag zur passenden Aufgabe

Der [Abgleich aller 2’562 Registerzeilen](stationsabgleich.md) verbindet die Einträge mit 1’405 verschiedenen Stationscodes. Er prüft die Zuordnung und die vorhandenen Texte. Die fachliche Abnahme der einzelnen Tätigkeiten bleibt offen.

Das [Ergebnisblatt jeder Station](fallproben.md) bietet einen weiteren Weg an. [1’859 bisherige Verbindungen](stationsplus.tsv) und [1’304 Anwendungen](fallproben.tsv) ergeben 3’163 Verbindungen. Die gleiche Frage kann in beiden Kantonen eingesetzt werden. Für 652 Stationen gibt es [zwei verschiedene Situationen](fallwechsel.md) und [eine Gegenüberstellung der Antwortpaare](fallwechsel.tsv).

## Alle Fächer nach Klasse und Kanton

Die [Übersicht mit 120 Fach- und Klassenkombinationen](fachuebersicht.md) zeigt die Anzahl der Lektionen, Teilziele, Fragen und Lernstationen je Schuljahr. Bei jedem Jahresauftrag stehen die herangezogenen Fundstellen. Die [Prüfung der Tabellen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441575801/job/162225655793) verwendet die Lernwege und Modulfragen aus [9de93e9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9de93e9902c3e480a0b6608e8c54c24ee4707c9b) und die in den beiden Kantonslisten eingetragenen Blattnummern.

## Erneute Prüfung am 28. Dezember 2026

Der [aktuelle Swift-Katalog](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273349872/job/161655500451) zu [b23fde2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b23fde24c7c371da6f4469df4a14d8676ac5cde6) ergab 378 Lektionen, 60 Lernwege und 62 offene Anwendungen je Profil. Gemeinsame Lektionen werden einmal gezählt. Insgesamt sind es 390 Lektionen, 147 Teilziele und 64 offene Anwendungen. Die Reihenfolge der Fremdsprachen unterscheidet sich. Alle acht gezielt veränderten Kataloge wurden zurückgewiesen. Das eingebettete Register stimmt bei 414 Einträgen, davon 402 je Kanton, mit den Quellen überein. Diese Zählung belegt die Zuordnung. Der [volle Kompetenznachweis](abnahme.md) bleibt offen.

Der [Wechseltest](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273349872/job/161655500504) schrieb mit ebc4019 in beiden Kantonen und allen sechs Klassen insgesamt 276 synthetische Hefte. Verglichen wurden unter anderem Bericht, Karten, geöffnete Hinweise, Tonanforderung und eine Wahl vor der Abgabe. Das aktuelle Paket lud die Hefte und führte die unterbrochenen Runden fort. Es prüfte auch das Speichern einer neuen Antwort und das erneute Öffnen. Der [Laufnachweis](heftvergleich-b23fde2.json) nennt beide Stände. Die Probe verwendet temporäre Ordner und ersetzt keine Prüfung von Gerätespeicher und Schlüsselbund auf dem iPad.

### Ausführung und Grenzen

Der [erste neue Versuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52245087546) scheiterte bei der Einrichtung. Im Swift-Container fehlte Python. Beim Heftwechsel hatten das Verzeichnis für die älteren Quellen und das erste ausführbare Programm denselben Namen. Beim [zweiten Kataloglauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52245326375/job/161563950270) fand das ältere Python-Werkzeug mit Swift 6.4.3 die erwarteten Objektdateien nicht. Für die [Katalogprobe](../../steuerung/werkzeuge/lernreise/katalogprobe.sh) wurde das Swift-Programm deshalb mit Swift 6.2.1 im gebundenen Container gebaut. Seine Ausgabe wurde mit den unveränderten Python-Funktionen für Vollständigkeit und die acht Gegenproben abgeglichen. Auch das Elternregister wurde gesondert geprüft. Das [Wechselskript](../../steuerung/werkzeuge/lernreise/heftwechsel.sh) gibt den Programmen nun eigene Namen. Beim Lauf im Container war der Projektordner das Arbeitsverzeichnis. Die alte und die neue Version wurden separat gebaut. Die Swift-Probe und ihre Erwartungen blieben unverändert.

## Ursprüngliche Erhebung

Am 27. Dezember 2026 wurde für den [Produktstand 6d71efe](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6d71efe93765402511e36d92c3bfe50aca49bc2b) der tatsächliche Swift-Katalog abgefragt. Die Fachbereiche sind als elf Lernbereiche organisiert. Zusammenleben und Umwelt bündelt auch überfachliche Themen. Die Lernwege sind redaktionell gewählte Abfolgen. Die Anzahl geöffneter Seiten oder richtiger Wahlen belegt keine Kompetenzstufe.

| Klasse | Lernwege je Profil | Abschnitte LU | Abschnitte BE | Lektionen je Profil | Offene Anwendungen je Profil |
|---|---:|---:|---:|---:|---:|
| 1 | 9 | 20 | 20 | 55 | 10 |
| 2 | 9 | 20 | 20 | 56 | 9 |
| 3 | 10 | 24 | 24 | 62 | 10 |
| 4 | 10 | 25 | 26 | 61 | 10 |
| 5 | 11 | 27 | 27 | 72 | 12 |
| 6 | 11 | 26 | 26 | 72 | 11 |
| Gesamt | 60 | 142 | 143 | 378 | 62 |

Luzern beginnt in Klasse 3 mit Englisch, das deutschsprachige Bern mit Französisch. Die zweite Sprache kommt in beiden Profilen in Klasse 5 dazu. 166 Wortpaare in Luzern und 162 in Bern ergeben nach Abzug gemeinsam verwendeter Paare 219 Einträge. Für beide Profile zusammen sind 390 verschiedene Lektionen, 276 feste Karten, 147 Abschnitte und 64 offene Anwendungen enthalten. Im Matheatelier gibt es zusätzlich 108 Aufgaben in 18 Reihen. Generierte Rechnungen zählen dabei nicht als zusätzliche Lektionen.

## Fragen und Anwendungen

Für [252e321](https://github.com/mrdevn4ever-sys/learning-game-m/commit/252e3214eb51734e45091e27c58b8ca1e93876a4) wurden der vollständige aktive Katalog und die Übereinstimmung des Registers erneut geprüft. Zu den 142 oder 143 Abschnitten pro Kanton kommen im [Prüfheft](pruefheft.md) jeweils zwei Modulfragen mit Hilfen und einer offenen Gegenfrage. Zusammengenommen sind das 294 eindeutige Auswahlfragen. Die Zuordnung zu einem Abschnitt liefert noch keinen unabhängigen Nachweis einer Lehrplanstufe. Die 64 Anwendungen sind auch über den Kapiteltest erreichbar.

Die Quellenprüfung meldete die geänderte Datei mit den offenen Anwendungen. Beim Vergleich mit 2c1a548 war ausschliesslich der Beispieltext zur Mathematikaufgabe in Klasse 6 verändert. Er kennzeichnet den Median als freiwilligen Zusatz und erklärt seine Berechnung. Die sechs BNE-Anwendungen blieben identisch. Die Prüfsumme der gemeinsamen Quelldatei wurde im BNE-Register aktualisiert, die Prüflogik blieb unverändert. Danach bestanden der Abgleich, alle acht Gegenproben und der Vergleich des eingebauten Registers.

## Nachschlagen im Reisebuch

Die Prüfung wurde für [b900d8e](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b900d8e67b47b9da936e20d7f7a16aba03fd2cfc) mit gleichem Bestand wiederholt. Unter **Reisebuch für Erwachsene → Lernziele und Quellen** erscheint die gewählte Klasse. Je Kanton umfasst das Register über alle Klassen 402 Einträge. Das sind 378 Lektionen, die 18 Reihen des Matheateliers und die sechs zusätzlichen BNE-Anwendungen. Zusammen ergeben sich 414 verschiedene Kennungen. Die übrigen offenen Anwendungen sind über den Jahresweg erreichbar. Eintrag, Lehrplanstufe und erreichter Lernstand sind verschiedene Grössen.

## Zuordnung und Grenzen

- Die [168 Grundkarten](lernreise-v1.json) werden über [25 Ersetzungen](ersatz-v2.json) und die [108 Vertiefungskarten](vertiefung-v1.json) über [13 Ersetzungen](vertiefung-v2.json) dem aktiven Katalog zugeordnet. Pro Kanton sind davon 270 Karten aktiv. Die alten Kennungen bleiben für bereits gestartete Runden erhalten.
- [54 Mathematiklektionen und 18 Reihen](mathematik-lernziele.json) enthalten Hinweise auf Stufen, Tätigkeiten und Grenzen. Der Kartenmassstab greift auf Zyklus 3 vor. Median und das genaue Berechnen einer Wahrscheinlichkeit sind Erweiterungen.
- [42 zusätzliche Sprachlektionen](sprachzusatz-lernziele.json) nennen die berührten Kompetenzen. Die Zuordnung zur passenden Stufe bleibt fachlich zu beurteilen.
- [18 zusätzliche BNE-Lektionen und sechs Anwendungen](bne-zusatz-lernziele.json) enthalten 15 fachliche Teilbezüge und neun thematische oder überfachliche Bezüge. Die 18 älteren BNE-Grundkarten haben eigene thematische Bezüge ohne Kompetenzcode.
- Sachauskünfte in den eigenen Texten und das tatsächliche Verständnis eines Kindes sind getrennt zu prüfen. Ein Lehrplanverweis belegt die fachliche Einordnung einer Tätigkeit, keine einzelne Sachbehauptung. Die unabhängige Inhaltsprüfung und der umgekehrte Nachweis aller geforderten Lehrplanstufen bleiben offen. Die Zuordnung der offenen Anwendungen ausserhalb von BNE erfolgt über den Jahresweg.

## Reproduzieren

Im vollständigen Arbeitsbaum mit Swift 6.2 und Python 3 ausführen.

```sh
python3 -B produkt/werkzeuge/lernreise/lernziele.py --gegenproben
bash steuerung/werkzeuge/lernreise/heftwechsel.sh
python3 -B produkt/werkzeuge/lernreise/heimregister.py
```

Die dritte Prüfung vergleicht die eingebauten Daten bytegenau mit den redaktionellen Quellen. Der Schalter `--schreiben` erzeugt die Daten nach einer Änderung der Quellen neu.

Die erste Prüfung baut die TaskEngine neu, vergleicht die aktiven Kennungen mit den Registern und erkennt acht absichtlich falsche Eingaben. Der zweite Test baut zwei getrennte Programme. Er übernimmt 276 synthetische Hefte aus ebc4019 inklusive gespeicherter Auswahl, Tonwunsch, Tipp, Kartenreihenfolge, Bericht und Pause. Er beendet die angefangenen Runden im neuen Stand, speichert eine weitere Antwort und liest die Hefte erneut ein. Die injizierte Testprüfsumme enthält hier nur die kodierten Testdaten. Geräteschutz und Schlüsselbund gehören in die [Geräteprüfung](geraetecheck.md).
