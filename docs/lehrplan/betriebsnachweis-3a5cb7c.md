# Wiederherstellung und Freigabesperren für 3a5cb7c

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-3a5cb7c.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717977) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717480) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-3a5cb7c.json) ändert keines dieser Ergebnisse.

## Rückgabe der Heftaufgabe

Der [Mac-Lauf zu 107eff2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52496577304/job/162410403637) bestand die 1’881 Pakettests. Beim unsignierten Gerätebuild und beim Simulatorbuild brach Xcode mit derselben Meldung an Zeile 99 der [damaligen Heftansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/107eff290d095195b64821282c5d7fe9ddb74286/produkt/App/Chnobel/Views/NotebookView.swift) ab. Die Eigenschaft für die Aufgabe legt zuerst die Breitenwahl und das Layout fest. Sie hatte keine ausdrückliche Rückgabe für den anschliessend erstellten Stapel. Die zugehörige Warnung meldete das ungenutzte Ergebnis am Ende der Ansicht.

Im [aktuellen Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) gibt die Eigenschaft diese Ansicht zurück. Die [zusätzliche statische Probe](../../steuerung/werkzeuge/lernreise/aufgabenansicht.py) durchlief 70 Quelldateien mit 898 Zeilen der geprüften Deklarationsform. Bei Wegnahme genau dieser Rückgabe erhielt sie den früheren Dateiinhalt mit derselben SHA-256-Prüfsumme und dem Treffer in Zeile 99. Die Suche erkennt ein bestimmtes Muster und kann weitere Fehler übersehen. Der [Apple-Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) für die geänderte Datei ist noch offen. Eine Kompilierung oder die Ausführung auf dem iPad ist damit nicht belegt.

## Was der abgebrochene iPad-Lauf zeigt

Der [frühere iPad-Lauf für 6afaa79](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52198705652/job/161415243235) endete nach 305 Minuten im Testschritt. Das Protokoll zeigt 44 bestandene native Tests. Von 127 vorgesehenen Oberflächenfällen wurden 80 begonnen. Davon bestanden 65, 14 meldeten Fehler, einer blieb offen und 47 kamen nicht zum Start. Die Ergebnisdatei war unvollständig. Der [Vergleich der Testkennungen](ipad-vergleich-6afaa79.md) ordnet die offenen Stellen dem aktuellen Plan zu. Diese Zuordnung ist kein Ausführungsergebnis für 3a5cb7c.

## Kontrollfragen und Lernkompass

Im [ersten Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52586160810/job/162715502153) zu [8dc4261](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8dc42617f562a581a672eafc0a20af03e91deb62) bestanden 2’042 Tests. Anschliessend wurde der zweite Antwortvorschlag für die sichtbare und gesprochene Rückmeldung ergänzt. Weitere Änderungen betreffen die Zusatzfrage nach einer älteren Angabe und die Einschätzung nach einem ausgelassenen Versuch. Im [neuen Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) bestanden 2’043 Tests in 195 Gruppen.

Der [Heftvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) meldet KONTROLLHILFEN-V1 6 181 362 362 905. Er vergleicht pro Nummer die Aufgabe samt beiden Optionen, den Tipp, den Lösungsweg, die Auflösung mit Begründung und die beiden Registerverweise. Für jede Nummer wurde in jedem der fünf Teile eine separate Kopie verändert. Die Prüfung wies alle 905 Kopien zurück. Der Vergleich deckt Abschreib- und Zuordnungsfehler ab. Eine fehlerhafte fachliche Vorgabe kann in App und Heft übereinstimmen.

Die [Paketprobe zu den Stationen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/Packages/Tests/TaskEngineTests/EigenwegTests.swift) läuft über alle 2’562 kantonalen Zuordnungen, darunter gemeinsame Aufgaben. Sie prüft die unpassende Wahl nach Platztausch und eine eigene Angabe zur zweiten Aufgabe. Die Sprachprobe vergleicht zusätzlich die vorgesehenen Texte und Sprachen für die vorgegebenen Antworten. Die Ausführung von VoiceOver und der Hörvergleich am Gerät bleiben offen.

Die [beiden Diagnoseaufträge](heftmessung-3a5cb7c.json) verwenden denselben Produktstand. Die früheren Messungen und Unterbrüche gelten für die früheren Stände. Die [Originalprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) meldete erneut die drei Abweichungen zur historischen Quellbindung.

## Heftstart, Vorlesen und Messungen

Das [Paketprotokoll](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) enthält 2’043 erfolgreiche Tests in 195 Gruppen. Die fünf zusätzlichen Prüfungen des Heftlesers sind im [Ablauf](heftstart-3a5cb7c.md) beschrieben. Die [Inhaltsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) und die [Auswertung der Betriebsproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588302309/job/162722857569) bestanden. Eine [Übersicht](heftmessung-3a5cb7c.json) ordnet den Messungen ihre Läufe zu.

Im [ersten Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52579184786/job/162691296024) liess sich die simulierte Sprachprobe wegen der doppelten Deklaration von «neu» nicht übersetzen. Nach der Umbenennung bestanden [mit und ohne Optimierung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) die drei simulierten Stimmensituationen. In beiden Durchgängen erschien REISESTIMMEN-V1 3 3 9. Im selben Auftrag meldete die historische Integration bei 554 Tests weiterhin drei Fehler. Zwei Prüfungen erwarten den damaligen App-Baum, eine dritte die damalige Änderungsliste.

Ein [früherer Bereichsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52580512919/job/162695940038) brach wegen einer veralteten Baumkennung ab. Der [korrigierte Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52580859097/job/162697108675) gehörte zum damaligen Stand. Der [aktuelle Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588699091/job/162724227174) bestätigt für [dieses Produkt](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) alle 63 Gegenproben. Die geschützte Originalprüfung bleibt unverändert.

Die [Auswertung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588302309/job/162722857569) bestand 76 Gegenproben zur Messung und 100 zur Zuordnung. Dazu kommen fünf aufgeteilte Starts, 14 ungültige Startfolgen, sieben fehlerhafte Wechselmeldungen, 20 eingespielte Fehler mit erwartetem Grund und ein fehlender Stimmwert. Diese Versuche verwenden künstliche Antworten. Für den [Simulatorlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589571726) bleiben die [vorab gesetzten Grenzen](betriebsmessung.md) bestehen. Aus dem Auftrag allein lassen sich keine Messwerte ableiten.

Die [zehn Apple-Gruppen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) haben einen eigenen Auftrag mit demselben Produkt und denselben Prüfwerkzeugen. Die Zuordnung der früheren fünf UI-Fehler ist getrennt von ihrem Ergebnis am jetzigen Stand zu lesen. Ein Simulatorlauf erstellt kein TestFlight-Archiv.

## Bildvergleich und Hausblatt

Der [erste Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52572569741/job/162668220162) auf [3f92167](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3f921671ce89f18cef644d28c61992b72bf9e052) bestätigte 2’026 Tests. Danach kamen der Fokus an der geladenen Zeile, der an die Skizze angepasste Rahmen sowie sechs Papieraufgaben und vier weitere Tests hinzu. Der neue [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) bestätigte 2’043 Prüfungen in 195 Gruppen.

Der [Heftvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) enthält FENSTERBILDER-V1 6 24 96 16 und FACHPROBE-V1 35 3 75 5. [Das Prüfprogramm](../../steuerung/werkzeuge/lernreise/fensterbilder.py) berechnet die Kanten aller Beispiele erneut. Es prüft auch die vier Möglichkeiten bei den zwei diagonal gesetzten Feldern sowie jede einzelne Helligkeitsänderung im Schachbrett. Alle 96 absichtlichen Änderungen an Kopien der sechs Raster wurden erkannt. Die [Zuordnung](ipad-fachvergleich-3a5cb7c.json) der früheren 75 UI-Fälle erfasst die fünf Fehler. Die beiden Bildfälle und die drei Fälle bei Skizze, Textaufgabe und Bildwirkung bleiben am neuen Stand zu prüfen.

Für [d21694b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d21694b43dc2416e5252d224eec330d49b4504c4) meldet [Xcode 26.3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502546318/job/162432836005) 1’900 bestandene Pakettests und danach einen Compilerfehler in NotebookView.swift, Zeile 99. Die explizite Rückgabe ist im heutigen Stand enthalten. Die unten beschriebene Gegenprobe prüft weiterhin das frühere Fehlermuster. Der [Apple-Lauf für 4090ceb](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52570271877) wurde ohne gestarteten Job abgebrochen. Keiner dieser beiden Läufe weist einen erfolgreichen Build für den aktuellen Stand nach.

## Satzverständnis und frühere Gerätefehler

Im [ersten Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52567618164/job/162650968485) zu [9aef5d5](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9aef5d5f18474e04086dd2db0aa2cee15b4eb619) meldete der neue Speichertest einen Fehler. Das Testprofil «dachs» war unzulässig. Der [korrigierte Test](../../produkt/Packages/Tests/TaskEngineTests/BildheftTests.swift) verlangt nun ausdrücklich die Ablehnung dieses Profils und wiederholt die Speicherschritte mit «hase». Die Liste der zulässigen Profile blieb unverändert. Auf dem [aktuellen Stand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) bestanden im [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) 2’043 Tests in 195 Gruppen.

Die [Satzrunden](bildweg.md) durchliefen beide Irrwege pro Angebot in den 192 Kombinationen aus Profil, Gruppe und Sprache. Der [Heftvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) erfasste alle 288 Sätze in den acht Gruppen und erkannte 1’056 einzeln veränderte Felder in Kopien. Die Prüfung belegt die Zuordnung und den Wortlaut. Die unabhängige sprachliche und didaktische Beurteilung steht aus.

Die [früheren iPad-Läufe](ipad-bildproben-ff556d5.md) enthalten fünf Fehler in 75 verschiedenen UI-Fällen, vier Überschreitungen bei fünf Starts, einen fehlenden Arbeitsspeicherwert und Laufzeitwarnungen. Die Prüfung auf dem heutigen Stand ist offen.

## Reiseaufgaben und Rückwege

Auf dem [ersten Stand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d4fe983fbd000d1a8c1994643f9ba47fd233d560) bestanden im [ersten Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52560872284/job/162627456722) 2’008 Tests. Anschliessend wurden Hinweise ohne verräterische Zeitangabe formuliert, Antwortplätze ausbalanciert und die Rückkehr nach einem Vergleich oder einer getippten Folgefrage ergänzt. Auf dem [aktuellen Stand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) bestanden im [erneuten Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) 2’043 Tests in 195 Gruppen.

Der [Abgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) vergleicht die [36 Aufgaben](reiseaufgaben.md) mit den Halten und gesonderten Lösungen. Die 72 Hinweise zu abweichenden Wahlen und die 216 anschliessenden Zweitwahlen decken beide Irrwege je Aufgabe ab. Die Swift-Tests führen die Aktionen aus. Im Heftvergleich fielen alle 324 einzeln veränderten Felder in Kopien auf. Die fachliche und sprachliche Prüfung durch unabhängige Personen steht aus.

Die [Gegenüberstellung von fünf Auszügen](ipad-vergleich-c70145f.md) ordnet die 13 offenen Fälle des ersten Protokolls der heutigen Verteilung zu. Die Fälle zum Mondvergleich und zur kurzen Deutschaufgabe scheiterten in allen fünf Auszügen. Am heutigen Stand sind Sichtbarkeit, Vorlesen und Rückkehr am Gerät offen.

## Fächer hören

Die [Hörwahl](hoerwahl.md) verknüpft Kurznamen über die Kennung der aktiven Lektion mit den Heftnummern. Die [acht zusätzlichen Paketprüfungen](../../produkt/Packages/Tests/TaskEngineTests/LernmaterialTests.swift) laufen mit allen bisherigen Prüfungen. Sie vergleichen die Öffnungsziele mit dem aktiven Katalog, prüfen den Profilwechsel zwischen Luzern und Bern über getrennte Instanzen, Anfang und Ende beider Listen sowie die Trennung von Ansage und Heftfrage.

Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52552145693/job/162596988516) bestanden die Pakettests. Eine zusätzliche KI-Gegenlesung der ersten Fragen ergab dennoch neun Änderungen an Hörnamen. «Befehle zählen» etwa vermeidet die Vorwegnahme eines überzähligen Schritts. Für acht anfällige Zuordnungen prüfen die [erneuten Tests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) den genauen Wortlaut. Dies ist keine unabhängige pädagogische Prüfung.

Der [erste Dokumentvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52552895369/job/162599630915) erkannte einen Absatz zum Medienlabor, den das Werkzeug für die Fachübersicht noch nicht erzeugte. Der Generator erzeugt nun auch die beiden Verweise zu Medien und Hörwahl. Die vollständige Vergleichsprüfung bleibt aktiv.

~~~bash
python3 -I -B steuerung/werkzeuge/lernreise/hoerwahl.py .
~~~

Ergebnis · HOERWAHL-V1 390 120 378 378 1560. Der [Abgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) prüft die Heftfrage, das Profil, die Fachposition und das Linkziel. Er erkennt 1’560 Änderungen an Kopien der Verzeichniszeilen. Der erweiterte Oberflächenfall mit der direkten Fragehilfe prüft auch beide Einstiege, das Blättern und das Öffnen der Lernseite. Er ist für den Apple-Lauf registriert. Hörbarkeit, Fokus, Abbruch und Nutzung im Unterricht bleiben im [Geräteplan](geraetecheck.md) offen.

## Medienlabor und Wiederaufnahme

Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) umfassen acht neue Prüfungen im [Labortest](../../produkt/Packages/Tests/TaskEngineTests/MedienlaborTests.swift). Unter anderem wurden 20 Aufträge mit je 24 Belegungen der drei Plätze aus vier Karten in beiden Profilen durchlaufen. Von 960 Erstbelegungen entsprechen 40 der Vorlage. Bei 920 folgen Rückmeldung, eine inhaltliche Hilfe und eine korrigierte Zuordnung. Diese Zahlen beschreiben den vollständigen Test der Kombinationen. Sie sind keine Erfolgsquote von Kindern.

Eine zusätzliche KI-Lesung erhielt gekürzte Szenen mit vier gemischten Karten ohne Schlüssel. Alle 20 Erstzuordnungen entsprachen der Vorlage. Die Frage zum Tonstück wurde danach genauer gefasst. Der [Abgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) vergleicht die zugeordneten Buchstaben, prüft die 41 Aufträge in den sechs Heften und die [82 Einträge beider Profile](medienlabor-bezuege.tsv). Die bisherigen 21 Aufträge wurden zusätzlich zwischen JSON und Swift verglichen. Vier Klassenangaben unterscheiden sich von der Stationseinteilung. Der Vergleich erkannte 636 absichtliche Auslassungen in Kopien. Er belegt keine unabhängige fachliche Freigabe.

~~~bash
python3 -I -B steuerung/werkzeuge/lernreise/medienfolge.py .
~~~

Ergebnis · MEDIENFOLGE-V1 41 21 20 82 4 636. Für den [ersten Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52546412346/job/162577170122) und den jetzigen Stand gelten getrennte Läufe. Nach der ersten Prüfung wurden die Ziele für das Fortsetzen und die Rückkehr zum Auftrag nachgeschärft. Die Modellprüfung umfasst Titel, Hilfen, freie Plätze, Prüfung, Vergleich, Wechsel und Beispiel. Der erste Startversuch für die Apple-Diagnose blieb bei der lokalen Prüfung der alten Paketanzahl stehen. Der neue Auftrag verwendet die mit dem Quellinventar abgeglichenen 2’043 Paketfälle sowie unverändert 294 Apple-Fälle. Ob sie auf dem Bildschirm und bei VoiceOver tatsächlich erreicht wird, bleibt im [Geräteplan](geraetecheck.md) offen.

## Klassenrat, Zugriff auf den Text und Profile

Die [erste Registerprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52539343649) konnte eine Methode wegen eines Umlauts im Namen nicht zuordnen. Nach der Umbenennung kam der [Swift-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52539590836/job/162553638275) bis zur Speicherprobe. Er wies den nicht zugelassenen Profilnamen «rat» zurück. Für die Wiederherstellung verwendet der Test nun «hase» und «vogel». Zusätzlich verlangt er die Ablehnung des ungültigen Namens. Die Beschränkung im Speicher blieb unverändert. Die Wiederholungsprüfung unterscheidet jetzt eine vor dem Versuch genutzte inhaltliche Hilfe von einer Vorleseanfrage und einem nachträglichen Vergleich.

Im [neuen Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) bestanden alle 2’043 Pakettests. Die acht Prüfungen zum Klassenrat umfassen unter anderem 2’016 Wege über eine Korrektur, zwei getrennte Profile, ungültige Reihenfolgen und Gerätezeiten. Der [Inhaltslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) liefert KLASSENRAT-V1 42 84 42 798. Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/klassenrat.py) vergleicht 42 Fälle, 84 thematische Profilverweise und 42 separat gelesene Sachantworten. Pro Fall erkannte es 19 Veränderungen an Testkopien. Die [Nachprüfung der Zahlenaufgaben](zahlenaufgaben.md) lieferte ZAHLENAUFGABEN-V1 181 362 180 13 181 2172.

~~~bash
python3 -I -B steuerung/werkzeuge/lernreise/klassenrat.py .
python3 -I -B steuerung/werkzeuge/lernreise/ratdruck.py .
~~~

Die sechs [HTML-Druckfassungen](klassenrat.md) mit [wiederholbarer Vergleichsprüfung](../../steuerung/werkzeuge/lernreise/ratdruck.py) wurden aus den gleichen Daten erstellt. Ein gesonderter Textvergleich prüfte die 84 Abschnitte, die Trennung von Aufgaben und Erklärungen, 84 Lehrplanverweise und die Ziele der 288 internen Links. Entfernen einzelner Felder in Kopien wurde in 672 von 672 Fällen erkannt. Im [Druckversuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52543448019/job/162566919867) lieferte Chrome 158 unter Linux für jede der sechs Klassen 14 A4-Seiten, insgesamt 84. Der [Text- und Linkvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52543351373/job/162566578841) lief auf dem [Heftstand a7d5b50](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a7d5b507e69837df5b303e8a588b4e0ecd08ce20) mit identischen Produktdateien. Der Versuch prüft Seitenzahl und Format der temporären PDFs. Die Desktop-Dienste für D-Bus waren im Testsystem nicht verfügbar. Der Druck gelang. Sichtprüfung, physischer Ausdruck, Vorlesen und der Vergleich mit Safari auf dem iPad sind offen.

Die Änderungen im Bildweg, am Bauatelier, an der Hausaufgabe, in der Themenliste und an der Belegstelle betreffen frühere Fehler aus den Simulatorläufen. Die statischen Prüfungen und die Zuordnung der früheren Fehler liefern kein Ergebnis zur Bedienung auf 3a5cb7c. Die [Geräteanleitung](geraetecheck.md) enthält die zu beobachtenden Schritte.

## Nachtrag zum Simulatorlauf von 4161ac0

Seit dem Anlegen der Diagnose ist der [Vergleich von 45 gemeinsamen Fällen](ipad-vergleich-4161ac0.md) verfügbar. Der [eigenständige Prüfauftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52536771497/job/162543937668) hat die 13 Fehler und den einen Abbruch den heutigen Gruppen zugeordnet. Im selben Auftrag bestanden die 64 Prüfungen der Aufteilung und die sechs Zahlenhefte samt 2’172 Gegenproben auf einem mit dem Produkt identischen Verzeichnis. Der Simulatorlauf gehört ausschliesslich zum früheren Stand.

## Eigene Zahlen und Nachversuche

Acht zusätzliche [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) prüfen alle 181 Mathematikstationen in beiden Profilen. In 724 Abläufen werden die Hilfen vor dem zweiten Versuch einzeln geöffnet. Der Text zum Vorlesen darf den Lösungsweg erst nach der Korrektur enthalten. Ausserdem geprüft sind absichtliche Fehlzuordnungen, ungültige Zahlen, versehentliche Doppelabgaben, Zeiten und die getrennte Wiederherstellung zweier lokaler Profile. Zwei verschiedene Eingaben mit gleichem Vergleich ergaben dieselbe gespeicherte Aktion. Aus einem Treffer und dem bekannten Auftrag ist die Zielzahl ableitbar.

Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/zahlenaufgaben.py) wurde lokal mit den aus Git gelesenen vier Dateien und den sechs neuen [Heften](zahlenaufgaben.md) ausgeführt. Im Projektordner mit Python 3 wiederholbar.

~~~bash
python3 -I -B steuerung/werkzeuge/lernreise/zahlenaufgaben.py .
~~~

Ergebnis · ZAHLENAUFGABEN-V1 181 362 180 13 181 2172. Die Werte bezeichnen Fragen, Profilzuordnungen, passende erste Antworten, neu gelöste Fragen, passende Antworten im Endstand und erkannte Änderungen in Kopien. Pro Block wurden einzeln Code, Titel, Frage, beide Hilfen, Zahl, Lösung, weiterer Auftrag, Stationsname, beide Quellen und ein Klappelement gestört. Die Durchgänge ohne Schlüssel stammen von KI. Die Prüfung kontrolliert Verweise anhand beider Register und bewertet keine pädagogische Wirkung.

Die native Diagnose umfasst die bisherigen 294 Fälle. Eine Beobachtung der neuen Interaktion auf dem Gerät ist separat im [Geräteplan](geraetecheck.md) beschrieben und noch offen.

## Eigene Wortantworten und zweisprachiges Vorlesen

Zehn zusätzliche Tests im [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) umfassen die 73 Wortpaare, die 32 zusätzlichen Formen, die 20 auf Nachfrage erhältlichen Hilfen und den Eintrag beim Vorlesen. Von den 61 Abschnitten enthalten 27 fremdsprachige Zitate. Acht deutschsprachige Zitate wurden gesondert geprüft. Die Bedienung, VoiceOver, der Wechsel von Stimmen und das Anhalten bei Unterbrechungen stehen im [Geräteplan](geraetecheck.md).

Der [lokale Heftabgleich](../../steuerung/werkzeuge/lernreise/selbstantworten.py) auf der Katalogdatei mit Git-Kennung 3511c1972e794be206307e7135d84e09f005d495 lieferte SELBSTANTWORTEN-V1 147 142 143 73 74 1176. Er vergleicht die sechs Hefte mit der App-Vorlage. Zu jeder Aufgabe wurden sieben Textstellen einzeln entfernt und ein Vergleich vorab geöffnet. Alle 1’176 Änderungen in Kopien wurden erkannt. Die Übereinstimmung mit dem Katalog ersetzt keine fachliche Abnahme.

## Zweite Anwendung in der Jahresbilanz

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) prüft die beiden Hilfestufen in den 124 Klassenangeboten der zwei Kantone. Es gibt 744 Kombinationen aus Angebot, bestätigter Option und gewähltem Hilfeumfang. Die acht neuen Tests bilden die Texte, die Kombinationen, die Reihenfolge der Eingaben, die Terminbindung, den Sprachwechsel, alternative Lösungen und zwei Speicherfolgen ab. Die Speicherproben laden die Datei in einem temporären Ordner nach jedem Schritt erneut. Der [Gerätefall](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) erweitert den bisherigen Vergleich um den Neustart mit geöffneter Hilfe.

Die [offene Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) vergleicht die Position der 64 richtigen Antworten mit den getrennten Lesungen und erkennt 320 Veränderungen. Bei der Passaufgabe gibt es fünf mögliche Folgen mit B am Ende, wenn die Diagonale offen ist und alle Figuren beteiligt sind. Mit gesperrter Diagonale sind es drei Folgen mit A oder C am Ende. Die [Aufgaben nach Klasse](jahreswechsel.md) verweisen auf die Kapitel in beiden Registern.

## Erklären, ausprobieren und vergleichen

Sechs zusätzliche [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) prüfen die 24 Aufgabenerweiterungen, die freiwilligen Zwischenhilfen in beiden Kantonen, die Rückkehr ohne vorgelesene Lösung, die beiden Tempi und ausgewählte Begriffe. Der [iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) umfasst denselben registrierten Oberflächenfall mit zusätzlichem Durchgang auf der Papierkarte.

Beim [Vergleich von App und Heft](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) stimmen elf Textfelder je Karte überein. Alle 264 Ersetzungen durch das jeweils nächste Feld und 72 zusätzlich offen angezeigte Lösungen wurden erkannt. Die Prüfung wurde mit dem aktuellen Produkt und den im Wortlaut unveränderten Aufgaben wiederholt. Die [Blindprobe](praxisvergleich.md) enthält auch die Mehrdeutigkeiten der früheren Formulierungen.

## Eingaben und Speichern

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) bestand mit 2’043 Tests in 195 Gruppen. [22 weitere Pakettests und vier native Speicherfälle](heftstart-3a5cb7c.md) betreffen die Übernahme von Uhrzeit und Geld, die Handschrift, die Bindung an das Nachrichtenjournal, die Zeitpause und den Start des lokalen Hefts. Die vier neuen Fälle bestanden mit dem Speicherersatz unter Linux. Dazu kommen [sechs Pakettests zum eigenen Erklären](weiterwahl.md) und elf Prüfungen der Tabellen. Die 24 praktischen Versuche werden nicht benotet. Im [älteren Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52515533929/job/162471685622) überschritt die Sportaufgabe für Klasse 5 mit 202 Zeichen die Grenze von 200. Die korrigierte Aufgabe umfasst 195 Zeichen. Die Grenze und der Test blieben unverändert. Die native Ausführung steht aus. Die [Stellenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) führte 34’320 Positionsvergleiche über das echte Eingabeblatt aus. Derselbe Lauf umfasst die 16 neuen Mitteilungen mit 96 Gegenproben, 794 Satzfassungen und 108 Heftrechnungen mit 540 Gegenproben.

Der [ältere iPad-Lauf für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752520) endete nach der Zeitgrenze von 305 Minuten ohne vollständiges Ergebnis. Bei 42 begonnenen Bedienfällen gab es 34 Erfolge, sieben Fehler und eine fehlende Abschlussmeldung. Bei 46 nativen Methoden meldete das Protokoll Erfolg. Der [Abgleich](ipad-rueckwege-3a5cb7c.json) listet die betroffenen Fälle in ihren heutigen Gruppen auf. Die aktuelle App muss getrennt geprüft werden.

Die [erneute Prüfung der Änderungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588699091/job/162724227174) bestätigte 715 Produktpfade und erkannte 63 Fehlerproben. Die ursprüngliche Integrationsprüfung bleibt gesperrt.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588302309/job/162722857569) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) umfasst 25 Nachfolger, 50 Varianten, 64 Jahresaufgaben, 2’562 Zuordnungen und 3’163 Verbindungen. Die 64 Prüfungen der Aufteilung und der simulierten Xcode-Ausgaben bestätigten die Zuordnung aller 294 Apple-Fälle.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) hat noch kein Ergebnis. Die [zehn Gruppen](ipadfolgen-3a5cb7c.json) enthalten je 24 Oberflächenprüfungen sowie zusammen 44 Speicher- und zehn Tonfälle. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.

## Getrennt geprüfte ältere Apple-Fehler

Die [Mac-Ausführung für 3abcd4b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52207555099/job/161443483969) und die [Mac-Ausführung für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752205) brachen beide in Zeile 751 der damals erzeugten Sprachprobe ab. Beide nutzen [dieselbe ältere Prüffassung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3abcd4b00e5b25b05eff3e9e7b4bc0e1e241d9fa/steuerung/werkzeuge/lernreise/stimmprobe.py) mit der Git-Dateikennung `0731331d233c5c8fefcbf6b99be466ea967afb70`.

Der [aktuelle Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/steuerung/werkzeuge/lernreise/stimmprobe.py) trägt die Dateikennung `62195707b618cb2871672f7ecb054b7add9de1f3`. Der [Diagnosejob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) bestätigt die synthetische Ausgabe einschliesslich Abbruch ohne falsche Bestätigung in beiden Übersetzungsarten. Derselbe Job meldet anschliessend die drei offenen Fehler des historischen Abgleichs. Die beiden älteren Apple-Fehler bleiben bei ihren ursprünglichen Ständen. Es gibt keinen Gerätebefund für 3a5cb7c.
