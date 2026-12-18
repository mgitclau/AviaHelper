import SwiftUI

enum Tab: String, CaseIterable { case always, timer, away, tools }

// MARK: - building blocks

struct Card: ViewModifier {
    var fill: Color = .white
    var radius: CGFloat = 14
    var line: CGFloat = 2
    var dashed = false
    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle(cornerRadius: radius).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: radius)
                .strokeBorder(Theme.ink, style: StrokeStyle(lineWidth: line, dash: dashed ? [5, 3] : [])))
    }
}
extension View {
    func card(_ fill: Color = .white, radius: CGFloat = 14, line: CGFloat = 2, dashed: Bool = false) -> some View {
        modifier(Card(fill: fill, radius: radius, line: line, dashed: dashed))
    }
}

struct ChunkyButton: ButtonStyle {
    var fill: Color = .white
    var text: Color = Theme.ink
    var big = false
    func makeBody(configuration: Configuration) -> some View {
        let r: CGFloat = big ? 16 : 12
        let drop: CGFloat = big ? 4 : 3
        configuration.label
            .font(.system(size: big ? 17 : 13, weight: .heavy, design: .rounded))
            .foregroundStyle(text)
            .padding(.vertical, big ? 12 : 6).padding(.horizontal, 12)
            .frame(maxWidth: big ? .infinity : nil)
            .background(RoundedRectangle(cornerRadius: r).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: r).strokeBorder(Theme.ink, lineWidth: big ? 2.5 : 2))
            .offset(y: configuration.isPressed ? drop - 1 : 0)
            .background(RoundedRectangle(cornerRadius: r).fill(Theme.ink).offset(y: drop))
            .contentShape(Rectangle())
    }
}

struct Note: View {
    enum Kind { case plain, ok, warn }
    var text: String
    var kind: Kind = .plain
    var body: some View {
        Text(text)
            .font(.system(size: 12, design: .rounded))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .card(kind == .ok ? Theme.ok : kind == .warn ? Theme.warn : .white, radius: 10, dashed: true)
    }
}

struct StepRow: View {
    var label: String
    @Binding var value: Int
    var range: ClosedRange<Int>
    var step = 1
    var unit: String
    var disabled = false
    var body: some View {
        HStack {
            Text(label).font(.system(size: 13.5, weight: .semibold, design: .rounded))
            Spacer()
            HStack(spacing: 0) {
                btn("−") { value = max(range.lowerBound, value - step) }
                Text(L(unit, value))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded).monospacedDigit())
                    .frame(minWidth: 70)
                btn("+") { value = min(range.upperBound, value + step) }
            }
            .card(radius: 10)
            .opacity(disabled ? 0.45 : 1)
            .disabled(disabled)
        }
    }
    func btn(_ t: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).font(.system(size: 17, weight: .heavy)).frame(width: 30, height: 28).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

// MARK: - root

struct RootView: View {
    @EnvironmentObject var h: Helper
    @State private var tab: Tab = .always

    var body: some View {
        VStack(spacing: 0) {
            Header()
            Hero().padding(.horizontal, 14)
            TabBar(tab: $tab).padding(.horizontal, 14).padding(.top, 12)
            Group {
                switch tab {
                case .always: AlwaysPanel()
                case .timer: TimerPanel()
                case .away: AwayPanel()
                case .tools: ToolsPanel()
                }
            }
            .padding(.horizontal, 16).padding(.top, 12)
            Footer(tab: tab)
        }
        .frame(width: 360)
        .background(Theme.cream)
        .foregroundStyle(Theme.ink)
        .environment(\.colorScheme, .light)
        .font(.system(size: 13, design: .rounded))
    }
}

struct Header: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L("app.name")).font(.system(size: 20, weight: .heavy, design: .rounded))
                Text(L("app.sub")).font(.system(size: 11.5, design: .rounded)).foregroundStyle(Theme.soft)
            }
            Spacer()
            let (t, f, c): (String, Color, Color) =
                !h.running ? (L("pill.idle"), .white, Theme.ink)
                : h.isAway ? (L("pill.away"), Theme.yellow, Theme.ink)
                : (L("pill.run"), Theme.green, .white)
            Text(t).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(c)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Capsule().fill(f)).overlay(Capsule().strokeBorder(Theme.ink, lineWidth: 2))
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 10)
    }
}

struct Hero: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        HStack(spacing: 14) {
            Mascot(sleeping: h.isAway, bobbing: h.running && !h.isAway).frame(width: 84, height: 89)
            VStack(alignment: .leading, spacing: 3) {
                Text(say).font(.system(size: 13.5, design: .rounded))
                Text(big).font(.system(size: 25, weight: .heavy, design: .rounded).monospacedDigit())
                Text(sub).font(.system(size: 12, design: .rounded))
                    .foregroundStyle(h.running && !h.trusted ? Theme.red : Theme.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .card(Theme.paper, radius: 18, line: 2.5)
    }

    var say: String {
        !h.running ? L("hero.idle.say") : h.isAway ? L("hero.away.say") : L("hero.run.say")
    }
    var big: String {
        !h.running ? "--" : h.isAway ? L("hero.minutes", h.awayMinutesLeft) : L("hero.seconds", h.secondsToNudge)
    }
    var sub: String {
        guard h.running else { return L("hero.idle.sub") }
        if !h.trusted { return L("hero.noperm") }
        if h.isAway { return L("hero.away.sub") }
        guard let end = h.endDate else { return L("hero.always.sub") }
        let s = h.secondsLeft
        return L("hero.timed.sub", s / 3600, s % 3600 / 60, end.formatted(date: .omitted, time: .shortened))
    }
}

struct TabBar: View {
    @Binding var tab: Tab
    var body: some View {
        HStack(spacing: 6) {
            ForEach(Tab.allCases, id: \.self) { t in
                let on = t == tab
                Button { tab = t } label: {
                    VStack(spacing: 3) {
                        Circle().fill(color(t)).frame(width: 20, height: 20)
                            .overlay(Circle().strokeBorder(Theme.ink, lineWidth: 2))
                        Text(L("tab." + t.rawValue)).font(.system(size: 12, weight: .bold, design: .rounded))
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 7)
                    .card(on ? tint(t) : .white, radius: 12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.ink).offset(y: on ? 3 : 0))
                    .offset(y: on ? -2 : 0)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
    func color(_ t: Tab) -> Color { [Tab.always: Theme.green, .timer: Theme.blue, .away: Theme.yellow, .tools: Theme.red][t]! }
    func tint(_ t: Tab) -> Color { [Tab.always: Theme.tintGreen, .timer: Theme.tintBlue, .away: Theme.tintYellow, .tools: Theme.tintRed][t]! }
}

// MARK: - panels

struct PanelTitle: View {
    var title: String, desc: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 15, weight: .bold, design: .rounded))
            Text(desc).font(.system(size: 12.5, design: .rounded)).foregroundStyle(Theme.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CommonRows: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        StepRow(label: L("row.interval"), value: $h.interval, range: 15...180, step: 15, unit: "unit.sec", disabled: h.running)
        StepRow(label: L("row.px"), value: $h.px, range: 1...5, unit: "unit.px", disabled: h.running)
    }
}

struct AlwaysPanel: View {
    var body: some View {
        VStack(spacing: 10) {
            PanelTitle(title: L("tab.always"), desc: L("always.desc"))
            CommonRows()
            Note(text: L("always.note"))
        }
    }
}

struct TimerPanel: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        VStack(spacing: 10) {
            PanelTitle(title: L("tab.timer"), desc: L("timer.desc"))
            StepRow(label: L("row.hours"), value: $h.hours, range: 1...12, unit: "unit.hours", disabled: h.running)
            CommonRows()
            let end = h.running && h.mode == .timer ? h.endDate! : h.now.addingTimeInterval(Double(h.hours) * 3600)
            Note(text: L("timer.note", end.formatted(date: .omitted, time: .shortened)), kind: .ok)
        }
    }
}

struct AwayPanel: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        VStack(spacing: 10) {
            PanelTitle(title: L("tab.away"), desc: L("away.desc"))
            StepRow(label: L("row.awayHours"), value: $h.hours, range: 1...12, unit: "unit.hours", disabled: h.running)
            StepRow(label: L("row.times"), value: $h.times, range: 1...Schedule.maxTimes(hours: h.hours), unit: "unit.times", disabled: h.running)
            CommonRows()
            densityNote
            Timeline()
            HStack {
                Text(L("away.plan")).font(.system(size: 13, weight: .bold, design: .rounded))
                Spacer()
                Button(L("away.reroll")) { h.regenerate() }
                    .buttonStyle(.plain).font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.soft).underline()
                    .disabled(h.running).opacity(h.running ? 0.4 : 1)
            }
            PlanList()
        }
    }

    @ViewBuilder var densityNote: some View {
        if Schedule.isSparse(hours: h.hours, times: h.times) {
            Note(text: L("away.sparse", String(format: "%.1f", Schedule.slot(hours: h.hours, times: h.times) / 60),
                         Schedule.suggestedMin(hours: h.hours)), kind: .warn)
        } else {
            Note(text: L("away.ok", Int(Schedule.slot(hours: h.hours, times: h.times).rounded()),
                         h.plan.reduce(0) { $0 + $1.minutes }), kind: .ok)
        }
    }
}

struct Timeline: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        let total = Double(h.hours * 60)
        VStack(spacing: 3) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Theme.tintGreen
                    ForEach(Array(h.plan.enumerated()), id: \.offset) { _, b in
                        Rectangle().fill(Theme.yellow)
                            .overlay(Rectangle().stroke(Theme.ink, lineWidth: 1.5))
                            .frame(width: max(2, g.size.width * Double(b.minutes) / total))
                            .offset(x: g.size.width * b.startMinute / total)
                    }
                    if h.running && h.mode == .away {
                        let pos = min(1, h.now.timeIntervalSince(h.startDate) / 60 / total)
                        Rectangle().fill(Theme.red).frame(width: 3).offset(x: g.size.width * pos - 1.5)
                    }
                }
            }
            .frame(height: 28)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.ink, lineWidth: 2))
            HStack {
                ForEach(0..<5) { i in
                    Text(h.planBase.addingTimeInterval(total * 60 * Double(i) / 4).formatted(date: .omitted, time: .shortened))
                    if i < 4 { Spacer() }
                }
            }
            .font(.system(size: 10, design: .rounded).monospacedDigit()).foregroundStyle(Theme.soft)
        }
    }
}

struct PlanList: View {
    @EnvironmentObject var h: Helper
    var body: some View {
        let m = h.now.timeIntervalSince(h.startDate) / 60
        let live = h.running && h.mode == .away
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible())], spacing: 6) {
                ForEach(Array(h.plan.enumerated()), id: \.offset) { i, b in
                    let done = live && m >= b.endMinute
                    let cur = live && m >= b.startMinute && m < b.endMinute
                    HStack(spacing: 4) {
                        Text("\(i + 1). " + h.planBase.addingTimeInterval(b.startMinute * 60).formatted(date: .omitted, time: .shortened))
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded).monospacedDigit())
                        Text(L("away.item", b.minutes)).font(.system(size: 11, design: .rounded)).foregroundStyle(Theme.soft)
                        Spacer(minLength: 0)
                    }
                    .strikethrough(done)
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .card(cur ? Theme.yellow : .white, radius: 10)
                    .opacity(done ? 0.45 : 1)
                }
            }
        }
        .frame(maxHeight: 132)
    }
}

struct ToolsPanel: View {
    @EnvironmentObject var h: Helper
    @State private var checking = false
    @State private var checked = false
    @State private var testing = false
    @State private var ask = false
    @State private var saw: Bool?

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(L("tools.perm")).font(.system(size: 14, weight: .bold, design: .rounded))
                HStack(spacing: 8) {
                    Circle().fill(checking ? Theme.yellow : !checked ? Color(white: 0.85) : h.trusted ? Theme.green : Theme.red)
                        .frame(width: 18, height: 18)
                        .overlay(Circle().strokeBorder(Theme.ink, lineWidth: 2))
                        .overlay(Text(checking || !checked ? "" : h.trusted ? "✓" : "!")
                            .font(.system(size: 11, weight: .black)).foregroundStyle(.white))
                    Text(L("tools.ax")).font(.system(size: 13, design: .rounded))
                }
                if checked && !checking {
                    Note(text: h.trusted ? L("tools.ok") : L("tools.no"), kind: h.trusted ? .ok : .warn)
                }
                HStack(spacing: 8) {
                    Button(L("tools.check")) { check() }.buttonStyle(ChunkyButton(fill: Theme.yellow))
                    if checked && !checking && !h.trusted {
                        Button(L("tools.open")) { Mouse.requestAccess(); Mouse.openSettings() }.buttonStyle(ChunkyButton())
                    }
                }.padding(.bottom, 3)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(12).card()

            VStack(alignment: .leading, spacing: 8) {
                Text(L("tools.test")).font(.system(size: 14, weight: .bold, design: .rounded))
                Text(L("tools.test.desc")).font(.system(size: 12.5, design: .rounded)).foregroundStyle(Theme.soft)
                    .fixedSize(horizontal: false, vertical: true)
                Button(L("tools.test.btn")) { test() }
                    .buttonStyle(ChunkyButton(fill: Theme.blue)).disabled(testing).padding(.bottom, 3)
                if ask {
                    Text(L("tools.test.ask")).font(.system(size: 13, weight: .bold, design: .rounded))
                    HStack(spacing: 8) {
                        Button(L("tools.saw.yes")) { saw = true; ask = false }.buttonStyle(ChunkyButton(fill: Theme.green, text: .white))
                        Button(L("tools.saw.no")) { saw = false; ask = false }.buttonStyle(ChunkyButton())
                    }.padding(.bottom, 3)
                }
                if let s = saw {
                    Note(text: s ? L("tools.saw.ok") : L("tools.saw.bad"), kind: s ? .ok : .warn)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(12).card()
        }
    }

    func check() {
        checking = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            h.refreshPermission(); checking = false; checked = true
        }
    }

    func test() {
        testing = true; ask = false; saw = nil
        Task { @MainActor in
            await Mouse.drawSquare()
            testing = false; ask = true
        }
    }
}

struct Footer: View {
    @EnvironmentObject var h: Helper
    var tab: Tab
    var body: some View {
        VStack(spacing: 10) {
            if tab != .tools || h.running {
                if h.running {
                    Button(L("foot.stop")) { h.stop() }.buttonStyle(ChunkyButton(big: true))
                } else {
                    Button(L("foot.start")) { h.start(Helper.Mode(rawValue: tab.rawValue) ?? .always) }
                        .buttonStyle(ChunkyButton(fill: Theme.red, text: .white, big: true))
                }
            }
            HStack {
                Text(L("foot.moves", h.moves))
                Spacer()
                Button(L("foot.quit")) { NSApp.terminate(nil) }.buttonStyle(.plain).underline()
            }
            .font(.system(size: 11.5, design: .rounded)).foregroundStyle(Theme.soft)
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 14)
    }
}
