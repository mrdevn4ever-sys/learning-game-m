import Foundation
import InputKit
#if canImport(CoreML)
@preconcurrency import CoreML
#endif

/// Nur eine Vorschau. Die Formprüfung muss selbst ein Zeichen liefern.
/// Das Raster kann eine widersprüchliche Lesart zur Rückfrage machen.
@MainActor
public enum Schriftleser {
    public static func vorschlag(_ input: StrokeInput, expected: ExpectedSymbols) -> String? {
        guard let text = SymbolReader().suggest(input, expected: expected),
              let spur = Schriftraster.spur(input) else { return nil }
        let lokal = Schriftraster.vergleich(spur)
        let offen = Schriftraster.widerspruch(text, lokal, expected)
        if let werte = ausführen(spur), gleichwertig(werte, lokal) {
            // Selbst an einer Rundungsgrenze dieselbe Rückfrage vor und
            // nach dem Laden. Eine Abweichung liefert nie eine neue Lesart.
            let neu = Schriftraster.widerspruch(text, werte, expected)
            if neu == offen { return neu ? nil : text }
        }
        return offen ? nil : text
    }

    static func gleichwertig(_ a: [Float], _ b: [Float]) -> Bool {
        a.count == Schriftraster.gewichte.count && a.count == b.count &&
            zip(a, b).allSatisfy { abs($0 - $1) < 0.001 }
    }

    #if canImport(CoreML)
    private static var modell: MLModel?
    private static var vorgang: Task<Bool, Never>?
    #endif

    @discardableResult
    public static func vorbereiten() async -> Bool {
        #if canImport(CoreML)
        if modell != nil { return true }
        if let vorgang { return await vorgang.value }
        let laden = Task { @MainActor in
            do {
                let quelle = try MLModelAsset(specification: Schreibnetz.daten())
                let konfiguration = MLModelConfiguration()
                konfiguration.computeUnits = .cpuOnly
                modell = try await MLModel.load(asset: quelle, configuration: konfiguration)
                return true
            } catch { return false }
        }
        vorgang = laden
        let bereit = await laden.value
        vorgang = nil
        return bereit
        #else
        return false
        #endif
    }

    static func ausführen(_ spur: [Float]) -> [Float]? {
        #if canImport(CoreML)
        guard let modell, spur.count == Schriftraster.breite else { return nil }
        do {
            let daten = try MLMultiArray(shape: [NSNumber(value: spur.count)], dataType: .double)
            for i in spur.indices { daten[i] = NSNumber(value: spur[i]) }
            let quelle = try MLDictionaryFeatureProvider(dictionary: ["spur": MLFeatureValue(multiArray: daten)])
            let antwort = try modell.prediction(from: quelle)
            guard let werte = antwort.featureValue(for: "werte")?.multiArrayValue,
                  werte.count == Schriftraster.gewichte.count else { return nil }
            return (0..<werte.count).map { werte[$0].floatValue }
        } catch { return nil }
        #else
        return nil
        #endif
    }
}

/// Core-ML-Format, Spezifikation 1. Eine lineare Schicht ohne Bias.
/// Die Gewichte kommen direkt aus den festen offenen Vorlagen. Die
/// Spezifikation enthält keine Nutzereingabe und braucht keine Datei.
/// Schema siehe apple/coremltools, mlmodel/format/{Model,FeatureTypes,NeuralNetwork}.proto.
enum Schreibnetz {
    private static func zahl(_ wert: Int) -> [UInt8] {
        var rest = wert
        var bytes: [UInt8] = []
        while rest >= 128 {
            bytes.append(UInt8(rest & 127) | 128)
            rest >>= 7
        }
        return bytes + [UInt8(rest)]
    }

    private static func nummer(_ feld: Int, _ wert: Int) -> [UInt8] {
        zahl(feld * 8) + zahl(wert)
    }

    private static func block(_ feld: Int, _ daten: [UInt8]) -> [UInt8] {
        zahl(feld * 8 + 2) + zahl(daten.count) + daten
    }

    private static func vektor(_ name: String, _ länge: Int) -> [UInt8] {
        let form = block(1, zahl(länge)) + nummer(2, 65600)
        return block(1, Array(name.utf8)) + block(3, block(5, form))
    }

    static func daten() -> Data {
        let m = Schriftraster.breite, n = Schriftraster.gewichte.count
        let beschreibung = block(1, vektor("spur", m)) + block(10, vektor("werte", n))
        var bytes: [UInt8] = []
        for zeile in Schriftraster.gewichte {
            for wert in zeile {
                withUnsafeBytes(of: wert.bitPattern.littleEndian) { bytes.append(contentsOf: $0) }
            }
        }
        let matrix = nummer(1, m) + nummer(2, n) + block(20, block(1, bytes))
        var schicht = block(1, Array("vergleich".utf8))
        schicht += block(2, Array("spur".utf8))
        schicht += block(3, Array("werte".utf8))
        schicht += block(140, matrix)
        return Data(nummer(1, 1) + block(2, beschreibung) + block(500, block(1, schicht)))
    }
}
