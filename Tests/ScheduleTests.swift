// Build & run: swiftc Sources/Schedule.swift Tests/ScheduleTests.swift -o build/tests && build/tests
import Foundation

@main struct Tests {
    static func main() {
        var fails = 0
        func check(_ ok: Bool, _ msg: String) { if !ok { fails += 1; print("FAIL:", msg) } }
        for hours in 1...12 {
            for times in 1...Schedule.maxTimes(hours: hours) {
                for _ in 0..<200 {
                    let p = Schedule.make(hours: hours, times: times)
                    let total = Double(hours * 60), slot = Schedule.slot(hours: hours, times: times)
                    check(p.count == times, "count \(hours)h \(times)x")
                    for (i, b) in p.enumerated() {
                        check(b.startMinute >= 0 && b.endMinute <= total, "bounds \(hours)h \(times)x \(b)")
                        check(b.minutes >= 1 && b.minutes <= 30, "duration \(b)")
                        if slot >= 34 { check(b.minutes >= 15, "min 15 when room \(hours)h \(times)x \(b)") }
                        if i > 0 {
                            check(b.startMinute >= p[i-1].endMinute, "overlap \(hours)h \(times)x")
                            check(b.startMinute - p[i-1].startMinute <= 2 * slot, "gap \(hours)h \(times)x")
                        }
                    }
                }
            }
        }
        // Too many requested → clamped to 2/hour
        check(Schedule.make(hours: 3, times: 20).count == 6, "clamp")
        check(Schedule.isSparse(hours: 8, times: 3) && !Schedule.isSparse(hours: 8, times: 4), "sparse rule")
        print(fails == 0 ? "ALL PASS" : "\(fails) failures")
        exit(fails == 0 ? 0 : 1)
    }
}
