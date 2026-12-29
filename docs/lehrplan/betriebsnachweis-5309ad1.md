# Wiederherstellung und Freigabesperren für 5309ad1

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/5309ad17a3c8fa36f226678312aaced57da4f69d) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443256646) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-5309ad1.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443256646/job/162231261882) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443256646/job/162231261826) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443256646/job/162231261833) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-5309ad1.json) ändert keines dieser Ergebnisse.

## Prüfung der Aufgabenfassungen

Die [erste Zusatzprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443467131/job/162231949332) hat einen Widerspruch zwischen dem Prüfplan und dem ausgecheckten Produkt erkannt. In einem der 49 Tests verwies der Plan noch auf 9de93e9. Die [Änderung am Plan](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a6ea85b9311c0bc654b09e3795e91ae5793de48c) betrifft allein die Produktkennung. Testinventar, Verteilung, Nachprüfungen und Sollwerte blieben unverändert.

Der [neue Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443607857/job/162232424281) hat alle 49 Tests mit nachgebildeten Xcode-Antworten bestanden und die [Fachübersicht](fachuebersicht.md) neu erzeugt und verglichen. Auch die [37 Aufgaben](fallwechsel.md) sind darin mit zusätzlichen Textprüfungen abgedeckt. Die [neun Gruppen](ipadfolgen-5309ad1.json) sind damit an die Produktquelle gebunden. Für die [Diagnose bei Apple](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52443869882) fehlt noch das Ergebnis. Eine erfolgreiche Aufteilung belegt keine Ausführung auf einem iPad.

Die [Prüfung der geänderten Bereiche](spannen.md) umfasst die Quellen bis 5309ad1. Alle 63 Gegenproben an 21 veränderten Bestandsdateien wurden verworfen. Die ältere Ausgabe zu 9de93e9 wurde im gleichen Lauf nochmals mit Git abgeglichen.
