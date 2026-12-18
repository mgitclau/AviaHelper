import Foundation

/// One planned "step away" break, relative to the start of the session.
struct AwayBreak: Equatable {
    var startMinute: Double   // minutes after session start
    var minutes: Int          // length of the break
    var endMinute: Double { startMinute + Double(minutes) }
}

enum Schedule {
    /// At most 2 breaks per hour.
    static func maxTimes(hours: Int) -> Int { max(1, hours * 2) }

    /// Average gap (minutes) between break starts.
    static func slot(hours: Int, times: Int) -> Double { Double(hours * 60) / Double(max(1, times)) }

    /// Longer than 2 h between breaks on average → warn.
    static func isSparse(hours: Int, times: Int) -> Bool { slot(hours: hours, times: times) > 120 }

    static func suggestedMin(hours: Int) -> Int { max(1, Int((Double(hours) / 2).rounded(.up))) }

    /// Cut the session into `times` equal slots and put one random 15–30 min break in each.
    /// Consecutive break starts are therefore never more than 2 slots apart.
    static func make<G: RandomNumberGenerator>(hours: Int, times: Int, using rng: inout G) -> [AwayBreak] {
        let times = min(max(1, times), maxTimes(hours: hours))
        let slot = slot(hours: hours, times: times)
        var out: [AwayBreak] = []
        for i in 0..<times {
            let wanted = Int.random(in: 15...30, using: &rng)
            let dur = max(1, min(wanted, Int(slot) - 4))
            let room = max(0, slot - Double(dur) - 4)
            let start = Double(i) * slot + 2 + Double.random(in: 0...room, using: &rng)
            out.append(AwayBreak(startMinute: start, minutes: dur))
        }
        return out
    }

    static func make(hours: Int, times: Int) -> [AwayBreak] {
        var g = SystemRandomNumberGenerator()
        return make(hours: hours, times: times, using: &g)
    }
}
