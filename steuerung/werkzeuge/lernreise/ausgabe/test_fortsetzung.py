"""Statische Anschlussprüfung für drei SwiftUI-Quellen. Kein Geräte- oder Laufzeitnachweis."""
import argparse
from pathlib import Path
import sys
import unittest

WURZEL = None
POST = "SprachmittlungView.swift"
SEITE = "TransferView.swift"
FRIST = "WortkartenView.swift"


def laden(wurzel):
    ort = wurzel / "produkt/App/Chnobel/Views"
    return {name: (ort / name).read_text(encoding="utf-8") for name in (POST, SEITE, FRIST)}


def einmal(text, *stellen):
    # Nur die Einrückung der Swift-Zeilen ignorieren. Keine Treffer in Kommentarzeilen.
    zeilen = " ".join(z.strip() for z in text.splitlines() if z.strip() and not z.lstrip().startswith("//"))
    for stelle in stellen:
        if zeilen.count(stelle) != 1:
            raise AssertionError("Anschluss fehlt oder ist mehrfach vorhanden: " + stelle)


def prüfen(quellen):
    post, seite, frist = (quellen[name] for name in (POST, SEITE, FRIST))
    # Die Nachricht ist beim Anzeigen zugänglich. Das deutsche Beispiel braucht das Aufklappen.
    einmal(post,
        'original(spur.nachricht, "Nachricht", "nachricht")',
        '.accessibilityIdentifier("hoerspur-" + id) .onChange(of: phase, initial: true) { _, neu in '
        'if neu == .active && id == "nachricht" { originalSichtbar(spur) } }',
        'musterOffen = offen if offen { geöffnet(spur) }',
        'let id = UUID() let spur: Hörspur',
        'übung = Übung(spur: spur)',
        'originalSichtbar: { spur in guard phase == .active, übung?.id == wert.id, !ende else { return } '
        'runde.originalGeöffnet(in: spur) }) { spur in guard übung?.id == wert.id else { return } '
        'runde.musterGeöffnet(in: spur) }',
        'runde.originalGeöffnet(', 'runde.musterGeöffnet(')
    # Die Abfrage zum Verwerfen gehört zum aktuellen Entwurf, nicht zu einer früheren Übung.
    einmal(post,
        'private var vergleich: Sprachmittlung.Vergleich? { entwurf.vergleich }',
        'TextField("Deine Nachricht", text: $entwurf.text, axis: .vertical)',
        'if übung == nil { entwurf = Nachrichtenentwurf() }',
        'if phase != .active { stoppen(); schreibt = false; entwurf.behalten() }',
        'if !passt { entwurf.behalten() }',
        'if let id = entwurf.rückfrage {',
        'Button("Weiterschreiben") { guard phase == .active, id == entwurf.rückfrage else { return } '
        'entwurf.behalten() schreibt = true',
        'Button("Text verwerfen und weiter", role: .destructive) { wechseln(scroll, verwerfen: id) }',
        'guard phase == .active, !ende, weiterErlaubt, übung == nil else { return }',
        'let ziel = entwurf.wechseln(in: &runde, verwerfen: id) switch ziel { case .bleiben: return '
        'case .nachfragen: bewegen(.rückfrage, scroll) case .nächste, .ende: offen = false',
        'let vergleichswert = entwurf.prüfen(in: &runde) if let heft, let v = vergleichswert, !v.nachRückmeldung { '
        'if anfang == nil { anfang = heft.journal.einträge.count } '
        'heft.eintragen(.nachricht(runde.serie.id, runde.nummer, v))',
        'heft.eintragen(', 'entwurf.wechseln(')
    # Gleiches Zeitargument für Abfrage und Ansage. Termine gehören zur jeweiligen Nachricht oder Karte.
    einmal(post,
        'Sprachfrist(kennung: "post-termin-" + String(nr),',
        'heft.journal.nachrichtentermin(runde.serie.id, nummer: nr, ort: heft.ort, jetzt: jetzt)')
    einmal(frist,
        r'@Environment(\.calendar) private var kalender',
        'let jetzt = Int64(Date().timeIntervalSince1970) let wert = termin(jetzt) '
        'let ab: Int64? = wert.flatMap { $0.ab > jetzt ? $0.ab : nil }',
        'Text(wert?.ansage(jetzt: jetzt, kalender: kalender) ?? unklar) if let ab {',
        '.accessibilityIdentifier(kennung) .task(id: Wechsel(ab: phase == .active ? ab : nil, anker: anker)) {',
        'guard !Task.isCancelled, phase == .active else { return } anker = Date()',
        'if neu == .active { anker = Date() }',
        'UIApplication.significantTimeChangeNotification)) { _ in anker = Date() }',
        'Sprachfrist(kennung: "wort-termin") { jetzt in journal.worttermin(s, richtung, jetzt: jetzt) }',
        'if bestätigt { Sprachfrist(kennung: "satz-wiederholen") { jetzt in journal.satztermin(s, jetzt: jetzt) }')
    # Der Vorschlag braucht gerade sichtbare Hilfen. Der Eintrag braucht alle in diesem Besuch geöffneten.
    einmal(seite,
        'prüfung.tipp() tippOffen.toggle()',
        'if tippOffen { hinweis("Tipp", aufgabe.tipp, "tipp")',
        'prüfung.vergleichen() lösungOffen.toggle()',
        'if lösungOffen { hinweis("Ein möglicher Weg", aufgabe.beispiel, "lösung") }',
        'let idee = prüfung.vorschlag(zu: aufgabe, tippOffen: tippOffen, beispielOffen: lösungOffen) { '
        'hinweis("Probier das", idee, "idee")',
        'if let art = eigeneAngabe { let eintrag = Kapitelnotiz.Angabe(id: aufgabe.id, art: art, '
        'tipp: prüfung.tippGenutzt, beispiel: prüfung.beispielGesehen, mitgelesen: lesefassungGeöffnet || schrift, '
        'ton: hörprobe.stand, folgehilfe: folge.genutzt, fragetipp: fragetipp.geöffnet)',
        'if let frage = aufgabe.fragetipp {',
        'guard phase == .active else { return } anhalten() fragetipp.wechseln(für: aufgabe) if !fragetipp.sichtbar { fokus = "fragetipp-taste" }',
        'if fragetipp.sichtbar { hinweis("Tipp als Frage", frage, "fragetipp") }',
        '.onChange(of: prüfung.einschätzung) { fragetipp.zudecken()',
        '.accessibilityFocused($fokus, equals: "fragetipp-taste") .accessibilityIdentifier("transfer-fragetipp-taste")',
        'if prüfung.tippGenutzt || prüfung.beispielGesehen || fragetipp.geöffnet {',
        'Button("Angabe eintragen und schliessen") { anhalten() speichern(eintrag) }',
        'if phase != .active { anhalten(); fragetipp.zudecken(); folge.zudecken() }')


GEGENPROBEN = (
    (POST, 'original(spur.nachricht,', 'original(spur.start,'),
    (POST, 'phase, initial: true', 'phase, initial: false'),
    (POST, 'id == "nachricht"', 'id == "beleg"'),
    (POST, 'if offen { geöffnet(spur)', 'if !offen { geöffnet(spur)'),
    (POST, 'übung?.id == wert.id, !ende', 'übung != nil, !ende'),
    (POST, 'guard übung?.id == wert.id else', 'guard übung != nil else'),
    (POST, 'runde.originalGeöffnet(in: spur)', 'runde.musterGeöffnet(in: spur)'),
    (POST, 'text: $entwurf.text', 'text: .constant("")'),
    (POST, 'if übung == nil { entwurf', 'if übung != nil { entwurf'),
    (POST, 'schreibt = false; entwurf.behalten()', 'schreibt = false; entwurf = Nachrichtenentwurf()'),
    (POST, 'if !passt { entwurf.behalten()', 'if passt { entwurf.behalten()'),
    (POST, 'id == entwurf.rückfrage', 'entwurf.rückfrage != nil'),
    (POST, 'wechseln(scroll, verwerfen: id)', 'wechseln(scroll, verwerfen: UUID())'),
    (POST, 'entwurf.wechseln(in: &runde, verwerfen: id)', 'entwurf.wechseln(in: &runde, verwerfen: nil)'),
    (POST, 'case .nachfragen: bewegen(.rückfrage, scroll)', 'case .nachfragen: bewegen(.start, scroll)'),
    (POST, '!v.nachRückmeldung', 'v.nachRückmeldung'),
    (POST, '.nachricht(runde.serie.id, runde.nummer, v)', '.nachricht(runde.serie.id, 0, v)'),
    (POST, 'nummer: nr, ort: heft.ort', 'nummer: runde.nummer, ort: heft.ort'),
    (FRIST, 'kalender: kalender', 'kalender: .current'),
    (FRIST, 'let wert = termin(jetzt)', 'let wert = termin(0)'),
    (FRIST, '$0.ab > jetzt', '$0.ab >= jetzt'),
    (FRIST, 'if neu == .active { anker', 'if neu == .background { anker'),
    (FRIST, 'journal.worttermin(s, richtung, jetzt: jetzt)', 'journal.worttermin(s, richtung, jetzt: 0)'),
    (FRIST, 'journal.satztermin(s, jetzt: jetzt)', 'journal.satztermin(s, jetzt: 0)'),
    (SEITE, 'tippOffen: tippOffen', 'tippOffen: prüfung.tippGenutzt'),
    (SEITE, 'beispielOffen: lösungOffen', 'beispielOffen: prüfung.beispielGesehen'),
    (SEITE, 'tipp: prüfung.tippGenutzt', 'tipp: tippOffen'),
    (SEITE, 'beispiel: prüfung.beispielGesehen', 'beispiel: lösungOffen'),
    (SEITE, 'fragetipp: fragetipp.geöffnet', 'fragetipp: fragetipp.sichtbar'),
    (SEITE, 'if let frage = aufgabe.fragetipp', 'if prüfung.einschätzung == .unsicher, let frage = aufgabe.fragetipp'),
    (SEITE, 'if fragetipp.sichtbar {\n                    hinweis', 'if fragetipp.geöffnet {\n                    hinweis'),
    (SEITE, '.onChange(of: prüfung.einschätzung) {\n                fragetipp.zudecken()', '.onChange(of: prüfung.einschätzung) {'),
    (SEITE, 'fokus = "fragetipp-taste"', 'fokus = "fragetipp"'),
    (SEITE, 'equals: "fragetipp-taste"', 'equals: "fragetipp"'),
    (SEITE, 'anhalten()\n                    fragetipp.wechseln', 'anhalten()\n                    fragetipp.zudecken'),
    (SEITE, 'if phase != .active { anhalten(); fragetipp.zudecken(); folge', 'if phase != .active { anhalten(); folge'),
    (SEITE, 'folgehilfe: folge.genutzt', 'folgehilfe: folge.sichtbar'),
    (SEITE, 'if phase != .active { anhalten(); fragetipp.zudecken(); folge.zudecken()', 'if phase != .active { anhalten(); fragetipp.zudecken(); folge = Kapitelversuch()'),
)


class FortsetzungTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.quellen = laden(WURZEL or Path(__file__).resolve().parents[4])

    def test_anschluesse(self):
        prüfen(self.quellen)

    def test_einzelne_aenderungen(self):
        prüfen(self.quellen)
        for name, alt, neu in GEGENPROBEN:
            with self.subTest(datei=name, stelle=alt):
                self.assertEqual(self.quellen[name].count(alt), 1)
                kopie = dict(self.quellen)
                kopie[name] = kopie[name].replace(alt, neu, 1)
                with self.assertRaises(AssertionError):
                    prüfen(kopie)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("--wurzel", type=Path)
    args, rest = parser.parse_known_args()
    WURZEL = args.wurzel
    unittest.main(argv=[sys.argv[0], *rest])
