# Lokale Uploadsperre

Dieses Python-Modul reserviert eine Apple-App-ID und eine Buildnummer einmalig
in einem lokalen SQLite-Journal. Es führt weder einen Upload noch Apple-Abfragen
aus. Alle Tests arbeiten mit erfundenen Daten.

## Einbindung

1. Der Dienst richtet in einem privaten, dauerhaft verfügbaren lokalen Verzeichnis
   ausserhalb des Repositorys einmalig `Journal.create(path)` ein. Er sichert
   den absoluten Pfad und die zurückgegebene `identity` getrennt. Alle Worker
   öffnen dasselbe Journal mit `Journal(path, identity)`. Bei Verlust sperren.
2. `Intent` enthält die vorab bestätigten Metadaten und SHA-256-Werte des
   unveränderlich verpackten Archivs und der IPA. Das Werkzeug erwartet zwei
   reguläre Dateien. Buildnummern sind hier positive ganze Zahlen mit höchstens
   vier Stellen ohne führende Nullen.
3. `reserve(intent, archive, ipa, lookup)` prüft die Dateien vor und nach der
   Abfrage. `lookup(app_id, build)` liefert eine frische, exakt gebundene
   `Observation`. Nur eine vollständige Suche über alle relevanten Versionen
   und Seiten darf `Status.ABSENT` melden. Unklare oder unvollständige
   Antworten liefern `Status.UNKNOWN` oder einen Fehler. Nur der erste
   erfolgreiche SQLite-Commit reserviert diese Kombination. Die Sperre bleibt
   auch bei neuer Version, anderer IPA oder höherer Berechtigungsnummer bestehen.
4. Nach Abbruch ausschliesslich `reconcile(intent, archive, ipa, lookup)`
   mit der ursprünglichen Absicht verwenden. Das Journal wird lesend geöffnet.
   Ohne eindeutigen Treffer bleibt `Recovery.PENDING`. Bei belegter Nummer
   verlangt `Recovery.FOUND_UNVERIFIED` die Prüfung der Zuordnung und
   Apple-Quittung. **Jedes Ergebnis und jede Ausnahme sperrt einen Zweitupload.**
   Es gibt keine Funktion zum Freischalten.

## Grenzen

Die Sperre setzt unveränderliche Artefakte, einen vertrauenswürdigen lokalen
Speicher und genau ein gemeinsames Journal voraus. Unabhängige CI-Runner,
zurückgesetzte Sicherungen und absichtliche Manipulation erfordern einen
dauerhaften, extern abgesicherten Release-Dienst. Die Prüfsumme erkennt
versehentliche Änderungen und ist keine Signatur. Der Dienst muss die
zulässige App, die Freigabe, die aktuelle Berechtigungsnummer, die eindeutige
Operations-ID, die Authentizität der Apple-Antwort und den tatsächlich
übermittelten Inhalt selbst prüfen. Hier wird die Berechtigungsnummer nur
mitgespeichert. Die echten Betriebsproben und TestFlight bleiben offen.

## Lokale Prüfung

Im Repository mit Python ab 3.11 und einem Dateisystem mit Symlink-Unterstützung
ausführen. Die Prozesse simulieren einen Abbruch unmittelbar vor und nach dem
Schreiben einer lokalen Testdatei.

```sh
python -B -m unittest discover -s steuerung/werkzeuge/uploadschutz -v
```
