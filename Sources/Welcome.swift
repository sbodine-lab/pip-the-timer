import AppKit

/// The first thing you see. A few short pages, and something to do on each: by the end Pip is yours and your town has a home.
/// Return or the right arrow moves on, and closing it early just means it is there next time.
final class Welcome: NSObject, NSTextFieldDelegate {
    enum Page: CaseIterable { case hello, voice, place, pip, build, life, work, exams, firms, news, away, day }
    /// Someone who has a town keeps the kinds of work they already made, unless they came to go through it all again.
    private var pages: [Page] { justVoice ? [.voice] : (app.welcomed && !again ? [.hello, .voice, .place, .pip, .build, .day] : Page.allCases).filter { ($0 != .place || app.game.sessions.isEmpty && app.game.stops.count == 1) && ($0 != .firms || seeks) && ($0 != .exams || app.life.contains(.college)) } }
    /// Someone who is looking for a job says where.
    private var seeks: Bool { chosen.contains { Kind.isSearch($0.name) } || !app.game.firms.isEmpty }
    private var again = false
    /// Only how Pip talks, from Settings.
    private(set) var justVoice = false
    func chooseVoice() { justVoice = true; let w = window ?? build(); go(to: .voice); w.present(takeFocus: true) }
    var chosen: [Label] = []
    /// Sites to keep shut from now on. Nothing happens to them before the end.
    private(set) var away: [String] = []
    /// There is a town already.
    private var known: Bool { app.game.best > 0 }
    /// The practice timer has run, and the first home is up.
    private(set) var built = false

    private unowned let app: AppDelegate
    private(set) var window: QuietWindow?
    private(set) var page = Page.hello
    private(set) var demo: Demo?
    private let stage = NSView()
    private var bar: NSView?

    static let size = NSSize(width: 600, height: 580)
    /// Everything on the page, from the top down.
    private var shown: [NSView] = []

    init(app: AppDelegate) { self.app = app }

    func show(takeFocus: Bool, again: Bool = false) {
        let fresh = window == nil || again || justVoice
        justVoice = false
        let w = window ?? build()
        let opens = !w.isVisible
        // What you had before is picked already.
        if fresh { self.again = again; away = []; KindShelf.last = app.life.contains(.college) && !app.life.contains(.work) ? 1 : 0; dateless = "" }
        if fresh, !app.welcomed || again, app.defaults.object(forKey: "game.labels") != nil { chosen = app.game.labels }
        if fresh { demo?.stop(); demo = nil; built = false; asks = !app.welcomed || again; go(to: .hello) } else if opens, page == .build, !built { go(to: .build) }
        w.present(takeFocus: takeFocus)
        if opens { enter() }
        if takeFocus { focus() }
    }

    /// The first moment: Pip drops in, and everything else comes up to meet it.
    private func enter() {
        guard Feel.on else { return }
        let views = shown
        guard page == .hello, let pip = views.first as? PipView else { return Feel.enter(views + [bar].compactMap { $0 }) }
        pip.fall(from: 330)
        pip.rock(0.22, after: 0.9)
        app.sounds.play(.land, after: PipView.landing)
        Feel.enter(Array(views.dropFirst()) + [bar].compactMap { $0 }, after: PipView.landing + 0.12, step: 0.09, rise: 22)
    }

    private func build() -> QuietWindow {
        let w = QuietWindow()
        window = w
        let root = NSView(frame: NSRect(origin: .zero, size: Self.size))
        stage.frame = NSRect(x: 0, y: 56, width: Self.size.width, height: Self.size.height - 56)
        stage.wantsLayer = true
        root.addSubview(stage)
        w.contentView = root
        w.setContentSize(Self.size)
        w.onArrow = { [weak self] step in
            guard let self else { return }
            if step == 1 { next() } else if step == -1 { back() }
        }
        return w
    }

    // MARK: Moving around

    func next() {
        guard let i = pages.firstIndex(of: page), i + 1 < pages.count else { return }
        let p = pages[i + 1]
        app.sounds.play(.tap)
        go(to: p, from: .fromRight)
    }
    func back() {
        guard let i = pages.firstIndex(of: page), i > 0 else { return }
        let p = pages[i - 1]
        app.sounds.play(.tap)
        go(to: p, from: .fromLeft)
    }

    /// What a page is made of. The words stand at the same height on every page like it, and so does the button that moves on, so only what is between them changes.
    private struct Sheet { var top: CGFloat = 40, head: [NSView], body: [NSView] = [], gap: CGFloat = 16, action: NSView? = nil }

    func go(to page: Page, from side: CATransitionSubtype? = nil) {
        guard let window else { return }
        // Whatever is half typed belongs to the page it was typed on.
        window.makeFirstResponder(nil)
        keepName()
        self.page = page
        if page != .build { demo?.stop() }
        let sheet = content(page), room = NSLayoutGuide()
        stage.subviews.forEach { $0.removeFromSuperview() }
        stage.layoutGuides.forEach(stage.removeLayoutGuide)
        func column(_ views: [NSView], _ gap: CGFloat) -> NSStackView {
            let v = NSStackView(views: views)
            v.orientation = .vertical
            v.spacing = gap
            v.translatesAutoresizingMaskIntoConstraints = false
            stage.addSubview(v)
            v.centerXAnchor.constraint(equalTo: stage.centerXAnchor).isActive = true
            return v
        }
        let head = column(sheet.head, 4)
        for v in sheet.head where v is PipView { head.setCustomSpacing(14, after: v) }
        head.topAnchor.constraint(equalTo: stage.topAnchor, constant: sheet.top).isActive = true
        stage.addLayoutGuide(room)
        // A button is 44 high, with 22 under it. A page without one keeps that room as well.
        NSLayoutConstraint.activate([room.topAnchor.constraint(equalTo: head.bottomAnchor), room.bottomAnchor.constraint(equalTo: stage.bottomAnchor, constant: -66)])
        if !sheet.body.isEmpty { column(sheet.body, sheet.gap).centerYAnchor.constraint(equalTo: room.centerYAnchor).isActive = true }
        if let b = sheet.action { column([b], 0).centerYAnchor.constraint(equalTo: stage.bottomAnchor, constant: -44).isActive = true }
        shown = sheet.head + sheet.body + [sheet.action].compactMap { $0 }
        if let side, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            let t = CATransition()
            t.type = .push; t.subtype = side; t.duration = 0.34
            t.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.2, 1)
            stage.layer?.add(t, forKey: "page")
        }
        bar?.removeFromSuperview()
        bar = bottomBar()
        window.contentView!.addSubview(bar!)
        window.makeFirstResponder(nil)
        focus()
    }

    // MARK: Your name

    /// Only someone new is asked, or whoever takes the tour on purpose.
    private var asks = false
    private weak var name: NSTextField?
    private func nameField() -> NSView {
        let well = WellField(200, high: 36, font: roundedFont(17, .semibold)), f = well.field
        f.stringValue = app.game.you ?? Game.firstName()
        f.alignment = .center
        f.placeholderString = "Your name (optional)"
        f.delegate = self
        f.setAccessibilityLabel("What Pip calls you")
        name = f
        return well
    }
    /// Whatever stands in the field when you go on.
    private func keepName() { if let name { app.game.you = name.stringValue; self.name = nil } }

    private func focus() {
        if page == .build, !built, demo?.model.phase == .input, let field = demo?.view.field { window?.makeFirstResponder(field) }
    }

    /// Back, where you are, and a way to skip ahead.
    private func bottomBar() -> NSView {
        let v = NSView(frame: NSRect(x: 0, y: 16, width: Self.size.width, height: 26))
        let dots = NSStackView(views: pages.map { p in
            let d = NSImageView(image: symbol("circle.fill", 6, .regular, p == page ? accent : .secondaryLabelColor)!)
            d.setAccessibilityElement(false)
            return d
        })
        dots.spacing = 7
        dots.setFrameSize(dots.fittingSize)
        dots.setFrameOrigin(NSPoint(x: (v.bounds.width - dots.frame.width) / 2, y: (26 - dots.frame.height) / 2))
        v.addSubview(dots)
        func link(_ title: String, _ right: Bool, _ press: @escaping () -> Void) {
            let b = BubbleButton(title, filled: false, press: press)
            b.setFrameSize(b.fittingSize)
            b.setFrameOrigin(NSPoint(x: right ? v.bounds.width - b.frame.width - 18 : 18, y: 1))
            b.translatesAutoresizingMaskIntoConstraints = true
            v.addSubview(b)
        }
        if justVoice { dots.isHidden = true; return v }
        if page != .hello { link("Back", false) { [weak self] in self?.back() } }
        if page != .day { link("Skip", true) { [weak self] in self?.app.sounds.play(.tap); self?.go(to: .day, from: .fromRight) } }
        return v
    }

    // MARK: Pages

    private func content(_ page: Page) -> Sheet {
        func forward(_ title: String) -> BubbleButton { BubbleButton(title) { [weak self] in self?.next() } }
        switch page {
        case .hello:
            let pip = friend(.hello, 210)
            if window?.isVisible == true { DispatchQueue.main.async { pip.hop() } }
            return Sheet(top: 44, head: [pip, heading(known && asks ? "Hi again!" : app.persona.script.hello, 34), note((known && asks ? "Everything you built is still here." : app.persona.script.intro))], body: asks ? [nameField()] : [], action: forward("Hi, Pip"))

        case .voice:
            app.personaAsked = true
            let picker = PersonaPicker(app); self.picker = picker
            return Sheet(top: 14, head: [heading("How should I talk?")], body: [picker], action: justVoice ? BubbleButton("That's my Pip") { [weak self] in self?.app.sounds.play(.tap); self?.window?.close(); self?.window = nil; self?.justVoice = false } : forward("That's my Pip"))

        case .pip:
            let dots = ToneDot.row(app, gap: 10) { [weak self] in
                guard let self else { return }
                go(to: .pip)
                pip?.hop()
            }
            return Sheet(top: 44, head: [friend(.happy, 210), heading("What color should I be?", 34)], body: [dots], action: forward("That's you"))

        case .build:
            return built ? home(forward("Next")) : typing()

        case .place:
            let tiles = World.spots.sorted { a, b in a == .campus && b != .campus }.map { w in
                PlaceTile(w, on: w == app.game.world) { [weak self] in
                    guard let self else { return }
                    app.game.begin(in: w); app.decorate(); app.sounds.play(.tap); go(to: .place)
                }
            }
            let grid = NSStackView(views: [tiles[0..<3], tiles[3...]].map { let r = NSStackView(views: Array($0)); r.spacing = 10; return r })
            grid.orientation = .vertical; grid.spacing = 10
            return Sheet(top: 32, head: [heading("Where should we start?"), note("Build it up and we move on to the next place.")], body: [grid], action: forward("Next"))

        case .life:
            let tiles = Life.allCases.map { l in PlaceTile(l.art, l.title, says: l.title, on: app.life.contains(l)) { [weak self] in self?.live(l) } }
            let row = NSStackView(views: tiles); row.spacing = 12
            return Sheet(top: 32, head: [heading("What do you do?"), note("Pick all that fit.")], body: [row], gap: 24, action: forward(app.life.isEmpty ? "Not now" : "Next"))

        case .exams:
            let all = app.deadlines, coming = Array(all.coming.prefix(8))
            let chips = coming.map { d in SiteToggle(all.line(d), on: true, says: "Remove " + d.title) { [weak self] in self?.app.sounds.play(.tap); all.remove(d); self?.go(to: .exams) } }
            let well = WellField(280, high: 34, font: .systemFont(ofSize: 15)), own = well.field
            own.placeholderString = dateless.isEmpty ? "Bio midterm Oct 14" : "When is \(dateless.count > 18 ? dateless.prefix(17) + "…" : dateless[...])?"
            own.alignment = .center; own.delegate = self
            own.setAccessibilityLabel("An exam and its date")
            let some: [NSView] = chips.isEmpty ? [] : [FlowView(chips, width: 480, line: 36, gap: 9)]
            return Sheet(top: 26, head: [friend(.work, 96), heading("Any exams coming up?")], body: [well] + some, gap: 18, action: forward(chips.isEmpty ? "Not now" : "Next"))

        case .firms:
            let mine = app.game.firms, here = app.game.world?.city
            let usual = ["Goldman Sachs", "Evercore", "Lazard", "Houlihan Lokey", "McKinsey", "Bain", "Deloitte", "OpenAI", "Nvidia", "Google", "Stripe"], local = Firm.known.filter { k in here.map(k.cities.contains) ?? false && !usual.contains(k.name) }.prefix(4).map(\.name)
            let names = mine.map(\.name) + (usual + local).filter { n in !mine.contains { $0.name == n } }
            let chips = names.prefix(24).map { n in
                SiteToggle(n, on: mine.contains { $0.name == n }) { [weak self] in
                    guard let self else { return }
                    if mine.contains(where: { $0.name == n }) { app.game.firms.removeAll { $0.name == n } } else { app.game.addFirm(n) }
                    app.sounds.play(.tap); go(to: .firms)
                }
            }
            let well = WellField(230, high: 28, font: .systemFont(ofSize: 14)), own = well.field
            own.placeholderString = "Another company"
            own.delegate = self
            own.setAccessibilityLabel("Another company")
            return Sheet(top: 32, head: [heading("Where are you applying?"), note("This list stays on your Mac.")], body: [FlowView(chips, width: 480, line: 36, gap: 9), well], action: forward(mine.isEmpty ? "Not now" : "Next"))

        case .news:
            let on = app.paper.topics
            let tiles = Topic.allCases.enumerated().map { i, t in TopicTile(t, on: on.contains(t), width: 2...4 ~= i ? 118 : 183) { [weak self] in self?.app.paper.toggle(t); self?.app.sounds.play(.tap); self?.go(to: .news) } }
            let grid = NSStackView(views: [tiles[0..<2], tiles[2..<5], tiles[5..<7]].map { let r = NSStackView(views: Array($0)); r.spacing = 12; return r })
            grid.orientation = .vertical; grid.spacing = 12
            let scenes = NSStackView(views: [Scene.chip, .latenight, .capitol].map { s in SceneView(s, side: 96) { [weak self] in self?.app.sounds.play(.tap) } })
            scenes.spacing = 6
            return Sheet(top: 32, head: [heading("Want news on your breaks?")], body: [scenes, grid, note("Pip gets it from the news sites, and tells them nothing about you.", small: true)], gap: 18, action: forward(on.isEmpty ? "Not now" : "Next"))

        case .work:
            let shelf = KindShelf(chosen: { [weak self] in self?.chosen ?? [] }, pick: { [weak self] in self?.pick($0) }, build: { [weak self] t, l in
                self?.app.sounds.play(.tap)
                BuildingGrid.show(from: t, l.icon) { i in self?.change(l, to: i) }
            })
            let start = Date(timeIntervalSince1970: 0)
            let street = StreetView(chosen.enumerated().map { i, l in Session(at: start.addingTimeInterval(Double(i)), seconds: 1500, label: l.name, icon: l.icon) }, plots: max(0, 4 - chosen.count), prize: nil, width: 520, oneRow: true, picked: true)
            street.onRemove = { [weak self] s in self?.drop(s.label) }
            self.street = street
            let well = WellField(190, high: 28, font: .systemFont(ofSize: 14)), own = well.field
            own.placeholderString = "Something else"
            own.delegate = self
            own.setAccessibilityLabel("Something else you work on")
            let pick = BuildingPicker(fitting(""), side: 22) { [weak self] icon in self?.ownIcon = icon; self?.app.sounds.play(.tap) }
            ownIcon = nil; ownPick = pick
            let line = NSStackView(views: [pick, well]); line.spacing = 8
            return Sheet(top: 32, head: [heading("What do you work on?")], body: [shelf, street, line], gap: 13, action: forward("Next"))

        case .away:
            let held = app.blocker.lock(), shut = (held?.shut == true ? held!.names : []) + app.sites.mine.map { Focus.site($0).name }
            let names = shut.count > 5 ? shut.prefix(4) + ["\(shut.count - 4) more"] : shut[...]
            let offer = (app.sites.often + away.filter { !app.sites.often.contains($0) })
            let chips = offer.map { host in
                SiteToggle(Focus.site(host).name, on: away.contains(host)) { [weak self] in
                    guard let self else { return }
                    if let i = away.firstIndex(of: host) { away.remove(at: i) } else { away.append(host) }
                    app.sounds.play(.tap); go(to: .away)
                }
            }
            let flow = FlowView(chips, width: 470, line: 36, gap: 9)
            let well = WellField(230, high: 28, font: .systemFont(ofSize: 14)), own = well.field
            own.placeholderString = "Another site"
            own.delegate = self
            own.setAccessibilityLabel("Another site to block")
            let foot: [NSView] = shut.isEmpty ? [] : [note("Blocked already: " + Game.list(Array(names)), small: true)]
            (foot.first as? NSTextField)?.preferredMaxLayoutWidth = 460
            let words = [heading("Which sites should I block?")]
            return Sheet(top: offer.count > 12 ? 40 : 26, head: offer.count > 12 ? words : [friend(away.isEmpty ? .happy : .work, 96)] + words, body: [flow, well] + foot, gap: 16, action: forward(away.isEmpty ? "Not now" : "Block them"))

        case .day:
            let bubbles = NSStackView(views: presetMinutes.prefix(3).map { m in
                BubbleButton("\(m)", big: true) { [weak self] in self?.finish(Double(m) * 60) }
            })
            bubbles.spacing = 16
            return Sheet(top: 32, head: [friend(.happy, 150), heading("Ready for the first one?"), note("Pick your minutes." + (app.game.progress.next.map { " It goes toward the " + $0.name.lowercased() + "." } ?? ""))], body: [bubbles], gap: 22,
                         action: BubbleButton("Maybe later", filled: false) { [weak self] in self?.app.sounds.play(.tap); self?.finish(nil) })
        }
    }

    // MARK: Kinds of work

    /// Picks what comes with it too, and takes that back again with it.
    private func live(_ l: Life) {
        let on = !app.life.contains(l)
        if on { app.life.insert(l) } else { app.life.remove(l) }
        for n in l.kinds {
            if !on { chosen.removeAll { $0.name == n && !app.game.labels.contains($0) } }
            else if !chosen.contains(where: { $0.name == n }), chosen.count < Game.mostLabels, let k = Kind.offered(besides: chosen).first(where: { $0.name == n }) { chosen.append(k) }
        }
        KindShelf.last = app.life.contains(.college) && !app.life.contains(.work) ? 1 : 0
        app.sounds.play(.tap); go(to: .life)
    }
    /// An exam typed without a date, while Pip asks when it is.
    private var dateless = ""
    private weak var street: StreetView?
    private func pick(_ l: Label) {
        if chosen.contains(where: { $0.name == l.name }) { return drop(l.name) }
        guard chosen.count < Game.mostLabels else { return app.sounds.play(.reject) }
        chosen.append(l)
        app.sounds.play(.tap)
        go(to: .work)
        street?.celebrate(all: false)
    }
    private func drop(_ name: String) {
        chosen.removeAll { $0.name == name }
        app.sounds.play(.tap)
        go(to: .work)
    }
    /// Another building for one of them, which picks it too.
    private func change(_ l: Label, to icon: String) {
        if let i = chosen.firstIndex(where: { $0.name == l.name }) { chosen[i].icon = icon } else if chosen.count < Game.mostLabels { chosen.append(Label(name: l.name, icon: icon)) }
        app.sounds.play(.tap)
        go(to: .work)
    }
    /// The building for "Something else", if one was picked. Without that it goes by the name.
    private var ownIcon: String?
    private weak var ownPick: BuildingPicker?
    /// What the name stands for, or else one that isn't on the page yet.
    private func fitting(_ name: String) -> String { Kind.building(for: name) ?? (["wheel"] + Game.buildings.map(\.icon)).first { i in !chosen.contains { $0.icon == i } } ?? "home" }

    func add(_ typed: String) {
        let name = Game.tidy(typed, 18)
        guard !name.isEmpty else { return }
        guard !chosen.contains(where: { $0.name.lowercased() == name.lowercased() }) else { return }
        guard chosen.count < Game.mostLabels else { return app.sounds.play(.reject) }
        let known = Kind.offered(besides: chosen).first { $0.name.lowercased() == name.lowercased() }
        chosen.append(Label(name: known?.name ?? name, icon: ownIcon ?? known?.icon ?? fitting(name)))
        app.sounds.play(.tap)
    }
    func controlTextDidChange(_ note: Notification) {
        guard let f = note.object as? NSTextField, page == .work, ownIcon == nil else { return }
        ownPick?.show(fitting(f.stringValue))
    }
    /// Return in the name goes on, as it does everywhere else.
    func control(_ control: NSControl, textView: NSTextView, doCommandBy command: Selector) -> Bool {
        guard control === name, command == #selector(NSResponder.insertNewline(_:)) else { return false }
        next()
        return true
    }
    func controlTextDidEndEditing(_ note: Notification) {
        guard let f = note.object as? NSTextField, [.work, .away, .firms, .exams].contains(page), f !== name, !f.stringValue.isEmpty else { return }
        let here = page
        if here == .exams {
            let typed = f.stringValue.trimmingCharacters(in: .whitespaces), all = app.deadlines, label = (chosen.first { $0.name == "Exams" } ?? chosen.first { $0.name == "Classes" } ?? chosen.first)?.name ?? ""
            if let d = (dateless.isEmpty ? nil : all.read(dateless + " " + typed, label: label)) ?? all.read(typed, label: label) { all.add(d); dateless = ""; app.sounds.play(.land) }
            else if !typed.isEmpty { if dateless.isEmpty { dateless = String(typed.prefix(40)) }; app.sounds.play(.reject) }
        } else if here == .work { add(f.stringValue) } else if here == .firms { app.sounds.play(app.game.addFirm(f.stringValue) == nil ? .reject : .land) } else {
            let new = Blocker.read(f.stringValue), held = app.blocker.lock()
            if new.isEmpty { app.sounds.play(.reject) } else { app.sounds.play(.tap) }
            away += new.filter { !away.contains($0) && !app.blocker.sites.contains($0) && held?.site($0) == nil }
        }
        f.stringValue = ""
        DispatchQueue.main.async { [weak self] in if self?.page == here { self?.go(to: here) } }
    }

    /// A real timer to type into. Its minutes fly by, and leave a home behind.
    private func typing() -> Sheet {
        let demo = freshDemo(NSSize(width: 380, height: 152))
        demo.view.showsChips = false
        demo.view.question = nil
        demo.stop()
        let title = heading("Type a time"), words = note("Then press Return.")
        demo.onStart = { [weak self, weak title, weak words] in
            title?.stringValue = self?.app.persona.script.rush ?? ""
            words?.stringValue = "This one runs fast."
            self?.pip?.mood = .work
            demo.rush { self?.land() }
        }
        let later = DateFormatter()
        later.locale = Locale(identifier: "en_US_POSIX") // "pm" is what it understands
        later.dateFormat = "h:mma"
        let half = Date(timeIntervalSinceReferenceDate: ((Date().timeIntervalSinceReferenceDate + 1200) / 1800).rounded(.up) * 1800)
        let examples = NSStackView(views: ["25", "1h 30m", "until " + later.string(from: half).lowercased(), "25 draft the intro"].map { s in
            Pill(s) { [weak self] in self?.app.sounds.play(.tap); demo.fill(s) }
        })
        examples.spacing = 8
        // Pip sits on the timer.
        let pip = friend(.happy, 92), seat = NSView()
        for v in [demo.view, pip] as [NSView] { v.translatesAutoresizingMaskIntoConstraints = false; seat.addSubview(v) }
        NSLayoutConstraint.activate([demo.view.leadingAnchor.constraint(equalTo: seat.leadingAnchor), demo.view.trailingAnchor.constraint(equalTo: seat.trailingAnchor), demo.view.bottomAnchor.constraint(equalTo: seat.bottomAnchor),
                                     pip.centerXAnchor.constraint(equalTo: seat.centerXAnchor), pip.topAnchor.constraint(equalTo: seat.topAnchor), pip.bottomAnchor.constraint(equalTo: demo.view.topAnchor, constant: 5)])
        return Sheet(head: [title, words], body: [seat, examples], gap: 24)
    }

    /// The minutes are up, and the first home comes down on the island.
    private func land() {
        guard page == .build else { return }
        app.game.giveStarter()
        built = true
        go(to: .build, from: .fromRight)
        app.sounds.play(.land, after: 0.62)
    }
    private func home(_ forward: NSView) -> Sheet {
        let game = app.game, first = game.sessions.isEmpty
        let town = TownScene(game.town, best: game.best, size: NSSize(width: 500, height: 272), weather: game.weather,
                             pip: Icon.fit(150, "pip cheer" + game.wearing.joined(separator: "+")) { Pip.picture(.cheer, game.wearing) }, rising: nil, fresh: 1)
        town.onTap = { [weak self] in self?.app.sounds.play($0) }
        return Sheet(head: [heading(first ? app.persona.script.house : "One more for the town"), note("Ten minutes of work builds the next one.")],
                     body: [town], gap: 14, action: forward)
    }

    private weak var pip: PipView?
    private(set) weak var picker: PersonaPicker?
    private func friend(_ mood: Mood, _ side: CGFloat, _ wearing: [String]? = nil) -> PipView {
        let p = PipView(mood, wearing ?? app.game.wearing, side: side) { [app] in app.sounds.play(.pip) }
        pip = p
        return p
    }
    private func freshDemo(_ size: NSSize) -> Demo {
        let d = demo ?? Demo(app: app)
        demo = d
        d.view.theme = app.view.theme
        d.view.aim = nil
        d.resize(to: size)
        return d
    }

    /// The end: from now on the icon opens Today, and the timer moves to its corner.
    private func finish(_ seconds: Double?) {
        let middle = window.map { NSPoint(x: $0.frame.midX, y: $0.frame.midY) }
        // Seeing the welcome again brings out no timer you had put away.
        let first = !app.welcomed || !app.metPip, comes = first || seconds != nil || app.panel.isVisible
        if !app.welcomed || again {
            let was = app.game.label
            app.game.giveStarter()
            if !chosen.isEmpty { app.game.setLabels(chosen) }
            if again, let same = chosen.first(where: { $0.name == was.name }) { app.game.label = same }
        }
        app.welcomed = true
        app.metPip = true
        demo?.stop(); demo = nil
        name = nil
        window?.close()
        window = nil
        // Your Mac may ask about the browsers now, with the welcome out of the way.
        if !away.isEmpty { app.sites.put(away, says: away.count == 1 ? Focus.site(away[0]).name + " is blocked" : "\(away.count) sites are blocked"); away = [] }
        again = false
        if let seconds { app.startTimer(seconds) }
        if let middle, comes { app.arrive(from: middle) }
    }

    // MARK: Words

    private func heading(_ s: String, _ size: CGFloat = 30) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        l.font = roundedFont(size, .bold)
        l.alignment = .center
        l.heightAnchor.constraint(equalToConstant: size * 1.4).isActive = true // room for the tail of a "y"
        return l
    }
    private func note(_ s: String, small: Bool = false) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        l.identifier = .init("note")
        l.maximumNumberOfLines = 0
        l.setContentCompressionResistancePriority(.required, for: .vertical)
        l.font = roundedFont(small ? 13 : 15, .regular)
        l.textColor = .secondaryLabelColor
        l.alignment = .center
        return l
    }
}
