# Wiederherstellung und Freigabesperren für 62e75d6

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/62e75d660da1d1d6638456ccf4618b0e1e9e79c8) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-62e75d6.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188/job/162354539239) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188/job/162354538859) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188/job/162354539325) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-62e75d6.json) ändert keines dieser Ergebnisse.

## Übungen in allen Lektionen

Im [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188/job/162354539408) bestanden 1’849 Tests in 195 Gruppen. Die zehn neuen Prüfungen der [Lektionswahl](lektionswahl.md) prüfen unter anderem die Zuordnung zu allen aktiven Lektionen in beiden Profilen, den zweiten Versuch, die Trennung der Hilfen und den Sprachwechsel. Die [Rechenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481497463/job/162356922053) kontrollierte 48 Fragen und verwarf 144 veränderte Fassungen. Sie prüft die Zahlen der Aufgabentexte, die richtige Wahl und den Ergebnissatz der Folgeantwort. Die Beurteilung der gesamten Erklärung bleibt offen.

Die [erste Kontrolle der Kennungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481070634) erwartete die beiden älteren Entwurfsarten ohne die zusätzliche Kennung der Lektionswahl. Die [ergänzte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481497463/job/162356922053) verlangt die bisherigen Zuordnungen und prüft das neue Feld und die Antworttasten zusätzlich. Die [erste Differenzprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481103410) erwartete 708 Produktpfade. Die neue Quelle Lektionswahl.swift ist der einzige hinzugekommene Produktpfad seit abc89d4. Die [erneute Git-Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481523584/job/162357010450) bestätigte 709 Produktpfade und 63 Gegenproben. Beide Korrekturen betreffen die ergänzenden Entwicklungsprüfungen. Die historischen Prüfvorgaben sind unverändert.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480801482/job/162354590361) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481497463/job/162356922053) umfasst 25 Nachfolger, 50 Varianten, 64 Jahresaufgaben, 2’562 Zuordnungen und 3’163 Verbindungen. Die 64 Prüfungen der Aufteilung und der simulierten Xcode-Ausgaben bestätigten die Zuordnung aller 290 Apple-Fälle.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52481886580) hat noch kein Ergebnis. Die [zehn Gruppen](ipadfolgen-62e75d6.json) enthalten je 24 Oberflächenprüfungen sowie zusammen 40 Speicher- und zehn Tonfälle. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.

## Getrennt geprüfte ältere Apple-Fehler

Die [Mac-Ausführung für 3abcd4b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52207555099/job/161443483969) und die [Mac-Ausführung für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752205) brachen beide in Zeile 751 der damals erzeugten Sprachprobe ab. Beide nutzen [dieselbe ältere Prüffassung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3abcd4b00e5b25b05eff3e9e7b4bc0e1e241d9fa/steuerung/werkzeuge/lernreise/stimmprobe.py) mit der Git-Dateikennung `0731331d233c5c8fefcbf6b99be466ea967afb70`.

Der [aktuelle Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/62e75d660da1d1d6638456ccf4618b0e1e9e79c8/steuerung/werkzeuge/lernreise/stimmprobe.py) trägt die Dateikennung `62195707b618cb2871672f7ecb054b7add9de1f3`. Der [Diagnosejob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52480786188/job/162354539325) bestätigt die synthetische Ausgabe einschliesslich Abbruch ohne falsche Bestätigung in beiden Übersetzungsarten. Derselbe Job meldet anschliessend die drei offenen Fehler des historischen Abgleichs. Die beiden älteren Apple-Fehler bleiben bei ihren ursprünglichen Ständen. Es gibt keinen Gerätebefund für 62e75d6.
