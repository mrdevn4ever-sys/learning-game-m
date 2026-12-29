# Wiederherstellung und Freigabesperren für 7651b0f

[Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/7651b0f2fdb27f549c46d20176b4d9b183fea0ef) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443) · [Gruppen, Fallzahlen und Prüfsummen](betriebsnachweis-7651b0f.json)

Der Entwicklungsdurchlauf nutzt feste Testidentitäten und die unveränderten Prüfprogramme des Projekts. Der Windows-Auftrag hat das eigene temporäre NTFS-Volume zum Schreiben und Lesen benutzt. Das separate Werkzeug [fc400b3](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fc400b34980be3c3e14b9715e10c061a892e122e) hat ausschliesslich dieses Volume angelegt und bereinigt. Seine Git-Kennung und die Datei wurden vor beiden Schritten abgeglichen. Die zusätzliche Kontextprüfung des Werkzeugs mit 38 Fällen bleibt getrennt.

## Beobachtete Fälle

Der [Windows-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443/job/162439081471) hat die acht Volumeprüfungen, 38 Kontextprüfungen und 83 Prüfungen der Steuerung bestanden. Die folgenden konkreten Fälle sind im Ausführungsprotokoll einzeln als erfolgreich verzeichnet. Sie verwenden eine lokale, synthetische Gegenstelle. Es gab keinen Apple-Upload.

| Fragestellung | Geprüfte Beobachtung | Ausgeführte Beispiele |
|---|---|---|
| Zwei Prozesse übernehmen denselben Auftrag | Eine lokale Wirkung wird genau einmal bestätigt. | `test_two_spawned_processes_confirm_only_one_local_effect` |
| Ende des Prozesses nach dem Versand | Die nachfolgende Instanz erkennt die Wirkung. Ein unklarer Vorgang bleibt offen. | `test_process_dies_after_local_effect_successor_finds_no_reupload`, `test_process_dies_after_intent_absence_stays_pending` |
| Ausgelassener oder leerer Pflichtlauf | Ausführung und positive Fallzahl sind nötig. | `test_every_job_requires_passed_and_boolean_executed_true`, `test_policy_cannot_omit_jobs_or_accept_zero_or_boolean_counts` |
| Anderer Kandidat oder anderes Archiv | Ein fremdes Archiv oder ein abweichender Vorgang wird zurückgewiesen. | `test_exact_candidate_archive_rules_and_issuer_at_both_levels`, `test_wrong_candidate_archive_target_or_operation_proof_fails` |
| Wiederherstellung der Steuerung | Aufträge, Artefakte und ungeklärte Wirkungen werden rekonstruiert. Eine gefundene Wirkung wird nicht erneut versandt. | `test_backup_restore_includes_jobs_artifact_bytes_and_open_effects`, `test_restored_unknown_effect_can_be_found_without_resending` |

Der [getrennte Referenzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443/job/162439081789) hat 232 und 424 Fälle vollständig ausgeführt und bestanden. Die Proben betreffen die bestehenden Referenzprogramme und die lokale Betriebssteuerung. Die fünf formellen Betriebsnachweise für einen integrierten und unabhängig abgenommenen Kandidaten, ein echtes signiertes Archiv und der Abgleich mit dem Apple-Dienst bleiben offen.

## Warum die Integration gesperrt bleibt

Die ursprüngliche Windows-Einrichtung [brach auf 9abb1f8 ab](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52211907957) und meldete beim aktuellen Systemabbild die nicht erfüllte Bedingung für ImageOS. Die [getrennte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52212321751) mit dem dafür vorgesehenen Werkzeug war erfolgreich. Die Einrichtung im Produktzweig und die alte Prüfvorgabe bleiben unverändert. Der gemeinsame Nachweis benötigt die externe Bindung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) und [ADR 0012](../adr/0012-geraeteproben-und-lernheft.md).

Die [unveränderte Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443/job/162439081457) startete alle 554 registrierten Fälle. 551 bestanden. Zwei Prüfungen des alten Quellstands beanstanden den Baum `produkt/App`. Die dritte Prüfung beanstandet die Abweichungen von der historischen Änderungsliste. Die vollständigen Namen stehen im verknüpften JSON. Die [Erhaltung der Testdefinitionen](erhaltung-7651b0f.json) ändert keines dieser Ergebnisse.

## Rückgabe der Heftaufgabe

Der [Mac-Lauf zu 107eff2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52496577304/job/162410403637) bestand die 1’881 Pakettests. Beim unsignierten Gerätebuild und beim Simulatorbuild brach Xcode mit derselben Meldung an Zeile 99 der [damaligen Heftansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/107eff290d095195b64821282c5d7fe9ddb74286/produkt/App/Chnobel/Views/NotebookView.swift) ab. Die Eigenschaft für die Aufgabe legt zuerst die Breitenwahl und das Layout fest. Sie hatte keine ausdrückliche Rückgabe für den anschliessend erstellten Stapel. Die zugehörige Warnung meldete das ungenutzte Ergebnis am Ende der Ansicht.

Im [aktuellen Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/7651b0f2fdb27f549c46d20176b4d9b183fea0ef) gibt die Eigenschaft diese Ansicht zurück. Die [zusätzliche statische Probe](../../steuerung/werkzeuge/lernreise/aufgabenansicht.py) durchlief 70 Quelldateien mit 843 Zeilen der geprüften Deklarationsform. Bei Wegnahme genau dieser Rückgabe erhielt sie den früheren Dateiinhalt mit derselben SHA-256-Prüfsumme und dem Treffer in Zeile 99. Die Suche erkennt ein bestimmtes Muster und kann weitere Fehler übersehen. Der [Apple-Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52507330925) für die geänderte Datei ist noch offen. Eine Kompilierung oder die Ausführung auf dem iPad ist damit nicht belegt.

## Nachrichten und Wiederholung

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443/job/162439080808) bestand mit 1’912 Tests in 195 Gruppen. Zwölf zusätzliche Fälle prüfen unter anderem die Wiederholung, den Zeitpunkt des Musterzugriffs, die Zuordnung von Hörproben und den Übergang zu 16 neuen Aufgaben. Bei den bisherigen 16 Nachrichten prüfte die Suite 80 Texte, die als Antwort offen bleiben müssen. Dafür wurden jeweils Original, Auftrag, Tipp, Sortierhinweis und das andere Beispiel aus der Zweiergruppe eingesetzt. Die zugehörigen deutschen Muster ergaben jeweils eine passende Angabe.

Beim erneuten Üben derselben Nachrichten bleibt die vorangehende Einblendung des Mustertextes erkennbar. Bei der Hörprobe wird sie erst beim Öffnen des Textes registriert. Ein früher Vergleich wird nicht nachträglich geändert. Beim Verlassen der Ansicht endet dieser lokale Zusammenhang. Es gibt keine übergreifende Aussage über erstmalige Begegnung oder Selbstständigkeit.

Der [Inhaltslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52506088486/job/162439974220) verglich die im Programm verwendeten Mitteilungen mit den [16 Aufgaben](nachrichtenwechsel-v1.json). Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/weitergabe.py) wies pro Aufgabe sechs gezielte Änderungen ab. Geprüft wurden doppelter Hörtext, falsche Position, doppelte Lösung, verräterischer Auftrag, leere Erklärung und vertauschtes Beispiel. Die parallel abgelegten Formulierungen sind redaktionelle Vergleichswerte. Der technische Vergleich allein belegt die sprachliche Eignung nicht.

Eine zweite KI-Bearbeitung der 16 vorgelesenen Ausgangstexte ohne Lösungsvorgabe wies auf die fehlende Tageszeit bei den beiden englischen Zugdurchsagen hin. Die Aufträge grenzen den Zeitpunkt jetzt auf den Vormittag und den frühen Morgen ein. «Shirt» und «Hemd» stehen beide in den Beispielen. Eine unabhängige Schlussprüfung der überarbeiteten Version ist offen.

Der Inhaltslauf prüfte ausserdem die 794 [Satzfassungen](satzbau.md), den [Verlauf der Lückenänderungen](lueckensaetze.md) und die 108 Heftrechnungen mit 540 Gegenproben. Der [Apple-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52507330925) deckt dieselben Produktdateien ab und ist bisher ohne vollständiges Ergebnis.

Der [ältere iPad-Lauf für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752520) endete nach der Zeitgrenze von 305 Minuten ohne vollständiges Ergebnis. Bei 42 begonnenen Bedienfällen gab es 34 Erfolge, sieben Fehler und eine fehlende Abschlussmeldung. Bei 46 nativen Methoden meldete das Protokoll Erfolg. Der [Abgleich](ipad-rueckwege-7651b0f.json) listet die betroffenen Fälle in ihren heutigen Gruppen auf. Die aktuelle App muss getrennt geprüft werden.

Die [erneute Prüfung der Änderungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52506190351/job/162440313070) bestätigte 709 Produktpfade und erkannte 63 Fehlerproben. Die ursprüngliche Integrationsprüfung bleibt gesperrt.

Die [separate Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505837823/job/162439116375) prüfte 652 Aufgabenpaare mit 20’864 Abgaben und 11’736 Zeitvarianten. Der [Inhaltsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52506088486/job/162439974220) umfasst 25 Nachfolger, 50 Varianten, 64 Jahresaufgaben, 2’562 Zuordnungen und 3’163 Verbindungen. Die 64 Prüfungen der Aufteilung und der simulierten Xcode-Ausgaben bestätigten die Zuordnung aller 290 Apple-Fälle.

Die [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52507330925) hat noch kein Ergebnis. Die [zehn Gruppen](ipadfolgen-7651b0f.json) enthalten je 24 Oberflächenprüfungen sowie zusammen 40 Speicher- und zehn Tonfälle. Der unabhängige Pflichtlauf und die interne Verarbeitung eines signierten Builds bei Apple bleiben offen.

## Getrennt geprüfte ältere Apple-Fehler

Die [Mac-Ausführung für 3abcd4b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52207555099/job/161443483969) und die [Mac-Ausführung für f2d4718](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52210096100/job/161451752205) brachen beide in Zeile 751 der damals erzeugten Sprachprobe ab. Beide nutzen [dieselbe ältere Prüffassung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3abcd4b00e5b25b05eff3e9e7b4bc0e1e241d9fa/steuerung/werkzeuge/lernreise/stimmprobe.py) mit der Git-Dateikennung `0731331d233c5c8fefcbf6b99be466ea967afb70`.

Der [aktuelle Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/7651b0f2fdb27f549c46d20176b4d9b183fea0ef/steuerung/werkzeuge/lernreise/stimmprobe.py) trägt die Dateikennung `62195707b618cb2871672f7ecb054b7add9de1f3`. Der [Diagnosejob](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52505828443/job/162439081457) bestätigt die synthetische Ausgabe einschliesslich Abbruch ohne falsche Bestätigung in beiden Übersetzungsarten. Derselbe Job meldet anschliessend die drei offenen Fehler des historischen Abgleichs. Die beiden älteren Apple-Fehler bleiben bei ihren ursprünglichen Ständen. Es gibt keinen Gerätebefund für 7651b0f.
