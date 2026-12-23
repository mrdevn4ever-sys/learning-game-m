# ADR 0011 – Externe Revisionsbindung für Phase 0

## Entscheid und Geltung

Der Auftraggeber hat die Fortsetzung mit eigenem Ermessensspielraum und sparsamer Ausführung bestätigt. Prospektiv gilt ergänzend zu ADR 0010 ein eigener, unabhängig zu prüfender Umfang für die Versorgung der Pflichtverbraucher. Die bisherigen Voten, Originalquellen, Nenner und Sperren bleiben bestehen.

Im ersten Schritt wird genau `produkt/werkzeuge/ci/phase0_snapshot.py` zur Ersatzliste im bestehenden Revisionskern ergänzt. Preflight und nativer Treiber benutzen bereits diese gemeinsame Grenze. Geänderte Quellen brauchen vor einer Integration eigene Commit-, Rohbyte-, Modus- und Spannenbindungen. Die Historie bleibt unverändert. Der Rahmen bleibt bei 706 Dateien im Payload und einer zusätzlichen Kontrolldatei. Eine spätere Anpassung von Workflow, Workflowprüfer, Preflight, Treiber oder zugehörigen Tests erfordert jeweils vorab die Benennung der konkreten Pfade und eine erneute Bindung.

## Vertrauensgrenze

Ein externer Bereitsteller liefert die vorab gebundenen Ersatzquellen, den fest gepinnten Erhaltungsbeleg und nach Festlegung des Kandidaten die separate Quittung. Die beiden unabhängigen SHA-256-Vorgaben dürfen weder aus dem Kandidaten noch aus dessen Ergebnissen stammen. Fehlende, teilweise, umgeleitete oder geänderte Eingaben sperren. Eine synthetische Gegenprobe in einem getrennten Checkout erteilt keine Freigabe. Private Belege, verdeckte Aufgaben, Apple-Zugang und Schreibrechte bleiben dem öffentlichen Entwicklungsworkflow entzogen.

## Abnahme

Vor echtem Runner-Einsatz sind lokale Gegenproben und die unabhängige Prüfung der geänderten Grenzen vorgesehen. Ein externer Pin allein beweist keine Herausgeberidentität. Erst die nachgewiesene Versorgung der echten Jobs und alle bisherigen Kandidaten-, Betriebs- und Apple-Gates erlauben den jeweiligen Abschluss. Kein automatischer Start alter Aufträge.
