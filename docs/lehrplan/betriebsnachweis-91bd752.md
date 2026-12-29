# Wiederherstellung und Freigabesperren für 91bd752

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/91bd752d4ca5bcfa61bd80074e1c2605d2d1400e) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-91bd752.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759/job/162326183062) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759/job/162326183285) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759/job/162326183239) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-91bd752.json) ändert keines dieser Ergebnisse.

## Papieraufträge und Kinderfragen

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759/job/162326183228) bestätigt 1’831 Tests in 195 Gruppen. Die [Papieraufträge](forscherheft.md) decken alle 108 Geschichten ab. Die getrennte Prüfung hat die Nummern, Titel und Codes mit 216 kantonalen Einträgen verglichen und alle 648 absichtlich verfälschten Papieraufträge zurückgewiesen. Zusätzlich wurde die Auswertung der 648 fehlerhaften Hinweispaare wiederholt. Keine der beiden Kontrollen bewertet die Bearbeitung durch Kinder.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472179613/job/162326246340) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472541756/job/162327426627) umfasst 25 Nachfolger, 50 Varianten, 64 Jahresaufgaben, 2’562 Zuordnungen und 3’163 Verbindungen. Bei der Verteilung der 286 Apple-Fälle bestanden 64 Prüfungen mit den Testdefinitionen der Produktquelle und nachgebildeten Antworten von Xcode. Alle 283 bisherigen Fälle bleiben in ihrer Gruppe. Die 249 historisch zugeordneten Tests stimmen mit dem gespeicherten Plan überein. Für die 37 übrigen Methoden werden keine historischen Laufzeiten unterstellt.

Für die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472937076) stehen Ergebnisse aus. Die [zehn Gruppen](ipadfolgen-91bd752.json) enthalten 236 Oberflächen-, 40 Speicher- und zehn Tonfälle. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.

## Fehler im ersten Durchgang

Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52471381970/job/162323630566) scheiterte `test_beide_blaetter_auch_bei_leerem_text_einzeln_adressierbar`. Eine neue Verzweigung bei den Kennungen des gemeinsamen Entwurfs wich von der kontrollierten Zuordnung ab. Der Papierauftrag verwendet nun in seinem eigenen Fenster die Kennungen des bestehenden Feldes. Der [erneute Durchgang](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472541756/job/162327426627) hat alle zwölf Prüfungen dieses Ablaufs bestanden. Die eigentliche Bedienung mit Bildschirmtastatur bleibt auf dem Gerät zu prüfen.

Der [Vergleich der gedruckten Ausgabe](forscherheft.md) wurde lokal mit dem Swift-Quelltext dieses Produktstands, dem Register und beiden PDF-Fassungen ausgeführt. Alle 324 Textblöcke standen auf der erwarteten Seite.

## Getrennt geprüfte ältere Apple-Fehler

Die [Mac-Ausführung für 3abcd4b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52207555099/job/161443483969) und die [Mac-Ausführung für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752205) brachen beide in Zeile 751 der damals erzeugten Sprachprobe ab. Beide nutzen [dieselbe ältere Prüffassung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3abcd4b00e5b25b05eff3e9e7b4bc0e1e241d9fa/steuerung/werkzeuge/lernreise/stimmprobe.py) mit der Git-Dateikennung `0731331d233c5c8fefcbf6b99be466ea967afb70`.

Der [aktuelle Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/91bd752d4ca5bcfa61bd80074e1c2605d2d1400e/steuerung/werkzeuge/lernreise/stimmprobe.py) trägt die Dateikennung `62195707b618cb2871672f7ecb054b7add9de1f3`. Der [Diagnosejob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52472160759/job/162326183239) bestätigt die synthetische Ausgabe einschliesslich Abbruch ohne falsche Bestätigung in beiden Übersetzungsarten. Derselbe Job meldet anschliessend die drei offenen Fehler des historischen Abgleichs. Die beiden älteren Apple-Fehler bleiben bei ihren ursprünglichen Ständen. Es gibt keinen Gerätebefund für 91bd752.
