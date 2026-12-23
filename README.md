# Chnobel

Chnobel ist ein digitales Arbeitsheft für das iPad. Es richtet sich an die 1. bis 6. Primarklasse in der Deutschschweiz. Die App befindet sich in Entwicklung und ist noch nicht für TestFlight freigegeben. Verwende zum Testen ausschliesslich synthetische Profile.

Der [letzte Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51356497446) hat 479 Swift- und 68 iPad-Tests bestanden. Eine Prioritätswarnung beim erneuten Vorlesen eines Lesetipps blockiert den iPad-Job. Die [weiteren Freigabepunkte](steuerung/BLOCKER.md) bleiben offen.

## Eine Lernreise starten

Öffne das [Xcode-Projekt](produkt/App/Chnobel.xcodeproj) mit dem Schema **Chnobel** und wähle einen iPad-Simulator ab iPadOS 18. Die [Bauanleitung](produkt/App/README.md) beschreibt die lokale Ad-hoc-Signatur für den Schlüsselbund.

1. Wähle ein Bildprofil. Die Reise mit Zug oder Schiff steht allen offen.
2. Tippe **Lernreise** an. Wähle Luzern oder Bern, die Klasse und ein Fach.
3. Pro Runde erhältst du drei Karten. Eine Auswahl lässt sich bis zu **Auswahl prüfen** ändern. Erst dann erscheint die Erklärung.
4. Über **Pause** kommst du zu anderen Fächern. **Weiterlernen** öffnet die letzte Seite. **Wiederholen** bietet bis zu drei Karten an, bei denen du einen Tipp genutzt oder eine andere Antwort gewählt hast.
5. **Mein Reisebuch** zeigt bis zu 20 bestätigte Antworten des aktuellen Bildprofils. Zum Sichern des vollständigen Lernreiseberichts oder zum Löschen dieser Lernreise verlangt die App den Gerätecode. Wer den Code kennt, kann diese Funktionen nutzen. Für die übrigen Heftseiten gelten eigene Speicherregeln.

Die [168 Auswahlkarten](produkt/inhalte/lernreise/karten-v1.json) umfassen zehn Fachbereiche neben Mathematik. Pro angebotener Kombination aus Fach und Klasse gibt es drei Karten. Sie wiederholen sich mit wechselnder Reihenfolge. Der [offene Lehrplanabgleich](docs/lehrplan/lernreise-v1.json) nennt für jede Karte die Grenzen der Aussage. Die Mathematikaufgaben werden mit einem reproduzierbaren Startwert erzeugt. Der [Mathematikabgleich](produkt/inhalte/lernreise/mathe-v1.json) hält die geprüften Teilbezüge und die Grenzen der Klassenauswahl fest.

Das eigenständige Schreibblatt dient der Vorschau und Korrektur einzelner Ziffern. Die App verwendet diese Vorschau nicht zur automatischen Benotung. Die [Entwicklungsprüfung](docs/lernreise.md) erklärt die Aussagegrenzen sowie die noch offenen Schritte.

## Für den Agenten

1. Lies **[`MASTERPROMPT.md`](MASTERPROMPT.md)**. Er ist der vollständige, verbindliche Auftrag.
2. Lies [`steuerung/STATUS.md`](steuerung/STATUS.md). Dort steht, wo die Arbeit steht.
3. Folge der Startsequenz in Abschnitt 2 des Masterprompts.

## Für den Menschen: das einmalige Startpaket

Bevor der Agent startet, müssen diese vier Bausteine bereitstehen. Alles andere erledigen die Agenten. Details stehen in Abschnitt 3 des Masterprompts.

- [ ] **Apple-Developer-Mitgliedschaft**: aktiv, Verträge akzeptiert, App-Datensatz mit Bundle-ID in App Store Connect angelegt
- [ ] **App-Store-Connect-API-Schlüssel** (.p8, Key-ID, Issuer-ID) und Signiermaterial als CI-Secrets
- [ ] **Separater privater Prüfbereich**, z.B. ein privates Repository `chnobel-pruefung`, für verdeckte Prüfaufgaben, auf den nur die Prüf-Identität Zugriff hat
- [ ] **macOS-Build-Umgebung** mit aktuellem Xcode (GitHub-Actions-macOS-Runner oder Xcode Cloud)

Fehlt etwas, trägt der Agent es in [`steuerung/BLOCKER.md`](steuerung/BLOCKER.md) ein und arbeitet an allem weiter, was unabhängig davon möglich ist.

## Agent starten

Öffne in Claude Code (oder einem vergleichbaren Agenten) dieses Repository und gib ein:

> Lies MASTERPROMPT.md und führe den Auftrag aus.

Ist die App fertig und intern in TestFlight testbereit, steht in `steuerung/STATUS.md` `ZUSTAND: WARTEN`, und die Details stehen in `steuerung/ABSCHLUSS.md`.

## Struktur

| Pfad | Inhalt |
|---|---|
| `MASTERPROMPT.md` | Auftrag, Regeln, Spezifikation, Roadmap, Definition of Done |
| `produkt/` | App, Swift-Packages, Inhalte, Verträge (JSON-Schemas), Werkzeuge |
| `pruefung/` | öffentliche Abnahmekriterien und Gegenprobenkatalog. Verdecktes Material liegt getrennt. |
| `steuerung/` | Status, Blocker, Aufträge, Projektgedächtnis, Release-Quittungen |
| `docs/` | Entscheidungen (ADR), Planungshistorie, Datenschutz, Rechteverzeichnis |
