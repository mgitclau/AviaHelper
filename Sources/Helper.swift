import Foundation
import SwiftUI

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }
func L(_ key: String, _ args: CVarArg...) -> String { String(format: L(key), arguments: args) }

/// The engine: settings, run state and the once-a-second tick.
@MainActor final class Helper: ObservableObject {
    enum Mode: String { case always, timer, away }

    private let d = UserDefaults.standard

    @Published var interval: Int { didSet { d.set(interval, forKey: "interval") } }
    @Published var px: Int { didSet { d.set(px, forKey: "px") } }
    @Published var hours: Int {
        didSet {
            d.set(hours, forKey: "hours")
            if times > Schedule.maxTimes(hours: hours) { times = Schedule.maxTimes(hours: hours) }
            regenerate()
        }
    }
    @Published var times: Int { didSet { d.set(times, forKey: "times"); regenerate() } }

    @Published private(set) var running = false
    @Published private(set) var mode: Mode = .always
    @Published private(set) var startDate = Date()
    @Published private(set) var endDate: Date?
    @Published private(set) var nextNudge = Date()
    @Published private(set) var plan: [AwayBreak] = []
    @Published private(set) var moves = 0
    @Published private(set) var now = Date()
    @Published private(set) var trusted = Mouse.isTrusted()

    private var timer: Timer?

    init() {
        let ud = UserDefaults.standard
        func int(_ k: String, _ def: Int) -> Int { ud.object(forKey: k) == nil ? def : ud.integer(forKey: k) }
        interval = int("interval", 45)
        px = int("px", 1)
        hours = int("hours", 8)
        times = int("times", 6)
        times = min(times, Schedule.maxTimes(hours: hours))
        plan = Schedule.make(hours: hours, times: times)
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    // MARK: derived

    /// Plan times are relative to this date (session start, or "now" for the preview).
    var planBase: Date { running && mode == .away ? startDate : now }

    var currentBreak: AwayBreak? {
        guard running, mode == .away else { return nil }
        let m = now.timeIntervalSince(startDate) / 60
        return plan.first { m >= $0.startMinute && m < $0.endMinute }
    }
    var isAway: Bool { currentBreak != nil }

    var awayMinutesLeft: Int {
        guard let b = currentBreak else { return 0 }
        return Int((b.endMinute - now.timeIntervalSince(startDate) / 60).rounded(.up))
    }
    var secondsToNudge: Int { max(0, Int(nextNudge.timeIntervalSince(now).rounded(.up))) }
    var secondsLeft: Int { endDate.map { max(0, Int($0.timeIntervalSince(now))) } ?? 0 }

    var trayText: String? {
        guard running else { return nil }
        if isAway { return "zz" }
        guard endDate != nil else { return nil }
        let s = secondsLeft
        return String(format: "%d:%02d", s / 3600, s % 3600 / 60)
    }

    // MARK: actions

    func regenerate() {
        guard !running else { return }
        plan = Schedule.make(hours: hours, times: times)
    }

    func start(_ m: Mode) {
        now = Date()
        mode = m
        startDate = now
        endDate = m == .always ? nil : now.addingTimeInterval(Double(hours) * 3600)
        nextNudge = now.addingTimeInterval(Double(interval))
        moves = 0
        running = true
    }

    func stop() { running = false }

    func refreshPermission() { trusted = Mouse.isTrusted() }

    private func jittered() -> TimeInterval { Double(max(10, interval + Int.random(in: -5...5))) }

    private func tick() {
        now = Date()
        trusted = Mouse.isTrusted()
        guard running else { return }
        if let e = endDate, now >= e { stop(); return }
        if isAway {
            nextNudge = now.addingTimeInterval(2)   // nudge soon after the break ends
            return
        }
        if now >= nextNudge {
            // If the user is actually using the computer, no need to move anything.
            if Mouse.idleSeconds() >= 10 {
                Mouse.nudge(px: px)
                moves += 1
            }
            nextNudge = now.addingTimeInterval(jittered())
        }
    }
}
