# Wiederherstellung und Freigabesperren für 799f413

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/799f4135af47cda5802ae5e44ea72ec7bc0e498d) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445895611) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-799f413.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445895611/job/162239925538) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445895611/job/162239925728) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445895611/job/162239925530) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-799f413.json) ändert keines dieser Ergebnisse.

## Fragen und Hilfen

Die 652 [Aufgabenpaare](fallwechsel.md) beginnen mit einer verdeckten Auswahl. Von 1’304 Fragen lassen sich 1’300 in Situation und Frage gliedern. Drei Hilfen führen über den Tipp und die beiden Antwortideen zur begründeten Lösung. Das Heft merkt sich bereits die Vorschau. Wer den Vergleich erneut liest, erhält bei einem Treffer mit dieser Hilfe keine längere Wiederholungsfrist. Die [getrennte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445884843/job/162239888744) hat 20’864 Abgaben und 11’736 Zeitvarianten mit den Fragen beider Kantone durchgespielt.

[1’726 Swift-Pakettests in 195 Suites](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52445895611/job/162239925110) bestanden. Die [statische Erfassung](erhaltung-799f413.json) ergab 194 UI-Methoden mit dem üblichen Präfix und zehn zusätzliche registrierte Methoden. Die 46 nativen Prüfungen der Speicherung und des Tons sind davon getrennt.

Die [erste Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52446328882/job/162241330194) scheiterte an der Erwartung von 249 Gerätefällen. Die [Änderung des Plans](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2ea30c58027a1c9c90712d0d93599e3903122b03) sichert die bisherigen 249 Zuordnungen und nimmt genau die neue Frage in Gruppe drei auf. Keine ältere Messung wird ihrem Ergebnis zugerechnet. Die [Prüfung der Inhalte und des Geräteplans](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52446527037/job/162241997766) bestand einschliesslich der 53 Kontrollen der Planung und Auswertung. Vier davon prüfen die zusätzliche Methode, darunter ihr Fehlen, ein Duplikat und eine Verschiebung.

Die [neun Gruppen](ipadfolgen-799f413.json) enthalten zusammen 250 Apple-Fälle. Der [iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52446724264) wartete bei der Erfassung. Der [Bereichsvergleich](spannen.md) hat 63 veränderte Kopien des Index verworfen und 21 Änderungen an Bestandsdateien sowie 1’566 neue Pfade seit der ersten Revision erfasst. Die unabhängige Begutachtung und der gemeinsame Freigabelauf stehen aus.
