import SwiftUI

/// "Doudou": an original little white mouse hugging a honey pot.
struct Mascot: View {
    var sleeping = false
    var bobbing = false

    var body: some View {
        if bobbing {
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let s = (sin(t * 2 * .pi / 1.6) + 1) / 2
                MascotDrawing(sleeping: sleeping)
                    .offset(y: -4 * s)
                    .rotationEffect(.degrees(-3 * s))
            }
        } else {
            MascotDrawing(sleeping: sleeping)
        }
    }
}

struct MascotDrawing: View {
    var sleeping: Bool

    var body: some View {
        Canvas { c, size in
            let k = min(size.width / 100, size.height / 106)
            c.translateBy(x: (size.width - 100 * k) / 2, y: (size.height - 106 * k) / 2)
            c.scaleBy(x: k, y: k)

            func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double) -> Path {
                Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))
            }
            let ink = GraphicsContext.Shading.color(Theme.ink)
            func blob(_ p: Path, _ fill: Color, _ w: Double = 3.2) {
                c.fill(p, with: .color(fill))
                c.stroke(p, with: ink, style: StrokeStyle(lineWidth: w, lineJoin: .round))
            }

            // ears + head
            for x in [24.0, 76.0] {
                blob(oval(x, 30, 17, 17), .white)
                c.fill(oval(x, 30, 9, 9), with: .color(Theme.pink))
            }
            blob(oval(50, 60, 33, 30), .white)

            // eyes
            if sleeping {
                for x in [33.0, 57.0] {
                    var p = Path()
                    p.move(to: CGPoint(x: x, y: 57))
                    p.addQuadCurve(to: CGPoint(x: x + 10, y: 57), control: CGPoint(x: x + 5, y: 61))
                    c.stroke(p, with: ink, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
            } else {
                c.fill(oval(38, 56, 4, 4), with: ink)
                c.fill(oval(62, 56, 4, 4), with: ink)
            }

            // cheeks, nose, whiskers
            c.fill(oval(30, 66, 4, 4), with: .color(Theme.pink.opacity(0.7)))
            c.fill(oval(70, 66, 4, 4), with: .color(Theme.pink.opacity(0.7)))
            blob(oval(50, 66, 4.5, 4.5), Theme.red, 2.4)
            var w = Path()
            for (a, b) in [((30.0, 68.0), (18.0, 68.0)), ((30, 73), (19, 77)), ((70, 68), (82, 68)), ((70, 73), (81, 77))] {
                w.move(to: CGPoint(x: a.0, y: a.1)); w.addLine(to: CGPoint(x: b.0, y: b.1))
            }
            c.stroke(w, with: ink, style: StrokeStyle(lineWidth: 2, lineCap: .round))

            // honey pot
            var pot = Path()
            pot.move(to: CGPoint(x: 34, y: 82))
            pot.addQuadCurve(to: CGPoint(x: 37, y: 101), control: CGPoint(x: 31, y: 92))
            pot.addQuadCurve(to: CGPoint(x: 63, y: 101), control: CGPoint(x: 50, y: 106))
            pot.addQuadCurve(to: CGPoint(x: 66, y: 82), control: CGPoint(x: 69, y: 92))
            pot.closeSubpath()
            blob(pot, Theme.pot, 2.8)
            blob(Path(roundedRect: CGRect(x: 31, y: 77, width: 38, height: 7), cornerRadius: 3.5), Theme.potRim, 2.8)
            var drip = Path()
            drip.move(to: CGPoint(x: 40, y: 84))
            drip.addQuadCurve(to: CGPoint(x: 43, y: 90), control: CGPoint(x: 40, y: 90))
            drip.addQuadCurve(to: CGPoint(x: 46, y: 84), control: CGPoint(x: 46, y: 90))
            blob(drip, Theme.honey, 2)
            var shine = Path()
            shine.move(to: CGPoint(x: 44, y: 92))
            shine.addQuadCurve(to: CGPoint(x: 56, y: 92), control: CGPoint(x: 50, y: 95))
            c.stroke(shine, with: .color(Theme.ink.opacity(0.6)), lineWidth: 2)
            // paws
            blob(oval(33, 80, 5, 4), .white, 2.8)
            blob(oval(67, 80, 5, 4), .white, 2.8)

            if sleeping {
                c.draw(Text("z z").font(.system(size: 15, weight: .black, design: .rounded)).foregroundColor(Theme.soft),
                       at: CGPoint(x: 86, y: 12))
            }
        }
    }
}

/// Template image for the menu bar: mouse head silhouette with eye holes.
enum MenuIcon {
    static let image: NSImage = {
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            NSColor.black.setFill()
            NSBezierPath(ovalIn: NSRect(x: 1, y: 1.5, width: 7, height: 7)).fill()
            NSBezierPath(ovalIn: NSRect(x: 10, y: 1.5, width: 7, height: 7)).fill()
            NSBezierPath(ovalIn: NSRect(x: 2.5, y: 4.5, width: 13, height: 12)).fill()
            NSGraphicsContext.current?.compositingOperation = .clear
            NSBezierPath(ovalIn: NSRect(x: 5.6, y: 8.6, width: 2.2, height: 2.2)).fill()
            NSBezierPath(ovalIn: NSRect(x: 10.2, y: 8.6, width: 2.2, height: 2.2)).fill()
            NSBezierPath(ovalIn: NSRect(x: 7.9, y: 11.8, width: 2.2, height: 2)).fill()
            return true
        }
        img.isTemplate = true
        return img
    }()
}
