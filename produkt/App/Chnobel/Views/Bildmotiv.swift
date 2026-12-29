import SwiftUI
import TaskEngine

/// Die Motive bleiben in einem eigenen hellen Bildfeld, auch im Dunkelmodus.
/// Die Bedeutung für VoiceOver bestimmt das jeweilige Lernziel.
@MainActor
struct Bildmotiv: View {
    let id: String
    let seite: CGFloat

    var body: some View {
        Canvas { kontext, grösse in
            let faktor = min(grösse.width, grösse.height) / 100
            kontext.scaleBy(x: faktor, y: faktor)
            if let bild = Bildwort.finden(id), bild.gruppe < 4 {
                BildweltNatur.zeichne(id, in: &kontext)
            } else {
                BildweltAlltag.zeichne(id, in: &kontext)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: seite, maxHeight: seite)
        .background(Color(red: 1, green: 0.972, blue: 0.91), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityHidden(true)
    }
}

@MainActor
struct BilderEinstieg: View {
    let weiter: Bool
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        let stapel = schrift.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 9))
        stapel {
            HStack(spacing: 2) {
                Bildmotiv(id: "katze", seite: 48)
                Bildmotiv(id: "apfel", seite: 48)
            }.frame(width: 98, height: 48)
            Text(weiter ? "Bilder weiterspielen" : "Bilder entdecken")
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
            Image(systemName: weiter ? "play.fill" : "chevron.right").accessibilityHidden(true)
        }
        .padding(.vertical, 3)
    }
}

@MainActor
struct Bildbeispiel: View {
    let spiel: Bildheft.Spiel
    let gruppe: Int

    private var motive: (String, String) { gruppe == 0 ? ("apfel", "banane") : ("katze", "fisch") }
    private var erklärt: String {
        let a = Bildwort.finden(motive.0)?.wort ?? ""
        let b = Bildwort.finden(motive.1)?.wort ?? ""
        switch spiel {
        case .paar: return "Beispiel. Zweimal das gleiche Bild. \(a), \(a)."
        case .menge: return "Beispiel. Zwei Punkte und zwei Bilder sind gleich viele."
        case .reihe: return "Beispiel. \(a), \(b), \(a), \(b). Dann wieder \(a)."
        case .rätsel: return "Beispiel. " + (Bildwort.finden(motive.0)?.merkmal ?? "") + " Das ist " + a + "."
        case .satz(let fach):
            guard let bild = Bildwort.finden(motive.0), let satz = Bildsatz.finden(bild, fach, erneut: false) else { return "" }
            return "Beispiel. " + satz.text + " Das ist " + a + "."
        case .wort(.deutsch): return "Beispiel. Zum Wort «" + a + "» passt das Bild mit diesem Namen."
        case .wort(let fach): return "Beispiel. " + (Bildwort.finden(motive.0)?.name(fach) ?? "") + " bedeutet " + a + "."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("So geht es", systemImage: "lightbulb.fill").font(.subheadline.bold())
            HStack(spacing: 5) {
                switch spiel {
                case .paar: Bildmotiv(id: motive.0, seite: 56)
                case .menge:
                    HStack(spacing: 5) {
                        Circle().frame(width: 16, height: 16)
                        Circle().frame(width: 16, height: 16)
                    }
                case .reihe:
                    ForEach(0..<4, id: \.self) { i in
                        Bildmotiv(id: i % 2 == 0 ? motive.0 : motive.1, seite: 41)
                    }
                case .satz(let sprache):
                    if let bild = Bildwort.finden(motive.0), let satz = Bildsatz.finden(bild, sprache, erneut: false) {
                        Text(satz.text).fixedSize(horizontal: false, vertical: true)
                            .environment(\.locale, sprache.sprachort)
                    }
                case .wort(let sprache):
                    Text(Bildwort.finden(motive.0)?.name(sprache) ?? "").font(.headline)
                case .rätsel:
                    Text(Bildwort.finden(motive.0)?.merkmal ?? "").fixedSize(horizontal: false, vertical: true)
                }
                Image(systemName: "arrow.right").font(.headline)
                Bildmotiv(id: motive.0, seite: 56)
                if spiel == .menge { Bildmotiv(id: motive.0, seite: 56) }
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(12)
        .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .ignore).accessibilityLabel(Text(erklärt))
    }
}

@MainActor
struct Punkterahmen: View {
    let anzahl: Int
    let zählen: Bool
    @State private var markiert = Set<Int>()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(0..<2, id: \.self) { zeile in
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { spalte in
                        punkt(3 * zeile + spalte)
                    }
                }
            }
            if zählen {
                Text("Gezählt · \(markiert.count)").font(.headline)
                    .accessibilityIdentifier("bildweg-gezaehlt")
            }
        }
    }

    @ViewBuilder private func punkt(_ i: Int) -> some View {
        if i < anzahl {
            if zählen {
                Button {
                    if !markiert.insert(i).inserted { markiert.remove(i) }
                } label: {
                    Image(systemName: markiert.contains(i) ? "checkmark.circle.fill" : "circle.fill")
                        .resizable().scaledToFit().frame(width: 31, height: 31)
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Punkt \(i + 1)")
                .accessibilityValue(markiert.contains(i) ? "Gezählt" : "Noch nicht gezählt")
                .accessibilityIdentifier("bildweg-punkt-\(i)")
            } else {
                Circle().fill(Color.primary).frame(width: 31, height: 31).frame(width: 48, height: 48)
                    .accessibilityElement(children: .ignore).accessibilityLabel("Punkt")
            }
        } else {
            RoundedRectangle(cornerRadius: 9).fill(Color.secondary.opacity(0.10))
                .frame(width: 48, height: 48).accessibilityHidden(true)
        }
    }
}

@MainActor
struct Bildreihe: View {
    let karte: Bildheft.Karte
    let gruppiert: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if gruppiert {
                ForEach(0..<3, id: \.self) { zeile in
                    HStack(spacing: 4) {
                        ForEach(0..<karte.takt, id: \.self) { spalte in
                            stelle(zeile * karte.takt + spalte)
                        }
                    }.padding(6)
                    .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                }
            } else {
                HStack(spacing: 2) {
                    ForEach(0...karte.folge.count, id: \.self) { i in stelle(i) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(karte.vorlage))
    }

    @ViewBuilder private func stelle(_ i: Int) -> some View {
        if karte.folge.indices.contains(i) {
            Bildmotiv(id: karte.folge[i].id, seite: 68)
        } else if i == karte.folge.count {
            Image(systemName: "questionmark.square.dashed")
                .resizable().scaledToFit().frame(maxWidth: 44, maxHeight: 44)
        }
    }
}

@MainActor
struct Bildmenge: View {
    let option: Bildheft.Wahl
    let rahmen: Bool

    var body: some View {
        if option.anzahl == 1 && !rahmen {
            Bildmotiv(id: option.bild.id, seite: 146)
        } else {
            let spalten = rahmen ? 3 : 2
            VStack(spacing: 3) {
                ForEach(0..<(6 / spalten), id: \.self) { zeile in
                    HStack(spacing: 3) {
                        ForEach(0..<spalten, id: \.self) { spalte in
                            let i = spalten * zeile + spalte
                            if i < option.anzahl {
                                Bildmotiv(id: option.bild.id, seite: 48)
                            } else {
                                Color.clear.aspectRatio(1, contentMode: .fit).frame(maxWidth: 48, maxHeight: 48)
                            }
                        }
                    }
                }
            }.accessibilityHidden(true)
        }
    }
}
