import SwiftUI

/// Eigene Illustration. Sie vermittelt keine Hinweise zu einer Aufgabe.
struct LuzernPanorama: View {
    let weg: Reiseweg?

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 1000, y: size.height / 380)
            func paint(_ color: Color, _ points: [CGPoint]) {
                var shape = Path()
                shape.addLines(points)
                shape.closeSubpath()
                context.fill(shape, with: .color(color))
            }
            func box(_ rect: CGRect, _ color: Color, radius: CGFloat = 0) {
                context.fill(Path(roundedRect: rect, cornerRadius: radius), with: .color(color))
            }
            let lake = Color(red: 0.24, green: 0.68, blue: 0.74)
            let pine = Color(red: 0.055, green: 0.29, blue: 0.28)
            let snow = Color(red: 1, green: 0.99, blue: 0.91)
            let meadow = Color(red: 0.48, green: 0.72, blue: 0.39)
            box(CGRect(x: 0, y: 0, width: 1000, height: 380), Color(red: 0.79, green: 0.92, blue: 0.95))
            context.fill(Path(ellipseIn: CGRect(x: 731, y: 33, width: 114, height: 114)),
                         with: .color(Color(red: 1, green: 0.76, blue: 0.25)))
            for (x,y) in [(433,60),(842,84),(331,117)] {
                box(CGRect(x: x, y: y, width: 104, height: 14), snow, radius: 7)
                box(CGRect(x: x + 24, y: y - 10, width: 48, height: 21), snow, radius: 11)
            }
            for (x,y,w) in [(475.0,125.0,165.0),(742,114,160),(910,58,205),(615,48,190)] {
                let foot = 258.0
                paint(Color(red: 0.33, green: 0.54, blue: 0.62), [
                    .init(x: x-w, y: foot), .init(x: x, y: y), .init(x: x+w, y: foot)])
                paint(Color(red: 0.22, green: 0.40, blue: 0.50), [
                    .init(x: x, y: y), .init(x: x+w, y: foot), .init(x: x+22, y: foot)])
                let edge = (foot-y)*0.37
                paint(snow, [.init(x: x, y: y), .init(x: x+w*0.37, y: y+edge),
                             .init(x: x+21, y: y+edge*0.70), .init(x: x+4, y: y+edge*1.08),
                             .init(x: x-17, y: y+edge*0.65), .init(x: x-w*0.37, y: y+edge)])
            }
            paint(meadow, [.init(x: 250,y: 185),.init(x: 675,y: 238),.init(x: 1000,y: 167),
                           .init(x: 1000,y: 290),.init(x: 250,y: 290)])
            box(CGRect(x: 0, y: 244, width: 1000, height: 136), lake)
            for (x,y,width) in [(465,257,84),(695,271,114),(785,261,31),(818,288,78),(365,282,140)] {
                box(CGRect(x: x, y: y, width: width, height: 4), snow.opacity(0.65), radius: 2)
            }
            for i in 0..<5 {
                let x = 735 + i*34
                let y = 215 - (i%3)*8
                box(CGRect(x: x, y: y, width: 30, height: 246-y), snow)
                box(CGRect(x: x+11, y: y+9, width: 7, height: 12), pine)
                paint(Color(red: 0.74, green: 0.27, blue: 0.20), [
                    .init(x: x-4, y: y),.init(x: x+15, y: y-20),.init(x: x+34, y: y)])
            }
            let red = Color(red: 0.87, green: 0.19, blue: 0.14)
            switch weg {
            case .zug:
                // Viadukt mit rotem Zug.
                for i in 0..<6 {
                    let x = 360 + i*85
                    box(CGRect(x: x, y: 320, width: 24, height: 60), pine)
                }
                box(CGRect(x: 305, y: 311, width: 565, height: 16), pine)
                for x in [549,631,713] {
                    box(CGRect(x: x, y: 274, width: 80, height: 37), red, radius: 9)
                    for i in 0..<3 {
                        box(CGRect(x: x+9+i*22, y: 281, width: 17, height: 14), snow, radius: 3)
                    }
                    box(CGRect(x: x, y: 299, width: 80, height: 3), snow)
                }
            case .schiff:
                // Wellen, Schiffsrumpf, zwei Decks und Wimpel.
                for (x, y, width) in [(471,322,115),(520,335,84),(590,348,114),(651,330,95)] {
                    box(CGRect(x: x, y: y, width: width, height: 5), snow, radius: 2)
                }
                paint(pine, [.init(x: 558, y: 292), .init(x: 802, y: 292),
                             .init(x: 770, y: 323), .init(x: 582, y: 323)])
                box(CGRect(x: 579, y: 265, width: 188, height: 28), snow, radius: 6)
                box(CGRect(x: 615, y: 241, width: 106, height: 26), snow, radius: 6)
                box(CGRect(x: 665, y: 197, width: 5, height: 45), pine)
                paint(red, [.init(x: 667, y: 197), .init(x: 623, y: 209), .init(x: 667, y: 221)])
                for i in 0..<8 {
                    box(CGRect(x: 590 + i*22, y: 273, width: 13, height: 12), pine, radius: 3)
                }
                for i in 0..<4 {
                    box(CGRect(x: 628 + i*22, y: 246, width: 14, height: 12), pine, radius: 3)
                }
                box(CGRect(x: 570, y: 291, width: 215, height: 7), red, radius: 3)
            case nil:
                break
            }
            paint(pine, [.init(x: 675,y: 380),.init(x: 845,y: 300),.init(x: 1000,y: 258),.init(x: 1000,y: 380)])
            for (x,y,h) in [(885,298,112),(948,302,168),(989,267,92),(827,326,76)] {
                for tier in 0..<3 {
                    let top = y-h+tier*h/5
                    let width = h/5+tier*6
                    paint(tier == 2 ? pine : Color(red: 0.10, green: 0.42, blue: 0.32), [
                        .init(x: x, y: top),.init(x: x+width, y: top+h/2),.init(x: x-width, y: top+h/2)])
                }
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
