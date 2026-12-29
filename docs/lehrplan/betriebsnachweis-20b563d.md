# Wiederherstellung und Freigabesperren für 20b563d

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/20b563d5b2411ed1e5b7d5c2e8d1f883f1d62569) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457648923) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-20b563d.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457648923/job/162278655112) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457648923/job/162278654511) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457648923/job/162278655040) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-20b563d.json) ändert keines dieser Ergebnisse.

## Lektionswege, Aussagen und Offline-Suche

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457648923/job/162278654829) umfasst 1’775 bestandene Tests in 195 Gruppen mit beiden XML-Berichten. Geprüft sind unter anderem die 390 Lektionsseiten, die 147 zugehörigen Abschnitte, die direkt angesprungenen Modulhilfen und die beiden möglichen Antworten auf jede der 50 Aussagen. Die Tests für das Hausaufgabenblatt verfolgen die Kurzfragen über beide Profile und prüfen die Sperre bei einem Profilwechsel. Die Farbfrage zur Deckfarbe stellt sicher, dass der Titel und die Quellenzeile die Lösung vor der Wahl nicht nennen. Die Prüfung der Suchwege schliesst die Kurzfrage, die Aussage und die Form mit «Stimmt das?» sowie Gegenproben mit anderen Zahlen, Hilferufen, Kontaktangaben und zeitabhängigen Anfragen ein.

Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52455810623/job/162272629891) wurde eine inaktive Uhrlektion mitgezählt, der Bericht grenzte die Hilfen zeitlich ungenau ein und der Vergleich der 374 Teilhandlungen meldete eine geänderte Quelldatei. Die Prüfung der zweiten Klasse nutzt nun die aktive Zehnerlektion. Die Hilfe bezieht sich ausdrücklich auf den Besuch bis zur Angabe. Der neue Katalog liegt im Lektionsheft. Die geschützte Materialdatei ist wieder unverändert. Die ursprünglichen Prüfungen bleiben bestehen.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457660197/job/162278693179) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52457851035/job/162279314882) erfasst 25 Karten, 64 Jahresaufträge, 2’562 Zuordnungen und 3’163 Verbindungen. Die 59 Prüfungen zur Verteilung der 259 Apple-Fälle nutzen das Testinventar der Produktquelle und nachgebildete Xcode-Antworten. Die 249 historisch zugeordneten Testidentitäten behalten ihre Gruppe. Für zehn zusätzlich registrierte Methoden werden keine historischen Laufzeiten unterstellt.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52458498917) wartet auf Ausführung. Die [neun Gruppen](ipadfolgen-20b563d.json) enthalten 213 UI-Fälle, 40 Speicher- und sechs Tonprüfungen. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.
