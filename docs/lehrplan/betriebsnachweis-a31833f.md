# Wiederherstellung und Freigabesperren für a31833f

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a31833f474a726e7147a114eb225ecb78b19ddd2) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452829720) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-a31833f.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452829720/job/162262852622) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452829720/job/162262852477) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452829720/job/162262852618) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-a31833f.json) ändert keines dieser Ergebnisse.

## Was zu den neuen Rechenwegen geprüft wurde

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452829720/job/162262852578) bestätigt 1’752 Tests in 195 Gruppen mit beiden XML-Berichten. Zu den neuen Fällen gehören Rücknahme und Rückkehr zum gespeicherten Plättchenbild, die Frist der Zuggeschichte und die neun im [Lernkompass](denkwege.md) zugeordneten Spielkarten. Die wiederholte Abgabe der unveränderten Vorlage ohne Zahl bleibt ohne Einfluss auf die Frist. Für beide Kantone prüft derselbe Test die Abgabe unmittelbar vor der Frist und genau zur Frist.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52452839273/job/162262885380) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52453003484/job/162263414056) erfasst 25 Karten, 64 Jahresaufträge, 2’562 Zuordnungen und 3’163 Verbindungen. Die 57 Prüfungen zur Verteilung der 256 Apple-Fälle nutzen das Testinventar der Produktquelle und nachgebildete Xcode-Antworten. Die 249 historisch zugeordneten Testidentitäten behalten ihre Gruppe. Für sieben später ergänzte Methoden werden keine historischen Laufzeiten unterstellt.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52453872620) wartet auf Ausführung. Die [neun Gruppen](ipadfolgen-a31833f.json) enthalten 210 UI-Fälle, 40 Speicher- und sechs Tonprüfungen. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.
