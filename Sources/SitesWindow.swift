import AppKit

/// Everything about sites that stay shut, in one place: what the Mac holds, what Pip turns away, when, and what you see instead.
/// Adding is one step. Taking one off asks once, with your own words, because that is the moment they are for.
final class SitesWindow: NSObject, NSTextFieldDelegate {
    private unowned let app: AppDelegate
    private(set) var window: QuietWindow?
    let desk: LockDesk
    private let root = Root(), scroll = NSScrollView(), page = NSStackView()
    private let field = WellField(width - 28 - 66, high: 30, font: .systemFont(ofSize: 14)), words = WellField(width - 28, lines: 3)
    private let when = NSSegmentedControl(labels: ["Always", "During sessions"], trackingMode: .selectOne, target: nil, action: nil)
    /// The last change, for as long as it can be taken back.
    private var last: (says: String, was: [String]?)?
    /// Put on the list just now. Those come off without a question: it may have been a slip.
    private var fresh: Set<String> = []
    private var looks: Timer?, seen = ""

    static let width: CGFloat = 420
    private static let bar: CGFloat = 28, tallest: CGFloat = 740
    private final class Root: NSView { override var isFlipped: Bool { true } }
    private final class Floor: NSView { override var isFlipped: Bool { true } }

    init(app: AppDelegate) {
        self.app = app
        desk = LockDesk(app)
        super.init()
        desk.said = { [weak self] in self?.app.settings.refresh(); self?.refresh() }
    }

    func show(takeFocus: Bool) {
        let w = window ?? build(), opens = !w.isVisible
        if opens { last = nil; fresh = [] }
        refresh()
        if opens { scroll.contentView.scroll(to: .zero) }
        w.present(takeFocus: takeFocus)
        looks?.invalidate()
        let t = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.look() }
        t.tolerance = 1
        RunLoop.main.add(t, forMode: .common)
        looks = t
    }

    // MARK: What there is

    /// Pip's own list, without what the Mac holds already.
    var mine: [String] { let held = app.blocker.lock(); return app.blocker.sites.filter { held?.site($0) == nil } }
    /// "4 locked, 2 blocked", for the row in Settings and under the title.
    var summary: String {
        let held = app.blocker.lock(), n = held?.names.count ?? 0, m = mine.count
        let parts = [n == 0 ? nil : held!.shut ? "\(n) locked" : "\(n) open for \(Lock.State.long(held!.left))", m == 0 ? nil : "\(m) blocked"].compactMap { $0 }
        return parts.isEmpty ? "None yet" : parts.joined(separator: ", ")
    }

    /// The guard has its own clock, so the page looks again while it is open. Nothing moves while you type.
    private func look() {
        guard let window, window.isVisible else { looks?.invalidate(); looks = nil; return }
        guard stamp != seen, field.field.currentEditor() == nil, words.field.currentEditor() == nil else { return }
        refresh()
    }
    private var stamp: String {
        let s = app.blocker.lock()
        return "\(s?.title ?? "") \(s?.names ?? []) \(app.blocker.sites) \(app.blocker.always) \(app.focus.blocked) \(last?.says ?? "")"
    }

    func refresh() {
        guard let window else { return }
        // Once it is locked for good it is off Pip's own list, so an hour of open is an hour of open.
        if let s = app.blocker.lock() { app.blocker.set(app.blocker.sites.filter { !s.added.contains($0) }) }
        seen = stamp
        words.show(app.blocker.words)
        when.selectedSegment = app.blocker.always ? 0 : 1; when.selectedSegmentBezelColor = accent
        let typing = field.field.currentEditor() != nil
        page.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let parts = sections()
        parts.forEach(page.addArrangedSubview)
        for (a, b) in zip(parts, parts.dropFirst()) where b is Card { page.setCustomSpacing(a is Card ? 12 : a is Head ? 7 : 14, after: a) }
        for (a, b) in zip(parts, parts.dropFirst()) where b is Head { page.setCustomSpacing(18, after: a) }
        page.layoutSubtreeIfNeeded()
        let need = page.fittingSize.height, area = (window.isVisible ? window.screen : .main)?.visibleFrame.height ?? 900
        let high = min(need + Self.bar, Self.tallest, area - 20)
        scroll.documentView?.setFrameSize(NSSize(width: Self.width + 60, height: need))
        scroll.verticalScrollElasticity = need + Self.bar > high + 0.5 ? .automatic : .none
        var f = window.frame
        if abs(f.height - high) > 0.5 || f.width != Self.width + 60 {
            f = NSRect(x: f.minX, y: f.maxY - high, width: Self.width + 60, height: high)
            if window.isVisible, let a = window.screen?.visibleFrame { f.origin.y = max(f.origin.y, min(a.minY + 10, window.frame.minY)) }
            window.setFrame(f, display: true)
        }
        if typing { window.makeFirstResponder(field.field) }
    }

    // MARK: The page

    private func build() -> QuietWindow {
        let w = QuietWindow()
        window = w
        page.orientation = .vertical; page.alignment = .leading; page.spacing = 8
        page.edgeInsets = NSEdgeInsets(top: 6, left: 30, bottom: 24, right: 30)
        page.translatesAutoresizingMaskIntoConstraints = false
        let floor = Floor()
        floor.addSubview(page)
        scroll.drawsBackground = false; scroll.hasVerticalScroller = true; scroll.autohidesScrollers = true; scroll.scrollerStyle = .overlay
        scroll.automaticallyAdjustsContentInsets = false
        scroll.documentView = floor
        scroll.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(scroll)
        NSLayoutConstraint.activate([page.topAnchor.constraint(equalTo: floor.topAnchor), page.leadingAnchor.constraint(equalTo: floor.leadingAnchor), page.widthAnchor.constraint(equalToConstant: Self.width + 60),
                                     scroll.topAnchor.constraint(equalTo: root.topAnchor, constant: Self.bar), scroll.bottomAnchor.constraint(equalTo: root.bottomAnchor), scroll.leadingAnchor.constraint(equalTo: root.leadingAnchor), scroll.trailingAnchor.constraint(equalTo: root.trailingAnchor)])
        field.field.placeholderString = "Add a site, like reddit.com"
        field.field.setAccessibilityLabel("Add a site"); field.field.delegate = self
        words.field.setAccessibilityLabel("Reminder on blocked sites"); words.field.toolTip = "Write the message you want to see when a site is blocked"; words.field.delegate = self
        when.target = self; when.action = #selector(whenPicked); when.setAccessibilityLabel("When sites are blocked")
        w.contentView = root
        w.setContentSize(NSSize(width: Self.width + 60, height: 600))
        w.initialFirstResponder = root
        w.onClosed = { [weak self, weak w] in w?.makeFirstResponder(nil); self?.looks?.invalidate(); self?.looks = nil }
        return w
    }

    private func sections() -> [NSView] {
        var all: [NSView] = [top()]
        let held = app.blocker.lock(), mine = mine
        if app.focus.blocked {
            let allow = PushButton("Allow…") { [app] in app.allowWebsites() }
            all.append(Card([wide(line("Pip needs access to tab addresses", allow))]))
        }
        if let held { all += [Card([wide(lockTop(held)), wide(names(held))])] }
        all.append(Head(held == nil ? "Blocked" : "Blocked by Pip"))
        all.append(Card([wide(adding())] + mine.map { wide(SiteRow($0, lock: held.map { s in { [weak self] in self?.desk.add($0, s) } }) { [weak self] in self?.take($0) }) } + [wide(line("When", when))]))
        let see = PushButton("See the page") { [weak self] in self?.preview() }
        see.toolTip = "Opens it in your browser"
        all += [Head("What you see instead", see), Card([wide(message())])]
        return all
    }
    private func wide(_ v: NSView) -> NSView { v.widthAnchor.constraint(equalToConstant: Self.width).isActive = true; return v }

    private func top() -> NSView {
        let pip = PipView(.work, app.game.wearing, side: 84) { [app] in app.sounds.play(.pip) }
        let title = NSTextField(labelWithString: "Blocked sites"), about = NSTextField(labelWithString: Persona.now.script.door)
        title.font = roundedFont(26, .bold)
        about.font = roundedFont(14, .medium); about.textColor = .secondaryLabelColor
        let text = NSStackView(views: summary == "None yet" ? [title, about] : [title])
        text.orientation = .vertical; text.alignment = .leading; text.spacing = 1
        let r = NSStackView(views: [pip, text])
        r.spacing = 12
        return r
    }

    private func line(_ title: String, _ control: NSView, height: CGFloat = 36) -> NSStackView {
        let r = NSStackView(views: [NSTextField(labelWithString: title), NSView(), control])
        r.edgeInsets = NSEdgeInsets(top: 0, left: 14, bottom: 0, right: 12)
        r.heightAnchor.constraint(equalToConstant: height).isActive = true
        return r
    }

    /// How it stands with the lock, in words, and what can be done about it.
    private func lockTop(_ s: Lock.State) -> NSView {
        let title = NSTextField(labelWithString: s.title), about = NSTextField(wrappingLabelWithString: LockDesk.about(s))
        title.font = roundedFont(16, .bold)
        about.font = .systemFont(ofSize: 12); about.textColor = .secondaryLabelColor; about.isSelectable = false
        let acts = desk.acts(s).map { a in PushButton(a.title, press: a.run) }, buttons = NSStackView(views: acts)
        buttons.spacing = 6
        about.preferredMaxLayoutWidth = Self.width - 28
        let mark = NSImageView(image: symbol(s.shut ? "lock.fill" : "lock.open.fill", 14, .bold, s.shut ? Look.accentWords : .secondaryLabelColor)!)
        mark.setAccessibilityElement(false)
        let head = NSStackView(views: [mark, title, NSView(), buttons])
        head.spacing = 7
        let all = NSStackView(views: [head, about])
        all.orientation = .vertical; all.alignment = .leading; all.spacing = 4
        all.edgeInsets = NSEdgeInsets(top: 11, left: 14, bottom: 11, right: 12)
        head.widthAnchor.constraint(equalToConstant: Self.width - 26).isActive = true
        return all
    }
    private func names(_ s: Lock.State) -> NSView {
        let box = NSStackView(views: [FlowView(s.names.map { SiteChip($0) }, width: Self.width - 26, line: 26, gap: 6, left: true)])
        box.edgeInsets = NSEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        return box
    }

    /// The field, a few that people often add, and what was done last.
    private func adding() -> NSView {
        let add = PushButton("Add") { [weak self] in self?.typed() }
        add.controlSize = .regular; add.font = .systemFont(ofSize: 13)
        add.widthAnchor.constraint(equalToConstant: 58).isActive = true
        let first = NSStackView(views: [field, add]); first.spacing = 8
        var used: CGFloat = 0, pills: [NSView] = []
        let kinds = GroupButton(self); used = kinds.fittingSize.width
        for host in often {
            let p = SmallPill(Focus.site(host).name) { [weak self] in self?.put([host], says: Focus.site(host).name + " is blocked") }
            guard used + 6 + p.frame.width <= Self.width - 28 else { break }
            p.setAccessibilityLabel("Block \(Focus.site(host).name)")
            used += 6 + p.frame.width; pills.append(p)
        }
        let quick = NSStackView(views: pills + [NSView(), kinds]); quick.spacing = 6
        var rows: [NSView] = [first, quick]
        if let last {
            let said = NSTextField(labelWithString: last.says), undo = BubbleButton("Undo", filled: false) { [weak self] in self?.undo() }
            said.font = .systemFont(ofSize: 12); said.textColor = .secondaryLabelColor; said.lineBreakMode = .byTruncatingTail
            said.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            let r = NSStackView(views: last.was == nil ? [said] : [said, undo]); r.spacing = 4
            rows.append(r)
        }
        let all = NSStackView(views: rows)
        all.orientation = .vertical; all.alignment = .leading; all.spacing = 9
        all.edgeInsets = NSEdgeInsets(top: 12, left: 14, bottom: last?.was == nil ? 12 : 7, right: 14)
        quick.widthAnchor.constraint(equalToConstant: Self.width - 28).isActive = true
        return all
    }
    /// First the places you told Pip are not for work, then the ones most people name.
    var often: [String] {
        let held = app.blocker.lock(), told = app.focus.distractions.keys.filter { $0.hasPrefix("site:") }.map { String($0.dropFirst(5)) }.filter { !$0.contains("/") }.sorted()
        var all: [String] = []
        for h in told + ["youtube.com", "reddit.com", "tiktok.com", "facebook.com", "netflix.com", "twitch.tv", "snapchat.com", "discord.com", "amazon.com", "espn.com"]
            where !all.contains(h) && !app.blocker.sites.contains(h) && held?.site(h) == nil { all.append(h) }
        return all
    }

    private func message() -> NSView {
        let all = NSStackView(views: [words])
        all.orientation = .vertical; all.alignment = .leading; all.spacing = 8
        all.edgeInsets = NSEdgeInsets(top: 12, left: 14, bottom: 11, right: 14)
        return all
    }
    private func preview() {
        window?.makeFirstResponder(nil)
        app.sounds.play(.tap)
        if let u = Blocker.page(mine.first ?? "this one", app.blocker.words) { app.openPage(u) }
    }

    // MARK: Changing it

    /// Several at once work too: "reddit, youtube.com".
    private func typed() {
        let text = field.field.stringValue, new = Blocker.read(text)
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard !new.isEmpty else { return app.sounds.play(.reject) }
        field.field.stringValue = ""
        let held = app.blocker.lock(), locked = new.filter { held?.site($0) != nil }
        if locked.count == new.count {
            last = ("\(Focus.site(new[0]).name) is locked already", nil)
            app.sounds.play(.tap); return refresh()
        }
        put(new, says: new.count == 1 ? Focus.site(new[0]).name + " is blocked" : "\(new.count) sites are blocked")
    }
    func put(_ new: [String], says: String) {
        let was = app.blocker.sites, held = app.blocker.lock(), more = new.filter { !was.contains($0) && held?.site($0) == nil }
        guard !more.isEmpty else { return app.sounds.play(.tap) }
        change(to: more + was, says: says)
        fresh.formUnion(more)
        app.focus.askPermission()
    }
    func take(_ host: String) { take(host, sure: sure) }
    func take(_ host: String, sure: (String) -> Bool) {
        guard app.blocker.sites.contains(host), fresh.contains(host) || sure(host) else { return }
        fresh.remove(host)
        change(to: app.blocker.sites.filter { $0 != host }, says: Focus.site(host).name + " is open again")
    }
    private func change(to new: [String], says: String) {
        last = (says, app.blocker.sites)
        app.blocker.set(new)
        app.sounds.play(.tap)
        refresh(); app.settings.refresh()
    }
    /// Putting one back needs no question. Neither does taking off what was only just put on.
    func undo() {
        guard let was = last?.was else { return }
        last = nil
        app.blocker.set(was)
        app.sounds.play(.tap)
        refresh(); app.settings.refresh()
    }
    /// A whole kind of place. A site that is only a part of a bigger one, like a paper's games, would shut all of it, so those stay out.
    func kind(_ g: Focus.Group) -> [String] { g.sites.filter { !$0.contains("/") } }

    private func sure(_ host: String) -> Bool {
        let a = NSAlert()
        a.messageText = "Unblock \(Focus.site(host).name)?"
        a.informativeText = app.blocker.words
        a.addButton(withTitle: "Keep Blocked")
        a.addButton(withTitle: "Unblock")
        a.window.level = .modalPanel
        return a.runModal() == .alertSecondButtonReturn
    }
    @objc private func whenPicked() { app.blocker.always = when.selectedSegment == 0; app.sounds.play(.tap); refresh(); app.settings.refresh() }

    func controlTextDidEndEditing(_ note: Notification) {
        let f = note.object as? NSTextField, byReturn = note.userInfo?["NSTextMovement"] as? Int == NSTextMovement.return.rawValue
        if f === words.field {
            app.blocker.words = words.field.stringValue
            words.field.stringValue = app.blocker.words
            if byReturn { DispatchQueue.main.async { [weak self] in self?.window?.makeFirstResponder(nil) } }
        } else if byReturn {
            // The keyboard stays in the field, so the next one can be typed right after.
            DispatchQueue.main.async { [weak self] in guard let self else { return }; typed(); window?.makeFirstResponder(field.field) }
        }
    }
}

/// A word over a card.
private final class Head: NSStackView {
    convenience init(_ s: String, _ more: NSView? = nil) {
        let l = NSTextField(labelWithString: s)
        l.font = roundedFont(13, .semibold); l.textColor = .secondaryLabelColor
        self.init(views: more.map { [l, NSView(), $0] } ?? [l])
        edgeInsets.left = 4
        if more != nil { widthAnchor.constraint(equalToConstant: SitesWindow.width).isActive = true }
    }
}

/// The Mac's own small button, with something to do.
final class PushButton: NSButton {
    private let press: () -> Void
    init(_ title: String, press: @escaping () -> Void) {
        self.press = press
        super.init(frame: .zero)
        self.title = title
        bezelStyle = .rounded; controlSize = .small; font = .systemFont(ofSize: NSFont.systemFontSize(for: .small))
        target = self; action = #selector(go)
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func go() { press() }
}

/// The first letter of a site on a small round stone. Its own picture would mean asking the site for it.
enum SiteMark {
    private static let colors = [0xFA4761, 0xF08A3C, 0xD9A21B, 0x5D9B4C, 0x2B9C93, 0x3A86C8, 0x6A6FD0, 0xA75DC0, 0xD4527A]
    static func draw(_ name: String, in r: NSRect) {
        let n = name.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) & 0xFFFFFF }, c = Look.color(colors[n % colors.count])
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(ovalIn: r).addClip()
        NSGradient(starting: c.blended(withFraction: 0.22, of: .white)!, ending: c.blended(withFraction: 0.06, of: .black)!)!.draw(in: r, angle: -90)
        NSGraphicsContext.restoreGraphicsState()
        NSAttributedString(string: String(name.prefix(1)).uppercased(), attributes: [.font: roundedFont(r.height * 0.54, .bold), .foregroundColor: NSColor.white]).center(in: r)
    }
}

/// A locked one. There is nothing to press on it, and that is the idea.
private final class SiteChip: NSView {
    private let name: String
    private var words: NSAttributedString { NSAttributedString(string: name, attributes: [.font: roundedFont(12, .semibold), .foregroundColor: NSColor.labelColor]) }
    init(_ name: String) {
        self.name = name
        super.init(frame: .zero)
        setFrameSize(NSSize(width: ceil(words.size().width) + 38, height: 26))
        setAccessibilityElement(true); setAccessibilityRole(.staticText); setAccessibilityValue(name + ", locked")
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        Touch.well(bounds, radius: 13, dark: Touch.dark(effectiveAppearance))
        SiteMark.draw(name, in: NSRect(x: 4, y: 4, width: 18, height: 18))
        words.draw(at: NSPoint(x: 28, y: (bounds.height - words.size().height) / 2))
    }
}

/// One of Pip's own: what it is, a way to lock it for good, and a way off the list.
private final class SiteRow: NSStackView {
    private final class Mark: NSView {
        var name = ""
        override func draw(_ dirtyRect: NSRect) { SiteMark.draw(name, in: bounds) }
    }
    convenience init(_ host: String, lock: ((String) -> Void)?, off: @escaping (String) -> Void) {
        let mark = Mark(), known = Focus.site(host).name, name = NSTextField(labelWithString: known), at = NSTextField(labelWithString: known == host ? "" : host)
        mark.name = known
        mark.widthAnchor.constraint(equalToConstant: 24).isActive = true; mark.heightAnchor.constraint(equalToConstant: 24).isActive = true
        name.font = .systemFont(ofSize: 13, weight: .medium); name.lineBreakMode = .byTruncatingMiddle
        at.font = .systemFont(ofSize: 12); at.textColor = .secondaryLabelColor; at.lineBreakMode = .byTruncatingTail
        for t in [name, at] { t.setContentCompressionResistancePriority(.defaultLow, for: .horizontal) }
        let away = PressButton(image: symbol("xmark", 10, .bold, .secondaryLabelColor)!, says: "Unblock \(known)", near: 24) { off(host) }
        var all: [NSView] = [mark, name, at, NSView()]
        if let lock {
            let b = PushButton("Lock…") { lock(host) }
            b.toolTip = "Keep it shut in every browser, even when Pip is closed"; b.setAccessibilityLabel("Lock \(known)")
            all.append(b)
        }
        self.init(views: all + [away])
        spacing = 8
        setCustomSpacing(10, after: mark); setCustomSpacing(12, after: all.last!)
        edgeInsets = NSEdgeInsets(top: 0, left: 14, bottom: 0, right: 16)
        heightAnchor.constraint(equalToConstant: 40).isActive = true
    }
}

/// A site to add with one press.
private final class SmallPill: SoftButton {
    private var face: QuietFace!
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    override init(_ title: String, press: @escaping () -> Void) {
        super.init(title, press: press)
        face = QuietFace(in: layer!, rests: 1)
        let w = ceil(words.size().width) + 20
        setFrameSize(NSSize(width: w, height: 24)); size(w, 24)
    }
    required init?(coder: NSCoder) { fatalError() }
    private var words: NSAttributedString {
        let s = NSMutableAttributedString(string: "+ ", attributes: [.font: roundedFont(12, .semibold), .foregroundColor: NSColor.secondaryLabelColor])
        s.append(NSAttributedString(string: title, attributes: [.font: roundedFont(12, .medium), .foregroundColor: NSColor.labelColor]))
        return s
    }
    override func draw(_ dirtyRect: NSRect) { face.draw(self, surface: bounds, scale: window?.backingScaleFactor ?? 2) { words.center(in: $0) } }
}

/// A whole kind of place at once: every shop, every game.
private final class GroupButton: NSPopUpButton, NSMenuDelegate {
    private weak var desk: SitesWindow?
    init(_ desk: SitesWindow) {
        self.desk = desk
        super.init(frame: .zero, pullsDown: true)
        controlSize = .small; font = .systemFont(ofSize: NSFont.systemFontSize(for: .small))
        menu!.delegate = self
        menuNeedsUpdate(menu!)
        setAccessibilityLabel("Block a whole kind of site")
    }
    required init?(coder: NSCoder) { fatalError() }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(NSMenuItem(title: "All of a kind", action: nil, keyEquivalent: ""))
        for g in Focus.groups {
            let i = ActionItem(g.name) { [weak self] in guard let d = self?.desk else { return }; d.put(d.kind(g), says: g.name + " is blocked") }
            i.toolTip = desk?.kind(g).map { Focus.site($0).name }.joined(separator: ", ")
            menu.addItem(i)
        }
    }
}
