# Wiederherstellung und Freigabesperren für 4584ce0

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4584ce0c3a28db52279b750dde7820409344182b) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449853570) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-4584ce0.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449853570/job/162253008748) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449853570/job/162253008772) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449853570/job/162253008828) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-4584ce0.json) ändert keines dieser Ergebnisse.

## Vom Nachlesen zum zweiten Versuch

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449853570/job/162253008719) bestätigt 1’738 Swift-Tests in 195 Gruppen und beide XML-Berichte. Im [ersten Versuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52448473794/job/162248446686) fehlten zwei Wortschatztreffer. Bei «hilf mir» muss die freie Eingabe den Schutz auslösen, während die ausdrücklich angefragte Übersetzung als «aide-moi» im Katalog verbleibt. Der [zweite Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449399866/job/162251516350) bestand alle 1’737 damaligen Paketprüfungen. Für 4584ce0 kommt die Prüfung beider Entwürfe im Meinungsblatt dazu.

Die [getrennte Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449864798/job/162253044600) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52450063401/job/162253713703) prüfte die 25 Karten, 64 Aufträge, 2’562 Zuordnungen und 3’163 Verbindungen. Bei der [ersten Verteilung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449581813/job/162252115185) benutzten die früheren Fehler und die drei neuen Tests denselben Variablennamen. Nach der Trennung bestand die [erneute Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52449718229/job/162252564539). Beim aktuellen Stand bestätigten 55 Prüfungen mit nachgebildeten Xcode-Antworten die Aufteilung und die Auswertung.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52450882796) wartet auf Ausführung. Die [neun Gruppen](ipadfolgen-4584ce0.json) sind weder der gemeinsame Pflichtlauf noch eine unabhängige Abnahme. Der [Bereichsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52450075329/job/162253753606) hat die 21 geänderten Bestandsdateien rekonstruiert und 63 fehlerhafte Varianten erkannt. Die historische Sperre bleibt unverändert.
