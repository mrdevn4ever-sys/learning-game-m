import SwiftUI

/// Originale für das Bildwörterbuch. Mittelpunkt, Silhouette und Umriss
/// bleiben auch bei kleinen Karten und ohne Farbinformation unterscheidbar.
/// Der aufrufende Canvas stellt ein Quadrat mit 100 Einheiten bereit.
@MainActor
enum BildweltNatur {
    static func zeichne(_ id: String, in c: inout GraphicsContext) {
        var stift = Stift(kontext: c)
        switch id {
        case "katze": stift.katze()
        case "hund": stift.hund()
        case "fisch": stift.fisch()
        case "vogel": stift.vogel()
        case "hase": stift.hase()
        case "schmetterling": stift.schmetterling()
        case "apfel": stift.apfel()
        case "birne": stift.birne()
        case "banane": stift.banane()
        case "karotte": stift.karotte()
        case "brot": stift.brot()
        case "kaese": stift.käse()
        case "sonne": stift.sonne()
        case "mond": stift.mond()
        case "stern": stift.stern()
        case "wolke": stift.wolke()
        case "regen": stift.regen()
        case "schnee": stift.schnee()
        case "baum": stift.baum()
        case "blume": stift.blume()
        case "blatt": stift.blatt()
        case "pilz": stift.pilz()
        case "berg": stift.berg()
        case "fluss": stift.fluss()
        default: return
        }
        c = stift.kontext
    }

    private enum Zug {
        case l(CGFloat, CGFloat)
        case q(CGFloat, CGFloat, CGFloat, CGFloat)
        case b(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
    }

    private struct Stift {
        var kontext: GraphicsContext

        private let tinte: UInt32 = 0x203449
        private let creme: UInt32 = 0xFFF5D9
        private let gelb: UInt32 = 0xFFD154
        private let orange: UInt32 = 0xFF924D
        private let rot: UInt32 = 0xF46458
        private let grün: UInt32 = 0x85C95E
        private let tanne: UInt32 = 0x298579
        private let blau: UInt32 = 0x66BCF6
        private let see: UInt32 = 0x2F80C1
        private let eis: UInt32 = 0xD5F3FF
        private let nuss: UInt32 = 0xAE6444

        private func farbe(_ wert: UInt32) -> GraphicsContext.Shading {
            let r = Double((wert >> 16) & 255) / 255
            let g = Double((wert >> 8) & 255) / 255
            let b = Double(wert & 255) / 255
            return .color(Color(red: r, green: g, blue: b))
        }

        private func pfad(_ x: CGFloat, _ y: CGFloat, _ züge: [Zug]) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: x, y: y))
            for zug in züge {
                switch zug {
                case let .l(a, b):
                    p.addLine(to: CGPoint(x: a, y: b))
                case let .q(u, v, a, b):
                    p.addQuadCurve(to: CGPoint(x: a, y: b), control: CGPoint(x: u, y: v))
                case let .b(u, v, w, z, a, b):
                    p.addCurve(to: CGPoint(x: a, y: b), control1: CGPoint(x: u, y: v),
                               control2: CGPoint(x: w, y: z))
                }
            }
            return p
        }

        private mutating func rand(_ p: Path, _ dicke: CGFloat, _ ton: UInt32) {
            guard dicke > 0 else { return }
            let stil = StrokeStyle(lineWidth: dicke, lineCap: .round, lineJoin: .round)
            kontext.stroke(p, with: farbe(ton), style: stil)
        }

        private mutating func linie(_ x: CGFloat, _ y: CGFloat, _ züge: [Zug],
                                    _ dicke: CGFloat = 3, _ ton: UInt32 = 0x203449) {
            let p = pfad(x, y, züge)
            rand(p, dicke, ton)
        }

        private mutating func form(_ ton: UInt32, _ x: CGFloat, _ y: CGFloat,
                                   _ züge: [Zug], _ dicke: CGFloat = 3) {
            var p = pfad(x, y, züge)
            p.closeSubpath()
            kontext.fill(p, with: farbe(ton))
            rand(p, dicke, tinte)
        }

        private mutating func oval(_ ton: UInt32, _ x: CGFloat, _ y: CGFloat,
                                   _ rx: CGFloat, _ ry: CGFloat, _ dicke: CGFloat = 0) {
            let rechteck = CGRect(x: x - rx, y: y - ry, width: 2 * rx, height: 2 * ry)
            let p = Path(ellipseIn: rechteck)
            kontext.fill(p, with: farbe(ton))
            rand(p, dicke, tinte)
        }

        private mutating func auge(_ x: CGFloat, _ y: CGFloat) {
            oval(tinte, x, y, 4, 5.2)
            oval(0xFFFFFF, x - 1, y - 2, 1.5, 1.5)
        }

        // MARK: Tiere

        mutating func katze() {
            form(0xFFAE59, 21, 38, [
                .q(17, 20, 21, 14), .q(26, 12, 39, 26),
                .q(50, 23, 61, 26), .q(74, 12, 79, 14),
                .q(83, 20, 79, 38), .b(97, 69, 75, 85, 50, 85),
                .b(25, 85, 3, 69, 21, 38)
            ])
            form(0xFA7F76, 25, 21, [.q(24, 28, 26, 35), .l(34, 29)], 1.6)
            form(0xFA7F76, 75, 21, [.q(76, 28, 74, 35), .l(66, 29)], 1.6)
            for x: CGFloat in [40, 50, 60] {
                let y: CGFloat = x == 50 ? 39 : 35
                linie(x, 29, [.l(x, y)], 4.5, 0xB95936)
            }
            oval(creme, 50, 67, 21, 14)
            auge(34, 51)
            auge(66, 51)
            form(rot, 45, 59, [.q(50, 57, 55, 59), .q(55, 61, 50, 65), .q(45, 61, 45, 59)], 2.2)
            linie(41, 67, [.q(44, 74, 50, 65), .q(56, 74, 59, 67)], 2.5)
            linie(9, 55, [.l(27, 60)], 2.5)
            linie(10, 67, [.l(27, 65)], 2.5)
            linie(91, 55, [.l(73, 60)], 2.5)
            linie(90, 67, [.l(73, 65)], 2.5)
        }

        mutating func hund() {
            form(0xFAD29A, 19, 47, [
                .b(19, 23, 32, 16, 50, 16), .b(68, 16, 81, 23, 81, 47),
                .b(88, 75, 69, 81, 50, 81), .b(31, 81, 12, 75, 19, 47)
            ])
            form(nuss, 32, 21, [.b(10, 10, 5, 47, 12, 58), .q(20, 65, 26, 45), .q(30, 28, 32, 21)])
            form(nuss, 68, 21, [.b(90, 10, 95, 47, 88, 58), .q(80, 65, 74, 45), .q(70, 28, 68, 21)])
            linie(15, 39, [.q(16, 30, 21, 26)], 3, 0xE59B62)
            oval(0xC47A51, 63, 43, 11, 15)
            auge(35, 44)
            auge(63, 44)
            oval(creme, 50, 63, 22, 14)
            form(0xFF7C80, 41, 69, [.l(41, 79), .b(41, 92, 59, 92, 59, 79), .l(59, 69)])
            linie(50, 70, [.l(50, 78)], 2.2, 0xB04852)
            linie(36, 65, [.q(43, 75, 50, 66), .q(57, 75, 64, 65)], 2.8)
            form(tinte, 41, 56, [.q(50, 52, 59, 56), .b(61, 61, 54, 67, 50, 67), .b(46, 67, 39, 61, 41, 56)], 0)
            oval(0x98B1C6, 47, 58, 3, 1.4)
        }

        mutating func fisch() {
            form(orange, 70, 47, [.q(82, 30, 91, 31), .q(87, 50, 91, 69), .q(82, 70, 70, 53)])
            linie(79, 49, [.l(85, 44)], 2)
            linie(79, 53, [.l(85, 57)], 2)
            form(rot, 30, 35, [.q(37, 18, 58, 17), .l(54, 34)])
            form(rot, 35, 68, [.q(41, 80, 57, 82), .l(54, 66)])
            form(0xFFAA42, 9, 50, [.b(19, 22, 57, 18, 76, 50), .b(57, 82, 19, 78, 9, 50)])
            form(gelb, 17, 59, [.q(42, 71, 69, 56), .q(46, 84, 17, 59)], 0)
            linie(35, 34, [.q(48, 50, 35, 66)], 2.5)
            for y: CGFloat in [38, 48, 58] {
                linie(47, y - 3, [.q(54, y, 47, y + 4)], 2.2, nuss)
            }
            for y: CGFloat in [44, 54] {
                linie(57, y - 3, [.q(64, y, 57, y + 4)], 2.2, nuss)
            }
            auge(26, 45)
            linie(14, 56, [.q(20, 58, 23, 54)], 2.4)
            linie(21, 37, [.l(26, 34)], 2.8, creme)
        }

        mutating func vogel() {
            linie(41, 68, [.l(41, 83), .l(34, 85)])
            linie(57, 68, [.l(57, 83), .l(50, 85)])
            form(orange, 25, 32, [.l(9, 39), .l(25, 45)])
            form(see, 66, 52, [.l(90, 40), .l(86, 54), .l(91, 60), .l(66, 64)])
            form(blau, 22, 38, [.b(22, 13, 53, 6, 63, 33), .q(66, 43, 77, 52),
                                  .b(72, 86, 12, 84, 22, 38)])
            form(eis, 25, 46, [.q(46, 50, 51, 73), .q(23, 75, 25, 46)], 0)
            form(see, 46, 45, [.q(52, 38, 69, 52), .q(61, 65, 49, 60), .q(40, 54, 46, 45)], 2.5)
            linie(49, 51, [.q(53, 55, 58, 54)], 2.3, eis)
            auge(35, 33)
            linie(40, 21, [.q(44, 19, 48, 21)], 3.2, eis)
        }

        mutating func hase() {
            form(0xF5E4CF, 31, 45, [
                .b(5, 5, 36, -8, 44, 39), .q(50, 37, 56, 39),
                .b(64, -8, 95, 5, 69, 45), .b(93, 67, 76, 90, 50, 90),
                .b(24, 90, 7, 67, 31, 45)
            ])
            form(0xF99897, 34, 40, [.b(14, 11, 33, 6, 39, 39)], 0)
            form(0xF99897, 66, 40, [.b(86, 11, 67, 6, 61, 39)], 0)
            oval(0xFFFFFF, 50, 72, 23, 13)
            auge(36, 58)
            auge(64, 58)
            oval(0xF89586, 28, 67, 4, 2.5)
            oval(0xF89586, 72, 67, 4, 2.5)
            form(0xFFFFFF, 44, 71, [.l(56, 71), .l(55, 80), .l(45, 80)], 2)
            linie(50, 72, [.l(50, 79)], 1.8)
            linie(40, 70, [.q(45, 75, 50, 68), .q(55, 75, 60, 70)], 2.5)
            form(rot, 45, 64, [.q(50, 62, 55, 64), .q(50, 73, 45, 64)], 2)
        }

        mutating func schmetterling() {
            for seite: CGFloat in [-1, 1] {
                func x(_ abstand: CGFloat) -> CGFloat { 50 + seite * abstand }
                form(0xA996EF, x(3), 48, [
                    .b(x(11), 16, x(41), 10, x(41), 30),
                    .q(x(41), 49, x(27), 54), .q(x(39), 62, x(30), 77),
                    .q(x(16), 93, x(4), 62)
                ])
                form(0x794CAE, x(7), 51, [.q(x(22), 31, x(36), 31), .q(x(36), 50, x(7), 51)], 0)
                oval(gelb, x(26), 35, 8, 9, 2.2)
                oval(0xFFACA0, x(20), 66, 8, 9, 2.2)
                oval(creme, x(31), 47, 2.4, 2.4)
                linie(x(2), 42, [.q(x(1), 22, x(9), 16)], 2.5)
                oval(tinte, x(9), 16, 3, 3)
            }
            oval(tinte, 50, 57, 5, 17)
            oval(gelb, 50, 43, 6.5, 6.5, 3)
            linie(48, 55, [.l(52, 55)], 2.5, gelb)
            linie(48, 62, [.l(52, 62)], 2.5, gelb)
        }

        // MARK: Lebensmittel

        private mutating func stiel() {
            linie(49, 34, [.q(49, 18, 42, 13)], 5.5)
            form(grün, 49, 25, [.q(49, 9, 71, 10), .q(65, 28, 49, 25)], 2.6)
            linie(49, 25, [.l(60, 17)], 1.7, tanne)
        }

        mutating func apfel() {
            form(rot, 50, 32, [.b(24, 18, 6, 42, 18, 70), .q(30, 96, 50, 85),
                               .q(70, 96, 82, 70), .b(94, 42, 76, 18, 50, 32)])
            form(0xD94449, 30, 77, [.q(66, 85, 80, 47), .b(91, 64, 70, 94, 50, 82),
                                     .q(42, 89, 30, 77)], 0)
            linie(26, 52, [.q(26, 41, 36, 38)], 5, creme)
            oval(creme, 27, 61, 2.6, 3)
            stiel()
        }

        mutating func birne() {
            stiel()
            form(0xC5D94D, 49, 27, [
                .b(34, 27, 40, 41, 28, 51), .b(5, 72, 27, 91, 50, 90),
                .b(73, 91, 96, 72, 72, 51), .b(59, 39, 65, 27, 49, 27)
            ])
            form(grün, 33, 82, [.q(67, 80, 65, 50), .b(90, 72, 65, 97, 33, 82)], 0)
            linie(29, 67, [.q(30, 61, 37, 56)], 5, creme)
            oval(creme, 40, 49, 2.3, 2.6)
            oval(tanne, 58, 68, 1.8, 1.8)
            oval(tanne, 64, 59, 1.6, 1.6)
            oval(tanne, 65, 72, 1.5, 1.5)
        }

        mutating func banane() {
            form(gelb, 70, 14, [
                .l(79, 11), .l(83, 24), .b(105, 73, 48, 109, 10, 65),
                .q(8, 61, 13, 59), .b(41, 72, 75, 49, 70, 14)
            ])
            form(0xF3A438, 19, 68, [.b(49, 94, 87, 57, 84, 38),
                                      .b(92, 74, 51, 100, 19, 68)], 0)
            linie(29, 70, [.q(63, 74, 76, 40)], 3.7, creme)
            linie(73, 25, [.l(81, 23)], 2.6, nuss)
            form(nuss, 69, 13, [.l(80, 10), .l(81, 15), .l(70, 18)], 2)
            linie(11, 64, [.l(14, 61)], 5)
        }

        mutating func karotte() {
            form(grün, 54, 36, [
                .b(37, 11, 57, 3, 62, 26), .b(67, 0, 82, 8, 72, 28),
                .b(93, 10, 99, 29, 78, 36), .b(99, 38, 91, 54, 69, 45)
            ])
            linie(62, 39, [.l(69, 25)], 2.7, tanne)
            linie(64, 42, [.l(79, 33)], 2.7, tanne)
            form(orange, 11, 84, [.q(29, 44, 44, 31), .b(57, 21, 80, 44, 67, 57),
                                  .q(51, 72, 16, 89), .q(9, 92, 11, 84)])
            linie(22, 78, [.q(34, 54, 47, 41)], 4.4, 0xFFCA79)
            linie(36, 41, [.l(46, 50)], 2.8)
            linie(55, 65, [.l(49, 58)], 2.8)
            linie(23, 62, [.l(29, 68)], 2.4)
        }

        mutating func brot() {
            form(0xDD8940, 14, 67, [
                .b(-1, 50, 20, 24, 51, 21), .b(82, 17, 99, 39, 86, 60),
                .b(76, 77, 30, 85, 14, 67)
            ])
            form(nuss, 16, 64, [.b(40, 78, 81, 61, 87, 46), .b(89, 75, 28, 84, 16, 64)], 0)
            form(0xFFCE74, 26, 31, [.q(38, 36, 41, 54), .q(30, 53, 21, 35)])
            form(0xFFCE74, 46, 22, [.q(62, 32, 60, 49), .q(49, 46, 38, 24)])
            form(0xFFCE74, 68, 22, [.q(79, 32, 76, 42), .q(66, 39, 59, 21)])
            oval(creme, 22, 51, 2.5, 1.6)
            oval(creme, 29, 59, 2.3, 1.4)
            oval(creme, 52, 57, 2.4, 1.5)
        }

        mutating func käse() {
            form(gelb, 10, 49, [
                .l(67, 15), .q(87, 21, 90, 36), .l(90, 70), .l(10, 84),
                .l(10, 73), .b(23, 71, 23, 56, 10, 59)
            ])
            form(0xFFE988, 10, 49, [.l(67, 15), .q(87, 21, 90, 36)])
            oval(0xF2A035, 32, 63, 6, 6, 2.4)
            oval(0xF2A035, 55, 58, 9, 9, 2.4)
            oval(0xF2A035, 76, 63, 4, 4, 2.4)
            oval(0xF2A035, 76, 46, 4, 4, 2.4)
            oval(0xF2A035, 61, 31, 8, 4, 2)
            oval(0xF2A035, 43, 39, 4, 2)
            linie(42, 74, [.l(48, 73)], 3, creme)
        }

        // MARK: Himmel und Wetter

        mutating func sonne() {
            for i in 0..<12 {
                let winkel = CGFloat(i) * .pi / 6
                let x = cos(winkel)
                let y = sin(winkel)
                let länge: CGFloat = i.isMultiple(of: 2) ? 40 : 37
                let ende: [Zug] = [.l(50 + x * länge, 50 + y * länge)]
                linie(50 + 31 * x, 50 + 31 * y, ende, 7)
                linie(50 + 31 * x, 50 + 31 * y, ende, 2.5, orange)
            }
            oval(0xFFAE32, 50, 50, 24, 24, 3)
            oval(gelb, 48, 47, 20, 19)
            linie(35, 43, [.q(38, 36, 45, 35)], 4, creme)
        }

        mutating func mond() {
            form(gelb, 57, 10, [
                .b(5, 10, -1, 88, 54, 90), .q(78, 90, 89, 68),
                .b(56, 77, 32, 36, 57, 10)
            ])
            linie(23, 47, [.q(25, 33, 36, 26)], 4.5, creme)
            oval(0xEBA03D, 33, 59, 5, 6)
            oval(0xEBA03D, 39, 46, 2.4, 2.4)
            oval(0xEBA03D, 51, 76, 4, 4)
        }

        mutating func stern() {
            form(gelb, 46, 14, [
                .q(50, 5, 54, 14), .l(64, 35), .l(88, 38), .q(95, 39, 89, 45),
                .l(71, 61), .l(75, 84), .q(76, 92, 69, 88),
                .l(50, 76), .l(31, 88), .q(24, 92, 25, 84),
                .l(29, 61), .l(11, 45), .q(5, 39, 12, 38), .l(36, 35)
            ])
            form(0xF7A03D, 34, 78, [.l(50, 65), .l(66, 73), .l(63, 58),
                                      .l(86, 42), .l(68, 60), .l(72, 85), .l(50, 73)], 0)
            linie(26, 44, [.l(42, 41), .l(49, 26)], 4.5, creme)
        }

        private mutating func wolkenform(_ y: CGFloat, _ ton: UInt32) {
            form(ton, 24, y + 50, [
                .b(3, y + 50, 4, y + 20, 25, y + 20),
                .b(29, y - 8, 65, y - 8, 70, y + 16),
                .b(94, y + 13, 99, y + 50, 75, y + 50)
            ])
            form(0x87BCD9, 14, y + 40, [
                .q(22, y + 49, 38, y + 40), .q(65, y + 48, 87, y + 28),
                .q(92, y + 47, 74, y + 47), .l(25, y + 47),
                .q(16, y + 47, 14, y + 40)
            ], 0)
            linie(34, y + 19, [.q(38, y + 8, 48, y + 8)], 4, 0xFFFFFF)
        }

        mutating func wolke() {
            wolkenform(25, eis)
        }

        mutating func regen() {
            wolkenform(10, 0xACCEE3)
            for i in 0..<3 {
                let x: CGFloat = 27 + 23 * CGFloat(i)
                let y: CGFloat = i == 1 ? 73 : 65
                form(blau, x, y, [.b(x - 18, y + 21, x + 11, y + 22, x, y)], 2.7)
                linie(x - 3, y + 11, [.l(x - 2, y + 9)], 2, 0xFFFFFF)
            }
        }

        mutating func schnee() {
            for dicke: CGFloat in [8, 3] {
                let ton = dicke > 3 ? tinte : blau
                for i in 0..<6 {
                    let w = CGFloat(i) * .pi / 3
                    let u = sin(w)
                    let v = cos(w)
                    linie(50, 50, [.l(50 + 39 * u, 50 - 39 * v)], dicke, ton)
                    let a = 50 + 22 * u
                    let b = 50 - 22 * v
                    linie(a - 10 * v + 9 * u, b - 10 * u - 9 * v,
                          [.l(a, b), .l(a + 10 * v + 9 * u, b + 10 * u - 9 * v)], dicke, ton)
                }
            }
            form(eis, 50, 39, [.l(60, 45), .l(60, 55), .l(50, 61), .l(40, 55), .l(40, 45)])
        }

        // MARK: Pflanzen und Landschaften

        mutating func baum() {
            form(grün, 28, 66, [
                .b(4, 64, 4, 42, 19, 35), .q(17, 19, 32, 20),
                .b(37, 5, 62, 5, 67, 20), .q(84, 19, 82, 38),
                .b(101, 51, 84, 74, 65, 66), .q(49, 75, 28, 66)
            ])
            form(0x43A267, 17, 58, [
                .q(31, 60, 34, 52), .q(50, 64, 63, 48), .q(80, 49, 79, 35),
                .q(87, 44, 85, 54), .q(81, 69, 64, 62), .q(46, 74, 17, 58)
            ], 0)
            linie(27, 33, [.q(27, 26, 35, 27)], 4, 0xC7EE84)
            linie(41, 20, [.q(46, 15, 52, 17)], 4, 0xC7EE84)
            form(0xBE7749, 38, 90, [
                .q(45, 78, 45, 62), .l(32, 47), .l(44, 53),
                .l(49, 32), .l(54, 52), .l(70, 43),
                .l(56, 61), .q(56, 81, 63, 90)
            ])
            linie(49, 80, [.l(50, 66)], 2.5, 0xF4B874)
        }

        mutating func blume() {
            linie(50, 51, [.l(50, 89)], 7)
            linie(50, 51, [.l(50, 89)], 2.8, grün)
            form(grün, 48, 83, [.q(25, 85, 18, 63), .q(43, 61, 48, 83)])
            form(0x45B87A, 52, 76, [.q(76, 77, 82, 54), .q(60, 55, 52, 76)])
            linie(51, 85, [.l(32, 73)], 2)
            linie(51, 77, [.l(68, 64)], 2)
            form(0xF9768C, 39, 23, [
                .b(37, 5, 63, 5, 61, 23), .b(79, 12, 88, 39, 68, 41),
                .b(82, 57, 59, 70, 50, 52), .b(41, 70, 18, 57, 32, 41),
                .b(12, 39, 21, 12, 39, 23)
            ])
            oval(gelb, 50, 35, 12.5, 12.5, 3)
            linie(44, 33, [.q(45, 29, 50, 29)], 3, creme)
        }

        mutating func blatt() {
            form(grün, 24, 75, [.b(2, 22, 62, 21, 86, 10), .b(84, 60, 69, 93, 24, 75)])
            form(0x42AB69, 28, 73, [.q(62, 46, 83, 17), .q(77, 94, 28, 73)], 0)
            linie(13, 89, [.q(28, 72, 70, 32)], 3.5)
            linie(34, 66, [.l(34, 47)], 2.5)
            linie(48, 52, [.l(49, 36)], 2.5)
            linie(34, 66, [.l(54, 65)], 2.5)
            linie(50, 51, [.l(67, 49)], 2.5)
            linie(25, 52, [.q(26, 45, 31, 41)], 3, 0xE7F9AC)
        }

        mutating func pilz() {
            form(creme, 39, 47, [
                .q(38, 65, 32, 74), .b(21, 95, 79, 95, 68, 74), .q(62, 65, 61, 47)
            ])
            form(0xF4C890, 42, 51, [.l(59, 51), .l(62, 69), .q(55, 60, 40, 62)], 0)
            linie(44, 70, [.l(41, 78)], 2.4, 0xC4895F)
            form(rot, 10, 45, [
                .b(22, 1, 78, 1, 90, 45), .b(96, 61, 68, 54, 50, 54),
                .b(32, 54, 4, 61, 10, 45)
            ])
            oval(creme, 28, 40, 7, 7)
            oval(creme, 48, 25, 8, 7)
            oval(creme, 69, 38, 9, 8)
            oval(creme, 46, 45, 4, 4)
        }

        mutating func berg() {
            form(0x5B9BBE, 9, 83, [.l(43, 16), .q(46, 11, 49, 16),
                                     .l(63, 43), .l(70, 33), .q(73, 29, 75, 34), .l(91, 83)])
            form(0x315578, 46, 25, [.l(61, 45), .l(44, 81), .l(33, 81)], 0)
            form(0xFFFFFF, 28, 46, [.l(43, 16), .q(46, 11, 49, 16), .l(64, 45),
                                      .l(54, 40), .l(46, 51), .l(38, 40)])
            form(eis, 57, 54, [.l(70, 33), .q(73, 29, 75, 34), .l(82, 56),
                                .l(74, 51), .l(70, 59), .l(65, 52)])
            linie(57, 54, [.l(42, 83)])
            linie(23, 67, [.l(28, 58)], 3, eis)
        }

        mutating func fluss() {
            form(0xA8D464, 10, 40, [
                .q(24, 21, 48, 26), .q(73, 15, 90, 40), .l(90, 81),
                .q(69, 78, 55, 85), .q(27, 86, 10, 78)
            ])
            form(blau, 46, 26, [
                .b(75, 33, 22, 35, 24, 48), .b(26, 60, 78, 54, 18, 81),
                .q(40, 89, 64, 83), .b(102, 47, 38, 52, 48, 45),
                .b(60, 39, 77, 33, 54, 24)
            ])
            linie(34, 47, [.q(35, 45, 40, 44)], 2.6, 0xFFFFFF)
            linie(63, 61, [.q(72, 66, 53, 74)], 3.4, 0xFFFFFF)
            linie(42, 77, [.l(46, 75)], 3, 0xFFFFFF)
            linie(23, 30, [.l(23, 37)], 4)
            form(tanne, 14, 30, [.l(23, 10), .l(32, 30)], 2.7)
            linie(80, 44, [.l(80, 49)], 3.5)
            form(tanne, 72, 44, [.l(80, 27), .l(88, 44)], 2.7)
        }
    }
}
