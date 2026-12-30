# Acht Prüfungen in einer lokalen Vorlage

Bei Chnobel lösten am 29. Dezember 2026 zahlreiche Zwischenstände getrennte Diagnosen aus. Ein häufiger gemeinsamer Befund waren zwei Abweichungen am historischen App-Baum und eine abgewiesene Beschreibung der Änderungen. In [einem dieser Läufe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) stehen alle drei Fehler zusammen. Eine neu gestartete Kopie derselben Prüfung löst dieses Problem nicht. Der historische Abgleich und die Anforderungen für eine Freigabe bleiben bestehen.

## Gegenbeispiele und eigene Antworten · 30. Dezember 2026

[App 254c649](https://github.com/mrdevn4ever-sys/learning-game-m/commit/254c649a70d28f296963037d9c9ab3a5fdc1f282) · [Prüfbericht](../../../../docs/lehrplan/gegenbeispiele-254c649.md)

[Prüfwerkzeuge 6f94472](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f9447277bf5303fd0f0b3e4775b8bf1eeef3f16) · [iPad-Plan](iPad.md)

Die beiden neuen Vorlagen sind an 254c649 gebunden. Die 143 Tests der Sammelvorlagen bestanden lokal. Frühere Paare behalten ihre jeweiligen Prüfsummen. Es wurde kein Diagnosezweig angelegt.

## Eintrag verbessern und weiterfragen · 30. Dezember 2026

[App 062e3bd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0) · [Prüfbericht](../../../../docs/lehrplan/verbessern-062e3bd.md)

[Prüfwerkzeuge 11daf8a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/11daf8ac6bb42b924cfb751e39e12778e14ac165) · [Lokaler iPad-Plan](iPad.md)

Die Prüfung der inaktiven Start- und Gesamtvorlagen umfasst die beiden neuen Dateien für 062e3bd. Alle 143 Werkzeugtests bestanden. Die lokale Zusammenführung überprüft die Bindung an das Produkt und die Prüfprogramme. Es wurde kein Workflow aktiviert.

## Lesefenster und Vorleserückblick · 30. Dezember 2026

[App a24b1c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) · [Prüfbericht](../../../../docs/lehrplan/lesefenster-a24b1c2.md)

[Linux-Sammellauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52814393362/job/163483983088) · [Eingesetzte Vorlage](vorlagen/lernheft-4aef1fa.yml) · [Lokaler iPad-Plan](iPad.md)

Der Sammellauf meldete in 2’523 Swift-Tests genau einen Fehler beim Vergleich leerer Texte. Die korrigierte Prüfung für a24b1c2 ist noch nicht unter Swift gelaufen. Die Vorlage verwendet 4aef1fa. Bei 9d03c7c änderte sich eine UI-Testdefinition. Die Hilfe im Test für a24b1c2 liegt ausserhalb der einzelnen Testmethoden. Beide Inventarsummen stehen im Prüfbericht. Zwei Gegenproben scheiterten wie erwartet. Das alte Inventar hat nur 2’500 Pakettests. Beim Nachtrag stimmt die Zahl aller Fälle, aber die Prüfsumme einer UI-Testmethode weicht ab. Für den Nachtrag wurde kein weiterer Lauf ausgelöst.

## Vor dem nächsten Start

1. Den letzten Lauf für dieselben Quellen, Prüfschritte und Werkzeugstände nachsehen. Bereits laufende oder abgeschlossene Ergebnisse verwenden. Bei einem reproduzierbaren Fehler zuerst Ursache und konkrete Änderung prüfen. Ein neuer Zweigname allein ist keine Änderung am Prüfgegenstand.
2. Gehören Quellprüfung und Lernplan zusammen und sind beide geprüften Vorlagen vollständig vorhanden, lassen sich die Jobs lokal bündeln. Wenn der neue Testbestand bereits lokal vorliegt, kann auch der Bereichsabgleich zum selben Versuch gehören. Den Erhaltungsbericht dazu im Job aus den gebundenen Quellen erzeugen und unabhängig abgleichen. Vor dem abschliessenden Git-Vergleich die temporäre Kopie entfernen. Der Stand ae3a394 lief in diesen zwei Stufen.
3. Vor dem Start auch die noch offenen Mac-Aufträge und den [letzten Zuteilungsabbruch](iPad.md#ausfall-des-mac-dienstes) prüfen. Die Linux-Gruppe führt keine Apple-Tests aus. Für einen unveränderten Prüfumfang keinen weiteren Lauf auf Vorrat einreihen.

## Bekannte Abweichung vor einem weiteren Diagnosezweig erkennen

Bei 84 [fehlgeschlagenen Diagnosen vom 29. Dezember](../../../../docs/lehrplan/startbefund-d8ce758.md) unterschieden sich App und Pakete von der historischen Vorgabe. Die [Zuordnung](../../../../docs/lehrplan/altstand-2026-12-29.json) enthält 84 verschiedene Produktstände. Ein neuer Commit allein löst den Befund deshalb nicht.

Vor einer zusätzlichen Diagnose mit dem ursprünglichen Vergleich den [Erhaltungsbericht](../quellen/erhaltung.py) zum gebundenen Produkt lokal erstellen und die geplante Datei prüfen. Ein Bericht aus einem anderen Commit lässt die Zuordnung offen.

```sh
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/altstand.py "$VORLAGE" "$ERHALTUNG"
```

Sowohl [Einzelprobe](einzelprobe.py) als auch [Sammelprobe](buendeln.py) prüfen diesen Vergleich jetzt vor ihrer Ausgabe. Enthält die Vorlage einen direkten Aufruf, beim jeweiligen Befehl `--erhaltung "$ERHALTUNG"` mitgeben. Fehlt der Bericht oder passt er nicht, gibt es weder eine positive Kennung noch einen gebündelten Ablauf. Diese lokale Kontrolle ändert die Pflichtprüfungen auf GitHub nicht.

Der Leser prüft direkte Aufrufe mit der Zeichenfolge `phase0-ci` in den Shellschritten der bekannten Vorlagen. Er prüft die gebundene Checkout-Quelle und alle sechs Baumkennungen. Bei einer Abweichung oder mehrdeutigen Zuordnung endet er mit Fehler und leerer Standardausgabe. Die Ursache vor einem weiteren Diagnosezweig klären. Bei unbekannten Programmen, Variablen, indirekten Aufrufen oder mehreren Quellen den Ablauf zusätzlich lesen. Das Ergebnis bestätigt weder das Änderungsverzeichnis noch den Ursprung des Berichts. Die unveränderten Pflichtprüfungen bleiben für die Integration erforderlich.

## Offene Linux-Prüfungen vor beiden Aufrufen abgleichen

Am 29. Dezember 2026 begannen 323 Prüfungen auf Lernheft- und Lernplanzweigen. Bei 224 lag der Start eines früheren Auftrags vor dem neuen Start und dessen letzte Aktualisierung danach. Der Vergleich verwendet Schweizer Kalendertage und die GitHub-Felder `created_at` und `updated_at`. Er erfasst zeitliche Überschneidungen. Über die gleichzeitig belegten Rechner und die Zahl der E-Mails sagt er nichts aus.

Die beiden Befehle für Einzelprobe und Sammelprobe erwarten über `--laufstand` einen gemeinsamen Ordner. Unmittelbar vor der Entscheidung die fünf offenen Zustände und danach die jüngsten 100 Läufe ohne Statusfilter lesen. Beispiel mit GitHub CLI und Leserechten im Projekt. Die Antworten bleiben ausserhalb der Arbeitskopie.

```bash
set -euo pipefail
laufstand="$(mktemp -d)"
projekt=mrdevn4ever-sys/learning-game-m
for status in queued in_progress waiting requested pending; do
  gh api "repos/$projekt/actions/runs?per_page=100&status=$status" > "$laufstand/$status.json"
done
gh api "repos/$projekt/actions/runs?per_page=100" > "$laufstand/aktuell.json"
```

Beide Befehle berücksichtigen auch abgeschlossene Zweignamen der jüngsten 100 Läufe. Das verhindert die erneute Ausgabe bei einem inzwischen gelöschten Zweig. Für ältere Läufe und umbenannte Aufträge bleiben die Zweigliste und der Vergleich der Vorlagen erforderlich. Direkte Pushes sind davon unabhängig. [Gegenprobe mit zwei abgeschlossenen Läufen](../../../../docs/lehrplan/tagesblick-a4a05c4.md)

Ein offener Zweig mit `ci/lernheft-` oder `ci/lernplan-` unterbindet eine zweite Ausgabe, auch mit neuem Namen oder Commit. Zuerst die betroffenen Ergebnisse auswerten und die Änderungen gemeinsam prüfen. Eine laufende iPad-Prüfung allein belegt keinen Linux-Auftrag. Die [getrennte iPad-Sperre](iPad.md) bleibt bestehen. Ein abgeschlossener Lauf mit Fehler erfordert weiterhin eine Ursachenprüfung.

Bei fehlenden Dateien, widersprüchlichen Zuständen oder unvollständigen Statuslisten bleibt die Ausgabe leer. Bei mehr als 100 Treffern pro Status alle Seiten desselben Zustands zusammenführen, die Gesamtzahl dabei nur einmal übernehmen. Verschiebt sich ein Auftrag zwischen zwei Abfragen, alle Antworten neu lesen. Die jüngste ungefilterte Seite dient als Gegenprobe. Die Prüfung kann Alter und Herkunft lokaler Dateien, Starts nach der Abfrage und direkte Aufrufe ausserhalb der beiden Programme nicht absichern.

## Sprachlektionen vor dem Swift-Lauf prüfen

Mit [lesestimmen.py](lesestimmen.py) lassen sich die 48 aktiven Sprachlektionen in einer lokalen Produktkopie prüfen. Bei einem vorhandenen Git-Stand liest der folgende Befehl Dateien und Testvorgaben direkt aus dem angegebenen Commit. Er benötigt die lokalen Git-Objekte. Ohne `--stand` wird die Arbeitskopie geprüft. Nur in diesem Modus lässt sich über `--test` eine abweichende Testdatei als Gegenprobe angeben.

```sh
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/lesestimmen.py "$PROJEKT" --stand "$STAND"
```

Die Reihenfolge der acht Felder, die deutschen Ausnahmen, die Fremdzitate pro Feld und die drei ausgewählten Sprachproben werden vorab verglichen. Die 16 kurzen Prüfsummen erfassen die Reihenfolge und die Zuordnung zu den Lektionen. Wenn sich ein Zitat bewusst ändert, zuerst die Sprachauswahl, die aktuelle Zuordnung und den Wortlaut prüfen. Ein geändertes Textformat erfordert einen neuen Abgleich mit der Swift-Logik. Die Kontrolle führt keine Sprachwiedergabe aus.

## Einen einzelnen Paketlauf vergleichen

Für die Vorlage mit genau einem Job `inventar` die vorhandenen und geplanten Zweige in einer Textdatei sammeln. Jede zum Vergleich benötigte frühere Vorlage mit `--vorher` übergeben. Mindestens eine Datei ist erforderlich. Die Prüfsumme muss aus der vorab geprüften Fassung stammen.

```sh
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/einzelprobe.py "$VORLAGE" \
    --geprueft "$SUMME" --laufstand "$laufstand" --zweige "$LISTE" --vorher "$VORHER" --sprachquelle "$PROJEKT"
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/bestand.py "$VORLAGE" "$INVENTAR" "$STAND" \
    --einzel-summe "$SUMME"
```

Der Zusatz `--sprachquelle` bindet die lokale Sprachprüfung an den Produktstand der Vorlage. Bei einer Abweichung gibt die Einzelprobe keine Kennung aus. Historische Vorlagen bleiben ohne diesen Zusatz einzeln vergleichbar. Der zweite Aufruf vergleicht die drei Zahlen und die direkte UI-Registrierung mit dem Inventar für den gewählten App-Stand. Die Eingabedatei entsteht wie im folgenden Abschnitt. Er prüft auch die Vorlagensumme, den Paketbefehl und die feste Prüfsumme des vollständigen Inventars direkt nach der Messung. Die [Vorlage für ec94a0d](vorlagen/lernheft-ec94a0d.yml) mit dem ergänzten Skizzentest ist inaktiv. Der [Befund](../../../../docs/lehrplan/wechselhilfe-ec94a0d.md) trennt ihre lokalen Vergleiche von den schon ausgeführten Prüfungen. Die [Einzelvorlage für e0ba6d6](vorlagen/lernheft-e0ba6d6.yml) enthält diese Prüfung. Die Datei unter diesem Pfad ist inaktiv. [Der separate Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52788787469) hat diese Fassung bereits ausgeführt. Für denselben Auftrag den vorhandenen Befund verwenden. Nur die Einzelvorlage liefert `EINZELBESTAND-V1`. Für `TESTBESTAND-V1` bleiben alle acht Aufträge und der Vergleich der gebundenen Inventarprüfsumme erforderlich.

Das Programm liest nur lokale Dateien. Es kontrolliert den Paketaufruf und vergleicht Umgebung, Quelle, Runner und Schritte. Die Beschriftung des Schritts und äusserer Leerraum des Befehls zählen beim Vergleich nicht. Geschachtelte Argumente wie `with.name` bleiben erhalten. Bei einem Treffer bleibt die Standardausgabe leer. Für eine tatsächlich geänderte Vorlage erscheint die Produktkennung.

Auch nach einer übergebenen Acht-Job-Vorlage erkennt die Einzelprüfung das identische Inventar. Die drei zusätzlichen Variablen `PRODUKT`, `WERKZEUG` und `WERKZEUGE` dürfen dafür nur die übliche Ergänzung des Gesamtplans sein. Bei einem direkten Zugriff des Jobs auf diese Namen, anderen Varianten oder abweichenden Schritten muss der Unterschied geprüft werden. Eine Matrix ist in den vorbereiteten Linux-Vorlagen ausgeschlossen. So wird aus einem Einzelauftrag keine unbemerkte Serie. Diese Schutzmassnahmen ergänzen den historischen Vergleich. Aus den Laufdaten vom 29. Dezember folgt keine Matrix als Ursache.

Fehlende Vorlagen und gleichzeitige Starts kann diese Prüfung nicht entdecken. Sie ist keine serverseitige Sperre.

## Testbestand vor dem Start vergleichen

Für den [ersten Versuch](vorlagen/lernheft-daf099c.yml) ist die Summe `5dfb23748ce9eb1a15c4e30932fb15669d5b27accb9d67e5d8bca5fa8f37c07e`. Die zwei roten Tests und die getrennte Nachprüfung sind im [Bericht](../../../../docs/lehrplan/schreibpause-14f3fe0.md) dokumentiert. Für [14f3fe0](vorlagen/lernheft-14f3fe0.yml) ist die Vorlagensumme `878290b791161c5b78f5d305d6b0f00580af81b4cffb910ca77db74536f47275`. Die [gemeinsame Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52807841318) umfasst die Lerntexte und den Stand mit 2’500 Pakettests. Alle 2’500 Swift-Pakettests bestanden auf Linux. Die Vorlage ist für die Nachprüfung abgelegt. Keinen neuen Zweig für dieselbe Prüfung erzeugen.

Für [a4a05c4](vorlagen/lernheft-a4a05c4.yml) ist die Vorlagensumme `59f296a8ce81fcb4b7259723b37f57407d11d7116f8c56a49091d350c3cad2d6`. Zehn Pakettests kamen hinzu. Zwei UI-Tests wurden erweitert.

Für [6a7a9b2](vorlagen/lernheft-6a7a9b2.yml) ist die Vorlagensumme `88945b2e16e9bc72bdf4981684ffec145283caebbe3039dcbeee4fcebc32a034`. Beim [Inhaltsvergleich](../../../../docs/lehrplan/hoerauftraege-6a7a9b2.md) änderten sich zwei Methoden ohne Änderung der Gesamtzahl. Die frühere Prüfsumme passt daher nicht mehr.

Der [lokale Abgleich](bestand.py) liest den gebündelten Ablauf und das mit der Projektfunktion `phase0_snapshot.inventory()` für dieselben Quellen ermittelte Testinventar. Er prüft beide Zahlenvorgaben, Dateizugehörigkeit und Kennungen der drei Gruppen sowie die Prüfsumme im Bereichsabgleich. In den Aufträgen `inventar` und `antwortfolgen` muss ausserdem je ein direkter Aufruf von `test_registered_ui.py` mit der aktuellen Anzahl der UI-Fälle stehen. Jeder Aufruf enthält eine eigene Zahl. Der Vergleich erkennt eine veraltete Angabe bereits vor dem Start. Auch eine Änderung an einer einzelnen Definition bei unveränderter Anzahl muss zum neuen Inventar passen.

Im sauberen Produkt-Checkout mit den bereits installierten Abhängigkeiten aus `produkt/werkzeuge/ci/phase0-requirements.txt` ausführen. Die Vorlage und das Arbeitsverzeichnis für die Messung liegen ausserhalb des Checkouts. Das lesende Hilfsprogramm kann aus einer getrennten Werkzeugkopie stammen.

```bash
set -euo pipefail
test "$(git rev-parse HEAD)" = "$PRODUKT"
test -z "$(git status --porcelain)"
python -B -c 'import json; from produkt.werkzeuge.ci.phase0_snapshot import inventory; print(json.dumps(inventory(),sort_keys=True))' > "$ARBEIT/inventar.json"
python -B "$WERKZEUGE/steuerung/werkzeuge/lernreise/sammelprobe/bestand.py" "$ARBEIT/gesamt.yml" "$ARBEIT/inventar.json" "$PRODUKT"
```

Jede Abweichung beendet den Abgleich vor der Ausgabe von TESTBESTAND-V1. Ein Treffer belegt nur die Übereinstimmung der Angaben. Die Ausführung gegen Git, die Prüfung der Swift-Grammatik, der historische Vergleich und die vollständigen Tests bleiben erforderlich. Das Programm startet keinen Auftrag.

## Unlesbare Testnamen vor dem Start erkennen

Der Bestandsvergleich prüft jeden Teil einer Kennung gegen das Format des Ergebnislesers. Modul, Gruppen und Methoden beginnen mit einem lateinischen Buchstaben ohne Akzent oder einem Unterstrich. Danach sind zusätzlich die Ziffern 0 bis 9 zulässig. Gruppennamen können verschachtelt sein. Für Lerninhalte und Anzeigetexte gilt diese Einschränkung nicht.

Die [Vorlage zu ff83c02](vorlagen/lernheft-ff83c02.yml) ist an `f7765739dfef41f0152afc8c8f065af858a7a8285a2b1bd203f4e7a697ba15a5` gebunden. Sie enthält den [korrigierten Testbestand](../../../../docs/lehrplan/fragetipp-ff83c02.md). Bei einer Abweichung den Namen in der betroffenen Testquelle korrigieren, das Inventar neu ermitteln und den Abgleich wiederholen.

## Historische Reisehefttests vor dem ersten Linux-Lauf prüfen

Bei Änderungen an den Reisehefttests zuerst die [neun historischen Methoden](Heftstand.md) lokal vergleichen. Eine Abweichung des geschützten Bestands stoppte [diesen Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52729838270). Für Pläne mit `--profilstart` ruft `buendeln.py --app` den Vergleich zusätzlich nach der Prüfung der Aufgabenansicht auf. Bei einer Abweichung wird keine Vorlage ausgegeben.

## Anzahl der Ansichten vorab prüfen

Am 30. Dezember erwarteten vier frühere Vorlagen [927](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52657052603), [933](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676564708), [934](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689428597) und [935](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52695556630) Ansichten. Die jeweiligen Quellstände enthielten jeweils eine weitere.

Für die Vorprüfung einer neuen Gruppe mit der Aufgabenansicht den unten gezeigten Aufruf um `--app pfad/zur/produktkopie` ergänzen. Dort muss `produkt/App/Chnobel` des in der Vorlage angegebenen Produktstands liegen. Das Programm aus dem zugehörigen Werkzeugstand verwenden. Die Zuordnung der lokalen Kopien zu den beiden Commits vorab prüfen. Das Programm prüft diese Zuordnung nicht selbst.

Die Option prüft den Aufruf und die zugehörige Vergleichszeile im selben Arbeitsschritt. Sie startet die lokale [Prüfung der Aufgabenansicht](../aufgabenansicht.py). Wenn die Anzahl der Dateien, die Anzahl der Ansichten oder die Fehlerzeile der Gegenprobe abweicht, wird keine Vorlage ausgegeben. Die Ursache im Quellvergleich untersuchen. Die erwarteten Werte werden nie automatisch geändert. Ältere Aufrufe ohne diese Option bündeln die Vorlagen wie bisher.

## Paketprüfung unter Linux

Beim [ersten Lauf für 49b8e9a](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52747353438/job/163255329033) scheiterte eine von 2’402 Prüfungen. Sie meldete beim Öffnen des Lernhefts einen geänderten Stand. Sie dauerte 185,563 Sekunden, die Freigabe gilt 60 Sekunden. Aus der Meldung geht nicht hervor, ob die Frist bei diesem Zugriff bereits abgelaufen war.

[SwiftPM 6.2.1](https://github.com/swiftlang/swift-package-manager/blob/swift-6.2.1-RELEASE/Sources/Commands/SwiftTestCommand.swift) verwendet `--num-workers` für den XCTest-Runner. Swift Testing hat eine eigene Einstellung. Das [Skript](paketlauf.sh) baut die Tests einmal. Danach erzeugt der XCTest-Runner mit einem Worker den ersten Bericht. Swift Testing läuft mit `--no-parallel` auf demselben Bau. Die benannten Testfälle laufen nacheinander. Parallelität innerhalb einzelner Tests bleibt erhalten. Beide Berichte müssen vorliegen und zu den erwarteten Definitionen passen. Ein fehlgeschlagener Schritt beendet das Skript.

1. Für eine neue Vorlage den Schritt «Echte Swift-Pakete und beide XML-Berichte» aus der [getrennten Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/29c9595281a205d655e37c3602f03d4787a9c7d7/.github/workflows/geraeteprobe.yml) als Ausgangspunkt nehmen. Die Messmarken entsprechend den geprüften Tests ergänzen. Die Zeilen zwischen den beiden PAKETLAUF-Begrenzungen müssen nach der YAML-Auswertung exakt dem Inhalt von `paketlauf.sh` entsprechen.
2. Den Quellstand, die Pfade, das Containerabbild und die zwei Berichte prüfen. Die [Gegenprobe zur Freigabe](Buchzeit.swift) gehört zur separaten Startaufgabe. Sie arbeitet in einem temporären Ordner und prüft Ablauf und Wechsel der gespeicherten Revision getrennt.
3. Erst die lokal geprüften Dateien mit ihren Prüfsummen an `buendeln.py` übergeben. Die Funktion `paketlauf` vergleicht die Aufrufe und den XML-Abgleich im neuen Inventarjob. Bei einer Abweichung bleibt die Ausgabe leer. Als `--vorher` eingereichte ältere Abläufe bleiben für den Vergleich mit bereits gestarteten Jobs lesbar.

Lokal bestanden 83 Werkzeugtests. Die neue Vorlage enthielt acht Jobs und 54 mit `bash -n` geprüfte Shellblöcke. Zehn gezielte Änderungen, die alte Paketprüfung und drei Abgleiche mit bereits vorhandenen Abläufen führten jeweils zum Abbruch ohne Ausgabe. Dabei wurde der achtteilige Ablauf nicht erneut gestartet. Direkte Starts auf GitHub durchlaufen diese lokale Kontrolle nicht.

## Historischer Vergleich

Die folgende frühere Eingabe für ae3a394 ist jetzt eine Gegenprobe. Sie muss wegen der gemeinsamen Testausführung abgewiesen werden. Bei neuen Vorlagen die tatsächlich überprüften Dateiinhalte und deren aktuelle Prüfsummen einsetzen.

Python 3.10 oder neuer und PyYAML werden lokal benötigt. Die beiden Eingaben sind die unveränderten Dateien aus den Läufen [Lernkern](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e5797179769d9853bd450ca6f21a2700722d0b92/.github/workflows/geraeteprobe.yml) und [Lernplan](https://github.com/mrdevn4ever-sys/learning-game-m/blob/ec56a8448c4805f0642b732859608e23e0a7bb41/.github/workflows/geraeteprobe.yml). Die Namen in der Arbeitskopie sind `kern.yml` und `plan.yml`. In `zweige.txt` steht pro Zeile ein vorhandener oder schon geplanter Zweig einschliesslich `ci/`. Die Liste muss von der aufrufenden Stelle aktualisiert werden.

```bash
python3 -B -m unittest discover -s steuerung/werkzeuge/lernreise/sammelprobe
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/buendeln.py kern.yml plan.yml \
  --geprueft 7bcc70e0e308fecef0335fad13a0eea11bcd04f2e607a26b9024908d48a3b8f9 \
             f997c57791ed72ae133d846188e238ef68be087e6ef328bc9ec898d84c6b8d4c \
  --laufstand "$laufstand" --zweige zweige.txt
```

Die Prüfsummen beziehen sich auf die gesichteten Dateien einschliesslich der Shellprogramme. Bei anderen Vorlagen die Programme und alle Quellbindungen erneut prüfen. Eine Prüfsumme allein belegt keine Vertrauenswürdigkeit. Das Werkzeug liest nur lokale Dateien und schreibt die gemeinsame Vorlage auf die Standardausgabe. Es startet keine Workflows und ändert keine Einstellungen. Es ist kein Ersatz für eine unabhängige Prüfung, eine Sperre gegen gleichzeitige Starts oder eine Abfrage bei GitHub.

Die beiden Jobs namens `teilprobe` bleiben vollständig erhalten. Der Job aus der zweiten Vorlage erhält den Schlüssel `teilprobe_werkstatt`. Die lokalen Werkzeugstände der Jobs haben Vorrang. Der erzeugte Zweigname hängt von der gemeinsamen Vorlage ab. Wenn der Gesamtzweig oder bereits einer der beiden Einzelzweige in der Liste steht, bleibt die Ausgabe leer. Die Liste muss deshalb sowohl die Zweige mit `ci/lernheft-` als auch jene mit `ci/lernplan-` enthalten. Kurze Namen und vollständige Namen mit `refs/heads/` gelten als derselbe Zweig. Für die noch fehlende Gruppe den zugehörigen Einzelablauf prüfen. Bei einer umbenannten Einzelvorlage zusätzlich die früheren Quellstände, Jobs und Werkzeuge vergleichen. Für umbenannte Zweige dient zusätzlich die Option `--vorher datei.yml`. Für jede bereits gestartete Vorlage einmal angeben. Gleicher Stand, gleiche Umgebung, gleicher Runner und dieselben Schritte eines einzelnen Jobs stoppen die Ausgabe auch dann, wenn der Titel, der Zweigname, die Jobkennung oder die Beschriftung eines Schritts anders ist. Ohne übergebene Datei beschränkt sich der Vergleich auf die Namen aus der Liste. Geänderte Programme und unbekannte frühere Vorlagen müssen separat beurteilt werden. Auch das blosse Umbenennen der Eingabezweige führt zum selben Namen.

## Lokaler Befund für ae3a394

Sechs Tests mit künstlichen Eingaben bestanden. Die Zusammenführung der zwei tatsächlichen Vorlagen enthielt acht Jobs. Alle 54 Shellblöcke bestanden die Syntaxprüfung mit `bash -n`. Bei einem zweiten Aufruf mit eingetragenem Zweig blieb die Ausgabe leer. Die Zusammenführung wurde ausschliesslich lokal geprüft. Es gibt keinen zusätzlichen GitHub-Lauf dafür.

## iPad

Für 3a9e342, 49b8e9a, 115e2a7, a874b24, 8d05330, 97e38fa, 291381d, 63270ea, 958524c, b61f8d9, bbddd3d, 35f1d9d, f829728, a3af9aa, b80cd9f, 7ad8d38 und d8ce758 lässt sich der [Einstieg mit der vollständigen iPad-Prüfung](iPad.md) in einem einzigen Diagnoseablauf verbinden. Die Vorprüfung hält bei bereits offenen Aufträgen an. Für 51538bc und e0dc341 ist die Ausgabe wegen eines veralteten Zeilenvergleichs gesperrt.

### Schutz vor umbenannten iPad-Prüfungen

Die [iPad-Prüfung](iPad.md) verlangt zu den Zweignamen die vollständigen Workflowdateien. Ein passender Job in einer anderen Datei sperrt die Ausgabe auch bei abweichender Beschriftung. Für einen abgebrochenen Auftrag zeigt die [Auswertung](Laufstand.md) separat, ob ausser dem Schlussvergleich überhaupt eine Prüfung starten konnte. Die Auswertung ändert die ursprünglichen Ergebnisse nicht.
