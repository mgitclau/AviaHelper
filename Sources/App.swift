import SwiftUI

@main
struct AviaHelperApp: App {
    @StateObject private var helper = Helper()

    var body: some Scene {
        MenuBarExtra {
            RootView().environmentObject(helper)
        } label: {
            MenuLabel().environmentObject(helper)
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuLabel: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        HStack(spacing: 3) {
            Image(nsImage: MenuIcon.image)
            if let t = h.trayText { Text(t).monospacedDigit() }
        }
    }
}
