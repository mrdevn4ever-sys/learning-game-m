# Wiederherstellung und Freigabesperren für d21694b

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d21694b43dc2416e5252d224eec330d49b4504c4) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-d21694b.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864/job/162423354564) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864/job/162423354600) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864/job/162423354794) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-d21694b.json) ändert keines dieser Ergebnisse.

## Satzdiktat und Lernhilfen

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864/job/162423354759) bestand mit 1’900 Tests in 195 Gruppen. Die 19 neuen Fälle prüfen unter anderem die beiden Zugänge zum Diktat, alle 794 Fassungen, die Wahl der Auftragssprache und den Rückweg zum ursprünglichen Vergleich. Der Diktatzustand enthält keinen Entwurf. Die Kontrolle der Eingabefelder, der Systemstimmen und der Anzeige am Gerät ist offen.

Die [zusätzliche Inhaltsprüfung](../../steuerung/werkzeuge/lernreise/satzdiktat.py) glich die Wortkarten mit dem Text am Satzort ab. Bei 58 ersten und 70 zweiten Sätzen weicht die Grossschreibung ab. Bei 127 der 298 Lückenfassungen folgt unmittelbar oder nach einem Abstand ein Satzzeichen. Acht der 298 Ausdrücke enthalten selbst ein Fragezeichen am Schluss. Die Prüfung verglich das Zusammensetzen der Abschnitte mit der Vorlage und suchte in den deutschen Aufträgen nach Vorkommen des vollständigen gesuchten Kartenausdrucks. Sie ersetzt keine Prüfung der Aussprache, Verständlichkeit oder Eignung für die jeweilige Klasse.

Der [Inhaltslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502169582/job/162426580379) erfasste auch die 108 Heftrechnungen mit 540 Gegenproben, die 390 Heftaufgaben mit 3’510 Gegenproben und die 48 Rechenaufgaben mit 144 Gegenproben. Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502546318) wurde für denselben Produktstand angefordert.

Der [ältere iPad-Lauf für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752520) endete nach der Zeitgrenze von 305 Minuten ohne vollständiges Ergebnis. Bei 42 begonnenen Bedienfällen gab es 34 Erfolge, sieben Fehler und eine fehlende Abschlussmeldung. Bei 46 nativen Methoden meldete das Protokoll Erfolg. Der [Abgleich](ipad-rueckwege-d21694b.json) listet die betroffenen Fälle in ihren heutigen Gruppen auf. Die aktuelle App muss getrennt geprüft werden.

Die [erneute Prüfung der Änderungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502184696/job/162426632773) bestätigte 709 Produktpfade und erkannte 63 Fehlerproben. Die ursprüngliche Integrationsprüfung bleibt gesperrt.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501231536/job/162423407069) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502169582/job/162426580379) umfasst 25 Nachfolger, 50 Varianten, 64 Jahresaufgaben, 2’562 Zuordnungen und 3’163 Verbindungen. Die 64 Prüfungen der Aufteilung und der simulierten Xcode-Ausgaben bestätigten die Zuordnung aller 290 Apple-Fälle.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502546318) hat noch kein Ergebnis. Die [zehn Gruppen](ipadfolgen-d21694b.json) enthalten je 24 Oberflächenprüfungen sowie zusammen 40 Speicher- und zehn Tonfälle. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.

## Getrennt geprüfte ältere Apple-Fehler

Die [Mac-Ausführung für 3abcd4b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52207555099/job/161443483969) und die [Mac-Ausführung für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752205) brachen beide in Zeile 751 der damals erzeugten Sprachprobe ab. Beide nutzen [dieselbe ältere Prüffassung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3abcd4b00e5b25b05eff3e9e7b4bc0e1e241d9fa/steuerung/werkzeuge/lernreise/stimmprobe.py) mit der Git-Dateikennung `0731331d233c5c8fefcbf6b99be466ea967afb70`.

Der [aktuelle Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/d21694b43dc2416e5252d224eec330d49b4504c4/steuerung/werkzeuge/lernreise/stimmprobe.py) trägt die Dateikennung `62195707b618cb2871672f7ecb054b7add9de1f3`. Der [Diagnosejob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52501215864/job/162423354794) bestätigt die synthetische Ausgabe einschliesslich Abbruch ohne falsche Bestätigung in beiden Übersetzungsarten. Derselbe Job meldet anschliessend die drei offenen Fehler des historischen Abgleichs. Die beiden älteren Apple-Fehler bleiben bei ihren ursprünglichen Ständen. Es gibt keinen Gerätebefund für d21694b.
