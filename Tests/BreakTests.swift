import AppKit

// Breaks: the games by their rules, the room they are in, coming back after, and the short version of the news.

func breaks(_ folder: String?) {
    towers(); pairings(); keepingUp(); fiveLetters(); comingBack(); shortNews(); walking()
    let d = launch(); d.welcomed = true; d.model.reset()
    room(d, folder); fetched(d); stories(d, folder); parties(d, folder); d.game.got = []; d.game.cast = nil; d.game.came = false; d.game.raised = nil; d.personaAsked = true
    datesAhead(d, folder); smallStarts(d, folder); voices(d, folder)
    result("break"); forget()
}

private func towers() {
    var t = Tower(); check(t.count, 0, "nothing stands yet")
    // Whoever waits for the middle builds straight up.
    func middle() { var n = 0; while abs(t.swing - t.top.x) > 1.5, n < 4000 { t.pass(1 / 240); n += 1 } }
    for i in 1...30 { middle(); check(t.drop(), .neat, "floor \(i) lands on top") }
    check(t.count, 30, "thirty floors"); check(t.top.wide, Tower.wide, "never wider than the first"); check(t.over, false, "and still going")
    // A floor set down off to the side is cut, and what fell off and what stayed are one floor together.
    t = Tower(); while abs(t.swing) > 40 || abs(t.swing) < 20 { t.pass(1 / 240) }
    let off = abs(t.swing); check(t.drop(), .cut, "cut"); check(abs(t.top.wide - (100 - off)) < 0.001, true, "the part over the edge is gone"); check(abs(t.cut!.wide + t.top.wide - 100) < 0.001, true, "and it's the part that fell")
    middle(); t.drop(); middle(); t.drop(); let was = t.top.wide; middle(); t.drop(); check(t.top.wide, min(100, was + 6), "three neat ones give a little back")
    // Beside it is the end, and after that nothing happens.
    t = Tower(); check(t.drop(), .missed, "beside it"); check(t.over, true, "over"); check(t.drop(), .missed, "no more"); check(t.count, 0, "and nothing added")
}
private func pairings() {
    var p = Pairs(["a", "b", "c", "d", "e", "f"], shuffled: { $0 })
    check(p.cards.count, 12, "twelve cards"); check(p.turn(0), .first, "one"); check(p.turn(0), .no, "not the same one twice"); check(p.turn(1), .miss, "two that don't match")
    check(p.turn(2), .first, "the next one turns them over"); check(p.up, [2], "only the new one is up"); check(p.turn(8), .pair, "a pair"); check(p.turn(8), .no, "it stays")
    for i in [0, 1, 3, 4, 5] { p.turn(i); check(p.turn(i + 6), .pair, "pair \(i)") }
    check(p.over, true, "all of them"); check(p.turns, 7, "in seven turns"); check(p.turn(3), .no, "and nothing left to turn")
}
private func keepingUp() {
    var k = KeepUp(); k.pass(5); check(k.over, false, "he waits for the first tap"); check(k.tap(10, 10), false, "too far off")
    // Tapped every time he comes down, he stays up and never leaves the field.
    var n = 0, t = 0.0
    while t < 60, !k.over { if !k.begun || k.up < 0 && k.y < 110 { if k.tap(k.x + (n % 2 == 0 ? 12 : -12), k.y - 15) { n += 1 } }; k.pass(1 / 60); t += 1 / 60
        if k.x < KeepUp.size - 0.01 || k.x > KeepUp.wide - KeepUp.size + 0.01 || k.y > KeepUp.high { failures += 1; print("FAIL he left the field at \(k.x), \(k.y)"); break } }
    check(k.over, false, "a minute in the air"); check(k.count == n && n > 20, true, "\(n) taps counted")
    for _ in 0..<600 { k.pass(1 / 60) }; check(k.over, true, "left alone he comes down"); check(k.tap(k.x, k.y), false, "and it's over"); k = KeepUp(); k.tap(k.x, k.y); k.pass(1000); check(k.y >= KeepUp.size, true, "a long pause doesn't drop him through the floor")
}
private func fiveLetters() {
    check(Letters.words.count > 500, true, "enough words"); check(Letters.words.allSatisfy { $0.count == 5 && $0.allSatisfy { $0.isASCII && $0.isLowercase } }, true, "all five letters"); check(Set(Letters.words).count, Letters.words.count, "none twice")
    check(Set((0..<Letters.words.count).map(Letters.of)).count, Letters.words.count, "every word gets its day before one comes again"); check(Letters.of(-3).count, 5, "a clock that is wrong is fine")
    check(Letters.marks("crane", "crane"), [.right, .right, .right, .right, .right], "found"); check(Letters.marks("allow", "llama"), [.near, .right, .near, .no, .no], "two of one letter")
    check(Letters.marks("eerie", "eagle"), [.right, .no, .no, .no, .right], "no more marks than there are letters")
    var l = Letters("maple"); check(l.go { _ in true }, .short, "nothing typed"); "ma1ple x".forEach { l.type($0) }; check(l.typed, "maple", "letters only, five of them"); l.back(); l.type("s"); check(l.go { _ in false }, .unknown, "maybe not a word"); check(l.tries, [], "that costs nothing")
    for _ in 0..<5 { l.back() }; "grape".forEach { l.type($0) }; check(l.go { _ in true }, .fine, "a guess"); check(l.keys["a"], .near, "a is somewhere"); check(l.keys["e"], .right, "e is there")
    "grape".forEach { l.type($0) }; check(l.go { _ in true }, .tried, "not twice"); for _ in 0..<5 { l.back() }; "maple".forEach { l.type($0) }; check(l.go { _ in true }, .fine, "that's it"); check(l.found && l.over, true, "found in two")
    l.type("a"); check(l.typed, "", "and it's done for today"); l = Letters("maple", tries: ["crane", "crate", "trace", "brace", "grace", "place"]); check(l.over && !l.found, true, "six goes")
}

/// When Pip comes, without any window: every kind of person after a break.
private func comingBack() {
    func day(_ until: Double, call: (Double) -> Bool = { _ in false }, _ who: (Double) -> (Double, Focus.Whereabouts)) -> [(Int, Comeback.Act)] {
        var c = Comeback(), out: [(Int, Comeback.Act)] = []
        for s in stride(from: 0.0, through: until, by: 3) { let (idle, at) = who(s), a = c.act(since: s, idle: idle, place: at, call: call(s)); if a != .wait { out.append((Int(s), a)); if a == .stop { break } } }
        return out
    }
    func same(_ a: [(Int, Comeback.Act)], _ b: [(Int, Comeback.Act)], _ what: String) { check(a.map { "\($0.0) \($0.1)" }, b.map { "\($0.0) \($0.1)" }, what) }
    same(day(3600) { _ in (1, .lost) }, [(75, .fetch(0)), (210, .fetch(1)), (390, .fetch(2)), (600, .fetch(3)), (840, .fetch(4)), (843, .stop)], "on and on somewhere else: five times, and then no more")
    same(day(200) { _ in (1, .drifting) }, [(30, .fetch(0)), (90, .fetch(1)), (150, .fetch(2))], "sooner at a place that pulls")
    same(day(900) { _ in (2, .back) }, [(75, .ask)], "at work already: asked once about the clock")
    same(day(900) { s in (s, .unknown) }, [(75, .ring), (210, .ring), (390, .ring), (600, .ring), (840, .ring), (843, .stop)], "nobody home: it rings")
    same(day(330) { s in (s < 300 ? s : 1, .lost) }, [(75, .ring), (210, .ring), (300, .fetch(2))], "and Pip is there when they walk in")
    same(day(700, call: { $0 < 600 }) { _ in (1, .lost) }, [(600, .fetch(0)), (660, .fetch(1))], "never on a call, and one at a time after it")
    for r in 0..<Comeback.times.count { let w = Comeback.words(r, minutes: r * 3, why: "I saved your spot."); check(!w.title.isEmpty && w.title.count < 30 && w.reason.count < 70, true, "short words \(r)") }
}
private func walking() {
    let h = StillHands(); var t = 0.0; let w = Walk(hands: h, now: { t }); h.moved = 1; h.pressed = 1; w.look(); check(w.out, false, "still here")
    t = 60; h.moved = 50; h.pressed = 55; w.look(); check(w.out, true, "off"); check(w.words.0, "Out for a walk", "and he says so")
    t = 370; h.moved = 1; w.look(); check(w.out, false, "back"); check(w.took.map { Int($0.rounded()) }, 359, "after six minutes"); check(w.words.1, "You were out for 6 minutes.", "in words")
}

private func shortNews() {
    let u = { URL(string: "https://abcnews.com/" + $0)! }, now = Date()
    func line(_ t: String, _ g: String, _ s: String = "ABC News") -> Headline { Headline(title: t, link: u(s.filter(\.isLetter) + "\(t.count)"), source: s, at: now, topic: .business, gist: g) }
    let a = line("Chip maker Nvidia to buy a software firm for $2.4 billion", "Nvidia said on Monday it will buy the firm for $2.4 billion in cash, its biggest deal in 3 years.")
    let b = line("Nvidia strikes deal", "Chief executive Jensen Huang said the purchase should close by June.", "Sky News"), c = line("Nvidia buys", "Closed words that may not change.", "TechCrunch")
    check(Brief.sources(a, []).count, 0, "one line needs no shorter one"); check(Brief.sources(a, [b, c]).map(\.name), ["ABC News", "Sky News"], "only from those who allow it"); check(Brief.sources(c, [a, b]).count, 0, "words that may not change stay as they are")
    let s = Brief.sources(a, [b])
    check(Brief.tidy("Nvidia will buy the firm for $2.4 billion in cash. Jensen Huang expects it to close by June.", from: s) != nil, true, "all of it is there")
    for (t, why) in [("Nvidia will buy the firm for $2.6 billion in cash. It should close by June.", "another number"), ("Nvidia will buy the firm for $2.4 million in cash. It should close by June.", "millions, not billions"), ("Nvidia will buy the firm, and AMD is not happy about it at all.", "a name from nowhere"),
                     ("I'm sorry, but I can't help with a request like that one today.", "no answer"), ("Nvidia will buy.", "too short"), ("Nvidia will buy the firm for $2.4 billion in cash, and the purchase should", "cut off"), ("Nvidia will buy five firms for $2.4 billion in cash by June.", "a number in words")] { check(Brief.tidy(t, from: s), nil, why) }
    check(Brief.numbers("1,200 people, $3.5bn and two dogs"), ["1200", "3.5", "b", "2"], "numbers as they are"); check(Brief.names("The deal helps Huang. Others at Nvidia's office agree."), ["Huang", "Nvidia"], "names")
    // Who it is about.
    func wiki(_ title: String, _ about: String, _ text: String, type: String = "standard", host: String = "en.wikipedia.org") -> Data { try! JSONSerialization.data(withJSONObject: ["type": type, "title": title, "description": about, "extract": text, "content_urls": ["desktop": ["page": "https://\(host)/wiki/X"]]] as [String: Any]) }
    let huang = "Jen-Hsun \"Jensen\" Huang (born February 17, 1963) is a Taiwanese and American businessman. He is the president of Nvidia. " + String(repeating: "He did many other things as well. ", count: 20)
    let k = Known.read(wiki("Jensen Huang", "Businessman (born 1963)", huang), ("Jensen Huang", .person)); check(k?.name, "Jensen Huang", "found"); check(k.map { $0.text.count <= 330 && $0.text.hasSuffix(".") }, true, "whole sentences, and not too many")
    check(Known.read(wiki("Apple", "Fruit that grows on a tree", "An apple is a round, edible fruit of the apple tree."), ("Apple", .group)), nil, "not the fruit"); check(Known.read(wiki("Apple Inc.", "American multinational technology company", "Apple Inc. is an American technology company in Cupertino."), ("Apple", .group))?.name, "Apple Inc.", "the company")
    check(Known.read(wiki("Jordan", "Topics referred to by the same term", "Jordan may refer to many things.", type: "disambiguation"), ("Michael Jordan", .person)), nil, "no list of meanings"); check(Known.read(wiki("Jensen Huang", "Businessman (born 1963)", huang, host: "example.com"), ("Jensen Huang", .person)), nil, "only from there")
    check(Known.read(wiki("Erin Brockovich", "2000 film by Steven Soderbergh", "Erin Brockovich is a 2000 American film about a real person."), ("Erin Brockovich", .person)), nil, "a person, not the film"); check(Known.read(Data("nonsense".utf8), ("A B", .person)), nil, "nonsense is nothing")
}

// MARK: In the app

private func shoot(_ w: NSWindow, _ folder: String?, _ name: String) { guard let folder else { return }; w.level = .init(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 1); w.orderFrontRegardless(); wait(0.35); snap(w, "\(folder)/break-\(name).png") }
private func views<T: NSView>(_: T.Type, _ v: NSView) -> [T] { ((v as? T).map { [$0] } ?? []) + v.subviews.flatMap { views(T.self, $0) } }
private func words(_ d: AppDelegate) -> String { views(NSTextField.self, d.today.stage!.sheet!).map(\.stringValue).joined(separator: " | ") }
private func press(_ d: AppDelegate, _ title: String) {
    guard let b = views(NSControl.self, d.today.stage!.sheet!).first(where: { !$0.isHidden && (($0 as? SoftButton)?.title == title || $0.accessibilityLabel() == title) }) else { failures += 1; return print("FAIL no button \(title) in \(words(d))") }
    b.performClick(nil); wait(0.05)
}

private func room(_ d: AppDelegate, _ folder: String?) {
    d.startTimer(1500); check(d.today.window?.isVisible ?? false, false, "work opens nothing")
    d.planBreak(true); d.startTimer(300); wait(0.1)
    guard let w = d.today.window else { failures += 1; return print("FAIL no window on a break") }; check(w.isVisible, true, "a break opens the room"); check(w.isKeyWindow, false, "and takes no keyboard"); check(words(d).contains("Break time"), true, "it says so"); shoot(w, folder, "room")
    if folder != nil { w.appearance = NSAppearance(named: .darkAqua); shoot(w, folder, "room-dark"); w.appearance = NSAppearance(named: .aqua) }
    for p in Pastime.away.dropLast() + Pastime.games {
        press(d, p.title); check(d.room.open, p, "\(p.title) opens"); check(d.room.view?.window === w, true, "in the window"); check(words(d).contains("left"), true, "\(p.title): with the time left under it")
        if let g = d.room.view as? GameView {
            switch g {
            case let t as TowerView: for _ in 0..<7 { while abs(t.game.swing - t.game.top.x) > 2.5 { t.pass(1 / 240) }; t.tap(.zero) }; while abs(t.game.swing - t.game.top.x) > 12 || abs(t.game.swing - t.game.top.x) < 8 { t.pass(1 / 240) }; t.tap(.zero); check(t.game.count, 8, "eight floors")
            case let q as PairsView: for i in 0..<3 { let c = q.game.cards, j = c.indices.last { c[$0] == c[i] }!; if i != j { q.turn(i); q.turn(j) } }; q.turn(c0(q)); check(q.game.turns >= 2, true, "turned")
            case let k as KeepUpView: k.tap(NSPoint(x: 185, y: 185)); k.pass(0.1); k.pass(0.1); check(k.game.count, 1, "one tap")
            case let l as LettersView: for t in ["crane", "maple", "short"] where t != l.game.word { t.forEach { l.press($0) }; l.press("↩") }; "ab".forEach { l.press($0) }; check(l.game.tries.count >= 2, true, "guessed"); check(d.room.letters.tries, l.game.tries, "and kept for later today")
            default: break }
        }
        if let g = d.room.view as? Guide { g.pass(1); check(g.at, 0, "the first step"); g.pass(30); check(g.at, 1, "goes on by itself") }
        shoot(w, folder, p.rawValue); if folder != nil, [.tower, .letters, .pairs].contains(p) { w.appearance = NSAppearance(named: .darkAqua); shoot(w, folder, p.rawValue + "-dark"); w.appearance = NSAppearance(named: .aqua) }
        let was = d.room.view; d.today.refresh(); check(d.room.view === was, true, "the page made again keeps the game that is going")
        press(d, "Something else"); check(d.room.open, nil, "and back in the room"); check(words(d).contains("Break time"), true, "with everything there again")
    }
    // The best stays, the round over has a last word, and after the break there is no new one.
    press(d, "Tower"); let t = d.room.view as! TowerView; t.tap(.zero); check(t.over, true, "missed on purpose"); check(d.room.best(.tower), 0, "nothing built is no best"); t.tap(.zero); check(t.over, false, "again")
    for _ in 0..<3 { while abs(t.game.swing - t.game.top.x) > 2.5 { t.pass(1 / 240) }; t.tap(.zero) }; while abs(t.game.swing) < 97 { t.pass(1 / 240) }; t.tap(.zero); check(d.room.best(.tower), 3, "three is the best"); check(t.said.0, "3 floors", "said")
    d.room.done(.tower, 2); check(d.room.best(.tower), 3, "fewer changes nothing"); d.room.done(.pairs, 12); d.room.done(.pairs, 9); d.room.done(.pairs, 14); check(d.room.best(.pairs), 9, "fewer turns are better")
    d.model.reset(); d.game.onBreak = false; d.today.refresh(); wait(0.05); check(words(d).contains(d.persona.script.over), true, "over"); t.tap(.zero); check(t.over, true, "no new round after the break"); shoot(w, folder, "over")
    press(d, "Start \(Int(d.usualTime / 60)) min"); check(d.model.running && !d.resting, true, "one click and it's work"); check(w.isVisible, false, "with the window out of the way"); check(d.room.open, nil, "and the game put away")
    // Off in Settings, on a call, and with a day page that leads back here.
    d.room.greets = false; d.planBreak(true); d.startTimer(300); check(w.isVisible, false, "off means off"); d.today.show(takeFocus: false); press(d, "Things to do"); check(words(d).contains("Break time"), true, "still there for who wants it"); w.close(); d.room.greets = true
    Calls.pretend = true; d.planBreak(true); d.startTimer(300); check(w.isVisible, false, "nothing opens on a call"); Calls.pretend = false; d.model.reset(); d.game.onBreak = false
}
private func c0(_ p: PairsView) -> Int { p.game.cards.indices.first { !p.game.found.contains($0) } ?? 0 }

/// Kept, because the app goes on asking it what is going on.
private var player: Played?
private func fetched(_ d: AppDelegate) {
    let p = Played(d); player = p; d.setFocus(true)
    func breakOver() { p.inApp("com.apple.TextEdit", "TextEdit"); d.startTimer(1500); p.pass(60, using: true); d.planBreak(true); d.startTimer(300); d.today.window?.close(); p.pass(300.5); check(d.model.finished, true, "the break is over"); check(d.comeback != nil, true, "and he keeps an eye out") }
    breakOver(); d.stopAlarm(); check(d.comeback != nil, true, "stopping the alarm is not coming back")
    p.at("example.com"); var came = 0; for _ in 0..<60 { p.hands.moved = 1; p.hands.pressed = 2; p.pass(1.5); if d.carrier.step != .none { came += 1; break } }
    check(came, 1, "he comes"); check(d.carrier.panel != nil, true, "with a card"); check(views(Pill.self, d.carrier.panel!.contentView!).count, 1, "one button to start"); d.backToIt(); check(d.model.running && !d.resting, true, "work it is"); check(d.comeback == nil, true, "and he goes home"); d.carrier.show(.init(title: "", reason: ""), from: .zero, takes: false, when: { .never }, target: { nil }) {}
    breakOver(); d.enoughForNow(); check(d.comeback == nil, true, "done for now is done"); p.pass(900); check(d.carrier.step, .none, "nobody comes")
    breakOver(); d.hideTimer(); check(d.comeback == nil, true, "nor with the timer put away")
    d.pipFetches = false; p.inApp("com.apple.TextEdit", "TextEdit"); d.planBreak(true); d.startTimer(300); p.pass(301); check(d.comeback == nil, true, "off means off"); d.pipFetches = true
    d.stopFetching(); d.model.reset(); d.game.onBreak = false; d.setFocus(false); d.model.ticks = Ticks()
}

private func stories(_ d: AppDelegate, _ folder: String?) {
    let now = Date(); func h(_ t: String, _ g: String, _ s: String, _ n: Int, _ topic: Topic = .business) -> Headline { Headline(title: t, link: URL(string: "https://abcnews.com/story\(n)")!, source: s, at: now.addingTimeInterval(-1800 * Double(n)), topic: topic, gist: g) }
    let one = h("City council approves plan for a new train line to the airport", "The council voted 7 to 2 on Tuesday for a line with 11 stations. Work starts next spring, Mayor Dana Cole said.", "ABC News", 1), two = h("New airport train line gets approval from city council", "Mayor Dana Cole called it the largest project in 40 years. Fares will pay for a third of it.", "Sky News", 2), three = h("Studio names a director for its next space film", "Filming starts in May in Atlanta.", "TechCrunch", 3, .technology)
    func item(_ x: Headline) -> String { let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "EEE, d MMM yyyy HH:mm:ss Z"; return "<item><title>\(x.title)</title><link>\(x.link)</link><pubDate>\(f.string(from: x.at))</pubDate><description>\(x.gist)</description></item>" }
    let feeds = [one, two, three].map { x in (Feed(topic: x.topic, source: x.source, site: "abcnews.com", url: "https://abcnews.com/\(x.source.count)"), x) }
    d.paper.feeds = feeds.map(\.0); d.paper.load = { f, done in done(.data(Data("<rss><channel>\(feeds.first { $0.0 == f }.map { item($0.1) } ?? "")</channel></rss>".utf8))) }
    var asked: [String] = []; let write = Brief.write, look = Known.look
    Brief.write = { a, done in asked.append(a); DispatchQueue.main.asyncAfter(deadline: .now() + (folder == nil ? 0.05 : 1.6)) { done("The city council voted 7 to 2 for a train line to the airport. It will have 11 stations, and work starts next spring. Dana Cole, the mayor, called it the largest project in 40 years.") } }
    Known.look = { n, done in done(n == "Dana Cole" ? try? JSONSerialization.data(withJSONObject: ["type": "standard", "title": "Dana Cole", "description": "Mayor (born 1970)", "extract": "Dana Cole (born 1970) is the mayor of the city. Before that, Cole ran its buses for ten years.", "content_urls": ["desktop": ["page": "https://en.wikipedia.org/wiki/X"]]] as [String: Any]) : nil) }
    d.paper.topics = [.business, .technology]; d.planBreak(true); d.startTimer(300); wait(0.1); press(d, "News"); check(words(d).contains("News"), true, "the paper from the room"); let page = d.paper.page; check(page.count, 2, "two stories, and one of them told twice")
    guard let first = page.first(where: { $0.source == "ABC News" }) else { failures += 1; return print("FAIL no story") }
    let w = d.today.window!, book = { views(Booklet.self, d.today.stage!.sheet!)[0] }
    func key(_ code: UInt16) { book().keyDown(with: NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: w.windowNumber, context: nil, characters: code == 36 ? "\r" : " ", charactersIgnoringModifiers: code == 36 ? "\r" : " ", isARepeat: false, keyCode: code)!) }
    func dark(_ name: String) { guard folder != nil else { return }; w.appearance = NSAppearance(named: .darkAqua); shoot(w, folder, name); w.appearance = NSAppearance(named: .aqua) }
    d.today.tell(first, of: page); check(words(d).contains("Making it short"), true, "the headline first"); check(words(d).contains("ABC News, 30 min ago"), true, "and whose it is"); if folder != nil { wait(0.6) }; shoot(w, folder, "story-waiting"); let where0 = views(NSTextField.self, book()).first { $0.stringValue == first.title }!.frame
    wait(folder == nil ? 0.3 : 1.2); let said = words(d), b = book()
    check(said.contains("It will have 11 stations"), true, "then says it short"); check(said.contains("Shortened on this Mac"), true, "says who made it short"); check(said.contains("New airport"), false, "the rest is folded away"); check(asked.count, 1, "asked once"); check(d.paper.told[page[1].link] != nil || page[1] == first, true, "the next one is ready"); if folder != nil { wait(0.4) }; shoot(w, folder, "story")
    check(views(NSTextField.self, b).first { $0.stringValue == first.title }!.frame, where0, "the headline never moved")
    let sentences = views(NSTextField.self, b).first { $0.stringValue.contains("11 stations") }!, was = sentences.frame
    press(d, "More on this"); let more = words(d); check(more.contains("Shortened from ABC News and Sky News."), true, "from whom"); check(more.contains("New airport train line gets approval"), true, "how the others put it"); check(more.contains("is the mayor of the city"), true, "and who it is about"); wait(0.5); check(sentences.frame, was, "what you were reading stays where it is"); check(views(Leaf.self, b)[0].contentView.bounds.minY, 0, "and it all fits"); shoot(w, folder, "story-more"); dark("story-more-dark")
    check(views(BubbleButton.self, b).filter { $0.title == "Wikipedia" }.count, 1, "with where that is from"); press(d, "More on this"); wait(0.25); check(words(d).contains("New airport"), false, "folded again")
    d.paper.changed(); check(book() === b, true, "the page is not made again when something comes in")
    let other = page.first { $0.source == "TechCrunch" }!; d.today.tell(other, of: page); check(words(d).contains("Filming starts in May in Atlanta."), true, "TechCrunch in its own words, at once"); check(words(d).contains("Shortened"), false, "and nothing made shorter"); check(words(d).contains("TechCrunch, "), true, "it says whose"); check(views(FoldButton.self, book()).map(\.title), ["Full article"], "nothing to fold away"); shoot(w, folder, "story-own")
    // The paper as a booklet: by click, by key and by hand, to an end.
    press(d, "Done"); press(d, "News"); let c = book(); check(c.page, 0, "the headlines first"); check(views(HeadlineRow.self, c).count, 2, "both"); check(c.list[0].source == "TechCrunch", false, "what most have leads"); shoot(w, folder, "paper"); dark("paper-dark")
    key(125); check(views(HeadlineRow.self, c).map(\.at), [true, false], "down to the first"); key(125); key(125); check(views(HeadlineRow.self, c).map(\.at), [false, true], "and no further than the last"); key(36); check(c.page, 2, "Return opens it"); check(words(d).contains("2 of 2"), true, "where you are"); key(123); check(c.page, 1, "back"); key(124); key(124); check(c.page, 3, "and on, to the end"); check(words(d).contains("That's the news"), true, "it ends"); wait(0.6); shoot(w, folder, "paper-end"); dark("paper-end-dark"); key(124); check(c.page, 3, "nothing after it")
    c.drag(60); c.release(0); check(c.page, 3, "nor by hand"); c.drag(-60); c.release(0); check(c.page, 3, "a small pull is not a turn"); c.drag(-200); c.release(0); check(c.page, 2, "a good one is"); c.drag(-20); c.release(-900); check(c.page, 1, "and so is a quick one, while the last page still moves")
    press(d, "Next"); press(d, "Next"); check(c.page, 3, "one button all the way"); press(d, "Back"); check(c.page, 2, "and back"); wait(0.6); check(c.resting, true, "it comes to rest"); check(views(NSView.self, c).filter { $0 is Leaf }.count, 1, "with one page left"); key(53); check(words(d).contains("Break time"), true, "Esc leaves")
    press(d, "News"); press(d, "Topics"); check(views(TopicRow.self, d.today.stage!.sheet!).filter(\.on).count, 2, "what is picked is ticked"); shoot(w, folder, "paper-topics"); dark("paper-topics-dark"); press(d, "Done"); check(views(HeadlineRow.self, book()).count, 2, "and back to the paper")
    if folder != nil { // the odd ones: long, heavy, without a summary, and in somebody's own words
        let long = Headline(title: "Two of the largest regional banks agree to merge in a deal that both boards say will create the biggest lender between the coast and the mountains by next summer", link: URL(string: "https://abcnews.com/long")!, source: "ScienceDaily", at: now.addingTimeInterval(-7200), topic: .business, gist: String(repeating: "The two banks said on Monday that they had agreed to merge, and that branches in both states would stay open for now. ", count: 5).trimmingCharacters(in: .whitespaces))
        let heavy = h("Four people killed after bridge collapses in northern valley", "Four people died and eleven were taken to hospital after a road bridge fell on Sunday evening, officials said. The bridge had been closed to trucks since October. An inquiry begins this week.", "ESPN", 5, .world), bare = h("Lawmakers return to the capital for a short session", "", "ABC News", 6, .politics)
        for (x, name) in [(long, "story-long"), (heavy, "story-heavy"), (bare, "story-bare")] { d.today.tell(x, of: [heavy, long, bare]); wait(0.1); shoot(w, folder, name) }
        dark("story-bare-dark")
    }
    press(d, "Done"); check(words(d).contains("Break time"), true, "done leads back to the room")
    Brief.write = write; Known.look = look; d.today.window?.close(); d.model.reset(); d.game.onBreak = false; d.paper.topics = []
}

/// Today's real stories, to read by eye. Goes online, to the feeds and to Wikipedia.
func briefsLive() {
    let d = AppDelegate(); _ = d; let p = Paper(defaults: store); p.topics = Topic.allCases
    p.fetch(); var end = Date(timeIntervalSinceNow: 14); while p.loading, Date() < end { wait(0.1) }
    setLive(); let all = (p.stories.compactMap(\.headline) + p.page + p.company.keys.compactMap { u in p.company.values.joined().first { $0.link == u } }).reduce(into: [Headline]()) { if !$0.contains($1) { $0.append($1) } }.prefix(9)
    for h in all { let t = Date(); p.tell(h); end = Date(timeIntervalSinceNow: 9); while p.told[h.link] == nil, Date() < end { wait(0.05) }
        let g = p.told[h.link]; print("\n\(h.source): \(h.title)\n  OWN  \(h.gist)\n  PIP  \(g?.brief ?? "-") (from \(Brief.sources(h, p.company[h.link] ?? []).map(\.name)), \(String(format: "%.1f", Date().timeIntervalSince(t))) s)"); for k in g?.known ?? [] { print("  WHO  \(k.name): \(k.text)") } }
    result("brief")
}

/// The endings around the real timer: when they come, and pictures of them.
private func parties(_ d: AppDelegate, _ folder: String?) {
    if !d.panel.isVisible { d.toggleVisible() }; let had = d.view.theme
    func over(_ call: Bool = false, _ rest: Bool = false) { var t = 0.0; Calls.pretend = call; d.model.ticks = Ticks(now: { t }, awake: { t }, date: { Date(timeIntervalSince1970: 1_800_000_000 + t) }); if rest { d.planBreak(true) }; d.startTimer(rest ? 300 : 1500); t = rest ? 301 : 1501; d.model.refresh() }
    over(); let on = Feel.on; check(d.party.showing != nil, on, "time is up, and something happens"); if let w = d.party.window { check(w.ignoresMouseEvents && !w.canBecomeKey, true, "clicks go through it"); check(w.isOpaque, false, "and so does the light") }
    d.startTimer(1500); check(d.party.showing, nil, "a new timer clears the air"); over(true); check(d.party.showing, nil, "nothing on a call"); Calls.pretend = false; d.stopAlarm(); over(false, true); check(d.party.showing, nil, "nor after a break"); d.stopFetching(); d.stopAlarm(); d.today.window?.close()
    d.ending = .none; over(); check(d.party.showing, nil, "nothing means nothing"); d.ending = .theme; d.model.reset(); d.game.onBreak = false
    if on { over(); wait(4.6); check(d.party.showing, nil, "and it's gone by itself"); d.model.reset() }
    if let folder { for (e, t) in [(Ending.confetti, Theme.original), (.fireworks, .skyline), (.planes, .notebook), (.bubbles, .coldbrew), (.balloons, .citrus), (.tape, .ticker), (.stars, .nighttrain), (.petals, .blossom), (.confetti, .gameday)] {
        d.wear(t); d.party.show(e, behind: d.panel, theme: t, big: false, runs: false); guard let w = d.party.window else { failures += 1; print("FAIL no window for \(e)"); continue }
        d.party.place(1.15); let size = w.frame.size, root = NSView(frame: NSRect(origin: .zero, size: size)), dark = Look.now.night, held = w.contentView!
        root.wantsLayer = true; root.layer!.backgroundColor = Look.color(dark ? 0x1E1E1E : 0xF3F3F5).cgColor; held.removeFromSuperview(); held.frame = root.bounds; root.addSubview(held)
        let m = TimerModel(defaults: store), f = d.panel.frame.offsetBy(dx: -w.frame.minX, dy: -w.frame.minY), v = TimerView(model: m, theme: t, frame: f); m.start(0.01); wait(0.1); v.refresh(); root.addSubview(v)
        let off = NSPanel(contentRect: root.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false); off.contentView = root; snap(off, "\(folder)/ending-\(e)-\(t).png"); d.party.stop()
    } }
    d.wear(had); d.model.ticks = Ticks(); d.model.reset()
}

/// Exams: what to start with, the time in each, and the page about them.
private func datesAhead(_ d: AppDelegate, _ folder: String?) {
    d.game.setLabels([Label(name: "Classes", icon: "school"), Label(name: "Exams", icon: "hall")]); d.game.label = d.game.labels[0]; d.deadlines.coming.forEach(d.deadlines.remove)
    check(d.suggested, nil, "nothing to start with"); d.today.show(takeFocus: false); d.today.lookAhead(); wait(0.05); check(words(d).contains("Nothing coming up"), true, "and the page says so"); press(d, "Done")
    for t in ["Bio midterm in 3 days", "Econ exam in 6 days", "Stats quiz in 2 days", "History paper in 20 days"] { d.deadlines.add(d.deadlines.read(t, label: "Exams")!) }
    check(d.deadlines.crunch, true, "three in a week"); check(d.deadlines.headline, "Exam week", "has a name"); check(d.suggested?.title, "Stats quiz", "the closest, with nothing done yet")
    func did(_ t: String, _ h: Double) { d.aims.begin(t, guess: 1500); d.aims.close(done: true, worked: h * 3600) }
    did("Practice problems for the stats quiz", 2); check(d.spent(on: d.deadlines.coming[0]), 7200, "two hours in it"); check(d.about(d.deadlines.coming[0]), "In 2 days, 2 hours in", "said"); check(d.suggested?.title, "Bio midterm", "now the other one needs it more")
    did("Midterm outline", 5); check(d.suggested?.title, "Bio midterm", "another midterm is not this one"); check(Deadlines.about("Econ exam", "Economy"), false, "nor half a word")
    d.today.lookAhead(); wait(0.1); let said = words(d); check(said.contains("Exam week") && said.contains("Start with Bio midterm"), true, "the page says what to start with: \(said)"); check(views(DateRow.self, d.today.stage!.sheet!).count, 4, "all of them")
    if folder != nil { shoot(d.today.window!, folder, "exams"); d.today.window!.appearance = NSAppearance(named: .darkAqua); shoot(d.today.window!, folder, "exams-dark"); d.today.window!.appearance = NSAppearance(named: .aqua) }
    check(d.today.dateMenu(d.deadlines.coming[1]).items.map(\.title).contains("Remove"), true, "each has a menu"); press(d, "Start \(Int(d.usualTime / 60)) min"); check(d.model.running, true, "one click starts it"); check(d.aims.now?.text, "Bio midterm", "as something to finish"); check(d.game.label.name, "Exams", "under its own kind of work")
    d.deadlines.add(d.deadlines.read("Bio final in 4 days", label: "Exams")!); check(d.deadlines.headline, "Finals week", "finals have their own name"); d.deadlines.coming.forEach(d.deadlines.remove); d.aims.close(done: false, worked: 0); d.model.reset(); d.today.window?.close()
}

/// Five minutes, and then a little more, and more: one building, with a flag from the start.
private func smallStarts(_ d: AppDelegate, _ folder: String?) {
    check(Roll.words(planned: 300, did: 300), "5 min. That counts.", "as planned"); check(Roll.words(planned: 300, did: 1810), "Planned 5, did 30", "and more"); check(Kind.offered().allSatisfy { Roll.ideas($0.name).count == 3 && Roll.ideas($0.name).allSatisfy { $0.count <= 24 } }, true, "ideas for all of them")
    for k in Kind.offered() { let w = Roll.ideas(k.name).reduce(-8) { $0 + Pill($1) {}.fittingSize.width + 8 }; check(w <= 470, true, "first steps for \(k.name) fit: \(w)") }
    var t = 0.0; Calls.pretend = false; d.model.reset(); d.game.onBreak = false; d.stopFetching(); d.model.ticks = Ticks(now: { t }, awake: { t }, date: { Date(timeIntervalSince1970: 1_800_000_000 + t) })
    d.game.got = []; d.game.cast = nil; d.game.came = false; d.game.raised = nil; let had = d.game.sessions.count; d.today.show(takeFocus: false); wait(0.05)
    if d.game.goalMet { d.startSmall("Open the doc") } else { press(d, "Start small"); check(words(d).contains(d.persona.script.tiny), true, "asks for one small thing"); if folder != nil { shoot(d.today.window!, folder, "small"); d.today.window!.appearance = NSAppearance(named: .darkAqua); shoot(d.today.window!, folder, "small-dark"); d.today.window!.appearance = NSAppearance(named: .aqua) }
        views(Pill.self, d.today.stage!.sheet!)[0].performClick(nil); press(d, "Start 5 min") }
    check(d.today.window!.isVisible, false, "out of the way"); check(d.model.total, 300, "five minutes"); check(d.aims.now != nil && d.roll != nil, true, "with a step to do")
    t += 300.5; d.model.refresh(); check(d.view.ending?.rolls, true, "asks to go on"); check(d.view.ending?.yes, "10 more", "a little longer"); check(d.game.sessions.count, had + 1, "a building already"); check(d.game.sessions.last?.flag, true, "with a flag"); check(d.party.showing != nil, Feel.on, "and a small party")
    if let folder { let v = TimerView(model: d.model, theme: .original, frame: NSRect(x: 0, y: 0, width: 250, height: 84)); v.wearing = []; v.ending = d.view.ending; v.refresh(); let w = NSPanel(contentRect: v.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false); w.contentView = v; wait(0.1); snap(w, "\(folder)/break-roll.png") }
    d.ended(true); check(d.model.total, 600, "ten more"); check(d.party.showing, nil, "back to it"); t += 600.5; d.model.refresh(); check(d.view.ending?.yes, "15 more", "then fifteen"); check(d.game.sessions.count, had + 1, "still one building"); check(abs((d.game.sessions.last?.seconds ?? 0) - 900) < 3, true, "that has grown")
    d.ended(true); t += 900.5; d.model.refresh(); check(d.view.ending?.yes, "25 more", "then a whole one"); d.ended(false); check(d.view.praise, "Planned 5, did 30", "and that's what it came to"); check(d.model.hasTimer, false, "over"); check(d.roll, nil, "all of it"); check(d.aims.records.last?.done, true, "a goal that got done")
    // Finished sooner, or given up for something else: nothing hangs on.
    d.startSmall("One page"); t += 200; d.model.refresh(); d.reached(); check(d.view.praise, "3 min. That counts.", "sooner is fine"); d.startSmall(""); check(d.aims.now?.text, "A small start", "without a step too"); d.startTimer(1500); check(d.roll, nil, "another timer is another timer"); t += 1501; d.model.refresh(); check(d.view.ending?.rolls ?? false, false, "and asks nothing of the kind"); d.stopAlarm()
    d.model.reset(); d.model.ticks = Ticks(); d.today.window?.close()
}

/// Every way Pip can talk: all of it is there, short enough for where it goes, and can be heard and picked.
private func voices(_ d: AppDelegate, _ folder: String?) {
    let was = d.persona
    for p in Persona.allCases { let s = p.script, n = "\(p)"
        for l in s.rest + s.done + s.flag + [s.first, s.night] + s.morning + s.noon + s.evening + (s.doneTown + s.town).map({ Persona.fill($0, "Port Pipperton") }) { check(l.count <= 72, true, "\(n), too long: \(l)"); check(l.contains("—") || l.contains("TOWN"), false, "\(n): \(l)") }
        check(s.fetch.count, Comeback.times.count, "\(n) comes as often"); for (t, r) in s.fetch { check(t.count <= 28 && (r ?? "").count <= 46, true, "\(n): \(t)") }
        check(s.stray.count, 3, n); check(s.roll.count, 3, n); for t in s.roll { check(t.count <= 18, true, "\(n): \(t)") }; check(s.tiny.count <= 30 && s.hello.count <= 26, true, n); check(s.doneTown.allSatisfy { $0.contains("TOWN") } && s.town.allSatisfy { $0.contains("TOWN") } && s.shut.contains("NAME"), true, "\(n) says the name")
        check([s.rest.count, s.done.count, s.flag.count, s.morning.count, s.noon.count, s.evening.count].allSatisfy { $0 >= 3 }, true, "\(n) has enough to say"); for l in [s.walk, s.best, s.door] { check(l.count <= 50 && !l.contains("—"), true, "\(n): \(l)") }; for i in 0..<12 { check(["PAST", "TOWN", "NAME"].contains { p.sample(i).words.contains($0) }, false, "\(n): sample") }
    }
    // Good company, and no cheerleader: most lines have no exclamation mark, none has two, and nobody shouts.
    for p in Persona.allCases { let s = p.script, all = s.rest + s.done + s.doneTown + s.flag + s.town + s.morning + s.noon + s.evening + s.stray + s.roll + s.fetch.map(\.0) + [s.hello, s.intro, s.rush, s.house, s.first, s.night, s.back, s.over, s.ride, s.walk, s.best, s.door, s.tiny]
        let loud = all.filter { $0.contains("!") }; check(Double(loud.count) <= 0.25 * Double(all.count), true, "\(p) is not too loud: \(loud.count) of \(all.count)")
        for l in all { check(l.filter { $0 == "!" }.count <= 1, true, "\(p), once is enough: \(l)"); check(l.replacingOccurrences(of: "TOWN", with: "").replacingOccurrences(of: "NAME", with: "").range(of: "[A-Z]{3,}", options: .regularExpression) == nil, true, "\(p) shouts: \(l)") } }
    let every = Persona.allCases.flatMap { $0.script.morning + $0.script.noon + $0.script.done }; check(Set(every).count, every.count, "nobody says what another one says")
    d.chooseVoice(); wait(0.1); let w = d.welcome.window!; check(d.welcome.page, .voice, "a page of its own"); check(views(PersonaTile.self, w.contentView!).count, Persona.allCases.count, "all of them")
    for p in Persona.allCases { views(PersonaTile.self, w.contentView!).first { $0.persona == p }!.performClick(nil); check(d.persona, p, "picked"); check(d.welcome.picker?.words.contains(p.script.hello), true, "says hi"); check(d.defaults.string(forKey: "pip.persona"), p.rawValue, "kept"); if folder != nil { wait(2.6); shoot(w, folder, "voice-\(p)") } }
    if folder != nil { w.appearance = NSAppearance(named: .darkAqua);  shoot(w, folder, "voice-dark") }
    check(d.today.window?.isVisible ?? false, false, "nothing else is open")
    // One choice, and everything he says goes with it.
    d.game.raised = nil; for p in Persona.allCases { d.persona = p; check(Walk(hands: StillHands(), now: { 0 }).words.1.isEmpty, false, "a walk"); d.model.reset(); d.game.onBreak = true; d.today.rest(); wait(0.02); check(words(d).contains(p.script.over), true, "\(p) after a break"); d.today.window?.close(); d.begin("break"); wait(0.02); let on = words(d); check(p.script.rest.contains { on.contains($0) }, true, "\(p) in the break room"); d.resetTimer(); d.stopFetching(); d.today.window?.close(); d.game.onBreak = false; check(Blocker.html("X", "").contains(Persona.fill(p.script.shut, "X").prefix(5)), true, "\(p) at a shut site") }
    d.persona = .sergeant; check(Comeback.words(1, minutes: 3, why: "x").title, Persona.sergeant.script.fetch[1].0, "and comes to get you in the same way"); w.close(); d.persona = was
}
