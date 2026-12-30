# iPad-Start und vollständige Testreihe gemeinsam prüfen

Das lokale Programm [ipad.py](ipad.py) verbindet für den Produktstand 654fabc die [neun Start- und Eingabeproben](../ipadfolgen/vorlagen/start-654fabc.yml) mit der [Gesamtprüfung](../ipadfolgen/vorlagen/ipad-654fabc.yml). Die Gründe für die Reihenfolge stehen im [Befund](../../../../docs/lehrplan/startbefund-d8ce758.md). Der Aufruf löst keinen GitHub-Lauf aus.

## Speicherbedarf der Suche · 30. Dezember 2026

Für [654fabc](https://github.com/mrdevn4ever-sys/learning-game-m/commit/654fabcfe1433d42fabee1427918d070c854a54f) und die Prüfwerkzeuge c7f9e8c ergibt sich `ci/ipad-gemeinsam-54092c80f54074458b6a`. Die 2’545 Pakettests, 57 nativen Tests und 266 UI-Tests behalten sämtliche Kennungen und Definitionen. Die beiden zuvor abgebrochenen Suchtests bestanden unter Apple Swift. Die erneute iPad-Prüfung bindet die geänderte App an denselben Testumfang.

## Gegenbeispiele und eigene Antworten · 30. Dezember 2026

[App 254c649](https://github.com/mrdevn4ever-sys/learning-game-m/commit/254c649a70d28f296963037d9c9ab3a5fdc1f282) · [Prüfbericht](../../../../docs/lehrplan/gegenbeispiele-254c649.md)

Mit [Prüfwerkzeuge 6f94472](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f9447277bf5303fd0f0b3e4775b8bf1eeef3f16) ergibt sich lokal die Kennung `ci/ipad-gemeinsam-1b99f478a2adc48eca72`. Die 15 Jobs und 63 Shell-Blöcke wurden ohne Start geprüft. Nach Rücktausch der Standangaben stimmen die Prüfschritte mit dem Vorgänger überein. Die [Prüfung der Mac-Zuteilung](macstand.py) bleibt aktiv.

## Eintrag verbessern und weiterfragen · 30. Dezember 2026

[App 062e3bd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0) · [Prüfbericht](../../../../docs/lehrplan/verbessern-062e3bd.md)

Die Verbindung mit [Prüfwerkzeuge 11daf8a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/11daf8ac6bb42b924cfb751e39e12778e14ac165) ergibt lokal `ci/ipad-gemeinsam-46b0f929656b30d121cb`. Der Zweig wurde nicht angelegt. Die 15 Jobs umfassen Pakete, Einstieg, zwölf Gruppen und Zusammenführung. 63 Shell-Blöcke bestanden die Syntaxprüfung, 143 Werkzeugtests waren erfolgreich. Die [Prüfung der Mac-Verfügbarkeit](macstand.py) bleibt aktiv.

## Lesefenster und Vorleserückblick · 30. Dezember 2026

[App a24b1c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) · [Prüfbericht](../../../../docs/lehrplan/lesefenster-a24b1c2.md)

Die lokale Verbindung von App a24b1c2 und [Werkzeugen fe0b9d2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fe0b9d2676036ce3bde6e2f09f36b9af8e27b109) ergibt `ci/ipad-gemeinsam-dc7eebfbd35282d628e2`. Die 15 Jobs umfassen Pakete, Einstieg, zwölf Gruppen und Zusammenführung. 143 Tests der Vorlagen bestanden. Die [Prüfung der Mac-Verfügbarkeit](macstand.py) bleibt aktiv. Der Zweig wurde nicht angelegt. Das Ergebnis der neun Proben auf 3a9e342 bleibt getrennt.

## Schreibheft im Tagesziel und Auswertung der iPad-Proben · 30. Dezember 2026

[App 14f3fe0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/14f3fe01fd894e8797cc76efba1abe430dce0cf3) · [Prüfbericht](../../../../docs/lehrplan/schreibpause-14f3fe0.md)

Die aktuelle lokale Kombination ergibt `ci/ipad-gemeinsam-90432e4f471e23141c6a`. Sie wurde nicht gestartet. Beim [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) endete der Schritt mit den neun Proben erfolglos. Der Mac verlor später die Verbindung. Der [Laufbefund](Laufstand.md) trennt den Schrittfehler von fehlenden Endständen.

In der neuen Startvorlage erzeugt der Zeitmesser nach vollständigem Abgleich aller neun Positionen höchstens einen Hinweis zu fehlenden Erfolgsnachweisen. Die Reihenfolge steht in [zeitspur.py](zeitspur.py). Als Grund nennt der Hinweis Zeitgrenze, Abbruch, Xcode-Fehler, Ergebnislesen oder Abgleich. Der erste passende Grund hat Vorrang. Ein Hinweis ändert weder das Ergebnis noch die Zeitgrenze. Er enthält keine Eingaben, Kennungen des Geräts oder Xcode-Texte. Bricht der Rechner vor der Auswertung oder Übermittlung ab, kann auch der Hinweis fehlen.

Zeigt ein beendeter, fehlgeschlagener macos-26-Auftrag noch unfertige Schritte oder keine Schritte, reicht ein älterer erfolgreicher Auftrag für die lokale Ausgabe nicht mehr aus. Ein normal beendeter roter Test ist für sich kein Beleg eines Zuteilungsfehlers. Der Intel-Auftrag zählt nicht für den ARM64-Nachweis.

## Tagesziel, Umrechnen und Quellenfragen · 30. Dezember 2026

[App a4a05c4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a4a05c4dcfbadb4082e1a976669ef53439526d83) · [Prüfbericht](../../../../docs/lehrplan/tagesblick-a4a05c4.md)

Die lokale Vorlage ergibt `ci/ipad-gemeinsam-05127d86057c81955a77`. Keine Probe gestartet. Die UI-Tests für die Wahl im Grundpaar und für den Themenwechsel haben neue Prüfschritte. Die alten Vorlagen bleiben ihren bisherigen Ständen zugeordnet.

## Zeit und Prüfergebnis getrennt auswerten

Für den [Intel-Auftrag zu 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) enthält die [Gerätevorlage](../ipadfolgen/vorlagen/geraet-3a9e342.yml) eine Zeitmessung für genau neun Einstiege. Nur das vollständige, separat bezogene Protokoll dieses Jobs verwenden. `PROTOKOLL` bezeichnet die lokale Textdatei. Die Messung bezieht sich auf den gesamten Aufruf von xcodebuild.

```bash
python3 -IB steuerung/werkzeuge/lernreise/sammelprobe/zeitspur.py "$PROTOKOLL" 3a9e3426ba2f4af3a03652ac4696834cf18fb9dc
```

[zeitspur.py](zeitspur.py) prüft für jede Position die Reihenfolge von Start, Dauer, Zwischenmeldung und Abschluss. Im Schlussbericht müssen alle neun vorgegebenen Namen, der Produktstand und die Einzelergebnisse zusammenpassen. Fehlt der Bericht, ist er doppelt vorhanden oder stimmen Zuordnungen nicht überein, endet das Programm ohne Ergebnis. Die Herkunft des Protokolls und seine Zuordnung zu Job, Versuch und Workflow sind vor dem Aufruf getrennt zu bestätigen. Die Ausgabe enthält keine aufgezeichneten Texte, Gerätekennungen oder Namen von Bedienelementen.

| Meldung | Bedeutung |
| --- | --- |
| `fristgerecht` | Der vollständige Vergleich war erfolgreich und dauerte höchstens 600 Sekunden. |
| `erst_nach_frist` | Der vollständige Vergleich gelang erst nach über 600 Sekunden. Der Fall bleibt fehlgeschlagen. |
| `zeitabbruch` | Die Ausführung wurde wegen Zeitüberschreitung gestoppt. |
| `pruefstelle` | Der Bericht nennt eine oder mehrere Zeilen im UI-Test oder im gemeinsamen Starthelfer. |
| `unklar` | Eine Fehlermeldung liess sich der Testmethode nicht eindeutig zuordnen. |
| `ohne_erfolgsnachweis` | Für andere Fälle fehlen bestätigte Erfolgsdaten. Aus dem Status allein folgt keine Fehlerursache. |

Die zusätzliche Laufzeit bis 900 Sekunden dient der Fehlersuche. Die Grenze von 600 Sekunden bleibt bestehen. Weder die neun Fälle noch die lokalen [Gegenproben](test_zeitspur.py) liefern eine Freigabe.

## Hörfragen in 48 Sprachlektionen · 30. Dezember 2026

[App 6a7a9b2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6a7a9b2bfcaee02443d93c64890c402b5a0ff42e) · [Prüfbericht](../../../../docs/lehrplan/hoerauftraege-6a7a9b2.md)

Die lokal geprüfte Kombination für 6a7a9b2 ergibt `ci/ipad-gemeinsam-0497c9004ffc2b04637f`. Vorherige Vorlagen behalten ihr jeweiliges Inventar. Die Zusammenführung ist keine Ausführung.

## Fragen als Hilfe und Fehler bei den Prüfungen · 30. Dezember 2026

[App ff83c02](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ff83c02e9643466557d54f520b2db58af57e8142) · [Befund und Prüfgrenzen](../../../../docs/lehrplan/fragetipp-ff83c02.md)

Der neue Satz Vorlagen erzeugt lokal die Kennung `ci/ipad-gemeinsam-0be18c637da30c02d1c8`. Ältere Fassungen bleiben mit dem jeweiligen Produkt und Werkzeug verbunden. Vor der Ausgabe offene Aufträge und historische Vorlagen prüfen. Kein neuer iPad-Lauf gestartet.

## Hilfen zur zweiten Aufgabe und Prüfaufträge · 30. Dezember 2026

[App ec94a0d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ec94a0d78f21df294e9b8fac582a847878fe854d) · [Befund](../../../../docs/lehrplan/wechselhilfe-ec94a0d.md)

Die Vorlagen für ec94a0d und e0ba6d6 sind getrennt gebunden. Keine davon löst durch ihre Ablage eine Prüfung aus. Vor einem Start den [Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) auswerten.

## Fragen zum Lesetext und offene Aufträge · 30. Dezember 2026

[App e0ba6d6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e0ba6d643f552af67b3c7aea54792d052161cf4d) · [Prüfplan 45320a4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/45320a493203257f2614ca4c2769f15d22cc713b)

Die lokale Vorlage vergleicht 2’471 Pakettests und alle 323 Apple-Fälle. Die Startkontrolle lehnte mit der Kennung [52764742965](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965) des älteren laufenden iPad-Auftrags eine weitere Ausgabe ab. Der Abgleich der früheren Fassung 7610d7e umfasst zusätzlich deren Zweignamen, Werkzeugstand und Inventar.

## Fachwahl, Zeitlimit und Prüfstarts · 30. Dezember 2026

[App 7610d7e](https://github.com/mrdevn4ever-sys/learning-game-m/commit/7610d7e2839b3d7a0bc7f4016914075b2f26d7e6) · [Prüfbefund](../../../../docs/lehrplan/fachwahl-7610d7e.md)

Die lokale Vorlage umfasst 2’460 Pakettests und zwölf Gruppen mit 57 Speicher- und 266 UI-Tests. Die kombinierte Ausgabe blieb bei der Nummer des offenen Auftrags leer. Kein Start. Die früheren Dateien bleiben ihrem jeweiligen Stand zugeordnet.

## Übungszeiten und Elternzugang · 30. Dezember 2026

[App da9fc87](https://github.com/mrdevn4ever-sys/learning-game-m/commit/da9fc87832df9e042101024f0afab0e95f0d5dd5) · [Änderungen und Prüfungen](../../../../docs/lehrplan/uebungszeiten-da9fc87.md)

Die [neun Einstiege](../ipadfolgen/vorlagen/start-da9fc87.yml) und die [zwölf Gruppen](../ipadfolgen/vorlagen/ipad-da9fc87.yml) sind an da9fc87 und 8de6a1b gebunden. Die lokale Kombination umfasst 15 Jobs mit 63 Shellprogrammen. 105 lokale Tests bestanden. Der [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) verhinderte bei der Gegenprobe die Ausgabe einer neuen Diagnose.

## Sprachkarten, Musik und Startkontrolle · 30. Dezember 2026

[App 113d2ad](https://github.com/mrdevn4ever-sys/learning-game-m/commit/113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b) · [Änderungen und Prüfungen](../../../../docs/lehrplan/sprachkarten-113d2ad.md)

Die [neun Einstiege](../ipadfolgen/vorlagen/start-113d2ad.yml) und die [zwölf Gruppen](../ipadfolgen/vorlagen/ipad-113d2ad.yml) beziehen sich auf 113d2ad und das Werkzeug 7291528. Die lokale Kombination umfasst 15 Jobs mit 63 Shellprogrammen. 104 lokale Tests bestanden, darunter die Zuordnung des Vorgängers und die [Startkontrolle für die Linux-Diagnosen](README.md). Der offene [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) blockierte wie vorgesehen die Ausgabe für eine neue Diagnose.

## Tagesziele und Ziffern · 30. Dezember 2026

[App 775827c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/775827cc498714f7cfccf4585a687d1f4a9487e7) · [Änderungen und Prüfungen](../../../../docs/lehrplan/tagesempfehlung-775827c.md)

Für 775827c sind die [neun Einstiege](../ipadfolgen/vorlagen/start-775827c.yml) und die [vollständige Reihe](../ipadfolgen/vorlagen/ipad-775827c.yml) mit dem Prüfplan ddf976c verbunden. Die Paketprüfung steht vor den neun Einstiegen und zwölf Gruppen. Die 15 Jobs enthalten 63 Shellprogramme. Der Schlussvergleich umfasst 323 Gerätefälle. Die zwölf Gruppen für ba9ea06 bleiben separat an ihre 322 Fälle gebunden.

Die 102 lokalen Tests schliessen die Ablehnung geänderter Eingaben und doppelter Starts ein. Für den [einzelnen Linux-Lauf](README.md) gilt eine eigene Inhaltsprüfung. Vor der Wahl eines Ablaufs vorhandene Prüfergebnisse und offene Aufträge vergleichen. Diese Vorlagen führen selbst keine Tests auf GitHub aus.

## Vergleichen, Vorlesen und Nachschlagen · 30. Dezember 2026

[App ba9ea06](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ba9ea062078e2a2f747af4a418a09e449751ac84) · [Änderungen und Prüfungen](../../../../docs/lehrplan/lernzugang-ba9ea06.md)

Die [Startprobe](../ipadfolgen/vorlagen/start-ba9ea06.yml) und die [zwölf Gruppen](../ipadfolgen/vorlagen/ipad-ba9ea06.yml) gehören ausschliesslich zu ba9ea06 und dem Prüfplan a1f6c58. Die Reihenfolge ist Paketprüfung, neun Einstiege, zwölf Gruppen und Schlussvergleich. Bei einem fehlgeschlagenen Einstieg bleibt jede Gruppe geschlossen. Der Schlussvergleich berücksichtigt alle zwölf Gruppen, sobald eine davon angelaufen ist.

Alle älteren Vorlagen behalten elf Gruppen. Die neue Fassung hat 15 Jobs und 63 Shellprogramme. Die 96 lokalen Prüfungen umfassen auch abgewiesene Doppelstarts. Weder die Ausgabe einer Vorlage noch diese lokale Überprüfung startet einen Auftrag.

## Getrennte Paketberichte für 3a9e342

[App 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a9e3426ba2f4af3a03652ac4696834cf18fb9dc) · [Prüfplan de3ff47](https://github.com/mrdevn4ever-sys/learning-game-m/commit/de3ff47057ba20a40df0300e2f5216a49d2d6e74) · [Simulatorprüfung 6f55b17](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f55b171c9f84064076873bd0ccea0be0baaef5d) · [Vergleich und Grenzen](../../../../docs/lehrplan/ipadpruefung-3a9e342.md)

Die Gesamtvorlage nutzt für die Pakete denselben [Ablauf](paketlauf.sh) wie die erfolgreiche Linux-Prüfung. Der gewählte Swift-Befehl und die Version aus Xcode müssen übereinstimmen. In einem neuen Verzeichnis wird einmal gebaut. Zuerst läuft XCTest mit einem Worker. Danach läuft Swift Testing ohne parallele Tests. Die Auswertung verlangt die beiden Ergebnisdateien `gesamt.xml` und `gesamt-swift-testing.xml`. Ein einzelner grüner Bericht reicht nicht aus.

Die Vorlagen für den Einstieg und die Messung verlangen zusätzlich die [Prüfung des Zielgeräts](../betrieb/README.md) mit 6f55b17. Die [Intel-Vorlage](../ipadfolgen/vorlagen/geraet-3a9e342.yml) prüft mit dem früheren Werkzeug de3ff47 den Simulatorstart, neun gezielte Einstiege und einen unsignierten Gerätebuild separat. Dieser Lauf kann die Zuteilung für macos-26 auf ARM64 nicht bestätigen. Die Sperre für die Gesamtprüfung bleibt davon unabhängig.

## Ablauf

1. Die Pakete und der unsignierte Gerätebau müssen erfolgreich sein. Bei einer fehlenden Runnerzuweisung ist keine Ausführung belegt.
2. Die neun Einzelproben laufen nur nach Erfolg des ersten Jobs. Die Kontrolle des Produktbaums, die Vorversion für den Quellenvergleich, die Zeitgrenzen und die Negativfälle für gesperrte Profile bleiben erhalten.
3. Erst bei erfolgreichem Einstieg darf eine der elf Gruppen starten. Ein Fehler in einer bereits begonnenen Gruppe lässt die übrigen Gruppen weiterlaufen. Die bestehende Begrenzung auf drei parallele Gruppen bleibt erhalten.
4. Sobald mindestens eine Gruppe ausgeführt wurde, wertet der Schlussjob bei einem nicht abgebrochenen Lauf die Ergebnisse aller elf Gruppen aus. Er akzeptiert weiterhin nur die 318 vorgeschriebenen Testidentitäten für genau diesen Versuch. Die neun vorherigen Tests ersetzen dabei keinen Treffer. Die Ergebnisliste enthält ausschliesslich die elf Gruppen. Wenn alle elf übersprungen wurden, wird auch der Vergleich übersprungen. Eine fehlgeschlagene Vorprüfung bleibt rot.

## Zeilen der Startprüfung

Die Tonanzeige verschob die geprüften Stellen um 84 Zeilen. Beim späteren Profilstart kamen vier Zeilen hinzu. Die neue Startprüfung rekonstruiert die Tonfassung in einer temporären Datei ohne die vier zusätzlichen Zeilen. Ihre SHA-256-Prüfsumme muss mit der Datei aus 291381d übereinstimmen. Die ursprüngliche Testdatei bleibt unverändert und wird für den Bau verwendet. Sie prüft die aktuelle Datei mit `--profilstart` und dem Versatz 88. Beide Varianten sowie die Startaufrufe und die Helfer müssen vor dem Bau stimmen. Eine korrekte Prüfsumme der Vorlage allein hätte den alten Fehler nicht erkannt.

## Ausfall des Mac-Dienstes

Beim [Start für die Vorversion](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395) hat kein Mac den Paketauftrag übernommen. Die GitHub-Anmerkungen melden einen internen Serverfehler und Kapazitätsengpässe bei macOS auf ARM64. Alle 13 Folgeaufträge entfielen. Die leere Warteschlange nach diesem Abbruch liefert keinen Hinweis auf eine Erholung des Dienstes.

Darum prüft die Konsole [die Zuteilung](macstand.py) vor der Ausgabe. Für `macjobs.json` die vollständigen Joblisten der einschlägigen Läufe im Projekt seit dem Vorfall einschliesslich aller Seiten und Versuche aktuell abrufen. Daraus alle Jobs mit dem Label `macos-26` als eine flache JSON-Liste ohne Änderungen übernehmen. Abbrüche, Fehler und übersprungene Jobs einschliessen. Der Linux-Schlussjob gehört nicht in diese Liste. Nicht bloss den letzten grünen Lauf auswählen. Die Jobdaten bleiben lokal.

Nur ein anderer Lauf dieses Projekts mit einem von GitHub bereitgestellten Mac, der nach dem Vorfall und nach jedem weiteren belegten Zuteilungsabbruch begonnen hat und erfolgreich Schritte durchlief, erfüllt die Bedingung. Keinen zusätzlichen Auftrag als Verfügbarkeitsprobe starten. Ein veralteter Erfolg, das blosse Ende der Wartezeit, ein Linux-Ergebnis oder ein neuer Produktstand reichen nicht aus. Die Kontrolle der bereits vorhandenen Prüfschritte bleibt zusätzlich bestehen.

Diese Prüfung gilt beim Aufruf der Konsole. Sie kann eine unvollständige, manipulierte oder veraltete lokale Datenauswahl nicht zuverlässig erkennen. Die einzelnen Funktionen zum Vergleichen der historischen Vorlagen prüfen die Kapazität nicht. Die Konsole ändert weder die Einstellungen noch die Verfügbarkeit von GitHub. Direkte Workflow-Starts ausserhalb dieses Werkzeugs sind davon nicht betroffen. Eine erneute Zuteilung bleibt auch nach einer positiven Vorprüfung ungewiss.

## Lokal nachprüfen

Python ab 3.10, PyYAML und für die Shellprüfung Bash verwenden. Im Projektverzeichnis ausführen.

```bash
werk=steuerung/werkzeuge/lernreise/sammelprobe
python3 -B -m unittest discover -v -s "$werk"
python3 -B "$werk/ipad.py" --zweige zweige.txt --offen offen.txt --vorlagen bisher --macjobs macjobs.json
```

Die Standardauswahl ist 3a9e342. Für die bisherige Version gilt `--produkt 49b8e9ad7fdf8870b08dda94dd4e370c667cd296`. Die Vorlagen zu 51538bc und e0dc341 sind nur als Archiv erhalten. Die Ausgabe bleibt für beide gesperrt. Für 115e2a7 gilt `--produkt 115e2a784cbeb16f86d7b022676115c851432b4b`. Für a874b24 gilt `--produkt a874b24a480240c66e7642f5851dc43c31ca9e4a`. Für 8d05330 gilt `--produkt 8d0533073fbc12de7238c032be29916b2d481e34`. Für 97e38fa gilt `--produkt 97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad`. Für 291381d gilt `--produkt 291381d32ec0b656323e50484a0f35b21f28cbb9`. Für 63270ea gilt `--produkt 63270eae79bf05c5ea47e69e6b8e82dd882e063b`. Für 958524c gilt `--produkt 958524c65a301ca3d6368dc76a0aa25eae0d0587`. Für b61f8d9 gilt `--produkt b61f8d91ab356ec1375c4070b7b742a3a676863f`. Für bbddd3d gilt `--produkt bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5`. Für 35f1d9d gilt `--produkt 35f1d9d04eacead7839d51073be0e43023eddd5a`. Für f829728 gilt `--produkt f829728fb694be15a6850332557081714458d700`. Für a3af9aa gilt `--produkt a3af9aa77acbf4d4545c7fb4367a96de6b8091ea`. Für b80cd9f gilt `--produkt b80cd9f348cbc4855338133341d3cdae556a2119`. Für 7ad8d38 gilt `--produkt 7ad8d38ae41125924b357dac50f223d1d7aa9a64`. Der ältere Stand ist über `--produkt d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881` verfügbar. Eine Probe des einen Stands kann nicht mit der Testreihe des anderen verbunden werden.

In `zweige.txt` stehen alle vorhandenen und geplanten iPad-Diagnosezweige mit `ci/ipad-`, je einer pro Zeile. Auch frühere Läufe gelöschter Zweige und geplante Einzelprüfungen beim Erstellen der Liste berücksichtigen. In `offen.txt` stehen die Laufnummern der noch offenen iPad-Aufträge. Diese Datei ist nur bei nachweislich leerer Warteschlange leer. Im Ordner `bisher` liegt für jeden gelisteten Zweig dessen Workflowdatei aus dem jeweiligen Commit. Für mehrere Fassungen desselben Zweigs alle Fassungen mit verschiedenen Dateinamen ablegen. Der Ordner darf ausschliesslich YAML-Dateien enthalten. Die Prüfung liest pro Datei den Zielzweig unter `on.push.branches`. Bei fehlender Zuordnung, einem unerwarteten Zweig oder einer unlesbaren Datei bricht sie ab. Die Eingaben werden lokal bereitgestellt. Das Programm kann fehlende oder veraltete Einträge nicht selbst feststellen. Vor einem tatsächlichen Start die GitHub-Daten und bereits vorliegende Ergebnisse für dieselben Quellen erneut vergleichen.

Die Standardausgabe bleibt bei offenen Aufträgen, einer fehlenden Zweigliste, einer abweichenden Eingabevorlage oder einem bekannten Zweignamen der gemeinsamen oder einer der beiden getrennten Prüfungen leer. Bei Erfolg enthält sie die gemeinsame Vorlage für genau einen inhaltsabhängigen Diagnosezweig. Für einen anderen Produktstand die zwei vollständigen Vorlagen und die Quellbindungen neu prüfen. Die gekoppelten SHA-256-Werte beziehen sich auch auf sämtliche eingebetteten Programme.

Der Vergleich berücksichtigt die Ausführungsplattform und die vollständige Schrittfolge mit den festen Referenzen für App und Werkzeuge. Ein bereits vorhandener einzelner Job sperrt die Ausgabe auch bei geändertem Zweig-, Workflow-, Job- und Schrittnamen. Unterschiedliche Befehle, Plattformen und Referenzen erfordern weiterhin eine eigene Beurteilung. Der Vergleich weist keine semantische Gleichheit verschieden formulierter Programme nach. Es gibt keine automatische Verbindung mit GitHub.

## Start und Fehlerauswertung für 49b8e9a

Die [Fehlerspur](../ipadfolgen/startspur.py) gehört zur Gruppenprüfung. HEFTSTART-V1 enthält bei Abbruch, Auslassung oder Fehler höchstens die 36 letzten fest benannten Startschritte. Die Position zählt nach dem Sollinventar der jeweiligen Gruppe, zuerst Speicherfälle und danach Bedienfälle. Eine leere Liste belegt weder einen erfolgreichen Start noch einen Absturz. Manche Testwege erzeugen keine Startmarken.

FEHLERBAUM-V1 enthält bei einem Xcode-Fehlercode die verfügbaren Zähler für das gewählte Gerät und die zugeordneten Positionen. Fehlende, doppelte, unbekannte und übersprungene Einträge werden getrennt ausgewiesen. Der Status im Fehlerbaum ist eine Einzelbeobachtung. Der Job bleibt gesperrt und schreibt keinen Erfolgsbeleg, auch wenn alle enthaltenen Fälle Passed melden. Bei einem Hänger ohne Ergebnisbündel steht nur die letzte beobachtete Startphase zur Verfügung.

## Wiederaufnahme bei 49b8e9a

Der [Test der Startaufrufe](../ipadfolgen/tippweg.py) prüft die gemeinsame Startfunktion und die Reihenfolge von Aufruf, Startbereitschaft und direktem Tippen. Er setzt testweise jede der 54 Stellen einzeln auf eine ungesicherte Suche zurück. Hinzu kommen vier Veränderungen der gemeinsamen Funktion. Beim ersten Öffnen der leeren Lernreise wird die Klassenauswahl geprüft. Nach einem Neustart darf sich auch eine offene Aufgabe melden. Die Rückwege aus Profilwahl und Schreibblatt starten die App nicht erneut.

## Frühe Rückmeldung zur Einzelprobe

Bei der Startprobe steht nach jedem zurückgekehrten xcodebuild-Aufruf eine einzelne Meldung EINSTIEG-SPUR-V1 im Protokoll. Sie enthält die Position, gefilterte Startphasen und gegebenenfalls zuordenbare Stellen der öffentlichen Testquellen. Die Ausgabe erfolgt vor dem Auslesen des Ergebnisbündels. Ein später abgebrochener Lauf behält damit die zuvor geschriebenen Meldungen. Bei einem hängenden Aufruf ohne Rückkehr fehlt die Meldung zu diesem Fall. Die Kanäle werden getrennt gelesen. Die Liste ist keine gemeinsame Zeitachse. Keine dieser Meldungen gilt als bestandener Test.

## Grenzen

Die Reihenfolge ist lokal geprüft. Sie ändert keine bestehenden oder wartenden GitHub-Läufe. Die Vorlagen enthalten weder eine Zusammenführung noch eine TestFlight-Abgabe. Sie beurteilen keine Lernwirkung. Die geschützten Prüfungen auf dem Hauptzweig bleiben eigenständig.
