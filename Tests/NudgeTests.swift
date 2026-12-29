import AppKit

/// When Pip looks in on a slow day, what he says then, and deadlines that have a time.
func nudges() {
    func look(_ hour: Double, _ done: Int = 0, of target: Int = 2, _ change: (inout Nudge.Look) -> Void = { _ in }) -> Nudge.Moment? { var l = Nudge.Look(hour: hour, done: done, target: target); change(&l); return Nudge.now(l) }
    for (h, want) in [(9.0, nil), (13, nil), (14.8, .afternoon), (16.5, nil), (16.8, .late), (18.5, nil), (19.5, .evening), (21, nil), (2, nil)] as [(Double, Nudge.Moment?)] { check(look(h), want, "a slow day at \(h)") }
    check(look(15, 1), nil, "half of it by three is fine"); check(look(17, 1), .late, "but not done by five"); check(look(17, 2), nil, "nothing on a finished day"); check(look(17, 5), nil, "or a better one")
    check(look(17) { $0.worked = 20 }, nil, "not right after a session"); check(look(17) { $0.came = 50 }, nil, "not twice in an hour"); check(look(17) { $0.said = ["late"] }, nil, "each once"); check(look(19.5) { $0.said = ["afternoon", "late", "due"] }, nil, "three in a day")
    check(look(15) { $0.weekend = true }, nil, "weekends are yours"); check(look(17, 1) { $0.weekend = true }, .late, "unless you began"); check(look(15) { $0.weekend = true; $0.close = true }, .afternoon, "or something is close")
    check(look(11) { $0.due = 120 }, .due, "two hours before"); check(look(11, 2) { $0.due = 120 }, .due, "also on a finished day"); check(look(11) { $0.due = 10 }, nil, "too late to help"); check(look(11) { $0.due = 400 }, nil, "too early to say"); check(look(11) { $0.due = 120; $0.worked = 5 }, nil, "you are on it")

    var utc = Calendar(identifier: .gregorian); utc.timeZone = .gmt
    func at(_ h: Int, _ m: Int = 0, day: Int = 29) -> Date { utc.date(from: DateComponents(year: 2026, month: 12, day: day, hour: h, minute: m))! }
    for (h, m, want) in [(14, 50, "It's almost 3 PM."), (15, 2, "It's 3 PM."), (15, 15, "It's just past 3 PM."), (16, 30, "It's past 4 PM."), (11, 45, "It's almost noon."), (23, 50, "It's almost midnight.")] { check(Nudge.clock(at(h, m), utc), want, "\(h):\(m)") }

    // Every voice has a line for all of them, and they are short, kind and fit.
    for p in Persona.allCases {
        let s = p.script; check(s.nudge.count, Nudge.Moment.allCases.count, "\(p) has a title for each"); check(s.kind.count, 3, "\(p) is kind three ways")
        for t in s.nudge { check(t.count <= 28, true, "\(t) fits on a line") }
        for t in s.nudge + s.kind { check(t.contains("\u{2014}") || t.contains(", and ") && t.filter { $0 == "," }.count > 1, false, "plain: \(t)") }
        for k in s.kind { let r = Nudge.reason(clock: "It's almost midnight.", fact: "“" + String(repeating: "x", count: 34) + "” is still open.", kind: k); check(r.count <= 100, true, "fits: \(r)"); check(r.hasSuffix(k), true, "and the kind part stays") }
    }

    // Deadlines with a time.
    let id = "local.simpletimer.tests.due", s = UserDefaults(suiteName: id)!; s.removePersistentDomain(forName: id); defer { s.removePersistentDomain(forName: id) }
    let d = Deadlines(defaults: s); d.calendar = utc; var clock = at(13); d.now = { clock }
    for (typed, title, day, line) in [
        ("essay today 5pm", "Essay", at(17), "Essay is today at 5 PM"), ("essay due at 5:30 pm", "Essay", at(17, 30), "Essay is today at 5:30 PM"), ("Problem set by 17:00", "Problem set", at(17), "Problem set is today at 5 PM"),
        ("finals tomorrow at 9am", "Finals", at(9, day: 30), "Finals are tomorrow at 9 AM"), ("app by midnight", "App", at(23, 59), "App is today at midnight"), ("call at 11am", "Call", at(11, day: 30), "Call is tomorrow at 11 AM"),
        ("quiz Dec 31 at noon", "Quiz", at(12, day: 31), "Quiz in 2 days")] {
        let r = d.read(typed, label: ""); check(r?.title, title, typed); check(r?.day, day, "when: \(typed)"); check(r?.timed, true, "timed: \(typed)"); check(r.map(d.line), line, "said: \(typed)")
    }
    check(d.read("essay tomorrow", label: "")?.timed, false, "no time given"); check(d.read("essay tomorrow", label: "").map(d.line), "Essay is tomorrow", "and none said"); check(d.read("read chapter 5", label: "") == nil, true, "a number is no time")
    d.add(d.read("essay today 5pm", label: "")!); let e = Deadlines(defaults: s); e.now = { clock }; check(e.coming.first?.timed, true, "kept"); clock = at(17, 1); check(d.coming.count, 0, "gone once it is over"); clock = at(16, 59); check(d.coming.count, 1, "and not before")
}

/// The same with the whole app: he comes, you start, and "Not today" is the end of it.
func nudged(_ d: AppDelegate, _ m: Played) {
    let g = d.game, was = g.now, sessions = g.sessions; var t = Calendar.current.date(from: DateComponents(year: 2027, month: 3, day: 9, hour: 14, minute: 50))!
    g.now = { t }; d.deadlines.now = { t }; d.model.reset(); d.stopFetching(); d.carrier.leave(); for _ in 0..<200 where d.carrier.step != .none { d.carrier.fly(0.03) }; d.defaults.removeObject(forKey: "nudges"); g.onBreak = false; d.today.window?.close(); d.welcome.window?.close(); d.settings.window?.close(); d.view.field.stringValue = ""
    defer { g.now = was; d.deadlines.now = Date.init; d.defaults.removeObject(forKey: "nudges"); d.purposeInMind = "" }
    check(sessions.isEmpty || g.today.isEmpty, true, "nothing done today")
    let on = Calls.pretend; defer { Calls.pretend = on }; Calls.pretend = true; d.lookAtTheClock(); check(d.carrier.step == .none, true, "never on a call"); Calls.pretend = false
    d.startTimer(1500, remember: false); d.lookAtTheClock(); check(d.carrier.step == .none, true, "never while you work"); d.resetTimer(); (d.carrier.hands as? StillHands).map { $0.moved = 9; $0.pressed = 9 }
    d.pipNudges = false; d.lookAtTheClock(); check(d.carrier.step == .none, true, "not when it is off"); d.pipNudges = true
    d.purposeInMind = "a summer I'm proud of"; check(d.nudgeWords(.afternoon).reason.contains("a summer I'm proud of"), true, "in your own words"); check(d.nudgeWords(.afternoon).reason.hasPrefix("It's almost 3 PM."), true, "with the time")
    d.deadlines.add(d.deadlines.read("Essay today 5pm", label: "")!); check(d.nudgeWords(.due).reason.contains("Essay is today at 5 PM."), true, "what is due"); check(Nudge.now(d.howItGoes), .due, "comes first"); d.deadlines.coming.forEach(d.deadlines.remove)
    check(Nudge.now(d.howItGoes), .afternoon, "a slow afternoon")
    d.lookAtTheClock(); check(d.carrier.step == .none, false, "he comes"); t += 60
}
