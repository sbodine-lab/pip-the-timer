import AppKit

extension Game {
    /// Today's goal, for the checks that need a certain one.
    func plan(_ n: Int) { goals[day(now())] = n; store.set(goals, forKey: "game.goals") }
    /// One place from the very beginning.
    func settle(_ w: World) { stops = [Stop(place: w, since: 0)] }
}

/// The trip: what goes up in a place and when, the two to pick from, and that nothing is ever lost on the way.
func journey() {
    let id = "local.simpletimer.tests.journey", s = UserDefaults(suiteName: id)!; s.removePersistentDomain(forName: id); defer { s.removePersistentDomain(forName: id) }
    var clock = Date(timeIntervalSince1970: 1_800_000_000)
    let g = Game(defaults: s); g.now = { clock }
    func work(_ n: Int) { for _ in 0..<n { clock += 3600; _ = g.finish(worked: 1500) } }

    // Every place can be built, and what it is built of has a picture.
    for w in World.route {
        check(w.works.allSatisfy { $0.takes > 0 && !$0.art.isEmpty }, true, "\(w.title) can be built"); check(zip(w.works, w.works.dropFirst()).allSatisfy { $0.takes <= $1.takes }, true, "the quick ones first in \(w.title)")
        for a in w.works.flatMap(\.art) { check(TownArt.image(a, .snowyDay) != nil, true, "a picture of \(a)"); check(TownArt.cut(a) != nil, true, "and cut out") }
        check(Progress(w, 0).next, w.works[0], "starts with nothing"); let all = w.works.reduce(0) { $0 + $1.takes }; check(Progress(w, all - 1).done, false, "one short"); check(Progress(w, all).done, true, "done"); check(Progress(w, all + 50).built, w.works, "more changes nothing")
    }
    check(Set(World.route).count, World.route.count, "each place once"); check(Set(World.route), Set(World.allCases).subtracting([.christmas]), "and all of them")

    // Three sessions from before are a head start.
    check(g.world, .campus, "it starts in Ann Arbor"); check(g.progress.left, 1, "with a quick one"); work(1); check(g.raised?.name, "Coffee cart", "which is up at once"); g.raised = nil
    work(2); check(g.raised?.name, "Cube", "the second one"); check(g.progress.have, 1, "halfway to the third"); g.raised = nil
    check(g.move(to: .chicago), false, "no leaving before it is done"); check(g.stops.count, 1, "nothing moved")
    let last = g.sessions.last!; g.remove(last); check(g.progress.have, 1, "removing one tears nothing down"); g.putBack(last); check(g.progress.have, 1, "and it counts once")
    check(Game(defaults: s).progress, g.progress, "kept")
    let all = World.campus.works.reduce(0) { $0 + $1.takes }
    work(all - 3); check(g.progress.done, true, "all of it"); check(g.ahead, [.chicago, .bloom], "two to pick from"); g.raised = nil
    work(2); check(g.raised == nil, true, "nothing more goes up"); check(g.progress.done, true, "still waiting for you")
    check(g.move(to: .moon), false, "only one of the two"); let built = g.town.count, had = g.sessions.count, own = g.have
    check(g.move(to: .bloom), true, "off you go"); check(g.world, .bloom, "there"); check(g.town.filter { $0.session != nil }.count, 0, "an empty island"); check(g.sessions.count, had, "with every session kept"); check(g.have, own, "and everything Pip has")
    check(g.town(of: g.sessions[...], at: 0).count, built, "and the first town as it was"); check(g.progress(at: 0).done, true, "with all of it standing")
    check(g.ahead, [.chicago, .newyork], "the one left out is there again"); work(1); check(g.town.filter { $0.session != nil }.count, 1, "the first home"); check(g.progress.have, 1, "counts here"); check(g.sessions(at: 0).count, had, "not there")
    // A clock set back never puts new work into the old place.
    clock -= 90 * 86400; let before = g.sessions(at: 1).count; _ = g.move(to: .chicago); check(g.sessions(at: 1).count, before, "no trip backwards"); clock += 90 * 86400
    // All the way round, and on again.
    while g.stops.count < World.route.count { while !g.progress.done { work(1) }; g.raised = nil; check(g.move(to: g.ahead[0]), true, "on to \(g.ahead[0].title)") }
    check(Set(g.stops.map(\.place)).count, World.route.count, "everywhere once"); while !g.progress.done { work(1) }; check(g.ahead.count, 2, "and still somewhere to go"); check(g.ahead[0], .campus, "back to the first one"); check(g.move(to: .campus), true, "again"); check(g.progress.built.count, 0, "to build it anew")
    check(g.sessions.count, (0..<g.stops.count).map { g.sessions(at: $0).count }.reduce(0, +), "each session in one place")

    // The day sets its own goal.
    s.removePersistentDomain(forName: id); let d = Game(defaults: s); d.now = { clock }
    func days(_ counts: [Int]) { for n in counts { for _ in 0..<n { clock += 60; _ = d.finish(worked: 1500) }; clock += 86400 } }
    check(d.target, 2, "two at first"); days([5, 5]); check(d.target, 2, "two days say nothing yet"); days([5]); check(d.target, 5, "a usual day"); days([9, 9, 9, 9]); check(d.target, 6, "never more than six")
    let goal = d.target; _ = d.finish(worked: 1500); check(d.target, goal, "it stays all day"); clock += 30 * 86400; check(d.target, 2, "gentle after a long time away")
    days([1, 1, 1]); check(d.target, 2, "never fewer than two")
    for k in ["journey"] { check(Backups.keys.contains(k), true, "\(k) is backed up") }
}

/// Pictures of the trip, from an empty island to the next place, and of Pip looking in on a slow day.
func tripPictures(_ folder: String) {
    NSApplication.shared.setActivationPolicy(.accessory)
    let d = launch(); d.welcomed = true; d.metPip = true; d.model.reset(); d.personaAsked = true
    let g = d.game, t = d.today; var clock = Calendar.current.date(from: DateComponents(year: 2027, month: 4, day: 12, hour: 13))!
    g.now = { clock }; g.you = "Alex"; Weather.clock = { clock }; let names = ["Work", "School", "Reading"]
    func clear() { g.got = []; g.cast = nil; g.came = false; g.raised = nil }
    func work(to n: Int) { while g.sessions.count < n { clock += 5400; let l = g.labels[g.sessions.count % g.labels.count]; _ = g.finish(worked: 1500, label: l) }; _ = names; while g.waiting > 0, let p = g.nextPresent, let f = p.inside.first { g.choose(f) } }
    func words() -> String { func all(_ v: NSView) -> [String] { ((v as? NSTextField).map { [$0.stringValue] } ?? []) + v.subviews.flatMap(all) }; return all(t.window!.contentView!).joined(separator: " ") }
    func shoot(_ name: String, dark: Bool = false) { let w = t.window!; w.appearance = NSAppearance(named: dark ? .darkAqua : .aqua); wait(0.2); snap(w, "\(folder)/trip-\(name).png"); w.appearance = nil; check(w.frame.height <= 880, true, "\(name) fits") }
    t.show(takeFocus: false)
    for n in [0, 3, 9, 16, 20] { work(to: n); clear(); clock = Calendar.current.date(bySettingHour: 13, minute: 0, second: 0, of: clock)!; t.window!.close(); t.show(takeFocus: false); t.open(.town); shoot("town-\(n)"); if n == 9 { shoot("town-9-dark", dark: true); clock = Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: clock)!; d.newDay(); t.refresh(); t.open(.today); t.open(.town); shoot("town-9-night") } }
    t.open(.today); shoot("done"); t.choose(); check(words().contains("Where to next?"), true, "asks where to go"); shoot("choose");
    d.travel(to: g.ahead[0]); check(g.world, .chicago, "in Chicago"); shoot("chicago-0"); work(to: 24); clear(); t.window!.close(); t.show(takeFocus: false); t.open(.town); shoot("chicago-4")
    g.settle(.campus); g.stops[0].most = 0; clock += 86400
    // Something went up: it comes first, once.
    let d2 = g.sessions; while let l = g.sessions.last { g.remove(l) }; _ = d2; g.settle(.campus); _ = g.finish(worked: 1500); g.got = []; g.cast = nil; g.came = false
    t.window!.close(); t.show(takeFocus: false); check(words().contains("Coffee cart is up"), true, "says what went up"); shoot("raised"); t.window!.close(); t.show(takeFocus: false); check(words().contains("Coffee cart is up"), false, "once"); shoot("today")
    for (n, m) in Nudge.Moment.allCases.enumerated() { d.persona = Persona.allCases[n]; d.purposeInMind = n == 1 ? "a summer I'm proud of" : ""; Calls.pretend = false; clock = Calendar.current.date(bySettingHour: [14, 16, 19, 15][n], minute: 50, second: 0, of: clock)!
        if m == .due { d.deadlines.now = { clock }; d.deadlines.add(d.deadlines.read("Essay today 5pm", label: "")!) }
        let was = Stage.moves; Stage.moves = false; d.carrier.show(d.nudgeWords(m), from: d.panel.frame, takes: false, target: { nil }, acts: [("Start 25 min", {}), ("Not today", {})]) {}; d.carrier.quiet()
        if let p = d.carrier.panel { wait(0.1); snap(p, "\(folder)/trip-nudge-\(m.rawValue).png") } else { check(false, true, "a card for \(m)") }; d.carrier.leave(); Stage.moves = was }
    result("trip"); forget()
}

/// The town for the landing page, wide, at each step of Ann Arbor. `page <folder>`.
func pageTowns(_ folder: String) {
    NSApplication.shared.setActivationPolicy(.accessory);
    let d = launch(); d.welcomed = true; d.model.reset(); let g = d.game
    var clock = Calendar.current.date(from: DateComponents(year: 2027, month: 4, day: 12, hour: 13))!
    g.now = { clock }; Weather.clock = { clock }; let kinds = ["skyscraper", "home", "school", "library", "cafe", "studio"]
    var done = 0, step = 0
    for stop in [0, 1, 2, 4, 6, 9, 12, 16, 20] { while g.sessions.count < stop { clock += 5400; _ = g.finish(worked: 1500 + Double(done % 3) * 600, label: Label(name: "Work", icon: kinds[done % kinds.count])); done += 1 }
        clock = Calendar.current.date(bySettingHour: 13, minute: 0, second: 0, of: clock)!
        for (name, size) in [("wide", NSSize(width: 960, height: 660)), ("tall", NSSize(width: 480, height: 640))] {
            let v = TownScene(g.town, best: g.best, size: size, weather: g.weather, sign: name == "wide" ? 170 : 150, pip: Icon.fit(150, "page") { Pip.picture(.cheer, []) }, rising: nil)
            v.layer?.cornerRadius = 0; v.layer?.sublayers?.filter { $0.zPosition == 1000 }.forEach { $0.removeFromSuperlayer() }; v.layoutSubtreeIfNeeded()
            let k: CGFloat = 2.5, c = CGContext(data: nil, width: Int(size.width * k), height: Int(size.height * k), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.scaleBy(x: k, y: k); c.interpolationQuality = .high; v.layer?.render(in: c)
            try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(folder)/\(name)-\(step).png"))
        }; print("  \(step): \(stop) sessions, next \(g.progress.next?.name ?? "none")"); step += 1 }
    result("page"); forget()
}
