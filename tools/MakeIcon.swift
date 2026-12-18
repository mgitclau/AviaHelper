// Renders the app icon PNG from the mascot drawing.
// swiftc -swift-version 5 Sources/Theme.swift Sources/Mascot.swift tools/MakeIcon.swift -o build/makeicon && build/makeicon out.png
import SwiftUI

@main struct MakeIcon {
    @MainActor static func main() {
        let view = ZStack {
            RoundedRectangle(cornerRadius: 230).fill(Theme.yellow)
            RoundedRectangle(cornerRadius: 230).strokeBorder(Theme.ink, lineWidth: 36)
            MascotDrawing(sleeping: false).frame(width: 760, height: 806).offset(y: 10)
        }
        .frame(width: 1024, height: 1024)
        let r = ImageRenderer(content: view)
        r.scale = 1
        guard let cg = r.cgImage else { fatalError("render failed") }
        let rep = NSBitmapImageRep(cgImage: cg)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
    }
}
