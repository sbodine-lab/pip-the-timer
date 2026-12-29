import AppKit

/// Your companies: how they are found and kept, what is said about them, and their offices in the cities. Every list in here is made up.
func firms() {
    let id = "local.simpletimer.tests.firms", s = UserDefaults(suiteName: id)!; s.removePersistentDomain(forName: id); defer { s.removePersistentDomain(forName: id) }
    let g = Game(defaults: s)
    // The table.
    check(Set(Firm.known.map(\.name)).count, Firm.known.count, "each once"); check(Firm.known.allSatisfy { !$0.cities.isEmpty && Set($0.cities).count == $0.cities.count }, true, "each in a city")
    for w in World.cities { check(Firm.known.filter { $0.cities.contains(w.city!) }.count >= 10, true, "enough of them in \(w.title)") }
    check(Firm.matching("ever").first?.name, "Evercore", "half a name"); check(Firm.matching("gs").first?.name, "Goldman Sachs", "what people call it"); check(Firm.matching("big four", limit: 9).count, 4, "all four"); check(Firm.matching("  ").count, 0, "nothing for nothing"); check(Firm.matching("zzz").count, 0, "or for nonsense")
    check(Firm.named("jp morgan")?.name, "JPMorgan", "however it is written"); check(Firm.named("mbb") == nil, true, "a group is nobody"); check(Firm.named("ever") == nil, true, "half a name is not one")
    // Keeping them.
    g.settle(.nashville)
    check(g.addFirm("raymond james"), Firm(name: "Raymond James", city: "Nashville"), "in the city you are in"); check(g.addFirm("Evercore")?.city, "New York", "or in the first of its own"); check(g.addFirm("  A Startup of Our Own ")?.city, "Nashville", "one nobody knows is here"); check(g.addFirm("RAYMOND JAMES") == nil, true, "not twice"); check(g.addFirm("  ") == nil, true, "not nothing")
    check(Game(defaults: s).firms.map(\.name), ["Raymond James", "Evercore", "A Startup of Our Own"], "kept"); check(Backups.keys.contains("firms"), true, "and in the backups")
    let e = g.firms[1]; g.change(e) { $0.stage = .final }; check(g.firms[1].step, "Superday", "what a bank calls it"); check(Firm.title(.final, at: "OpenAI"), "Final round", "and everyone else")
    var arts: [String] = []; for x in Firm.Stage.allCases { g.change(e) { $0.stage = x }; arts.append(String(g.firms[1].art.prefix(7))) }
    check(arts, ["office1", "office1", "office2", "office2", "office3", "office4"], "it grows as you get further")
    s.set([["name": "Half"], ["name": "Whole", "city": "Chicago", "stage": 99]], forKey: "firms"); check(g.firms, [Firm(name: "Whole", city: "Chicago")], "odd ones in the file do no harm")
    // Whether something is about them.
    check(Firm(name: "Goldman Sachs", city: "Chicago").isIn("Goldman superday"), true, "by the short name"); check(Firm(name: "Bain", city: "Chicago").isIn("Read about Bainbridge"), false, "not inside a word"); check(Firm(name: "Deloitte", city: "Chicago").isIn("Big four essay"), false, "not for the group")
    // Where they stand: never on a home, never on each other, and the first ones stay when more come.
    for n in [0, 3, 4, 23, 90] { let high = (0..<(n / 4 + 1)).map(TownScene.block).map(\.1).max()! + 1, spots = (0..<30).map { TownScene.officeSpot($0, high: high) }, homes = (0...n).map(TownScene.plot)
        check(Set(spots.map { "\($0)" }).count, 30, "a place each with \(n)"); check(spots.allSatisfy { a in !homes.contains { hypot($0.x - a.x, $0.y - a.y) < 2 } }, true, "beside the homes with \(n)"); check(spots.allSatisfy { $0.y < CGFloat(high) * TownScene.block }, true, "and no further back") }
    // In the town they say where you are with them, and nothing else has moved.
    let size = NSSize(width: 416, height: 420), was = Stage.moves; Stage.moves = false; defer { Stage.moves = was }
    let all = ["office1", "office2-b", "office3-c", "office4", "office1-b"].enumerated().map { Office(name: "Firm \($0.offset)", art: $0.element, line: "Firm \($0.offset), Chicago", from: "On the list") }
    for (n, w) in [(0, World.chicago), (9, .newyork), (60, .sanfrancisco)] {
        let t = TownScene(someTown(n), best: n, size: size, weather: Weather(someDay(2027, 6, 15), world: w), pip: nil, rising: nil, visitors: Visitors(offices: all)), without = TownScene(someTown(n), best: n, size: size, weather: Weather(someDay(2027, 6, 15), world: w), pip: nil, rising: nil)
        check(t.buildings.map(\.spot), without.buildings.map(\.spot), "every home where it was in \(w)")
        for o in all { let f = t.found.first { $0.line == o.line }; check(f != nil, true, "\(o.name) has an office in \(w)"); guard let f else { continue }
            let r = t.frame(of: f).intersection(t.bounds.insetBy(dx: 4, dy: 4)); var ok = false
            for i in 1..<16 { for j in 1..<16 where !ok { t.tap(CGPoint(x: r.minX + r.width * CGFloat(i) / 16, y: r.minY + r.height * CGFloat(j) / 16)); ok = t.saying?.hasPrefix(o.line) == true } }
            check(ok, true, "\(o.name) says something in \(w) with \(n)"); check(t.source, "On the list", "and how far you are") }
    }
}

/// The page with your companies, and their offices in the town.
func firmPictures(_ d: AppDelegate, _ shoot: (NSWindow, String) -> Void) {
    let g = d.game, t = d.today, was = g.stops, news = Daily.news; defer { g.stops = was; g.firms = []; Daily.news = news }
    Daily.news = { [] }
    t.show(takeFocus: false); g.firms = []; t.seek(); shoot(t.window!, "firms-1empty")
    g.settle(.chicago)
    for n in ["Lazard", "Evercore", "William Blair", "Bain"] { t.add(firm: n) }
    check(g.firms.count, 4, "four of them"); for (n, s) in [("Evercore", Firm.Stage.final), ("Lazard", .talking), ("Bain", .applied)] { let f = g.firms.first { $0.name == n }!; g.change(f) { $0.stage = s; $0.city = "Chicago" } }
    let date = d.deadlines.read("Evercore superday in 5 days", label: "")!; d.deadlines.add(date); check(d.about(g.firms.first { $0.name == "Evercore" }!), "Superday in 5 days", "one date, said once")
    t.seek(); shoot(t.window!, "firms-2some"); t.window!.appearance = NSAppearance(named: .darkAqua); shoot(t.window!, "firms-2dark"); t.window!.appearance = nil
    check(t.firmMenu(g.firms[0]).items.filter { !$0.isSeparatorItem }.map(\.title), ["On the list", "Applied", "Talking", "Interview", "Superday", "Offer", "City", "Add a Date…", "Remove"], "what there is to do")
    for n in ["Jefferies", "OpenAI", "Moelis", "Stripe", "KPMG"] { t.add(firm: n) }; shoot(t.window!, "firms-3many")
    t.open(.town); check(d.offices.map(\.name).contains("Evercore"), true, "in the city it is in"); shoot(t.window!, "firms-4town")
    g.settle(.newyork); check(d.offices.contains { $0.name == "Evercore" }, true, "and wherever you go"); g.settle(.campus); check(d.offices.count, g.firms.count, "also in a college town")
    d.deadlines.remove(date); t.window!.close()
}
