import AppKit
import ApplicationServices
import CoreGraphics
import IOKit.pwr_mgt

/// Everything that touches the real mouse / system permissions.
enum Mouse {
    static func isTrusted() -> Bool { AXIsProcessTrusted() }

    /// Adds the app to the Accessibility list and shows the system prompt.
    static func requestAccess() {
        let opts = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
    }

    static func openSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    /// Seconds since the last real keyboard/mouse input.
    static func idleSeconds() -> Double {
        CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    }

    static var location: CGPoint { CGEvent(source: nil)?.location ?? .zero }

    private static let source = CGEventSource(stateID: .hidSystemState)

    static func move(to p: CGPoint) {
        CGEvent(mouseEventSource: source, mouseType: .mouseMoved,
                mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cghidEventTap)
    }

    /// Move `px` pixels and straight back, and tell the power manager the user is active.
    static func nudge(px: Int) {
        let p = location
        move(to: CGPoint(x: p.x + CGFloat(px), y: p.y))
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { move(to: p) }
        var id: IOPMAssertionID = 0
        IOPMAssertionDeclareUserActivity("Avia's Helper" as CFString, kIOPMUserActiveLocal, &id)
    }

    /// Visibly drag the cursor around a square so the user can confirm it works.
    @MainActor static func drawSquare(size: CGFloat = 60) async {
        let o = location
        let corners = [CGPoint(x: size, y: 0), CGPoint(x: size, y: size), CGPoint(x: 0, y: size), .zero]
        var from = CGPoint.zero
        for c in corners {
            for s in 1...12 {
                let t = CGFloat(s) / 12
                move(to: CGPoint(x: o.x + from.x + (c.x - from.x) * t, y: o.y + from.y + (c.y - from.y) * t))
                try? await Task.sleep(nanoseconds: 25_000_000)
            }
            from = c
            try? await Task.sleep(nanoseconds: 120_000_000)
        }
    }
}
