import SwiftUI
import TaskEngine

@MainActor
struct LegeprobeView: View {
    let punkte: Bool
    @State private var auswahl: Legeprobe.Runde
    @State private var offen = false
    @State private var blätter = Legeprobe.Runde.allCases.map { Legeblatt($0) }

    init(punkte: Bool) {
        self.punkte = punkte
        _auswahl = State(initialValue: punkte ? .punkte : .knöpfe)
    }

    var body: some View {
        DisclosureGroup("Mit Plättchen oder mit einer Zahl", isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Aufgabe", selection: $auswahl) {
                    if punkte {
                        Text("7 + 5").tag(Legeprobe.Runde.punkte)
                        Text("8 + 6").tag(Legeprobe.Runde.anschluss)
                    } else {
                        Text("8 + 7").tag(Legeprobe.Runde.knöpfe)
                        Text("9 + 6").tag(Legeprobe.Runde.wechsel)
                        Text("Im Zug").tag(Legeprobe.Runde.zug)
                    }
                }.pickerStyle(.menu).accessibilityIdentifier("legeprobe-aufgabe")
                Plättchenblatt(blatt: $blätter[auswahl.rawValue]).id(auswahl.rawValue)
            }.padding(.vertical, 10)
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
    }
}

private struct Legeblatt {
    var bild: Legeprobe
    var antwort = ""
    var vergleich: Legeprobe.Vergleich?
    init(_ runde: Legeprobe.Runde) { bild = Legeprobe(runde) }
}

@MainActor
private struct Plättchenblatt: View {
    @Binding var blatt: Legeblatt
    private var bild: Legeprobe { blatt.bild }
    @AccessibilityFocusState private var rückmeldung: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(bild.runde.auftrag).font(.headline).accessibilityIdentifier("legeprobe-auftrag")
            Text("Lege die erste Menge mit Kreisen und die zweite mit Vierecken. Oder gib nur eine Zahl ein.")
            Stepper("Kreise · \(bild.kreise)", value: Binding(
                get: { bild.kreise }, set: { wert in ändere { $0.lege(kreise: wert, ecken: $0.ecken) } }
            ), in: 0...10)
            gruppe(anzahl: bild.oben, kreise: min(bild.oben, bild.kreise), name: "Oben")
            Stepper("Vierecke · \(bild.ecken)", value: Binding(
                get: { bild.ecken }, set: { wert in ändere { $0.lege(kreise: $0.kreise, ecken: wert) } }
            ), in: 0...10)
            gruppe(anzahl: bild.unten, kreise: max(0, -bild.verschoben), name: "Unten")
            if bild.daneben > 0 {
                Text("Daneben")
                gruppe(anzahl: bild.daneben, kreise: bild.daneben, name: "Daneben")
            }
            if bild.mengenPassen { umlegen }
            TextField("Wie viele zusammen?", text: Binding(get: { blatt.antwort }, set: {
                blatt.antwort = String($0.prefix(10))
                blatt.vergleich = nil
            }))
            .keyboardType(.numberPad).textFieldStyle(.roundedBorder)
            .accessibilityIdentifier("legeprobe-zahl")
            Button("Bild oder Zahl prüfen") {
                blatt.vergleich = bild.prüfen(blatt.antwort)
                rückmeldung = true
            }.buttonStyle(.borderedProminent).frame(minHeight: 44)
            .accessibilityIdentifier("legeprobe-prüfen")
            if let geprüft = blatt.vergleich {
                Text(geprüft.text).font(.headline).fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($rückmeldung).accessibilityIdentifier("legeprobe-vergleich")
            }
            Button("Diese Aufgabe leeren") { blatt = Legeblatt(bild.runde) }.frame(minHeight: 44)
        }
    }

    private func ändere(_ aktion: (inout Legeprobe) -> Void) {
        var neu = blatt.bild
        aktion(&neu)
        blatt.bild = neu
        blatt.vergleich = nil
    }

    private var umlegen: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button("Eins nach oben") { ändere { $0.hoch() } }.disabled(!bild.kannHoch)
            Button("Eins nach unten") { ändere { $0.runter() } }.disabled(!bild.kannRunter)
            Button("Einen Kreis danebenlegen") { ändere { $0.abtrennen() } }.disabled(!bild.kannTrennen)
            Button("Ursprüngliche Gruppen zeigen") { ändere { $0.zurücklegen() } }
        }.buttonStyle(.bordered).controlSize(.large)
    }

    private func gruppe(anzahl: Int, kreise: Int, name: String) -> some View {
        VStack(spacing: 5) {
            ForEach(0..<2, id: \.self) { zeile in
                HStack(spacing: 6) {
                    ForEach(0..<5, id: \.self) { spalte in
                        let i = zeile * 5 + spalte
                        Image(systemName: i >= anzahl ? "square.dashed" : (i < kreise ? "circle.fill" : "square.fill"))
                            .resizable().scaledToFit().frame(width: 23, height: 23)
                            .foregroundStyle(i >= anzahl ? Color.secondary : (i < kreise ? Color.red : Color.blue))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name) · \(kreise) Kreise und \(anzahl - kreise) Vierecke")
    }
}
