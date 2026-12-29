import AppKit

// Pip looks at the clock with you. When the afternoon goes by, the evening comes or something is due and little has happened yet,
// he says so once, with something kind and one small way to start. He never comes with a timer running, on a call or in the middle of a word.

struct Nudge: Equatable {
    enum Moment: String, CaseIterable { case afternoon, late, evening, due }
    /// Everything there is to go by.
    struct Look {
        /// The time as hours, 14.5 is half past two.
        var hour: Double
        var done: Int, target: Int
        /// Minutes since the last session ended, and since Pip last came. Nil when neither happened today.
        var worked: Double?, came: Double?
        /// Minutes until the next thing with a time on it today.
        var due: Double?
        var weekend = false
        /// Something is due today or tomorrow.
        var close = false
        /// What he has come for today.
        var said: Set<String> = []
    }
    /// No more than this in a day, and never closer together than this many minutes.
    static let most = 3, apart = 75.0

    static func now(_ l: Look) -> Moment? {
        guard l.said.count < most, l.came ?? .infinity >= apart, l.worked ?? .infinity >= 45 else { return nil }
        // Something with a time comes before everything, also on a finished day.
        if let d = l.due, d >= 20, d <= 180, !l.said.contains(Moment.due.rawValue) { return .due }
        // Weekends are yours, unless you have begun or something is close.
        guard l.done < l.target, !l.weekend || l.done > 0 || l.close else { return nil }
        func new(_ m: Moment) -> Moment? { l.said.contains(m.rawValue) ? nil : m }
        switch l.hour {
        case 14.75..<16.25: return l.done * 2 < l.target ? new(.afternoon) : nil
        case 16.75..<18: return new(.late)
        case 19..<20.75: return new(.evening)
        default: return nil
        }
    }

    /// "It's almost 3 PM", the way you would say it.
    static func clock(_ date: Date, _ calendar: Calendar) -> String {
        let h = calendar.component(.hour, from: date), m = calendar.component(.minute, from: date)
        func name(_ h: Int) -> String { h % 24 == 0 ? "midnight" : h == 12 ? "noon" : "\(h % 12 == 0 ? 12 : h % 12) \(h % 24 < 12 ? "AM" : "PM")" }
        return m >= 40 ? "It's almost \(name(h + 1))." : m < 8 ? "It's \(name(h))." : m < 25 ? "It's just past \(name(h))." : "It's past \(name(h))."
    }
    /// The reason under the title: the time, one thing worth knowing, then something kind. What doesn't fit is left out from the middle.
    static func reason(clock: String, fact: String?, kind: String) -> String {
        let all = [clock, fact, kind].compactMap { $0 }.joined(separator: " ")
        return all.count <= 100 ? all : fact.map { f in (f + " " + kind).count <= 100 ? f + " " + kind : f.count <= 100 ? f : kind } ?? kind
    }
}

extension AppDelegate {
    /// Whether Pip looks in when a day is slow to start.
    var pipNudges: Bool {
        get { defaults.object(forKey: "pip.nudges") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "pip.nudges") }
    }
    /// What it is all for, in your own words.
    var purposeInMind: String {
        get { defaults.string(forKey: "you.why") ?? "" }
        set { defaults.set(Game.tidy(newValue, 48), forKey: "you.why") }
    }
    func watchTheClock() {
        let t = Timer(timeInterval: 60, repeats: true) { [weak self] _ in self?.lookAtTheClock() }
        t.tolerance = 15
        RunLoop.main.add(t, forMode: .common)
    }

    /// What was said today, and when. A new day begins with nothing.
    private var saidToday: (all: [String], at: Double) {
        let d = defaults.dictionary(forKey: "nudges") ?? [:]
        return d["day"] as? String == game.day(game.now()) ? (d["said"] as? [String] ?? [], d["at"] as? Double ?? 0) : ([], 0)
    }
    private func say(_ s: String) {
        defaults.set(["day": game.day(game.now()), "said": saidToday.all + [s], "at": game.now().timeIntervalSince1970] as [String: Any], forKey: "nudges")
    }
    /// The next thing today that has a time.
    private var dueToday: Deadlines.Deadline? { deadlines.coming.first { $0.timed && deadlines.days($0) == 0 } }

    var howItGoes: Nudge.Look {
        let now = game.now(), c = game.calendar, said = saidToday, p = c.dateComponents([.hour, .minute], from: now)
        return Nudge.Look(hour: Double(p.hour!) + Double(p.minute!) / 60, done: game.today.count, target: game.target,
                          worked: game.today.last.map { now.timeIntervalSince($0.at) / 60 }, came: said.at > 0 ? (now.timeIntervalSince1970 - said.at) / 60 : nil,
                          due: dueToday.map { $0.day.timeIntervalSince(now) / 60 }, weekend: c.isDateInWeekend(now),
                          close: deadlines.coming.first.map { deadlines.days($0) <= 1 } ?? false, said: Set(said.all))
    }

    /// Once a minute. Costs next to nothing, because the hour is looked at first.
    func lookAtTheClock() {
        guard welcomed, pipNudges, !saidToday.all.contains("enough"), carrier.step == .none, comeback == nil, !model.hasTimer, !game.onBreak, !view.holding,
              welcome.window?.isVisible != true, today.window?.isKeyWindow != true, view.field.stringValue.isEmpty,
              min(carrier.hands.pressed, carrier.hands.moved) < 60, Calls.known == false, let m = Nudge.now(howItGoes) else { return }
        let small = m == .evening, minutes = small ? 10 : Int((usualTime / 60).rounded())
        carrier.show(nudgeWords(m), from: panel.frame, takes: false, patience: 40,
                     when: { [weak self] in self?.model.hasTimer == false ? .still(Carrier.pause) : .never }, target: { nil },
                     acts: [("Start \(minutes) min", { [weak self] in self?.startTimer(Double(minutes) * 60, remember: false) }), ("Not today", { [weak self] in self?.say("enough"); self?.sounds.play(.tap) })]) { [weak self] in
            self?.say(m.rawValue)
            self?.sounds.play(.pip)
        }
    }
    func nudgeWords(_ m: Nudge.Moment) -> Carrier.Words {
        let s = persona.script, turn = abs(game.sessions.count + saidToday.all.count + game.calendar.component(.day, from: game.now()))
        // First that a slow day is fine, then the evening you win by it. Once that is here, only the kind part.
        let kind = switch m { case .afternoon: s.kind[0]; case .evening: s.kind[2]; case .due: s.kind[1]; case .late: s.kind[1 + turn % 2] }
        return .init(title: s.nudge[Nudge.Moment.allCases.firstIndex(of: m)!], reason: Nudge.reason(clock: Nudge.clock(game.now(), game.calendar), fact: fact(m, turn), kind: kind), look: .happy, stays: 16)
    }
    /// The one thing worth knowing: what is due, what you set out to finish, or what it is all for.
    private func fact(_ m: Nudge.Moment, _ turn: Int) -> String? {
        if m == .due, let d = dueToday { return deadlines.line(d) + "." }
        if let r = aims.unfinished(on: game.day(game.now()), day: { [game] in game.day($0) }) { return "“\(r.text.count > 34 ? r.text.prefix(33).trimmingCharacters(in: .whitespaces) + "…" : r.text)” is still open." }
        if let d = deadlines.coming.first, deadlines.days(d) <= 3 { return deadlines.line(d) + "." }
        if !purposeInMind.isEmpty { return "Remember what it's for: \(purposeInMind)." }
        return game.target - game.today.count == 1 ? "One to go today." : nil
    }
}
