import AppKit

/// Kinds of work as pictures, four groups of them, one at a time. The welcome has it on a page and Today in a bubble.
final class KindShelf: NSView {
    static let columns = 5, gap: CGFloat = 4, width: CGFloat = 5 * 92 + 4 * 4, height: CGFloat = 26 + 10 + 84 * 2 + 4
    /// Where you were last, for as long as the app runs.
    static var last = 0
    private var tabs: [WordTab] = [], tiles: [NSView] = []
    private let underline = CALayer()
    private let chosen: () -> [Label], pick: (Label) -> Void, build: (WorkTile, Label) -> Void
    override var isFlipped: Bool { true }

    /// `build` is asked for another building for one of them, from its menu.
    init(chosen: @escaping () -> [Label], pick: @escaping (Label) -> Void, build: @escaping (WorkTile, Label) -> Void) {
        self.chosen = chosen; self.pick = pick; self.build = build
        super.init(frame: NSRect(x: 0, y: 0, width: Self.width, height: Self.height))
        widthAnchor.constraint(equalToConstant: Self.width).isActive = true
        heightAnchor.constraint(equalToConstant: Self.height).isActive = true
        wantsLayer = true
        tabs = Kind.groups.enumerated().map { i, g in WordTab(g.name) { [weak self] in PipView.sound(.tap); self?.turn(to: i) } }
        let gap: CGFloat = 10, wide = tabs.reduce(-gap) { $0 + $1.fittingSize.width + gap }
        var x = (Self.width - wide) / 2
        for t in tabs { t.frame = NSRect(x: x.rounded(), y: 0, width: t.fittingSize.width, height: 26); x += t.frame.width + gap; addSubview(t) }
        underline.backgroundColor = accent.cgColor; underline.cornerRadius = 1.25; underline.zPosition = 1
        layer!.addSublayer(underline)
        turn(to: min(Self.last, tabs.count - 1), first: true)
    }
    required init?(coder: NSCoder) { fatalError() }

    func turn(to n: Int, first: Bool = false) {
        let side: CGFloat = first || n == Self.last ? 0 : n > Self.last ? 1 : -1
        Self.last = n
        for (i, t) in tabs.enumerated() { t.on = i == n }
        CATransaction.begin(); CATransaction.setAnimationDuration(Feel.on && !first ? 0.22 : 0)
        underline.frame = CGRect(x: tabs[n].frame.minX + 9, y: 23.5, width: tabs[n].frame.width - 18, height: 2.5)
        CATransaction.commit()
        lay()
        guard side != 0, Feel.on else { return }
        for t in tiles {
            let a = CASpringAnimation(keyPath: "transform.translation.x")
            a.fromValue = side * 26; a.toValue = 0; a.stiffness = 380; a.damping = 30; a.duration = min(a.settlingDuration, 0.5)
            t.layer?.add(a, forKey: "turn")
        }
    }
    /// The tiles of this group, with what is picked now.
    func lay() {
        tiles.forEach { $0.removeFromSuperview() }
        let on = chosen(), all = Kind.offered(in: Self.last, besides: on), n = Self.columns
        tiles = all.enumerated().map { i, l in
            let t = WorkTile(l, on: on.contains { $0.name == l.name }, size: .snug) { [weak self] in self?.pick(l) }
            t.menu = NSMenu()
            t.menu!.addItem(ActionItem("Building…") { [weak self, weak t] in if let t { self?.build(t, l) } })
            // Fewer than fill the rows stand in the middle.
            let row = i / n, inRow = min(n, all.count - row * n), left = (Self.width - CGFloat(inRow) * (92 + Self.gap) + Self.gap) / 2
            t.translatesAutoresizingMaskIntoConstraints = true
            t.frame = NSRect(x: (left + CGFloat(i % n) * (92 + Self.gap)).rounded(), y: 36 + CGFloat(row) * (84 + Self.gap), width: 92, height: 84)
            addSubview(t)
            return t
        }
    }

    /// Opens next to something, to add a kind of work. `other` is for one that is not among them.
    @discardableResult
    static func show(from v: NSView, chosen: [Label], pick: @escaping (Label) -> Void, other: @escaping () -> Void) -> NSPopover {
        let p = NSPopover(), c = NSViewController()
        let shelf = KindShelf(chosen: { chosen }, pick: { [weak p] l in p?.close(); pick(l) }, build: { [weak p] t, l in
            BuildingGrid.show(from: t, l.icon) { i in p?.close(); pick(Label(name: l.name, icon: i)) }
        })
        let own = Pill("Something else…") { [weak p] in p?.close(); other() }
        let all = NSStackView(views: [shelf, own])
        all.orientation = .vertical; all.spacing = 12
        all.edgeInsets = NSEdgeInsets(top: 16, left: 14, bottom: 16, right: 14)
        all.widthAnchor.constraint(equalToConstant: width + 36).isActive = true
        c.view = all
        p.contentViewController = c
        p.behavior = .transient
        p.animates = false
        p.show(relativeTo: v.bounds, of: v, preferredEdge: .minY)
        return p
    }
}

/// A site in the welcome: press it to have it kept shut.
final class SiteToggle: SoftButton {
    private let name: String, on: Bool
    private var face: QuietFace!
    override var corner: CGFloat { bounds.height / 2 }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    init(_ name: String, on: Bool, says: String? = nil, press: @escaping () -> Void) {
        self.name = name; self.on = on
        super.init(name, press: press)
        face = QuietFace(in: layer!, rests: 1)
        let w = ceil(words.size().width) + 48
        setFrameSize(NSSize(width: w, height: 36))
        setAccessibilityLabel(says ?? (on ? "Leave " : "Block ") + name); setAccessibilityValue(says == nil && on ? "blocked" : "")
    }
    required init?(coder: NSCoder) { fatalError() }
    private var words: NSAttributedString { NSAttributedString(string: name, attributes: [.font: roundedFont(14, .semibold), .foregroundColor: on ? Look.accentWords : NSColor.labelColor]) }
    override func draw(_ dirtyRect: NSRect) {
        let dark = Touch.dark(effectiveAppearance)
        func inside(_ b: NSRect) {
            let r = NSRect(x: 6, y: (b.height - 24) / 2, width: 24, height: 24)
            if on {
                accent.setFill(); NSBezierPath(ovalIn: r).fill()
                if let t = symbol("checkmark", 11, .bold, .white) { t.draw(in: NSRect(x: r.midX - t.size.width / 2, y: r.midY - t.size.height / 2, width: t.size.width, height: t.size.height)) }
            } else { SiteMark.draw(name, in: r) }
            words.draw(at: NSPoint(x: 37, y: (b.height - words.size().height) / 2))
        }
        if on { Touch.well(bounds, radius: corner, dark: dark, fill: accent.withAlphaComponent(0.14)); inside(bounds) } else { face.draw(self, surface: bounds, scale: window?.backingScaleFactor ?? 2) { inside($0) } }
    }
}
