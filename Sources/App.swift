import SwiftUI

@main
struct AviaHelperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            RootView().environmentObject(delegate.helper)
        } label: {
            MenuLabel().environmentObject(delegate.helper)
        }
        .menuBarExtraStyle(.window)
    }
}

/// Owns the shared engine and the welcome window, which appears on every launch
/// and whenever the app is double-clicked again while already running —
/// so the app is usable even if the menu-bar icon is hidden behind the notch.
@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    let helper = Helper()
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ note: Notification) { showWelcome() }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showWelcome()
        return true
    }

    func showWelcome() {
        if window == nil {
            let host = NSHostingController(rootView: WelcomeView().environmentObject(helper))
            host.sizingOptions = .preferredContentSize
            let w = NSWindow(contentViewController: host)
            w.title = L("app.name")
            w.styleMask = [.titled, .closable, .miniaturizable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                Image(nsImage: MenuIcon.image).renderingMode(.template)
                    .padding(5).background(RoundedRectangle(cornerRadius: 6).fill(Theme.yellow))
                Text(L("welcome.tip"))
                    .font(.system(size: 12, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(10)
            .card(Theme.paper, radius: 12, dashed: true)
            .padding(.horizontal, 14).padding(.top, 12)
            RootView()
        }
        .background(Theme.cream)
        .foregroundStyle(Theme.ink)
        .environment(\.colorScheme, .light)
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
