import SwiftUI

/// Eigene Motive im quadratischen Zeichenraum von 0 bis 100.
/// Konturen und Silhouetten tragen die Merkmale auch ohne Farbe.
@MainActor
enum BildweltAlltag {
    static func zeichne(_ id: String, in c: inout GraphicsContext) {
        var bild = Zeichnung(c: c)
        switch id {
        case "buch": bild.buch()
        case "stift": bild.stift()
        case "schere": bild.schere()
        case "lineal": bild.lineal()
        case "rucksack": bild.rucksack()
        case "pinsel": bild.pinsel()
        case "haus": bild.haus()
        case "stuhl": bild.stuhl()
        case "tisch": bild.tisch()
        case "bett": bild.bett()
        case "lampe": bild.lampe()
        case "uhr": bild.uhr()
        case "velo": bild.velo()
        case "bus": bild.bus()
        case "zug": bild.zug()
        case "auto": bild.auto()
        case "schiff": bild.schiff()
        case "flugzeug": bild.flugzeug()
        case "ball": bild.ball()
        case "trommel": bild.trommel()
        case "gitarre": bild.gitarre()
        case "drachen": bild.drachen()
        case "puzzle": bild.puzzle()
        case "wuerfel": bild.wuerfel()
        default: return
        }
        c = bild.c
    }

    private enum Ton: Int {
        case tinte = 0x203449, papier = 0xFFF5D9, weiss = 0xFFFFFF, sand = 0xF1C988
        case gelb = 0xFFD154, orange = 0xFF924D, rot = 0xF46458, dunkelrot = 0xCD4853
        case türkis = 0x55CCBD, petrol = 0x208886, grün = 0x85C95E, violett = 0xA996EF
        case blau = 0x66BCF6, meer = 0x3983BD, himmel = 0xBEEBFF, stahl = 0x86A4BC
        case holz = 0xCD8448, nuss = 0x975639

        var farbe: Color {
            let r = Double((rawValue >> 16) & 255) / 255
            let g = Double((rawValue >> 8) & 255) / 255
            let b = Double(rawValue & 255) / 255
            return Color(red: r, green: g, blue: b)
        }
    }

    /// Absolute Pfadbefehle wie in SVG. Die letzten beiden Werte sind jeweils der Zielpunkt.
    private enum Zug {
        case m(CGFloat, CGFloat)
        case l(CGFloat, CGFloat)
        case q(CGFloat, CGFloat, CGFloat, CGFloat)
        case c(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
        case z
    }

    private struct Zeichnung {
        var c: GraphicsContext

        private func pfad(_ züge: [Zug]) -> Path {
            var p = Path()
            for zug in züge {
                switch zug {
                case .m(let x, let y): p.move(to: CGPoint(x: x, y: y))
                case .l(let x, let y): p.addLine(to: CGPoint(x: x, y: y))
                case .q(let u, let v, let x, let y):
                    p.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: u, y: v))
                case .c(let a, let b, let u, let v, let x, let y):
                    p.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: a, y: b), control2: CGPoint(x: u, y: v))
                case .z: p.closeSubpath()
                }
            }
            return p
        }

        private mutating func strich(_ p: Path, _ breite: CGFloat, _ ton: Ton) {
            guard breite > 0 else { return }
            let stil = StrokeStyle(lineWidth: breite, lineCap: .round, lineJoin: .round)
            c.stroke(p, with: .color(ton.farbe), style: stil)
        }

        private mutating func fläche(_ p: Path, _ ton: Ton, _ rand: CGFloat) {
            c.fill(p, with: .color(ton.farbe))
            strich(p, rand, .tinte)
        }

        private mutating func linie(_ züge: [Zug], _ breite: CGFloat = 3, _ ton: Ton = .tinte) {
            strich(pfad(züge), breite, ton)
        }

        private mutating func form(_ ton: Ton, _ züge: [Zug], _ rand: CGFloat = 3) {
            fläche(pfad(züge), ton, rand)
        }

        private mutating func kasten(_ ton: Ton, _ x: CGFloat, _ y: CGFloat, _ b: CGFloat, _ h: CGFloat,
                                     _ radius: CGFloat, _ rand: CGFloat = 3) {
            let rahmen = CGRect(x: x, y: y, width: b, height: h)
            fläche(Path(roundedRect: rahmen, cornerRadius: radius), ton, rand)
        }

        private mutating func oval(_ ton: Ton, _ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ rand: CGFloat = 3) {
            let rahmen = CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)
            fläche(Path(ellipseIn: rahmen), ton, rand)
        }

        private mutating func punkt(_ ton: Ton, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ rand: CGFloat = 0) {
            oval(ton, x, y, r, r, rand)
        }

        // MARK: Schule

        mutating func buch() {
            form(.meer, [.m(10, 25), .q(33, 21, 50, 30), .q(67, 21, 90, 25),
                         .q(92, 25, 92, 29), .l(92, 79), .q(70, 75, 54, 84),
                         .l(46, 84), .q(30, 75, 8, 79), .l(8, 29), .q(8, 25, 10, 25), .z])
            form(.papier, [.m(13, 18), .q(34, 13, 50, 24), .q(66, 13, 87, 18), .l(87, 72),
                           .q(65, 68, 50, 79), .q(35, 68, 13, 72), .z])
            linie([.m(50, 24), .l(50, 77)], 2.5)
            for y: CGFloat in [32, 42, 52] {
                linie([.m(21, y), .q(30, y - 1, 42, y + 4)], 2.7, .stahl)
                linie([.m(58, y + 4), .q(70, y - 1, 79, y)], 2.7, .stahl)
            }
            form(.rot, [.m(63, 18), .l(74, 16.5), .l(74, 41), .l(68.5, 36), .l(63, 42), .z], 2.5)
        }

        mutating func stift() {
            form(.sand, [.m(10, 90), .l(18, 61), .l(66, 13), .l(87, 34), .l(39, 82), .z])
            form(.gelb, [.m(18, 61), .l(66, 13), .l(87, 34), .l(39, 82),
                         .q(40, 75, 32, 75), .q(33, 67, 25, 68), .q(26, 61, 18, 61), .z])
            linie([.m(28, 63), .l(63, 28)], 4, .papier)
            linie([.m(36, 72), .l(75, 33)], 5, .orange)
            form(.rot, [.m(63, 16), .l(68, 11), .q(74, 5, 81, 12), .l(88, 19),
                        .q(95, 26, 89, 32), .l(84, 37), .z])
            form(.himmel, [.m(56, 23), .l(64, 15), .l(85, 36), .l(77, 44), .z])
            linie([.m(62, 23), .l(77, 38)], 2, .stahl)
            form(.tinte, [.m(10, 90), .l(14, 77), .q(20, 79, 23, 86), .z], 1)
        }

        mutating func schere() {
            form(.stahl, [.m(28, 65), .l(69, 13), .q(74, 6, 75, 15),
                          .q(76, 34, 56, 54), .l(36, 72), .z])
            form(.himmel, [.m(72, 65), .l(31, 13), .q(26, 6, 25, 15),
                           .q(24, 34, 44, 54), .l(64, 72), .z])
            linie([.m(31, 23), .q(33, 31, 40, 38)], 3, .weiss)
            punkt(.gelb, 50, 47, 4, 2.5)
            for x: CGFloat in [26, 74] {
                let ring = Path(ellipseIn: CGRect(x: x - 12, y: 62, width: 24, height: 25))
                strich(ring, 11, .tinte)
                strich(ring, 5.5, x == 26 ? .rot : .orange)
            }
        }

        mutating func lineal() {
            form(.orange, [.m(8, 59), .l(70, 10), .l(92, 38), .l(92, 43), .l(30, 92), .l(8, 64), .z])
            form(.gelb, [.m(8, 59), .l(70, 10), .l(92, 38), .l(30, 87), .z])
            linie([.m(31, 79), .l(69, 49)], 3.5, .papier)
            for i in 1...9 {
                let x = 8 + CGFloat(i) * 6.2
                let y = 59 - CGFloat(i) * 4.9
                let länge: CGFloat = i.isMultiple(of: 2) ? 6 : 10
                linie([.m(x, y), .l(x + länge * 0.79, y + länge)], 2.6)
            }
            punkt(.papier, 78, 37, 4.2, 2.3)
        }

        mutating func rucksack() {
            linie([.m(39, 23), .c(39, 6, 61, 6, 61, 23)], 7)
            kasten(.meer, 10, 52, 80, 30, 8)
            kasten(.blau, 19, 18, 62, 72, 17)
            linie([.m(27, 48), .l(27, 39), .q(27, 26, 41, 26), .l(58, 26),
                   .q(73, 26, 73, 40), .l(73, 48)], 3)
            linie([.m(34, 32), .l(49, 32)], 3, .himmel)
            kasten(.rot, 22, 39, 10, 14, 4, 2.4)
            kasten(.gelb, 28, 54, 44, 29, 8)
            linie([.m(29, 63), .l(71, 63)], 2.5)
            kasten(.dunkelrot, 55, 62, 8, 9, 3, 2)
        }

        mutating func pinsel() {
            form(.rot, [.m(39, 49), .q(49, 33, 78, 10), .q(85, 5, 90, 12),
                        .q(94, 18, 87, 24), .q(60, 50, 52, 60), .z])
            linie([.m(56, 38), .l(80, 16)], 3.5, .papier)
            form(.türkis, [.m(31, 55), .q(11, 56, 16, 74), .q(18, 82, 9, 88),
                           .c(30, 92, 51, 88, 49, 70), .z])
            form(.holz, [.m(31, 55), .q(23, 55, 19, 61), .q(29, 70, 33, 65),
                         .q(36, 77, 48, 77), .q(51, 72, 49, 68), .z], 2.4)
            linie([.m(25, 82), .q(36, 81, 37, 77)], 3, .papier)
            form(.himmel, [.m(28, 52), .l(41, 39), .l(61, 58), .l(48, 72), .z])
            linie([.m(38, 49), .l(51, 62)], 3, .stahl)
        }

        // MARK: Wohnen

        mutating func haus() {
            kasten(.dunkelrot, 65, 16, 12, 25, 2)
            form(.gelb, [.m(18, 42), .l(50, 17), .l(82, 42), .l(82, 88), .l(18, 88), .z])
            form(.rot, [.m(8, 42), .l(47, 10), .q(50, 7, 53, 10), .l(92, 42),
                        .l(85, 51), .l(50, 23), .l(15, 51), .z])
            linie([.m(26, 33), .l(46, 17)], 3, .papier)
            punkt(.himmel, 50, 40, 6, 2.5)
            kasten(.himmel, 26, 54, 20, 18, 2, 2.5)
            linie([.m(36, 55), .l(36, 72), .m(26, 63), .l(46, 63)], 2)
            kasten(.petrol, 55, 54, 20, 34, 2, 2.5)
            punkt(.gelb, 61, 72, 2.5)
            linie([.m(11, 88), .l(89, 88)], 3.5)
        }

        mutating func stuhl() {
            kasten(.holz, 28, 10, 46, 48, 6)
            kasten(.sand, 32, 14, 38, 18, 4, 0)
            kasten(.papier, 36, 37, 30, 15, 2, 2.5)
            kasten(.nuss, 28, 53, 8, 29, 3, 2.5)
            kasten(.nuss, 65, 53, 8, 29, 3, 2.5)
            kasten(.holz, 19, 61, 10, 30, 3)
            kasten(.holz, 73, 61, 10, 30, 3)
            kasten(.petrol, 16, 58, 70, 10, 4)
            form(.türkis, [.m(17, 57), .l(27, 48), .q(29, 46, 33, 46), .l(69, 46),
                           .q(74, 46, 76, 49), .l(85, 57), .q(88, 61, 81, 61),
                           .l(21, 61), .q(14, 61, 17, 57), .z])
            linie([.m(28, 54), .l(56, 54)], 3, .papier)
        }

        mutating func tisch() {
            for x: CGFloat in [22, 70] { kasten(.nuss, x, 38, 9, 32, 2) }
            kasten(.holz, 14, 44, 11, 40, 3)
            kasten(.holz, 75, 44, 11, 40, 3)
            kasten(.holz, 8, 39, 84, 12, 4)
            form(.sand, [.m(8, 39), .l(20, 19), .q(21, 17, 25, 17),
                         .l(75, 17), .q(79, 17, 80, 19), .l(92, 39), .q(93, 42, 89, 42),
                         .l(11, 42), .q(7, 42, 8, 39), .z])
            linie([.m(27, 24), .l(55, 24), .m(40, 34), .l(78, 34)], 3, .papier)
            linie([.m(19, 56), .l(19, 72), .m(80, 56), .l(80, 72)], 2.5, .sand)
        }

        mutating func bett() {
            kasten(.holz, 9, 21, 11, 60, 5)
            kasten(.papier, 20, 46, 67, 17, 7)
            form(.weiss, [.m(22, 45), .q(21, 28, 38, 34), .q(49, 35, 48, 46), .z])
            kasten(.holz, 17, 60, 69, 11, 3)
            kasten(.holz, 81, 39, 10, 42, 4)
            form(.blau, [.m(42, 67), .l(42, 45), .q(42, 40, 48, 40), .l(73, 40),
                         .q(81, 40, 81, 49), .l(81, 67), .z])
            kasten(.himmel, 38, 39, 13, 29, 4, 2.5)
            linie([.m(60, 48), .l(73, 48)], 3.5, .himmel)
            linie([.m(58, 59), .l(75, 59)], 3.5, .meer)
        }

        mutating func lampe() {
            let arm: [Zug] = [.m(39, 79), .l(17, 43), .l(52, 18), .l(65, 30)]
            linie(arm, 12)
            linie(arm, 6, .stahl)
            punkt(.rot, 17, 43, 8, 3)
            punkt(.gelb, 17, 43, 3)
            punkt(.rot, 52, 18, 8, 3)
            punkt(.gelb, 52, 18, 3)
            punkt(.gelb, 72, 51, 11, 2.5)
            form(.türkis, [.m(48, 50), .q(44, 22, 66, 23), .q(78, 24, 85, 39),
                           .l(91, 42), .l(91, 49), .l(45, 57), .l(44, 52), .z])
            linie([.m(54, 38), .q(56, 30, 64, 30)], 3.5, .papier)
            linie([.m(64, 66), .l(60, 74), .m(74, 68), .l(76, 78), .m(84, 63), .l(90, 69)], 4, .orange)
            form(.petrol, [.m(12, 89), .q(13, 76, 33, 76), .l(42, 76),
                          .q(61, 76, 62, 89), .z])
            linie([.m(24, 83), .l(39, 83)], 3, .türkis)
        }

        mutating func uhr() {
            punkt(.rot, 50, 50, 41, 3)
            punkt(.papier, 50, 50, 33, 2.5)
            for i in 0..<12 {
                let winkel = CGFloat(i) * .pi / 6
                let x = cos(winkel), y = sin(winkel)
                let länge: CGFloat = i.isMultiple(of: 3) ? 24 : 27
                linie([.m(50 + x * länge, 50 + y * länge), .l(50 + x * 30, 50 + y * 30)], 2.6)
            }
            linie([.m(35, 41), .l(50, 50), .l(61, 31)], 5)
            linie([.m(50, 50), .l(50, 72)], 2.5, .rot)
            punkt(.gelb, 50, 50, 4.5, 2)
        }

        // MARK: Unterwegs

        private mutating func rad(_ x: CGFloat, _ y: CGFloat) {
            punkt(.tinte, x, y, 10)
            punkt(.himmel, x, y, 5.5)
            punkt(.stahl, x, y, 2.5)
        }

        mutating func velo() {
            for x: CGFloat in [25, 75] {
                punkt(.papier, x, 64, 16, 4)
                linie([.m(x - 10, 54), .l(x + 10, 74), .m(x - 10, 74), .l(x + 10, 54),
                       .m(x, 49), .l(x, 79)], 1.6, .stahl)
            }
            let rahmen: [Zug] = [.m(25, 64), .l(38, 39), .l(67, 39), .l(46, 64), .z,
                                  .m(34, 29), .l(46, 64), .m(75, 64), .l(63, 23)]
            linie(rahmen, 8)
            linie(rahmen, 4, .rot)
            linie([.m(63, 23), .l(77, 23), .q(86, 23, 82, 31), .l(79, 32)], 5)
            linie([.m(26, 27), .l(41, 27)], 7)
            punkt(.gelb, 46, 64, 6, 2.5)
            linie([.m(46, 64), .l(50, 74), .l(55, 74)], 3.5)
            punkt(.tinte, 25, 64, 3)
            punkt(.tinte, 75, 64, 3)
        }

        mutating func bus() {
            kasten(.orange, 8, 24, 84, 48, 9)
            kasten(.gelb, 8, 24, 84, 39, 9)
            for x: CGFloat in [14, 30, 46] { kasten(.himmel, x, 31, 13, 17, 3, 2.5) }
            kasten(.himmel, 65, 31, 20, 36, 3, 2.5)
            linie([.m(75, 32), .l(75, 67), .m(65, 50), .l(85, 50)], 2.5)
            linie([.m(16, 55), .l(56, 55)], 3, .dunkelrot)
            linie([.m(18, 41), .l(22, 35), .m(34, 41), .l(38, 35), .m(50, 41), .l(54, 35)], 2.5, .weiss)
            rad(24, 71)
            rad(59, 71)
        }

        mutating func zug() {
            linie([.m(37, 24), .l(48, 10), .l(62, 24), .m(35, 10), .l(65, 10)], 4)
            linie([.m(36, 69), .l(16, 90), .m(64, 69), .l(84, 90)], 5)
            linie([.m(22, 81), .l(78, 81), .m(12, 89), .l(88, 89)], 3.5)
            kasten(.tinte, 29, 61, 42, 16, 4)
            kasten(.rot, 22, 21, 56, 51, 12)
            kasten(.himmel, 29, 29, 42, 21, 6)
            linie([.m(50, 29), .l(50, 50)], 3.5)
            linie([.m(35, 43), .l(41, 35), .m(57, 43), .l(63, 35)], 3, .weiss)
            for x: CGFloat in [35, 65] { punkt(.gelb, x, 61, 5, 2.4) }
            linie([.m(45, 60), .l(55, 60), .m(45, 65), .l(55, 65)], 2)
        }

        mutating func auto() {
            form(.blau, [.m(9, 62), .l(12, 48), .q(13, 43, 23, 42), .l(31, 29),
                         .q(35, 23, 43, 23), .l(55, 23), .q(63, 23, 68, 32),
                         .l(75, 43), .q(92, 45, 92, 59), .l(92, 63),
                         .q(92, 70, 84, 70), .l(16, 70), .q(8, 70, 9, 62), .z])
            form(.himmel, [.m(31, 43), .l(38, 32), .q(39, 30, 45, 30), .l(55, 30),
                           .q(59, 30, 61, 34), .l(67, 43), .z], 2.5)
            linie([.m(48, 30), .l(48, 43)], 3)
            linie([.m(46, 52), .l(53, 52)], 3)
            linie([.m(16, 51), .l(23, 51)], 4, .rot)
            punkt(.gelb, 83, 55, 4.5, 2)
            rad(27, 67)
            rad(72, 67)
        }

        mutating func schiff() {
            kasten(.rot, 28, 16, 15, 27, 2)
            linie([.m(29, 23), .l(42, 23)], 4, .papier)
            kasten(.papier, 22, 35, 50, 23, 4)
            for x: CGFloat in [32, 46, 60] { punkt(.blau, x, 45, 4, 2) }
            linie([.m(71, 39), .l(71, 12)], 3)
            form(.gelb, [.m(71, 12), .l(89, 19), .l(71, 26), .z], 2.5)
            form(.meer, [.m(9, 55), .l(91, 50), .q(82, 69, 70, 78), .l(23, 78), .z])
            linie([.m(19, 62), .l(81, 58)], 4, .papier)
            let welle: [Zug] = [.m(10, 81), .q(19, 81, 23, 75), .q(36, 88, 49, 75),
                                .q(63, 88, 76, 75), .q(81, 81, 90, 81)]
            linie(welle, 7)
            linie(welle, 3, .türkis)
        }

        mutating func flugzeug() {
            form(.blau, [.m(54, 51), .l(11, 33), .l(19, 25), .l(66, 31), .z])
            form(.rot, [.m(35, 76), .l(9, 64), .l(14, 59), .l(38, 60), .z])
            form(.papier, [.m(19, 75), .q(19, 71, 26, 64), .l(68, 21),
                           .c(75, 14, 86, 11, 89, 14), .c(96, 21, 83, 34, 80, 37),
                           .l(38, 74), .q(20, 87, 19, 75), .z])
            linie([.m(76, 22), .q(81, 21, 82, 27)], 4)
            for x: CGFloat in [44, 52, 60, 68] { punkt(.meer, x, 96 - x, 2.4) }
            form(.blau, [.m(51, 59), .l(67, 44), .l(73, 82), .l(65, 90), .z])
            linie([.m(64, 80), .l(70, 74)], 3, .papier)
            form(.rot, [.m(29, 75), .l(41, 66), .l(44, 86), .l(38, 92), .z], 2.6)
        }

        // MARK: Spiel und Musik

        mutating func ball() {
            punkt(.papier, 50, 50, 41, 3)
            form(.himmel, [.m(18, 73), .c(43, 86, 79, 77, 89, 40),
                           .c(98, 82, 45, 109, 18, 73), .z], 0)
            form(.tinte, [.m(50, 32), .l(67, 44), .l(60, 64), .l(40, 64), .l(33, 44), .z], 0)
            for i in 0..<5 {
                let winkel = CGFloat(i) * 2 * .pi / 5
                let x = sin(winkel), y = -cos(winkel)
                let u = -y, v = x
                linie([.m(50 + x * 16, 50 + y * 16), .l(50 + x * 35, 50 + y * 35)], 2.8)
                let a = 50 + x * 31, b = 50 + y * 31
                let m = 50 + x * 40, n = 50 + y * 40
                form(.tinte, [.m(a, b), .l(m + u * 11, n + v * 11),
                              .l(m - u * 11, n - v * 11), .z], 1.5)
            }
            linie([.m(21, 38), .q(23, 30, 31, 26)], 4, .weiss)
        }

        mutating func trommel() {
            form(.rot, [.m(15, 42), .l(85, 42), .l(85, 76),
                        .c(85, 92, 15, 92, 15, 76), .z])
            linie([.m(16, 70), .l(26, 49), .l(38, 80), .l(50, 53), .l(62, 80),
                   .l(74, 49), .l(84, 70)], 3, .papier)
            let rand: [Zug] = [.m(15, 74), .c(15, 90, 85, 90, 85, 74)]
            linie(rand, 10)
            linie(rand, 5, .gelb)
            oval(.gelb, 50, 42, 37, 15)
            oval(.papier, 50, 39, 37, 13)
            let stöcke: [Zug] = [.m(12, 10), .l(40, 39), .m(88, 10), .l(60, 40)]
            linie(stöcke, 8)
            linie(stöcke, 3.5, .sand)
            for x: CGFloat in [40, 60] { punkt(.holz, x, 39, 5, 2.5) }
        }

        mutating func gitarre() {
            form(.orange, [.m(11, 63), .c(14, 55, 23, 56, 26, 46),
                           .c(31, 31, 45, 32, 56, 43), .c(68, 55, 68, 68, 54, 73),
                           .c(45, 76, 46, 83, 39, 88), .c(23, 99, 1, 77, 11, 63), .z])
            linie([.m(15, 71), .q(16, 79, 24, 83)], 4, .gelb)
            linie([.m(45, 54), .l(80, 19)], 14)
            linie([.m(45, 54), .l(80, 19)], 9, .nuss)
            for x: CGFloat in [58, 64, 70] {
                linie([.m(x - 3, 96 - x), .l(x + 3, 102 - x)], 2, .sand)
            }
            punkt(.gelb, 41, 58, 11, 2)
            punkt(.tinte, 41, 58, 7)
            linie([.m(23, 68), .l(31, 76)], 5.5)
            for i in 0..<6 {
                let versatz = CGFloat(i) * 0.94
                linie([.m(25 + versatz, 69 + versatz), .l(79 + versatz, 15 + versatz)], 0.58, .papier)
            }
            form(.holz, [.m(69, 21), .l(82, 9), .l(91, 18), .l(79, 31), .z], 2.5)
            for x: CGFloat in [71, 75, 79] {
                punkt(.gelb, x, 88 - x, 1.9, 1.2)
                punkt(.gelb, x + 11, 99 - x, 1.9, 1.2)
            }
        }

        mutating func drachen() {
            linie([.m(34, 69), .c(33, 94, 74, 57, 76, 90)], 3)
            form(.gelb, [.m(9, 29), .l(48, 9), .l(75, 43), .l(34, 73), .z])
            form(.rot, [.m(9, 29), .l(48, 9), .l(42, 36), .z], 2.5)
            form(.türkis, [.m(42, 36), .l(75, 43), .l(34, 73), .z], 2.5)
            form(.blau, [.m(9, 29), .l(42, 36), .l(34, 73), .z], 2.5)
            form(.rot, [.m(40, 70), .l(57, 81), .l(57, 68), .l(40, 83), .z], 2.2)
            form(.gelb, [.m(77, 68), .l(65, 83), .l(78, 81), .l(64, 70), .z], 2.2)
        }

        mutating func puzzle() {
            form(.rot, [.m(10, 56), .l(10, 30), .q(10, 24, 16, 24), .l(42, 24),
                        .l(42, 35), .c(28, 28, 28, 52, 42, 45), .l(42, 56),
                        .l(31, 56), .c(38, 70, 14, 70, 21, 56), .z])
            form(.türkis, [.m(10, 56), .l(21, 56), .c(14, 70, 38, 70, 31, 56), .l(42, 56),
                           .l(42, 67), .c(56, 60, 56, 84, 42, 77), .l(42, 88),
                           .l(16, 88), .q(10, 88, 10, 82), .z])
            form(.gelb, [.m(42, 56), .l(53, 56), .c(46, 42, 70, 42, 63, 56), .l(74, 56),
                         .l(74, 82), .q(74, 88, 68, 88), .l(42, 88), .l(42, 77),
                         .c(56, 84, 56, 60, 42, 67), .z])
            form(.blau, [.m(59, 8), .l(85, 8), .q(91, 8, 91, 14), .l(91, 40),
                         .l(80, 40), .c(87, 26, 63, 26, 70, 40), .l(59, 40),
                         .l(59, 29), .c(45, 36, 45, 12, 59, 19), .z])
            linie([.m(66, 15), .l(81, 15)], 3, .himmel)
        }

        mutating func wuerfel() {
            form(.papier, [.m(12, 28), .l(50, 10), .l(88, 28), .l(50, 46), .z])
            form(.gelb, [.m(12, 28), .l(50, 46), .l(50, 90), .l(12, 72), .z])
            form(.orange, [.m(50, 46), .l(88, 28), .l(88, 72), .l(50, 90), .z])
            oval(.tinte, 50, 28, 7, 4, 0)
            for x: CGFloat in [22, 40] {
                let y: CGFloat = x == 22 ? 43 : 52
                oval(.tinte, x, y, 4, 5, 0)
                oval(.tinte, x, y + 23, 4, 5, 0)
            }
            oval(.tinte, 31, 59, 4, 5, 0)
            for i in 0..<3 {
                let x = 60 + CGFloat(i) * 9
                let y = 74 - CGFloat(i) * 15
                oval(.tinte, x, y, 4, 5, 0)
            }
        }
    }
}
