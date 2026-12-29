import AppKit

/// The home window. Today has one plot for each session you want to do and a building for each you finished;
/// Town has everything you ever built, and Pip has the presents.
final class Today: NSObject, NSTextFieldDelegate {
    private unowned let app: AppDelegate
    private(set) var window: QuietWindow?
    private var street: StreetView?
    private var game: Game { app.game }
    private var adding = false
    /// The building picked for the label being added. Until then the name picks one.
    private var newIcon: String?
    private weak var newPick: BuildingPicker?
    /// The kind of work, or the town, getting another name.
    private var renaming: Label?, naming = false
    private var asking: Bool { adding || dating || naming || renaming != nil || seeking || reading == .coming || reading == .small }
    /// The card on the page now, if one is.
    private(set) var card: Postcard?
    private var later: Postcard?
    /// The session that finished the day has just come in.
    private var justDone = false
    private var entry: TimeEntry?
    private var typed = ""
    /// The window is closing because a timer is about to start.
    private var starting = false
    private var timeLine: NSTextField?
    private var shownState = ""
    private var state: String { app.model.hasTimer && !app.model.finished ? app.model.running ? "running" : app.model.held ? "held" : "paused" : "none" }
    /// Everything the page depends on that the clock can change.
    private var shown: String { state + (state != "none" && app.resting ? " rest" : "") + (aim ?? "") }

    init(app: AppDelegate) { self.app = app }

    /// `built` drops the newest building into place; meeting the goal makes the whole street hop.
    func show(takeFocus: Bool, built: Bool = false, said: Bool = false) {
        let w = window ?? QuietWindow()
        window = w
        w.onClosed = { [weak self] in
            guard let self, !starting else { return }
            app.dropPlan()
            app.room.leave()
            if !app.model.hasTimer { game.onBreak = false } // a break nobody started is not waiting there tomorrow
        }
        adding = false; dating = false; naming = false; renaming = nil
        // A card that came while the window was open stays up, and something finished only puts it off.
        if w.isVisible, built { later = card ?? later }
        if !w.isVisible || built { card = nil }
        app.dropPlan()
        if !w.isVisible || built { reading = .no; unwrapping = false }
        justDone = built && game.today.count == game.target
        if !w.isVisible { typed = ""; undo = nil; weekBack = 0; if noteSeen || recordDay != nil && recordDay != game.day(game.now()) { note = nil }; tab = .today; if gotSeen == game.got { game.got = [] }; if raisedSeen != nil, raisedSeen == game.raised { game.raised = nil }; choosing = false; visiting = nil; if castSeen != nil, castSeen == game.cast { game.cast = nil }; shelving = false }
        if built {
            tab = .today; shelving = false; seeking = false; choosing = false; visiting = nil
            // Said once, when it happens, here or on the timer. What the app has to say goes first.
            if !said, note == nil, let last = game.sessions.last, let r = game.record(last) { say(record: r) }
        } else {
            game.came = false
            if state == "none", !w.isVisible { card = later ?? game.newPostcard(); later = nil } // the first open of a new month
        }
        build()
        let opens = !w.isVisible
        w.present(takeFocus: takeFocus)
        if opens, let sheet = stage?.sheet { Feel.enter((sheet.subviews.first as? NSStackView)?.views ?? []); pip?.pop() }
        if takeFocus { focusEntry() }
        let weather = game.weather
        TownArt.warm(TownScene.names(game.town, weather), weather)
        if built {
            street?.celebrate(all: game.goalMet)
            pip?.finish(game.finishing)
            if game.came { gift?.arrive(after: 0.35); game.came = false }
            // One soft knock as it touches down.
            app.sounds.play(.land, after: 0.1)
        }
    }

    /// After going back to a backup: nothing said, offered or half done on the page belongs to what is there now.
    func startOver() { card = nil; later = nil; undo = nil; note = nil; weekBack = 0; game.got = []; game.cast = nil; game.raised = nil; choosing = false; visiting = nil; game.came = false; unwrapping = false; shelving = false; seeking = false; reading = .no; tab = .today }

    /// A day begins with the window open. The first one of a month brings the card, like the first open does.
    func newDay() {
        weekBack = 0
        if let window, window.isVisible, state == "none", !asking, !special, typed.isEmpty, let c = game.newPostcard() { card = c; build() } else { refresh() }
    }
    /// It got dark or light since the town on the page was drawn.
    func look() { if let town, town.weather.light != game.weather.light { refresh() } }

    func refresh() { if let window, window.isVisible, !asking, !unwrapping, card == nil { build() } }

    /// Something is finished that was built before.
    func proud() { if window?.isVisible == true, tab == .today { pip?.lap() } }

    /// Keeps the time left right without rebuilding the window every second.
    func timeChanged() {
        if shown != shownState { refresh() } else { timeLine?.stringValue = left; moveOn() }
    }
    /// What this timer is to finish, if anything.
    private var aim: String? { state == "none" ? nil : app.aims.now?.text }
    private var left: String { app.model.displayText + (app.model.over ? " extra" : app.model.open ? " so far" : " left") + (app.model.running ? "" : app.model.held ? ", waiting for you" : ", paused") }

    /// Ready to type a time as soon as the window opens.
    private func focusEntry() {
        guard !asking, let field = entry?.field, let window, window.isKeyWindow else { return }
        window.makeFirstResponder(field)
        field.currentEditor()?.selectedRange = NSRange(location: field.stringValue.count, length: 0)
    }

    private static let width: CGFloat = 380

    /// The window has two sides, the day and the town. Behind Pip are the outfits.
    enum Tab: String, CaseIterable { case today = "Today", town = "Town", pip = "Pip" }
    private(set) var tab = Tab.today
    private var pip: PipView?
    private var town: TownScene?

    func open(_ t: Tab) {
        guard t != tab || special else { return }
        if t == .town { app.paper.fetch() }
        let all = Tab.allCases, side: CGFloat = special || all.firstIndex(of: t)! > all.firstIndex(of: tab)! ? 1 : -1
        tab = t
        game.got = []; game.cast = nil; game.raised = nil; choosing = false; visiting = nil; unwrapping = false; shelving = false; seeking = false; reading = .no; app.room.leave()
        card = nil; naming = false; renaming = nil; adding = false
        app.sounds.play(.tap)
        build(from: side)
    }

    /// A present is being opened, on a page of its own.
    private(set) var unwrapping = false
    /// The box waiting beside Pip, when there is one.
    private weak var gift: PresentBox?
    /// Something to show before the usual pages: what Pip just got, a present, a postcard or the paper.
    private var special: Bool { !game.got.isEmpty || game.cast != nil || game.raised != nil || choosing || shelving || seeking || unwrapping || card != nil || reading != .no }
    func unwrap() {
        guard game.waiting > 0 else { return }
        game.got = []; unwrapping = true
        build(from: 1)
    }

    private var mood: Mood {
        if game.onBreak { return .rest }
        switch state { case "running": return .work; case "held": return .wait; case "paused": return .rest; default: return game.goalMet ? .cheer : .happy }
    }

    /// The tabs and the gear stay put; only what is under them changes.
    private(set) var stage: Stage?
    private func makeStage(_ width: CGFloat) -> Stage {
        let gear = PressButton(image: symbol("gearshape.fill", 13, .medium, .secondaryLabelColor)!, says: "Settings", near: 26) { [weak self] in self?.settings() }
        let s = Stage(tabs: [Tab.today, .town].map { t in TextTab(t.rawValue) { [weak self] in self?.open(t) } }, gear: gear, width: width)
        stage = s
        return s
    }

    /// What is new goes first, then whatever was opened, then the day or the town.
    private func page() -> [NSView] {
        if !game.got.isEmpty { return giftPage(game.got) }
        if let m = game.cast { return castPage(m) }
        if let w = game.raised { return raisedPage(w) }
        if choosing { return choicePage() }
        if shelving { return shelfPage() }
        if seeking { return firmsPage() }
        if unwrapping { return presentPage() }
        if let card { return cardPage(card) }
        if let told { return storyPage(told) }
        switch reading {
        case .room: return roomPage()
        case .doing: return doingPage()
        case .coming: return comingPage()
        case .small: return smallPage()
        case .paper: return paperPage()
        case .topics: return topicsPage()
        case .no, .story: break
        }
        switch tab { case .today: return todayPage(); case .town: return townPage(); case .pip: return pipPage() }
    }

    private var high: CGFloat = 0
    /// `side` is where a new page comes in from.
    private func build(from side: CGFloat = 0) {
        guard let window else { return }
        entry = nil; timeLine = nil; street = nil; town = nil; pip = nil
        shownState = shown
        if working { reading = .no; app.room.leave() } // the paper and the games are for breaks
        game.pose()
        let stack = NSStackView(views: page())
        stack.orientation = .vertical
        stack.spacing = 20
        for v in stack.views { // small words belong to what is above them
            if v.identifier?.rawValue == "title", tab != .today || special || said {
                // Close to the line that belongs to it, and with some air over anything else.
                let next = stack.arrangedSubviews.firstIndex(of: v).flatMap { stack.arrangedSubviews.dropFirst($0 + 1).first }
                stack.setCustomSpacing(!special || next is NSTextField || next is BubbleButton ? 2 : 16, after: v)
            }
            if v is TimeEntry { stack.setCustomSpacing(6, after: v) }
            if v === pip || v.identifier?.rawValue == "pip" { stack.setCustomSpacing(special ? 20 : 12, after: v) }
        }
        stack.edgeInsets = NSEdgeInsets(top: 52, left: 30, bottom: 26, right: 30)
        if tab == .town, !special { stack.edgeInsets = NSEdgeInsets(top: 48, left: 12, bottom: 24, right: 12) }
        stack.widthAnchor.constraint(equalToConstant: Self.width + 60).isActive = true
        var size = stack.fittingSize
        // The three pages share one height. Resizing a window is the one thing that cannot be made smooth, so only the page moves.
        if tab == .today, !special { high = size.height } else if size.height < high {
            let spare = high - size.height, v = stack.views
            if tab != .town || special {
                stack.edgeInsets.top += spare / 2
                stack.edgeInsets.bottom += spare / 2
            } else { stack.setCustomSpacing(20 + spare, after: v[0]) }
            size.height = high
        }
        let stage = self.stage ?? makeStage(size.width)
        window.makeFirstResponder(nil)
        if window.contentView !== stage { window.contentView = stage; window.setContentSize(size) }
        stage.show(stack, size: size, tab: special ? nil : tab == .town ? 1 : 0, from: side)
        focusEntry()
    }

    private func friend(_ mood: Mood, _ side: CGFloat, onTap: (() -> Void)? = nil) -> PipView {
        let p = PipView(mood, game.wearing, side: side, onTap: onTap ?? { [app] in app.sounds.play(.pip) })
        pip = p
        return p
    }
    private func title(_ s: String) -> NSTextField { let t = text(s, 26, .bold); t.identifier = .init("title"); return t }
    /// The same with your name after it, if there is room for both.
    private func title(_ s: String, for you: String?) -> NSTextField {
        guard let you, !you.isEmpty else { return title(s) }
        let t = title(s + ", " + you)
        for size in stride(from: CGFloat(26), through: 21, by: -1) {
            t.font = roundedFont(size, .bold)
            if t.intrinsicContentSize.width <= Self.width { return t }
        }
        return title(s)
    }

    // MARK: The day

    /// Pip with a small hanger at the side: a click on either opens the outfits.
    private func wardrobe(_ p: PipView, beside paper: NSView? = nil) -> NSView {
        p.toolTip = "Dress Pip"
        p.setAccessibilityRole(.button)
        p.setAccessibilityLabel("Pip, opens the outfits")
        let b = PressButton(image: symbol("hanger", 12, .semibold, .secondaryLabelColor)!, says: "Dress Pip", round: 28) { [weak self] in self?.open(.pip) }
        let v = Wardrobe(b)
        v.addSubview(p); v.addSubview(b)
        p.translatesAutoresizingMaskIntoConstraints = false
        b.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([v.heightAnchor.constraint(equalTo: p.heightAnchor), v.widthAnchor.constraint(equalTo: p.widthAnchor, constant: paper == nil ? (game.waiting > 0 ? 144 : 72) : game.waiting > 0 ? 224 : 180),
                                     p.centerXAnchor.constraint(equalTo: v.centerXAnchor), p.topAnchor.constraint(equalTo: v.topAnchor),
                                     b.trailingAnchor.constraint(equalTo: p.trailingAnchor, constant: 36), b.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: -4)])
        if let paper {
            v.addSubview(paper)
            paper.translatesAutoresizingMaskIntoConstraints = false
            // A present stands on the left, and then the paper lies past the hanger.
            NSLayoutConstraint.activate([game.waiting > 0 ? paper.leadingAnchor.constraint(equalTo: b.trailingAnchor, constant: 8) : paper.trailingAnchor.constraint(equalTo: p.leadingAnchor, constant: -14), paper.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: -2)])
        }
        v.identifier = .init("pip")
        if game.waiting > 0 { // it stands there until you feel like it
            let box = PresentBox(side: 82) { [weak self] in self?.app.sounds.play(.tap); self?.unwrap() }
            box.translatesAutoresizingMaskIntoConstraints = false
            v.addSubview(box)
            NSLayoutConstraint.activate([box.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 1), box.bottomAnchor.constraint(equalTo: p.bottomAnchor, constant: 8)])
            p.interest = box
            gift = box
        }
        return v
    }

    // Pip has the quiet space under the greeting only when nothing else needs it.
    private func deskNote(left: Int, done: Int) -> NSTextField? {
        guard state == "none", typed.isEmpty else { return nil }
        let town = game.townNamed.flatMap { $0.count <= 16 ? $0 : nil }
        // Same greeting all day, with a fresh one when Pip's day rolls over.
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Daily.day(game.now(), .current)) ?? 0
        func pick(_ lines: [String]) -> String { lines[day % lines.count] }
        let words: String, p = app.persona.script
        func at(_ lines: [String]) -> String { Persona.fill(pick(lines), town ?? "") }
        if game.onBreak || done > 0 && left > 0 { return nil } // the headline has said it
        if left <= 0 { words = town != nil ? at(p.doneTown) : p.done[game.sessions.count % p.done.count] }
        else if game.sessions.isEmpty { words = p.first }
        else if town != nil { words = at(p.town) }
        else {
            switch Calendar.current.component(.hour, from: game.now()) {
            case 0..<4: words = p.night
            case 4..<12: words = pick(p.morning)
            case 12..<17: words = pick(p.noon)
            default: words = pick(p.evening)
            }
        }
        let line = text(words, 13, .medium, .secondaryLabelColor)
        return line.intrinsicContentSize.width <= Self.width ? line : nil
    }

    /// There is a small line under the headline.
    private var said = false
    private func todayPage() -> [NSView] {
        let done = game.today.count, left = game.target - done
        // Your name is only for the first hello of a day and the moment it is done.
        let head = left <= 0 ? title("Done for today", for: justDone ? game.you : nil) : done == 0 ? title(game.greeting, for: game.hello == game.greeting ? nil : game.you) : title(left == 1 ? "One to go" : "\(left) to go")
        let street = StreetView(game.today, plots: max(0, left), prize: left <= 0 ? game.prize : nil, width: Self.width, snowy: game.world == nil ? game.holiday == .christmas : game.weather.snow,
                                present: game.presentIn.map { done + $0 - 1 })
        street.onRemove = { [weak self] s in
            guard let self else { return }
            app.sounds.play(.tap)
            let i = game.remove(s)
            undo = { [weak self] in self?.game.putBack(s, at: i) }
            changed()
        }
        self.street = street

        let minutes = game.onBreak ? Game.rest : app.model.lastDuration >= Game.shortest ? app.model.lastDuration : 1500
        let line = note.map { noteSeen = true; return text($0, 13, .medium, .secondaryLabelColor) } ?? deadlineLine() ?? deskNote(left: left, done: done)
        said = line != nil
        var parts: [NSView] = [wardrobe(friend(mood, 104) { [weak self] in self?.open(.pip) }, beside: paperLies ? FoldedPaper { [weak self] in self?.read() } : nil), head] + (line.map { [$0] } ?? [])
        if state != "none", !app.planning {
            let line = text(self.left, 20, .semibold)
            timeLine = line
            let go = BubbleButton(app.model.running ? "Pause" : "Resume") { [weak self] in self?.app.togglePause() }
            let new = BubbleButton("New time", filled: false) { [weak self] in
                self?.app.sounds.play(.tap); self?.app.planNext(); self?.build()
            }
            var rows = [line, go, new]
            if let aim {
                let what = text(aim, 13, .medium, .secondaryLabelColor)
                what.lineBreakMode = .byTruncatingTail
                what.widthAnchor.constraint(lessThanOrEqualToConstant: 320).isActive = true
                rows = [what, line, BubbleButton("Did it") { [weak self] in self?.app.reached() },
                        BubbleButton(app.model.running ? "Pause" : "Resume", filled: false) { [weak self] in self?.app.togglePause() }]
            }
            let both = NSStackView(views: rows)
            both.orientation = .vertical
            both.spacing = 8
            parts.append(both)
        } else {
            let e = TimeEntry(app: app, typed: typed, usual: minutes)
            e.onCancel = { [weak self] in self?.window?.close() }
            e.onStart = { [weak self] in self?.starting = true; self?.window?.close(); self?.starting = false }
            e.onType = { [weak self] in self?.typed = $0 }
            entry = e
            parts.append(e)
        }
        var low: [NSView] = []
        if state == "none", !game.onBreak, left > 0 {
            let small = BubbleButton("Start small", filled: false) { [weak self] in self?.turnTo(.small) }
            small.toolTip = "One tiny step, five minutes"
            low.append(small)
        }
        if app.deadlines.coming.isEmpty, !dating, state == "none" { low.append(BubbleButton("Add a deadline", filled: false) { [weak self] in self?.app.sounds.play(.tap); self?.dating = true; self?.build() }) }
        if undo != nil { low = [text("Removed", 13, .medium, .secondaryLabelColor), BubbleButton("Undo", filled: false) { [weak self] in self?.putBack() }] }
        else if offersFocus {
            low = [text("Want Pip to bring you back when you get distracted?", 13, .medium, .secondaryLabelColor), BubbleButton("Yes", filled: false) { [weak self] in self?.keep(true) },
                   BubbleButton("No", filled: false) { [weak self] in self?.keep(false) }]
        } else if !app.personaAsked, !resting, state == "none", !game.sessions.isEmpty {
            // Someone who had Pip before he could talk in more than one way hears about it, once.
            low = [text("You can now pick how Pip talks.", 13, .medium, .secondaryLabelColor), BubbleButton("Try it", filled: false) { [weak self] in self?.app.personaAsked = true; self?.app.chooseVoice() },
                   BubbleButton("Not now", filled: false) { [weak self] in self?.app.personaAsked = true; self?.app.sounds.play(.tap); self?.build() }]
        } else if resting, app.paper.offers, mayAsk, game.sessions.count > game.today.count {
            app.paper.offerSeen()
            low = [text("Want news on your breaks?", 13, .medium, .secondaryLabelColor), BubbleButton("Pick topics", filled: false) { [weak self] in self?.turnTo(.topics) },
                   BubbleButton("No thanks", filled: false) { [weak self] in self?.app.paper.answer(); self?.app.sounds.play(.tap); self?.build() }]
        }
        else if resting { low.append(BubbleButton("Things to do", filled: false) { [weak self] in self?.turnTo(.room) }) }
        let bottom = NSStackView(views: low)
        bottom.spacing = 10
        return parts + [labels(), street, workBar(Self.width)] + (low.isEmpty ? [] : [bottom])
    }

    // MARK: The paper

    private enum Reading: Equatable { case no, paper, topics, story(Headline), room, doing, coming, small }
    private var reading = Reading.no { didSet { if reading == .no { fromRoom = false } else if reading == .room { fromRoom = true } } }
    /// The paper was picked in the break room, so that is where Done goes.
    private var fromRoom = false
    /// And the topics from the paper.
    private var fromPaper = false
    private var done: Reading { fromRoom && !working ? .room : .no }
    /// A session is on, running or not. No paper then, whatever is picked.
    private var working: Bool { state != "none" && !app.resting }
    private var resting: Bool { state != "none" && app.resting }
    /// It lies next to Pip on a break, and once a session is done.
    var paperLies: Bool { !app.paper.topics.isEmpty && (resting || state == "none" && !game.today.isEmpty) }
    func read() { app.paper.fetch(); turnTo(.paper) }
    private func turnTo(_ r: Reading) {
        let back = r == .no || r == .room || r == .paper && reading == .topics
        if r != .topics { fromPaper = false }
        reading = r; booklet = nil
        app.sounds.play(.tap)
        build(from: back ? -1 : 1)
    }
    /// The headlines are in, for the page or for the town.
    func paperCame() {
        if reading == .paper || told != nil { if booklet?.came() != false { refresh() } } else if tab == .town, !special, !working, town?.visitors.news != game.visitors.news { refresh() }
    }

    /// The story on the page, and the ones to go through from there.
    private var told: Headline? { if case .story(let h) = reading { h } else { nil } }
    private var pile: [Headline] = []
    /// Tells one story without leaving here.
    func tell(_ h: Headline, of all: [Headline]) { pile = all; turnTo(.story(h)) }
    /// The paper that is open. It stays the same one until another page comes.
    private var booklet: Booklet?
    private func storyPage(_ h: Headline) -> [NSView] { booklet(pile, from: h) }
    private func paperPage() -> [NSView] { booklet(nil, from: nil) }
    private func booklet(_ all: [Headline]?, from h: Headline?) -> [NSView] {
        let b = booklet ?? Booklet(app.paper, all, start: h,
                                   .init(done: { [weak self] in guard let self else { return }; turnTo(done) }, tap: { [app] in app.sounds.play(.tap) }, open: { [app] in app.openPage($0) },
                                         topics: all == nil ? { [weak self] in self?.fromPaper = true; self?.turnTo(.topics) } : nil))
        booklet = b
        b.fit(high - 78) // as high as the day, so the window stays as it is
        return [b]
    }

    // MARK: The break room

    /// A break begins: what there is to do comes up by itself, and takes nothing over.
    func rest() {
        guard card == nil, game.got.isEmpty, game.cast == nil, game.raised == nil else { return }
        if window?.isVisible != true { show(takeFocus: false) }
        guard card == nil, !special || fromRoom else { return }
        reading = .room
        build()
    }
    func enter(_ p: Pastime) {
        if p == .news { return app.paper.topics.isEmpty ? turnTo(.topics) : read() }
        _ = app.room.enter(p)
        turnTo(.doing)
    }
    private var restLeft: String { state == "none" ? app.persona.script.over : left }
    /// Under everything on a break: how long there still is, and the way back to work.
    private func wayBack(_ more: BubbleButton?) -> [NSView] {
        let line = text(restLeft, 14, .semibold, .secondaryLabelColor)
        if state != "none" { timeLine = line }
        let go = BubbleButton(state == "none" ? "Start \(Int((app.usualTime / 60).rounded())) min" : "Back to work", filled: state == "none") { [weak self] in
            guard let self else { return }
            starting = true; window?.close(); starting = false
            app.backToIt()
        }
        let row = NSStackView(views: [more, go].compactMap { $0 })
        row.spacing = 10
        return [line, row]
    }
    private func roomPage() -> [NSView] {
        app.room.leave()
        let rows = NSStackView(views: [Pastime.away, Pastime.games].map { ps in
            let r = NSStackView(views: ps.map { p in PastimeTile(p) { [weak self] in self?.enter(p) } })
            r.spacing = 4
            return r
        })
        rows.orientation = .vertical; rows.spacing = 10
        let over = state == "none", p = friend(over ? .happy : .rest, 104)
        let lines = app.persona.script, words = lines.rest[game.sessions.count % lines.rest.count]
        let head = title(over ? lines.over : "Break time"), small = text(words, 13, .medium, .secondaryLabelColor)
        guard !over else { return [p, head] + wayBack(nil).dropFirst() }
        return [p, head, small, rows] + wayBack(BubbleButton("My day", filled: false) { [weak self] in self?.turnTo(.no) })
    }
    private func doingPage() -> [NSView] {
        guard let open = app.room.open, app.room.view != nil else { return roomPage() }
        return [app.room.enter(open)] + wayBack(state == "none" ? nil : BubbleButton("Something else", filled: false) { [weak self] in self?.turnTo(.room) })
    }

    private func topicsPage() -> [NSView] {
        [TopicsList({ [app] in app.paper.topics }, high: high - 78, toggle: { [app] t in app.paper.toggle(t); app.sounds.play(.tap) }) { [weak self] in
            guard let self else { return }
            if fromPaper, !app.paper.topics.isEmpty { read() } else { turnTo(done) }
        }]
    }

    // MARK: Small starts

    private weak var step: NSTextField?
    private func smallPage() -> [NSView] {
        let well = WellField(320, high: 44, font: roundedFont(17, .semibold)), f = well.field
        f.placeholderString = "Open the doc"; f.alignment = .center; f.delegate = self; f.identifier = .init("step"); f.setAccessibilityLabel("The first step")
        step = f
        let ideas = NSStackView(views: Roll.ideas(game.label.name).map { s in Pill(s) { [weak self] in guard let self else { return }; app.sounds.play(.tap); step?.stringValue = s; typedStep = s } })
        ideas.spacing = 8
        f.stringValue = typedStep
        func go(_ m: Int, _ main: Bool) -> BubbleButton { BubbleButton(main ? "Start \(m) min" : "\(m) min", filled: main) { [weak self] in self?.goSmall(m) } }
        let row = NSStackView(views: [go(3, false), go(5, true), go(10, false)]); row.spacing = 10
        type(in: f)
        return [friend(.happy, 92), title(app.persona.script.tiny), well, ideas, row,
                BubbleButton("Never mind", filled: false) { [weak self] in self?.turnTo(.no) }]
    }
    private var typedStep = ""
    func goSmall(_ minutes: Int) {
        let s = step?.stringValue ?? ""
        typedStep = ""; reading = .no; starting = true; window?.close(); starting = false
        app.startSmall(s, minutes: minutes)
    }

    // MARK: What it is all for

    private var dating = false { didSet { if dating != oldValue { dateless = "" } } }
    /// What was typed without a date in it, while Pip asks when it is.
    private var dateless = ""
    private var dateHint: String { dateless.isEmpty ? "Essay Jan 14, exam in 3 days" : "When is \(dateless.count > 18 ? dateless.prefix(17) + "…" : dateless[...])?" }
    /// The next big thing, if there is one. Click it for the others.
    private func deadlineLine() -> NSView? {
        if dating {
            let well = WellField(250, high: 28, font: .systemFont(ofSize: 13)), f = well.field
            f.alignment = .center
            f.placeholderString = dateHint
            f.delegate = self
            f.identifier = .init("deadline")
            f.setAccessibilityLabel("Deadline")
            type(in: f)
            return well
        }
        guard let d = app.deadlines.next(for: game.label.name) else { return nil }
        let b = BubbleButton(app.deadlines.line(d) + " ▾", filled: false) { [weak self] in
            guard let self, let b = due else { return }
            // With more than one they have a page, where it says what to start with.
            if app.deadlines.coming.count > 1 { return lookAhead() }
            deadlineMenu.popUp(positioning: nil, at: NSPoint(x: 0, y: b.isFlipped ? b.bounds.height : 0), in: b)
        }
        b.setAccessibilityLabel(app.deadlines.line(d))
        due = b
        return b
    }
    private weak var due: NSView?
    /// Everything with a date, and the one to start with.
    func lookAhead() { turnTo(.coming) }
    private func comingPage() -> [NSView] {
        let all = app.deadlines, coming = all.coming
        guard !coming.isEmpty else { return [title("Nothing coming up"), dateWell(), BubbleButton("Done") { [weak self] in self?.turnTo(.no) }] }
        let first = app.suggested ?? coming[0], more = coming.count > 1
        let rows = coming.prefix(7).map { d in DateRow(d, about: app.about(d), near: all.days(d) <= 7) { [weak self] in self?.dateMenu(d).popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil) } }
        let list = NSStackView(views: rows); list.orientation = .vertical; list.spacing = 8
        let why = text("Start with \(first.title)", 13, .medium, .secondaryLabelColor)
        why.lineBreakMode = .byTruncatingTail; why.widthAnchor.constraint(lessThanOrEqualToConstant: 380).isActive = true
        let go = BubbleButton(state == "none" ? "Start \(Int((app.usualTime / 60).rounded())) min" : "Work on it now") { [weak self] in self?.app.study(first); self?.window?.close() }
        go.setAccessibilityLabel("Start on " + first.title)
        let low = NSStackView(views: [go, BubbleButton("Done", filled: false) { [weak self] in self?.turnTo(.no) }]); low.spacing = 10
        return [title(all.headline)] + (more ? [why] : []) + [list, dateWell(), low]
    }
    private func dateWell() -> NSView {
        let well = WellField(HeadlineRow.width, high: 32, font: .systemFont(ofSize: 13)), f = well.field
        f.placeholderString = dateless.isEmpty ? "Add another, like Econ final May 6" : dateHint
        f.delegate = self; f.identifier = .init("deadline"); f.setAccessibilityLabel("Add something with a date")
        return well
    }
    func dateMenu(_ d: Deadlines.Deadline) -> NSMenu {
        let m = NSMenu(), all = app.deadlines
        for n in presetMinutes.prefix(3) { m.addItem(ActionItem("Work On It for \(n) Min") { [weak self] in self?.app.study(d, minutes: Double(n)); self?.window?.close() }) }
        m.addItem(.separator())
        m.addItem(ActionItem("Remove") { [weak self] in self?.app.sounds.play(.tap); all.remove(d); self?.build() })
        m.addItem(.separator())
        for i in calendarItems { m.addItem(i) }
        return m
    }
    var deadlineMenu: NSMenu {
        let m = NSMenu(), all = app.deadlines
        for d in all.coming {
            let i = NSMenuItem(title: all.line(d), action: nil, keyEquivalent: ""), sub = NSMenu()
            sub.addItem(ActionItem("Remove") { [weak self] in
                self?.app.sounds.play(.tap)
                all.remove(d)
                self?.undo = { all.add(d) }
                self?.changed()
            })
            i.submenu = sub
            m.addItem(i)
        }
        if !all.coming.isEmpty { m.addItem(.separator()); m.addItem(ActionItem("See What's Coming") { [weak self] in self?.lookAhead() }) }
        m.addItem(.separator())
        m.addItem(ActionItem("Add another…") { [weak self] in self?.app.sounds.play(.tap); self?.dating = true; self?.build() })
        for i in calendarItems { m.addItem(i) }
        return m
    }
    /// Deadlines already in the Mac's calendar, once it may look.
    private var calendarItems: [NSMenuItem] {
        let all = app.deadlines
        guard Deadlines.allowed else {
            return [ActionItem(Deadlines.refused ? "Allow my calendar…" : "Find some in my calendar…") { [weak self] in
                if Deadlines.refused { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!); return }
                all.ask { ok in if ok { self?.pickFromCalendar() } }
            }]
        }
        return [ActionItem("Find some in my calendar…") { [weak self] in self?.pickFromCalendar() }]
    }
    private func pickFromCalendar() {
        guard let view = due ?? stage else { return }
        let m = NSMenu(), found = app.deadlines.found(label: game.label.name)
        if found.isEmpty {
            let none = NSMenuItem(title: "No deadlines found", action: nil, keyEquivalent: ""); none.isEnabled = false
            m.addItem(none)
            m.addItem(ActionItem("Add a Google account to this Mac…") { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Internet-Accounts-Settings.extension")!) })
        }
        for d in found { m.addItem(ActionItem("\(d.title), \(app.deadlines.when(d))") { [weak self] in self?.app.deadlines.add(d); self?.app.sounds.play(.tap); self?.changed() }) }
        m.popUp(positioning: nil, at: NSPoint(x: 0, y: view.bounds.height), in: view)
    }

    // MARK: The town

    private func townPage() -> [NSView] {
        // Under the island, only what the week was like.
        if let visiting { return visitPage(visiting) }
        let then = Self.next(game)
        let low = NSStackView(views: [workBar(Self.width - 24)] + (then.isEmpty ? [] : [text(then, 12, .medium, .secondaryLabelColor)]) + [week()] + (game.shelf.isEmpty ? [] : [shelfRow()]))
        low.orientation = .vertical
        low.spacing = 14
        let things = game.town, size = NSSize(width: Self.width + 60 - 24, height: max(330, high - 48 - 20 - low.fittingSize.height - 24))
        var next: (String, Double)?
        if state != "none", !app.resting, !app.model.over { next = (game.label.icon, app.model.total) }
        let new = max(0, things.count - app.defaults.integer(forKey: "town.seen"))
        app.defaults.set(things.count, forKey: "town.seen")
        let v = TownScene(things, best: game.best, size: size, weather: game.weather, sign: 58, pip: Icon.fit(150, "pip " + mood.rawValue + game.wearing.joined(separator: "+")) { [game, mood] in Pip.picture(mood, game.wearing) },
                          rising: next.map { (icon: $0.0, seconds: $0.1) }, fresh: new, glad: game.goalMet, visitors: game.visitors)
        v.words = { [weak self] s in
            let goal = self?.app.aims.records.last { abs($0.at.timeIntervalSince(s.at)) < 5 }?.text
            return (goal ?? s.label, (goal == nil ? "" : s.label + ", ") + "\(max(1, Int((s.seconds / 60).rounded()))) min, " + s.at.formatted(.dateTime.month().day()))
        }
        v.onTap = { [weak self] in self?.app.sounds.play($0) }
        v.open = { [weak self] link in
            guard let self else { return }
            let all = app.paper.stories.compactMap(\.headline)
            if let h = all.first(where: { $0.link == link }) { if !working { tell(h, of: all) } } else { app.openPage(link) }
        }
        if new > 0, TownScene.moves { app.sounds.play(.land, after: 0.62) }
        town = v
        moveOn()
        let here = game.sessions(at: game.stops.count - 1), n = here.count, place = game.progress.place.title
        let words = n == 0 ? things.isEmpty ? "Your first session builds the first home" : "Your first session builds the next one" : "\(n) built in " + Postcard.hours(here.reduce(0) { $0 + $1.seconds })
        // With a name of its own, how big it is becomes a small word.
        let ink = v.ink, big = game.townSize, line = text(place + ", " + (game.townNamed == nil || n == 0 ? words.prefix(1).lowercased() + words.dropFirst() : big + ", " + words), 12, .semibold, ink.withAlphaComponent(0.8))
        let name = naming ? townField(ink) : SignButton(game.townName, ink: ink, width: 324) { [weak self] in self?.openTownMenu() }
        townSign = name
        let lines = [name, inset(line)]
        let sign = NSStackView(views: lines)
        sign.orientation = .vertical
        sign.alignment = .leading
        sign.spacing = naming ? 3 : 0
        sign.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(sign)
        NSLayoutConstraint.activate([sign.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 12), sign.topAnchor.constraint(equalTo: v.topAnchor, constant: 11)])
        return [v, low]
    }
    /// Lines up with the words on the sign, which has room around it.
    private func inset(_ t: NSView) -> NSView {
        let v = NSStackView(views: [t])
        v.edgeInsets = NSEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
        return v
    }
    private weak var townSign: NSView?
    private func openTownMenu() {
        guard let v = townSign else { return }
        townMenu.popUp(positioning: nil, at: NSPoint(x: 0, y: v.isFlipped ? v.bounds.height + 4 : -4), in: v)
    }
    /// What there is to do with the town.
    var townMenu: NSMenu {
        let m = NSMenu()
        m.autoenablesItems = false
        m.addItem(ActionItem(game.townNamed == nil ? "Name Your Town…" : "Rename Town…") { [weak self] in self?.app.sounds.play(.tap); self?.edit(.naming) })
        if game.stops.count > 1 {
            let back = NSMenuItem(title: "Look Back At", action: nil, keyEquivalent: ""), sub = NSMenu()
            for (i, p) in game.stops.enumerated().dropLast() { sub.addItem(ActionItem(p.place.title) { [weak self] in self?.visit(i) }) }
            back.submenu = sub; m.addItem(back)
        }
        m.addItem(ActionItem("Your Companies…") { [weak self] in self?.app.sounds.play(.tap); self?.seek() })
        if let book = TownMenu.guestBook(app) { m.addItem(book) } // nil until a guest was met
        m.addItem(.separator())
        let card = game.postcardNow, send = ActionItem("Save a Postcard…") { [weak self] in self?.app.sounds.play(.tap); self?.card = card; self?.build(from: 1) }
        send.isEnabled = card != nil
        if card == nil { send.toolTip = "After the first session this month" }
        m.addItem(send)
        return m
    }
    /// The sign turns into a field. Return keeps the name, Esc leaves it, and an empty one takes it away.
    private func townField(_ ink: NSColor) -> NSView {
        // As high as the sign, with the words in the same place, so nothing moves.
        let well = WellField(250, high: 34, font: roundedFont(20, .bold)), f = well.field
        well.fill = (ink.usingColorSpace(.sRGB)?.redComponent ?? 0) > 0.5 ? NSColor.black.withAlphaComponent(0.26) : NSColor.white.withAlphaComponent(0.5)
        f.textColor = ink
        f.stringValue = game.townNamed ?? ""
        f.placeholderAttributedString = NSAttributedString(string: game.townName, attributes: [.font: roundedFont(20, .bold), .foregroundColor: ink.withAlphaComponent(0.5)])
        f.delegate = self
        f.identifier = .init("town")
        f.setAccessibilityLabel("Name of the town")
        type(in: f)
        return well
    }
    /// The keyboard goes to a field that has just come up. Not in the picture tests, where someone may be typing elsewhere.
    static var types = true
    private func type(in f: NSTextField) {
        guard let window, Self.types else { return }
        DispatchQueue.main.async { if f.window != nil { window.invited = true; window.makeKey(); window.makeFirstResponder(f) } }
    }

    // MARK: The postcard

    /// Last month, once, or this one so far from the town's menu.
    private func cardPage(_ c: Postcard) -> [NSView] {
        // Asked for, it is there to be saved. Come by itself, Return puts it away and the day can start.
        let save = BubbleButton("Save Picture…", filled: tab == .town) { [weak self] in c.save(over: self?.window) { ok in self?.app.sounds.play(ok ? .land : .reject) } }
        let done = BubbleButton("Done", filled: tab != .town) { [weak self] in self?.putCardAway() }
        let buttons = NSStackView(views: tab == .town ? [save, done] : [done, save])
        buttons.orientation = .vertical
        buttons.spacing = 10
        return [PostcardView(c, width: 344), buttons]
    }
    private func putCardAway() {
        app.sounds.play(.tap)
        card = nil
        build(from: tab == .town ? -1 : 1)
    }
    /// What is going up while you work rises with the time.
    private func moveOn() { if app.model.total > 0 { town?.progress(app.model.risen) } }

    // MARK: Pip

    private func pipPage() -> [NSView] {
        let page = WardrobePage(app) { [weak self] in self?.app.sounds.play(.tap); self?.unwrap() }
        pip = page.pip
        return [page, BubbleButton("Done") { [weak self] in self?.open(.today) }]
    }
    private func presentPage() -> [NSView] {
        [Unwrapping(app) { [weak self] in self?.unwrapping = false; self?.tab = .today; self?.build(from: 1) }]
    }

    /// Shown once, right after the session that brought it.
    private func giftPage(_ new: [Gift]) -> [NSView] {
        // Something from the season may be under what he chose himself, and here it is seen.
        let on = game.wearing, hidden = new.first { !on.contains($0.id) }
        let p = PipView(.cheer, hidden.map(game.trying) ?? on, side: 238, tall: true) { [app] in app.sounds.play(.pip) }
        pip = p
        gotSeen = new
        let words = Self.arrival(new), size = [26, 24, 22, 20, 18].first { NSAttributedString(string: words, attributes: [.font: roundedFont($0, .bold)]).size().width <= Self.width } ?? 17
        let t = text(words, size, .bold); t.identifier = .init("title")
        return [p, t, text(game.why(new), 13, .medium, .secondaryLabelColor),
                BubbleButton("Love it") { [weak self] in self?.game.got = []; self?.app.sounds.play(.day); self?.tab = .today; self?.build(from: 1) }]
    }

    // MARK: Where you want to work

    private(set) var seeking = false
    private weak var guesses: NSStackView?, firmField: NSTextField?
    /// All of your companies. The ones in the city the town is in have an office there.
    func seek() { seeking = true; shelving = false; reading = .no; unwrapping = false; build(from: 1) }
    private func firmsPage() -> [NSView] {
        let all = game.firms, well = WellField(HeadlineRow.width, high: 34, font: .systemFont(ofSize: 14)), f = well.field
        f.placeholderString = all.isEmpty ? "Add a company, like Evercore or OpenAI" : "Add another"
        f.delegate = self; f.identifier = .init("firm"); f.setAccessibilityLabel("Add a company")
        firmField = f
        let row = NSStackView(); row.spacing = 6
        row.heightAnchor.constraint(equalToConstant: 24).isActive = true
        guesses = row
        guess("")
        let add = NSStackView(views: [well, row]); add.orientation = .vertical; add.spacing = 6
        var parts: [NSView] = [title("Your companies"), all.isEmpty ? text("Each one gets an office in its city.", 13, .medium, .secondaryLabelColor) : nil, add].compactMap { $0 }
        if !all.isEmpty {
            let rows = all.sorted { ($0.stage.rawValue, $1.name) > ($1.stage.rawValue, $0.name) }.map { f in
                FirmRow(f, about: app.about(f, step: false)) { [weak self] in self?.firmMenu(f).popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil) }
            }
            let list = NSStackView(views: rows); list.orientation = .vertical; list.spacing = 8
            let most: CGFloat = 6 * 64 - 8
            if list.fittingSize.height <= most { parts.append(list) } else {
                let s = NSScrollView(), floor = Upright(frame: NSRect(origin: .zero, size: list.fittingSize))
                list.translatesAutoresizingMaskIntoConstraints = true; list.frame = floor.bounds; floor.addSubview(list)
                s.drawsBackground = false; s.hasVerticalScroller = true; s.autohidesScrollers = true; s.scrollerStyle = .overlay; s.documentView = floor
                s.widthAnchor.constraint(equalToConstant: HeadlineRow.width).isActive = true; s.heightAnchor.constraint(equalToConstant: most + 28).isActive = true
                parts.append(s)
            }
        }
        type(in: f)
        return parts + [BubbleButton("Done") { [weak self] in guard let self else { return }; app.sounds.play(.tap); seeking = false; build(from: -1) }]
    }
    private final class Upright: NSView { override var isFlipped: Bool { true } }
    /// Names that fit, to be picked with a click.
    private func guess(_ typed: String) {
        guard let guesses else { return }
        guesses.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let have = Set(game.firms.map(\.name))
        for k in Firm.matching(typed, limit: 6).filter({ !have.contains($0.name) }).prefix(3) { guesses.addArrangedSubview(BubbleButton(k.name, filled: false) { [weak self] in self?.add(firm: k.name) }) }
    }
    func add(firm typed: String) {
        firmField?.stringValue = ""
        app.sounds.play(game.addFirm(typed) == nil ? .reject : .land)
        build()
    }
    func firmMenu(_ f: Firm) -> NSMenu {
        let m = NSMenu()
        func change(_ how: @escaping (inout Firm) -> Void) -> () -> Void { { [weak self] in guard let self else { return }; let up = game.firms.first { $0.name == f.name }; game.change(f, how); app.sounds.play((game.firms.first { $0.name == f.name }?.stage.rawValue ?? 0) > (up?.stage.rawValue ?? 0) ? .day : .tap); build() } }
        for s in Firm.Stage.allCases { m.addItem(ActionItem(Firm.title(s, at: f.name), on: s == f.stage, change { $0.stage = s })) }
        m.addItem(.separator())
        let city = NSMenuItem(title: "City", action: nil, keyEquivalent: ""), sub = NSMenu(), own = Firm.named(f.name)?.cities ?? []
        for c in own + [""] + Firm.cities.filter({ !own.contains($0) }) {
            if c.isEmpty { if !own.isEmpty { sub.addItem(.separator()) } } else { sub.addItem(ActionItem(c, on: c == f.city, change { $0.city = c })) }
        }
        city.submenu = sub; m.addItem(city)
        m.addItem(ActionItem("Add a Date…") { [weak self] in
            guard let self else { return }
            app.sounds.play(.tap)
            seeking = false; tab = .today; dating = true
            dateless = f.name + (f.stage.rawValue < Firm.Stage.interview.rawValue ? " interview" : f.stage == .offer ? " answer" : " " + f.step.lowercased())
            build(from: -1)
        })
        m.addItem(.separator())
        m.addItem(ActionItem("Remove") { [weak self] in
            guard let self else { return }
            game.firms.removeAll { $0.name == f.name }; app.sounds.play(.tap); build()
        })
        return m
    }

    // MARK: The trip

    private func workBar(_ width: CGFloat) -> NSView {
        let p = game.progress
        return WorkBar(p, width: width) { [weak self] in
            guard let self else { return }
            if p.done { choose() } else if tab != .town { open(.town) } else { app.sounds.play(.tap) }
        }
    }
    /// Where you could go after this.
    private static func next(_ g: Game) -> String {
        let a = g.ahead.map(\.title)
        return a.count < 2 || g.progress.done ? "" : "Next up, \(a[0]) or \(a[1])"
    }
    private var raisedSeen: Work?
    /// Shown once, right after the session that finished it.
    private func raisedPage(_ w: Work) -> [NSView] {
        raisedSeen = w
        let p = game.progress, v = PictureView(TownArt.cut(w.art[0]), NSSize(width: 300, height: 200)), far = p.next.map { "Next, the \($0.name.lowercased()). \($0.takes) \($0.takes == 1 ? "session" : "sessions")." } ?? "That was the last of \(p.place.title)."
        v.setAccessibilityLabel(w.name)
        let done = BubbleButton(p.done ? "Where to next?" : "See it") { [weak self] in
            guard let self else { return }
            game.raised = nil
            if p.done { choose() } else { tab = .today; open(.town) }
        }
        return [v, title(w.name + (w.name.hasSuffix("s") ? " are up" : " is up")), text(far, 13, .medium, .secondaryLabelColor), done]
    }
    /// Which of the two places comes next.
    private(set) var choosing = false
    func choose() { guard game.progress.done else { return }; choosing = true; shelving = false; seeking = false; reading = .no; unwrapping = false; app.sounds.play(.tap); build(from: 1) }
    private func choicePage() -> [NSView] {
        let row = NSStackView(views: game.ahead.map { w in PlaceTile(w.landmark, w.title, says: w.title, on: false, NSSize(width: 180, height: 190)) { [weak self] in self?.app.travel(to: w) } })
        row.spacing = 12
        return [friend(.cheer, 92), title("Where to next?"), text("\(game.progress.place.title) stays just as you built it.", 13, .medium, .secondaryLabelColor), row,
                BubbleButton("Not yet", filled: false) { [weak self] in guard let self else { return }; choosing = false; app.sounds.play(.tap); build(from: -1) }]
    }
    /// The new island.
    func arrived() { choosing = false; game.raised = nil; tab = .town; build(from: 1) }

    /// A place from before, as you left it.
    private var visiting: Int?
    private func visit(_ stop: Int) { visiting = stop; app.sounds.play(.tap); build(from: -1) }
    private func visitPage(_ stop: Int) -> [NSView] {
        let mine = game.sessions(at: stop), sky = game.weather(at: stop)
        let v = TownScene(game.town(of: game.sessions[...], at: stop), best: game.best, size: NSSize(width: Self.width + 36, height: max(330, high - 140)), weather: sky, sign: 58, pip: nil, rising: nil)
        v.words = { s in (s.label, "\(max(1, Int((s.seconds / 60).rounded()))) min, " + s.at.formatted(.dateTime.month().day())) }
        v.onTap = { [weak self] in self?.app.sounds.play($0) }
        let sign = NSStackView(views: [text(sky.world?.title ?? "", 20, .bold, v.ink), text("\(mine.count) built in " + Postcard.hours(mine.reduce(0) { $0 + $1.seconds }), 12, .semibold, v.ink.withAlphaComponent(0.8))])
        sign.orientation = .vertical; sign.alignment = .leading; sign.spacing = 0; sign.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(sign)
        NSLayoutConstraint.activate([sign.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 20), sign.topAnchor.constraint(equalTo: v.topAnchor, constant: 14)])
        return [v, BubbleButton("Back to " + (game.world?.title ?? "town")) { [weak self] in guard let self else { return }; visiting = nil; app.sounds.play(.tap); build(from: 1) }]
    }

    // MARK: The shelf

    private var shelving = false
    private var castSeen: Model?
    /// Shown once, right after the hour that brought it.
    private func castPage(_ m: Model) -> [NSView] {
        castSeen = m
        let v = ModelView(m, side: 210, says: m.title) { [app] in app.sounds.play(.tap) }
        v.widthAnchor.constraint(equalToConstant: 210).isActive = true; v.heightAnchor.constraint(equalToConstant: 210).isActive = true
        if window?.isVisible == true { v.arrive() }
        let t = title(m.title + "!")
        for size in stride(from: CGFloat(26), through: 18, by: -1) where t.intrinsicContentSize.width > Self.width { t.font = roundedFont(size, .bold) }
        return [v, t, text((m.cast == .porcelain ? "Your first hour " : "\(m.cast.rawValue) hours ") + game.place(m.icon), 13, .medium, .secondaryLabelColor),
                BubbleButton("Put it on the shelf") { [weak self] in self?.game.cast = nil; self?.app.sounds.play(.day); self?.shelve() }]
    }
    /// All of them, and what got finished.
    func shelve() { shelving = true; reading = .no; unwrapping = false; build(from: 1) }
    private func shelfPage() -> [NSView] {
        let all = game.shelf, columns = all.count <= 3 ? 3 : all.count <= 12 ? 4 : all.count <= 20 ? 5 : 7, side: CGFloat = all.count <= 3 ? 112 : all.count <= 12 ? 78 : all.count <= 20 ? 62 : 46
        let line = text(" ", 13, .medium, .secondaryLabelColor)
        let boards = ModelShelf(all, width: Self.width, side: side, columns: columns, words: { [game] in "\($0.title), \(game.hours(at: $0.icon)) \(game.place($0.icon))" }) { [weak self, weak line] m in
            guard let self else { return }
            app.sounds.play(.tap)
            line?.stringValue = "\(m.title), \(game.hours(at: m.icon)) \(game.place(m.icon))"
        }
        var parts: [NSView] = [title("The shelf"), line, boards]
        let done = app.aims.records.filter(\.done)
        if !done.isEmpty {
            let rows = done.suffix(all.count <= 8 ? 5 : 3).reversed().map { r -> NSView in
                let i = NSImageView(image: Icon.menu("flag")), what = text(r.text, 13, .medium), when = text(r.at.formatted(.dateTime.month().day()), 12, .regular, .secondaryLabelColor)
                i.widthAnchor.constraint(equalToConstant: 20).isActive = true
                what.lineBreakMode = .byTruncatingTail; what.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
                let row = NSStackView(views: [i, what, NSView(), when]); row.widthAnchor.constraint(equalToConstant: Self.width - 24).isActive = true
                return row
            }
            let list = NSStackView(views: [text(done.count == 1 ? "One thing finished" : "\(done.count) things finished", 15, .semibold)] + rows)
            list.orientation = .vertical; list.alignment = .leading; list.spacing = 7
            parts.append(list)
        }
        return parts + [BubbleButton("Done") { [weak self] in guard let self else { return }; app.sounds.play(.tap); shelving = false; build(from: -1) }]
    }
    /// Under the town, once there is something on it.
    private func shelfRow() -> NSView {
        let all = Array(game.shelf.suffix(7)), side: CGFloat = 38
        let boards = ModelShelf(all, width: Self.width - 24, side: side, columns: max(7, all.count), words: { $0.title }) { [weak self] _ in self?.app.sounds.play(.tap); self?.shelve() }
        boards.setAccessibilityLabel("The shelf")
        return boards
    }

    /// A row of icons with names underneath. The one in use is underlined.
    private func labels() -> NSView {
        var tabs: [NSView] = game.labels.map { l in
            if l == renaming { return nameField(l.name, "Name it", "rename") }
            let t = LabelTab(l.name, icon: l.icon, on: !game.onBreak && l == game.label) { [weak self] in self?.choose(l) }
            t.menu = NSMenu()
            t.menu!.addItem(ActionItem("Rename…") { [weak self] in self?.app.sounds.play(.tap); self?.edit(.renaming(l)) })
            t.menu!.addItem(ActionItem("Building…") { [weak self, weak t] in
                guard let t else { return }
                self?.app.sounds.play(.tap)
                BuildingGrid.show(from: t, l.icon) { i in self?.game.setIcon(l, i); self?.app.sounds.play(.tap); self?.changed() }
            })
            if game.labels.count > 1 {
                t.menu!.addItem(.separator())
                t.menu!.addItem(ActionItem("Remove “\(l.name)”") { [weak self] in
                    guard let self, let i = game.labels.firstIndex(of: l) else { return }
                    app.sounds.play(.tap)
                    game.removeLabel(l)
                    undo = { [weak self] in self?.game.putBack(l, at: i) }
                    changed()
                })
            }
            return t
        }
        tabs.append(LabelTab("Break", icon: "cup", on: game.onBreak) { [weak self] in
            guard let self else { return }
            if app.planning { app.planBreak(!game.onBreak) } else { game.onBreak.toggle() }
            app.sounds.play(.tap); changed()
        })
        if adding {
            let pick = BuildingPicker(newIcon ?? game.building(for: ""), side: 20) { [weak self] i in self?.newIcon = i; self?.app.sounds.play(.tap) }
            newPick = pick
            // The two belong together, also when the row is full.
            let f = nameField("", "Name it", "label"), both = NSView(frame: NSRect(x: 0, y: 0, width: pick.frame.width + 6 + f.frame.width, height: 30))
            pick.setFrameOrigin(NSPoint(x: 0, y: 1)); f.setFrameOrigin(NSPoint(x: pick.frame.width + 6, y: 3))
            both.addSubview(pick); both.addSubview(f)
            tabs.append(both)
        } else if game.labels.count < Game.mostLabels {
            var tell: () -> Void = {}
            let add = LabelTab("Add", icon: nil, on: false) { tell() }
            tell = { [weak self, weak add] in
                guard let self, let add else { return }
                app.sounds.play(.tap)
                KindShelf.show(from: add, chosen: game.labels, pick: { [weak self] l in self?.add(l) }, other: { [weak self] in self?.app.sounds.play(.tap); self?.edit(.adding) })
            }
            tabs.append(add)
        }
        return FlowView(tabs, width: Self.width, line: LabelTab.height, gap: 3)
    }

    /// One of the ready ones. It is on at once, and one you have already is only put on.
    func add(_ l: Label) { game.addLabel(l.name, icon: l.icon); choose(game.label) }

    /// One small field at a time. The menus open them, and the tests.
    enum Edit { case adding, renaming(Label), naming }
    func edit(_ e: Edit) {
        adding = false; renaming = nil; naming = false; dating = false
        switch e { case .adding: adding = true; case .renaming(let l): renaming = l; case .naming: naming = true }
        build()
    }
    private func nameField(_ s: String, _ hint: String, _ id: String) -> WellField {
        let well = WellField(96, font: .systemFont(ofSize: 12)), f = well.field
        f.stringValue = s
        f.placeholderString = hint
        f.delegate = self
        f.identifier = .init(id)
        f.setAccessibilityLabel(id == "rename" ? "New name for \(s)" : "New label")
        type(in: f)
        return well
    }

    private func week() -> NSView {
        let letters = DateFormatter()
        letters.dateFormat = "EEEEE"
        let shown = game.week(back: weekBack)
        var days: [NSView] = shown.enumerated().map { i, d in
            let v = DayDot(letters.string(from: d.date), d.mark, today: i == 6 && weekBack == 0) { [weak self] v in self?.tell(d.date, from: v) }
            v.setAccessibilityLabel(d.date.formatted(.dateTime.weekday(.wide)) + (d.mark == .met ? ", all sessions done" : d.mark == .some ? ", some sessions" : ", no sessions"))
            return v
        }
        // Further back, as far as there is something to see.
        if let first = game.sessions.first?.at, let start = shown.first?.date, first < start { days.insert(arrow("chevron.left", "Week before") { [weak self] in self?.turn(1) }, at: 0) }
        if weekBack > 0 { days.append(arrow("chevron.right", "Week after") { [weak self] in self?.turn(-1) }) }
        let dots = NSStackView(views: days)
        dots.spacing = 6
        let streak = game.streak
        let words = streak == 1 ? "1 day streak" : streak > 1 ? "\(streak) day streak" : "This week"
        let range = shown.first.map { $0.date.formatted(.dateTime.month().day()) + " to " + shown.last!.date.formatted(.dateTime.month().day()) } ?? ""
        let row = NSStackView(views: [text(weekBack == 0 ? words : range, 15, .semibold), NSView(), dots])
        row.widthAnchor.constraint(equalToConstant: Self.width - 24).isActive = true
        return row
    }

    private func arrow(_ name: String, _ what: String, _ run: @escaping () -> Void) -> NSView {
        PressButton(image: symbol(name, 10, .semibold, .tertiaryLabelColor)!, says: what, press: run)
    }

    private func text(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor = .labelColor) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        l.font = roundedFont(size, weight)
        l.textColor = color
        if size > 20 { l.heightAnchor.constraint(equalToConstant: size * 1.4).isActive = true }
        return l
    }

    // MARK: Looking back

    /// One line said instead of the usual one, until the window has been closed or a new time started.
    var note: String? { didSet { noteSeen = false; recordDay = nil } }
    private var noteSeen = false
    /// The day a record was made, while it is the note. The next day it is old news.
    private var recordDay: String?
    func say(record: String?) { note = record; recordDay = record == nil ? nil : game.day(game.now()) }
    /// What Pip got that was on the page already. The rest waits until you open it.
    private var gotSeen: [Gift] = []
    private var undo: (() -> Void)?
    /// Brings back what was removed last.
    func putBack() {
        guard let undo else { return }
        self.undo = nil
        undo()
        app.sounds.play(.land)
        changed()
    }

    /// Pip asks one thing at a time, on a day with something done. A new present goes first, but one you leave for later doesn't hold him back.
    private var mayAsk: Bool { !game.today.isEmpty && (game.waiting == 0 || !game.presentToday) }
    /// Asked once, when there is something to protect: after the second session.
    private var offersFocus: Bool { state == "none" && mayAsk && game.sessions.count > 1 && !app.focus.on && !app.defaults.bool(forKey: "askedFocus") && !dating }
    private func keep(_ yes: Bool) {
        app.sounds.play(.tap)
        app.defaults.set(true, forKey: "askedFocus")
        if yes { note = "Your Mac may ask to let Pip see which site is open."; app.setFocus(true) }
        build()
    }
    private var weekBack = 0
    private func turn(_ n: Int) { weekBack = max(0, weekBack + n); app.sounds.play(.tap); build() }

    /// Everything that happened on a day: what was built, then what was set out to do.
    func story(of date: Date) -> [(icon: String, what: String, more: String)] {
        let d = game.day(date), time = Date.FormatStyle(date: .omitted, time: .shortened)
        let built = game.sessions.filter { game.day(of: $0) == d }.map { ($0.icon, $0.label, "\(max(1, Int(($0.seconds / 60).rounded()))) min, \($0.at.formatted(time))") }
        let goals = app.aims.records.filter { game.day($0.at) == d }.map { r in
            (r.done ? "flag" : "", r.text, "\(max(1, Int((r.spent / 60).rounded()))) min, " + (!r.done ? "not finished" : r.guess > 0 ? "guessed \(max(1, Int((r.guess / 60).rounded())))" : "no guess"))
        }
        return (built + goals).map { (icon: $0.0, what: $0.1, more: $0.2) }
    }
    private var telling: NSPopover?
    private func tell(_ date: Date, from v: NSView) {
        app.sounds.play(.tap)
        let story = story(of: date)
        let rows: [NSView] = story.isEmpty ? [text("Nothing on this day", 13, .regular, .secondaryLabelColor)] : story.map { s in
            let i = NSImageView(image: s.icon.isEmpty ? symbol("circle.dashed", 12, .regular, .tertiaryLabelColor)! : Icon.menu(s.icon))
            i.widthAnchor.constraint(equalToConstant: 20).isActive = true
            let what = text(s.what, 13, .medium), more = text(s.more, 12, .regular, .secondaryLabelColor)
            what.lineBreakMode = .byTruncatingTail
            what.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            let row = NSStackView(views: [i, what, NSView(), more])
            row.widthAnchor.constraint(equalToConstant: 280).isActive = true
            return row
        }
        let list = NSStackView(views: [text(date.formatted(.dateTime.weekday(.wide).month().day()), 15, .semibold)] + rows)
        list.orientation = .vertical
        list.alignment = .leading
        list.spacing = 8
        list.edgeInsets = NSEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
        let c = NSViewController(), p = NSPopover()
        c.view = list
        p.contentViewController = c
        p.behavior = .transient
        p.animates = false
        p.show(relativeTo: v.bounds, of: v, preferredEdge: .maxY)
        telling = p
    }

    // MARK: Choosing

    private func changed() { build(); app.view.refresh() }
    /// Not a break.
    private func work() { if app.planning { app.planBreak(false) } else { game.onBreak = false } }

    func choose(_ l: Label) {
        work()
        game.label = l
        app.sounds.play(.tap)
        app.view.refresh()
        refresh()
    }
    private func settings() {
        guard let window else { return }
        app.openSettings(over: window)
    }
    /// Esc leaves the small field, not the window.
    func control(_ control: NSControl, textView: NSTextView, doCommandBy command: Selector) -> Bool {
        guard command == #selector(NSResponder.cancelOperation(_:)) else { return false }
        if choosing { choosing = false; app.sounds.play(.tap); build(from: -1); return true }
        if seeking { seeking = false; app.sounds.play(.tap); build(from: -1); return true }
        if reading == .small { turnTo(.no); return true }
        if reading == .coming { dateless = ""; turnTo(.no); return true }
        dating = false; adding = false; naming = false; renaming = nil; newIcon = nil
        app.sounds.play(.tap)
        changed()
        return true
    }
    /// The building goes along with the name, until one is picked.
    func controlTextDidChange(_ note: Notification) {
        if let f = note.object as? NSTextField, f.identifier?.rawValue == "firm" { guess(f.stringValue); return }
        guard let f = note.object as? NSTextField, f.identifier?.rawValue == "label", newIcon == nil else { return }
        newPick?.show(game.building(for: f.stringValue))
    }
    func controlTextDidEndEditing(_ note: Notification) {
        guard let f = note.object as? NSTextField else { return }
        if f.identifier?.rawValue == "step" {
            if (note.userInfo?["NSTextMovement"] as? Int) == NSTextMovement.return.rawValue { DispatchQueue.main.async { [weak self] in self?.goSmall(5) } }
            return
        }
        if f.identifier?.rawValue == "firm" {
            // Only Return adds it. Clicking a name next to it must not add half a word.
            guard (note.userInfo?["NSTextMovement"] as? Int) == NSTextMovement.return.rawValue, !f.stringValue.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            let typed = f.stringValue
            DispatchQueue.main.async { [weak self] in self?.add(firm: typed) }
            return
        }
        if f.identifier?.rawValue == "deadline" {
            guard dating || reading == .coming, !(reading == .coming && f.stringValue.isEmpty) else { return }
            let typed = f.stringValue.trimmingCharacters(in: .whitespaces), all = app.deadlines
            // The date alone is enough once the name is known.
            if let d = (dateless.isEmpty ? nil : all.read(dateless + " " + typed, label: game.label.name)) ?? all.read(typed, label: game.label.name) { all.add(d); app.sounds.play(.land) }
            else if !typed.isEmpty {
                app.sounds.play(.reject)
                if dateless.isEmpty { dateless = typed }
                f.placeholderString = dateHint
                f.stringValue = ""
                return
            }
            dating = false
            DispatchQueue.main.async { [weak self] in self?.changed() }
            return
        }
        if f.identifier?.rawValue == "town" {
            guard naming else { return }
            naming = false
            game.townNamed = f.stringValue
            app.sounds.play(game.townNamed == nil ? .tap : .land)
            DispatchQueue.main.async { [weak self] in self?.changed() }
            return
        }
        if let l = renaming, f.identifier?.rawValue == "rename" {
            renaming = nil
            if let new = game.rename(l, f.stringValue) {
                for d in app.deadlines.coming where d.label == l.name { app.deadlines.remove(d); app.deadlines.add(.init(title: d.title, day: d.day, label: new.name)) }
                app.sounds.play(.land)
            } else if Game.tidy(f.stringValue, 18) != l.name { app.sounds.play(.reject) }
            DispatchQueue.main.async { [weak self] in self?.changed() }
            return
        }
        guard adding else { return }
        adding = false
        let name = f.stringValue
        if !name.isEmpty { work(); game.addLabel(name, icon: newIcon); app.sounds.play(.tap) }
        newIcon = nil
        DispatchQueue.main.async { [weak self] in self?.changed() }
    }
}

/// Pip's corner of the page. The hanger shows when you come near.
private final class Wardrobe: NSView, Drifts {
    func drift(_ p: CGPoint) { layer?.shift(p.x * 5, p.y * 3) }
    private let hanger: NSView
    init(_ hanger: NSView) {
        self.hanger = hanger
        super.init(frame: .zero)
        hanger.alphaValue = 0
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }
    required init?(coder: NSCoder) { fatalError() }
    private func show(_ a: CGFloat) { NSAnimationContext.runAnimationGroup { $0.duration = 0.16; hanger.animator().alphaValue = a } }
    override func mouseEntered(with event: NSEvent) { show(1) }
    override func mouseExited(with event: NSEvent) { show(0) }
}
