import EvidenceKit
import Foundation
import InputKit
import TaskEngine

// Linux-Gegenprobe mit der App-Session. Nur SwiftData und der geschützte
// Zeiger werden ersetzt. Jeder Neustart liest die bestätigten Bytes neu.
enum Phase0ArchiveError: Error {
    case checkpointUnavailable, unconfirmedCommit, keychainWrite(Int32)
}

@MainActor
final class Phase0ArchiveStore {
    struct Loaded {
        let snapshot: Phase0Snapshot
        let uncertainNewerCommit: Bool
    }

    private var confirmed: (Data, Phase0RestoreBinding)?
    private var uncertain = false
    private(set) var writes = 0
    var failure: Phase0ArchiveError?

    func load() throws -> Loaded? {
        guard let (data, binding) = confirmed else { return nil }
        let snapshot = try Phase0Store.restore(data: data, binding: binding)
        return Loaded(snapshot: snapshot, uncertainNewerCommit: uncertain)
    }

    func save(request: Phase0JSON, draft: String) throws -> Phase0Snapshot {
        writes += 1
        let page = Phase0JSON.obj([
            "localFormat": .string("p0-3"), "commitState": .string("committed"),
            "request": request, "draft": .string(draft)
        ])
        let data = try Phase0JCS.canonical(page)
        let binding = try Phase0RestoreBinding(value: .obj([
            "candidate": Phase0Session.candidate,
            "contractSha256": .string(Phase0Contract.contractSha256),
            "inputSha256": .string(try Phase0JCS.hash(request)),
            "transportSha256": .string(try Phase0JCS.hash(page))
        ]))
        let snapshot = try Phase0Store.restore(data: data, binding: binding)
        if let failure {
            switch failure {
            case .checkpointUnavailable: break
            case .unconfirmedCommit, .keychainWrite: uncertain = true
            }
            throw failure
        }
        confirmed = (data, binding)
        uncertain = false
        return snapshot
    }
}

@main
@MainActor
enum StartzahlProbe {
    private struct Abweichung: Error {
        let zeile: Int
        let grund: String
    }

    private static func prüfe(_ ok: Bool, _ grund: String, zeile: Int = #line) throws {
        if !ok { throw Abweichung(zeile: zeile, grund: grund) }
    }

    private static func abgewiesen(_ text: String, _ s: Phase0Session, _ store: Phase0ArchiveStore) throws {
        let alt = s.snapshot
        let vorher = store.writes
        try prüfe(!s.chooseNumber(text), "Unerlaubte Auswahl angenommen")
        try prüfe(store.writes == vorher && s.snapshot == alt && s.draft == alt.draft,
                  "Abweisung hat den Stand verändert")
    }

    private static func spur(_ s: Phase0Session, _ erwartete: [(String, String)]) throws {
        let events = s.events
        let eingaben = events.filter { $0["type"].text == "input.captured" }
        let antworten = events.filter { $0["type"].text == "answer.committed" }
        let rücknahmen = events.filter { $0["type"].text == "response.retracted" }
        try prüfe(eingaben.count == erwartete.count && antworten.count == erwartete.count,
                  "Anzahl Eingaben oder Antworten")
        try prüfe(rücknahmen.count == erwartete.count - 1, "Anzahl Rücknahmen")
        try prüfe(!events.contains { $0["type"].text == "recognition.proposed" },
                  "Lokale Vorschau als Erkennung gespeichert")
        for (i, (modus, text)) in erwartete.enumerated() {
            let eingabe = eingaben[i]["payload"]
            let antwort = antworten[i]["payload"]
            try prüfe(eingaben[i]["actor"].text == "child" && antworten[i]["actor"].text == "child",
                      "Eingabe oder Antwort mit falschem Akteur")
            try prüfe(eingabe["mode"].text == modus && eingabe["text"].text == text,
                      "Eingabeart oder Zeichenfolge verändert")
            try prüfe(antwort["inputId"] == eingabe["inputId"] && antwort["value"].integer == Int(text),
                      "Falsche Zuordnung oder Zahl")
            try prüfe(antwort["origin"].text == "direkt" && !antwort.has("fromRecognitionId"),
                      "Falsche Herkunft der Auswahl")
            if i < rücknahmen.count {
                try prüfe(rücknahmen[i]["payload"]["answerId"] == antwort["answerId"],
                          "Falsche Antwort zurückgenommen")
            }
        }
        try prüfe(s.report.facts["answer.activity"].text == "wahr", "Aktive Antwort fehlt")
        try prüfe(s.report.value["witnesses"]["recognitionEventId"] == .null, "Fremder Erkennungsbeleg")
        if !s.closed {
            try prüfe(s.report.claims.isEmpty && s.report.facts["proof.result.valid"].text == "unbekannt",
                      "Vorzeitige Bewertung")
        }
    }

    private static func zahlenraum() throws {
        let ziffern = (0...9).map { String($0) }
        let zahlen = ziffern + ziffern.flatMap { a in ziffern.map { a + $0 } }
        try prüfe(Set(zahlen).count == 110, "Unvollständige Prüfreihe")
        for text in zahlen {
            let store = Phase0ArchiveStore()
            let s = try Phase0Session(store: store)
            let vorher = store.writes
            try prüfe(s.chooseNumber(text), "Gültige Zahl abgewiesen")
            try prüfe(store.writes == vorher + 1 && s.draft.isEmpty && s.canEdit, "Auswahl nicht atomar")
            try spur(s, [("auswahl", text)])
            s.finish()
            let ziel = Int(text) == 15 ? "attempt.result.correct" : "attempt.result.deviation"
            try prüfe(s.closed && s.report.claims.map { $0["claimId"].text } == [ziel],
                      "Falsche Rückmeldung nach Abgabe")
        }
    }

    private static func korrektur() throws {
        let store = Phase0ArchiveStore()
        let s = try Phase0Session(store: store)
        var blatt = SymbolSheet()
        blatt.preview("1")
        blatt.confirm()
        blatt.add()
        blatt.preview("6")
        blatt.choose("5")
        try prüfe(blatt.confirmedText == nil && s.events.count == 1, "Offene Korrektur übernommen")
        blatt.confirm()
        let zahl = Blattzahl(bestätigt: blatt.confirmedText, ausVorschau: blatt.fields.map(\.previewed),
                             gezeigteLesart: { blatt.fields[$0].shownProposal })
        guard let zahl else { throw Abweichung(zeile: #line, grund: "Bestätigte Zahl fehlt") }
        try prüfe(zahl.text == "15" && zahl.vorschlagBestätigt && zahl.vorschlagKorrigiert,
                  "Bestätigung und Berichtigung nicht getrennt erkannt")
        try prüfe(s.chooseNumber(zahl.text), "Berichtigte Auswahl fehlgeschlagen")
        let neu = try Phase0Session(store: store)
        try prüfe(neu.snapshot == s.snapshot && neu.canEdit, "Auswahl nach Neustart verändert")
        try spur(neu, [("auswahl", "15")])
        neu.finish()
        let fertig = try Phase0Session(store: store)
        try prüfe(fertig.closed && fertig.report.claims.map { $0["claimId"].text } == ["attempt.result.correct"],
                  "Berichtigte Zahl nach Neustart falsch bewertet")
        try abgewiesen("14", fertig, store)
    }

    private static func wechselUndAbbruch() throws {
        let store = Phase0ArchiveStore()
        var s = try Phase0Session(store: store)
        for text in ["", "000", "100", "-1", "+5", "1 ", " 5", "0\n", "1×", "１", "١", "1\u{0}"] {
            try abgewiesen(text, s, store)
        }
        try prüfe(s.chooseNumber("14"), "Erste Auswahl fehlgeschlagen")
        s = try Phase0Session(store: store)
        s.digit(1)
        s.digit(5)
        s = try Phase0Session(store: store)
        try prüfe(s.draft == "15", "Tastenentwurf nach Neustart verloren")
        try abgewiesen("13", s, store)
        s.submit()
        let erste = [("auswahl", "14"), ("ziffernblock", "15")]
        try spur(s, erste)
        s = try Phase0Session(store: store)
        try prüfe(s.chooseNumber("05"), "Wechsel zurück zur Auswahl fehlgeschlagen")
        try prüfe(s.chooseNumber("16"), "Erneute Auswahl fehlgeschlagen")
        let alle = erste + [("auswahl", "05"), ("auswahl", "16")]
        try spur(s, alle)
        let wechsel = s.events.filter { $0["type"].text == "mode.changed" }
        try prüfe(wechsel.map { $0["payload"]["from"].text } == ["auswahl", "ziffernblock"] &&
                  wechsel.map { $0["payload"]["to"].text } == ["ziffernblock", "auswahl"],
                  "Moduswechsel fehlen oder wurden erfunden")
        s.digit(7)
        try prüfe(s.draft == "7", "Offener Entwurf für Abbruch fehlt")
        let vorAbgabe = s.snapshot
        s.finish()
        try prüfe(s.snapshot == vorAbgabe && s.draft == "7" && !s.closed,
                  "Nicht bestätigter Tastenentwurf wurde bei der Abgabe verworfen")
        s.finish(aborted: true)
        s = try Phase0Session(store: store)
        try prüfe(s.closed && s.draft.isEmpty && s.report.claims.isEmpty &&
                  s.report.facts["attempt.submitted"].text == "falsch", "Abbruch nach Neustart inkonsistent")
        try spur(s, alle)
        try abgewiesen("15", s, store)
    }

    private static func schreibfehler() throws {
        for fehler in [Phase0ArchiveError.checkpointUnavailable, .unconfirmedCommit, .keychainWrite(-1)] {
            let store = Phase0ArchiveStore()
            let s = try Phase0Session(store: store)
            try prüfe(s.chooseNumber("14"), "Erste Antwort fehlt")
            let alt = s.snapshot
            store.failure = fehler
            try prüfe(!s.chooseNumber("15") && s.errorText != nil && s.snapshot == alt,
                      "Fehlgeschlagene Ersetzung als übernommen gemeldet")
            store.failure = nil
            let neu = try Phase0Session(store: store)
            try prüfe(neu.snapshot == alt, "Letzte bestätigte Antwort nach Fehler verloren")
            switch fehler {
            case .checkpointUnavailable:
                try prüfe(s.canEdit && s.chooseNumber("15") && s.errorText == nil, "Wiederholung gesperrt")
                try spur(s, [("auswahl", "14"), ("auswahl", "15")])
            case .unconfirmedCommit, .keychainWrite:
                try prüfe(s.requiresNewContext && neu.requiresNewContext, "Unsichere Seite freigegeben")
                try abgewiesen("15", s, store)
                try abgewiesen("15", neu, store)
                neu.newAttempt()
                try prüfe(neu.canEdit && neu.chooseNumber("15"), "Neuer Versuch weiterhin gesperrt")
                try spur(neu, [("auswahl", "15")])
            }
        }
    }

    static func main() throws {
        try zahlenraum()
        try korrektur()
        try wechselUndAbbruch()
        try schreibfehler()
        print("Schreibprobe bestanden – 110 Zahlen, Berichtigung 16 → 15 als Auswahl, Moduswechsel, Rücknahmen, Neustart, Abbruch und drei Speicherfehler. Session und EvidenceKit mit Speicherdoppel.")
    }
}
