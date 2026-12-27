import SwiftUI

/// Je zwei Blickpunkte auf die jeweilige Geschichte. Die Figuren und
/// Gegenstände bleiben auch bei verändertem Farbsehen unterscheidbar.
struct Sprachbilder: View {
    let code: String
    @Environment(\.dynamicTypeSize) private var schrift

    private var beschreibung: [String] {
        switch code {
        case "FS1E.2.A.2.b": [
            "Am Rand einer Pfütze wartet eine Ameise. Ein Papierboot nähert sich.",
            "Die Ameise steht an Bord. Ein grosser Tropfen fällt auf das Wasser."
        ]
        case "FS1F.2.A.2.b": [
            "Zwei lange Ohren als riesiger Schatten an der Wand.",
            "Ein kleines Kaninchen springt auf das Bett. Die Lampe leuchtet."
        ]
        case "FS2E.2.A.2.b": [
            "Auf einer Buchseite ist eine kleine geschlossene Tür.",
            "Durch die offene Tür sieht man einen Strand am Meer."
        ]
        case "FS2F.2.A.2.b": [
            "Auf Papier sind ein Fisch und Wellen gezeichnet. Ein Wasserglas steht daneben.",
            "Der Fisch schwimmt jetzt zwischen kleinen Blasen im Glas."
        ]
        default: []
        }
    }

    @ViewBuilder var body: some View {
        if !beschreibung.isEmpty {
            let layout = schrift.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
            layout {
                ForEach(beschreibung.indices, id: \.self) { i in
                    Canvas { kontext, grösse in
                        let mass = min(grösse.width / 220, grösse.height / 160)
                        kontext.scaleBy(x: mass, y: mass)
                        let bild = Szene(k: kontext, ende: i == 1)
                        switch code {
                        case "FS1E.2.A.2.b": bild.pfütze()
                        case "FS1F.2.A.2.b": bild.zimmer()
                        case "FS2E.2.A.2.b": bild.buch()
                        default: bild.fisch()
                        }
                    }
                    .aspectRatio(1.375, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Bild \(i + 1). " + beschreibung[i])
                    .accessibilityIdentifier("sprachbild-\(i)")
                }
            }
        }
    }
}

private struct Szene {
    let k: GraphicsContext
    let ende: Bool
    let tinte = Color(red: 0.09, green: 0.15, blue: 0.28)
    let wasser = Color(red: 0.22, green: 0.74, blue: 0.84)
    let tag = Color(red: 0.93, green: 0.97, blue: 1)
    let sand = Color(red: 1, green: 0.86, blue: 0.61)

    func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ farbe: Color) {
        k.fill(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), with: .color(farbe))
    }
    func feld(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ farbe: Color, _ radius: CGFloat = 0) {
        k.fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius), with: .color(farbe))
    }
    func pfad(_ punkte: [(CGFloat, CGFloat)], _ farbe: Color, _ breite: CGFloat = 0) {
        var p = Path()
        for (i, punkt) in punkte.enumerated() {
            let ort = CGPoint(x: punkt.0, y: punkt.1)
            if i == 0 { p.move(to: ort) } else { p.addLine(to: ort) }
        }
        if breite == 0 { p.closeSubpath(); k.fill(p, with: .color(farbe)) }
        else { k.stroke(p, with: .color(farbe), style: StrokeStyle(lineWidth: breite, lineCap: .round, lineJoin: .round)) }
    }

    func pfütze() {
        feld(0, 0, 220, 160, tag)
        feld(0, 87, 220, 80, sand)
        oval(ende ? -30 : 52, 77, 260, 72, wasser)
        pfad([(89, 130), (124, 130)], .white, 3)
        pfad([(154, 123), (168, 123)], .white, 2)
        for i in 0...2 {
            let x = CGFloat(15 + i * 15)
            pfad([(x, 52), (x + 5, 79), (x + 13, 63)], .green, 4)
        }
        let x: CGFloat = ende ? 66 : 108
        pfad([(x + 11, 92), (x + 48, 47), (x + 78, 92)], .white)
        pfad([(x + 48, 47), (x + 42, 88), (x + 78, 92)], sand)
        pfad([(x, 71), (x + 42, 87), (x + 96, 70), (x + 75, 108), (x + 23, 108)], .orange)
        pfad([(x, 71), (x + 42, 87), (x + 75, 108), (x + 23, 108)], .red)
        let a: CGFloat = ende ? 82 : 11, b: CGFloat = ende ? 57 : 88
        for i in 0...2 {
            let d = a + CGFloat(6 + i * 9)
            pfad([(d, b + 15), (d + 4, b + 6), (d + 10, b + 15)], tinte, 2)
        }
        oval(a, b, 15, 11, tinte)
        oval(a + 13, b + 1, 10, 9, tinte)
        oval(a + 21, b - 4, 13, 13, tinte)
        oval(a + 28, b - 1, 3, 3, .white)
        pfad([(a + 22, b - 12), (a + 27, b - 2), (a + 34, b - 12)], tinte, 2)
        if ende {
            pfad([(176, 10), (166, 34), (186, 34)], .blue)
            oval(166, 25, 20, 20, .blue)
            oval(170, 31, 4, 6, .white)
            pfad([(181, 63), (191, 50)], tinte, 2)
            pfad([(189, 70), (203, 64)], tinte, 2)
        }
    }

    func zimmer() {
        feld(0, 0, 220, 160, ende ? sand : Color(red: 0.28, green: 0.34, blue: 0.52))
        feld(0, 132, 220, 28, tinte)
        feld(19, 77, 15, 70, .brown, 5)
        feld(33, 110, 162, 21, .brown, 4)
        feld(180, 126, 9, 21, .brown)
        feld(32, 97, 163, 20, ende ? .white : .gray, 8)
        oval(32, 86, 56, 18, ende ? .white : .gray)
        feld(88, 95, 110, 29, ende ? wasser : tinte, 7)
        if ende {
            oval(9, 4, 80, 80, .yellow)
            feld(46, 33, 6, 62, tinte)
            pfad([(28, 25), (69, 25), (80, 60), (17, 60)], .orange)
            oval(124, 89, 47, 6, tinte.opacity(0.25))
            oval(114, 53, 17, 17, .white)
            oval(121, 46, 42, 29, .white)
            oval(147, 37, 29, 30, .white)
            oval(148, 9, 9, 39, .white)
            oval(160, 13, 9, 35, .white)
            oval(150, 14, 4, 24, .pink)
            oval(162, 18, 4, 20, .pink)
            oval(164, 45, 5, 5, tinte)
            oval(173, 52, 5, 4, .pink)
            pfad([(115, 71), (104, 75)], tinte, 2)
            pfad([(120, 77), (111, 83)], tinte, 2)
        } else {
            oval(86, 9, 25, 82, tinte)
            oval(124, 4, 24, 80, tinte)
            oval(70, 57, 99, 76, tinte)
        }
    }

    func buch() {
        feld(0, 0, 220, 160, wasser)
        feld(10, 21, 200, 128, tinte, 8)
        feld(16, 14, 94, 125, .white, 9)
        feld(111, 14, 92, 125, tag, 9)
        for i in 0..<7 {
            feld(29, CGFloat(34 + i * 13), i == 6 ? 39 : 63, 4, tinte.opacity(0.5), 2)
        }
        feld(127, 36, 60, 90, tinte, 5)
        if ende {
            feld(132, 42, 50, 79, wasser)
            oval(161, 48, 15, 15, .yellow)
            feld(132, 73, 50, 48, .blue)
            pfad([(132, 108), (182, 89), (182, 121), (132, 121)], sand)
            pfad([(132, 108), (182, 89)], .white, 3)
            pfad([(132, 42), (100, 25), (100, 132), (132, 121)], .orange)
            oval(105, 74, 7, 7, tinte)
        } else {
            feld(132, 42, 50, 79, .orange, 2)
            feld(140, 48, 34, 26, sand, 4)
            oval(169, 81, 8, 8, tinte)
        }
    }

    func fisch() {
        feld(0, 0, 220, 160, sand)
        feld(12, 24, 107, 116, .white, 4)
        for i in 0...2 {
            let y = CGFloat(61 + 27 * i)
            pfad([(22, y), (43, y - 7), (65, y), (87, y - 7), (109, y)], .blue, 3)
        }
        pfad([(129, 39), (210, 39), (199, 135), (141, 135)], tag)
        pfad([(135, 59), (204, 59), (195, 130), (145, 130)], wasser)
        pfad([(129, 39), (141, 135), (199, 135), (210, 39)], tinte, 3)
        let x: CGFloat = ende ? 144 : 38, y: CGFloat = ende ? 92 : 65
        pfad([(x, y), (x + 21, y + 10), (x, y + 23)], .red)
        oval(x + 11, y, 39, 23, .orange)
        oval(x + 38, y + 5, 6, 6, tinte)
        if ende {
            oval(183, 79, 9, 9, .white)
            oval(190, 68, 6, 6, .white)
        }
    }
}
