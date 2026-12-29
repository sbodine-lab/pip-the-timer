import AppKit

/// The paper as a small booklet: the headlines, one page for each story, and an end. Arrow keys, two fingers sideways or a click
/// turn the page. It stays the same view while it is open, so nothing on it is made again, or moves, when something new comes in.
final class Booklet: NSView {
    struct Acts { var done: () -> Void, tap: () -> Void, open: (URL) -> Void, topics: (() -> Void)? = nil }
    /// The text, the way from one page to the next, and the strip with the buttons.
    static let wide: CGFloat = 380, stride: CGFloat = 440, side: CGFloat = 30, foot: CGFloat = 62
    static let least: CGFloat = 440, most: CGFloat = 640

    private let paper: Paper, acts: Acts
    /// With the headlines first and an end last. A story opened in the town is only itself and the others standing there.
    private let whole: Bool
    private(set) var list: [Headline]
    private(set) var page = 0
    private var at = Spring(0, pull: 17), leaves: [Int: Leaf] = [:]
    private var read: Set<URL> = [], chosen: Int?
    private var tall: NSLayoutConstraint!, low: CGFloat = 0
    private var link: CADisplayLink?, last: CFTimeInterval?

    private var next: BubbleButton!, done: BubbleButton!, leave: BubbleButton!, back: PressButton!, topics: BubbleButton?
    private let place = Print.words("", roundedFont(13, .medium), .secondaryLabelColor), rule = Hairline()

    /// All of the paper, or with `start` one story and the ones around it.
    init(_ paper: Paper, _ stories: [Headline]? = nil, start: Headline? = nil, _ acts: Acts) {
        self.paper = paper; self.acts = acts
        whole = stories == nil
        list = stories ?? Self.front(paper)
        super.init(frame: NSRect(x: 0, y: 0, width: Self.wide, height: Self.least))
        wantsLayer = true
        page = start.flatMap { list.firstIndex(of: $0) } ?? 0
        next = BubbleButton("Next") { [weak self] in self?.acts.tap(); self?.turn(1) }
        done = BubbleButton("Done") { [weak self] in self?.acts.done() }
        leave = BubbleButton("Done", filled: false) { [weak self] in self?.acts.done() }
        back = PressButton(image: symbol("chevron.left", 12, .semibold, .secondaryLabelColor)!, says: "Back", near: 28) { [weak self] in self?.acts.tap(); self?.turn(-1) }
        topics = acts.topics.map { t in BubbleButton("Topics", filled: false) { t() } }
        place.font = roundedFont(13, .medium); place.textColor = .secondaryLabelColor
        addSubview(rule); addSubview(place)
        for b in [next, done, leave, back, topics].compactMap({ $0 }) as [NSView] { b.translatesAutoresizingMaskIntoConstraints = false; addSubview(b) }
        tall = heightAnchor.constraint(equalToConstant: Self.least)
        NSLayoutConstraint.activate([tall, widthAnchor.constraint(equalToConstant: Self.wide),
                                     next.trailingAnchor.constraint(equalTo: trailingAnchor), next.bottomAnchor.constraint(equalTo: bottomAnchor), done.trailingAnchor.constraint(equalTo: trailingAnchor), done.bottomAnchor.constraint(equalTo: bottomAnchor),
                                     leave.trailingAnchor.constraint(equalTo: next.leadingAnchor, constant: -12), leave.centerYAnchor.constraint(equalTo: next.centerYAnchor),
                                     back.leadingAnchor.constraint(equalTo: leadingAnchor, constant: -2), back.centerYAnchor.constraint(equalTo: next.centerYAnchor)])
        if let topics { NSLayoutConstraint.activate([topics.leadingAnchor.constraint(equalTo: leadingAnchor, constant: -8), topics.centerYAnchor.constraint(equalTo: next.centerYAnchor)]) }
        setAccessibilityElement(false)
        fit(0)
        land()
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }

    /// What most newsrooms have goes first, and the others as they came.
    static func front(_ p: Paper) -> [Headline] {
        guard !p.loading, let lead = p.page.max(by: { (p.others[$0.link]?.count ?? 0) < (p.others[$1.link]?.count ?? 0) }) else { return [] }
        return [lead] + p.page.filter { $0 != lead }
    }

    // MARK: What is where

    private var count: Int { whole ? list.isEmpty ? 1 : list.count + 2 : list.count }
    private func story(_ i: Int) -> Headline? { let n = whole ? i - 1 : i; return list.indices.contains(n) ? list[n] : nil }
    /// Something came in: the headlines, or what there is to say about a story. True when there is more to show than there is room.
    func came() -> Bool {
        let was = tall.constant
        if whole, list.isEmpty {
            list = Self.front(paper)
            leaves[0]?.removeFromSuperview()
            leaves[0] = nil
            fit(low); land()
            if let l = leaves[0]?.layer { Print.show(l) }
        } else { tell() }
        return tall.constant != was
    }
    /// As high as the other pages of the window, or as the headlines need.
    func fit(_ low: CGFloat) {
        self.low = low
        let need = whole ? FrontLeaf(self, list, waiting: paper.loading, read: [], now: paper.now()).y + 10 + Self.foot : 0
        tall.constant = min(Self.most, max(Self.least, low, need)).rounded()
        setFrameSize(NSSize(width: Self.wide, height: tall.constant))
        needsLayout = true
    }
    override func layout() {
        super.layout()
        let h = bounds.height - Self.foot
        for l in leaves.values where l.bounds.height != h { l.setFrameSize(NSSize(width: Self.stride, height: h)); l.close() }
        rule.frame = NSRect(x: 0, y: h, width: Self.wide, height: 0.5)
        place.frame = NSRect(x: page == 0 ? -2 : 25, y: bounds.height - 30.5, width: 100, height: 17)
        put()
    }
    // The pages reach to the edges of the window, further than the text.
    override func hitTest(_ point: NSPoint) -> NSView? {
        let p = convert(point, from: superview)
        guard !isHidden, bounds.insetBy(dx: -Self.side, dy: 0).contains(p) else { return nil }
        return subviews.reversed().lazy.compactMap { $0.hitTest(p) }.first
    }

    /// A page next to the one you are on, made when it is about to be seen.
    @discardableResult private func bring(_ i: Int, _ slot: Int) -> Leaf {
        for (n, l) in leaves where l.slot == slot && n != i { l.removeFromSuperview(); leaves[n] = nil }
        if let l = leaves[i] { l.slot = slot; return l }
        let l: Leaf
        if let h = story(i) { l = StoryLeaf(self, h, now: paper.now(), others: paper.company[h.link] ?? [], open: acts.open, tap: acts.tap); (l as! StoryLeaf).tell(paper.told[h.link], still: true) }
        else if i == 0 { l = FrontLeaf(self, list, waiting: paper.loading, read: read, now: paper.now()); (l as! FrontLeaf).mark(chosen) }
        else { l = EndLeaf(self) }
        l.slot = slot
        l.frame = NSRect(x: -Self.side, y: 0, width: Self.stride, height: bounds.height - Self.foot)
        l.close()
        addSubview(l, positioned: .below, relativeTo: rule)
        leaves[i] = l
        return l
    }
    private var here: Leaf { leaves[page] ?? bring(page, Int((at.to / Self.stride).rounded())) }

    /// On a page for good: the story is asked for, and the strip says where you are.
    private func land() {
        let l = here
        if let h = story(page) { read.insert(h.link) }
        tell()
        let first = page == 0, end = page == count - 1, n = whole ? page : page + 1
        place.stringValue = story(page) == nil || list.count < 2 ? "" : "\(n) of \(list.count)"
        place.setAccessibilityLabel(place.stringValue.isEmpty ? nil : "Story \(n) of \(list.count)")
        back.isHidden = first
        needsLayout = true
        topics?.isHidden = !(whole && first)
        // On the headlines, leaving is as good as reading on.
        let closes = end || whole && first
        for (b, on) in [(next!, !closes), (done!, closes)] { if b.isHidden == on, let l = b.layer, window != nil { Print.show(l, over: 0.15) }; b.isHidden = !on; b.keyEquivalent = on ? "\r" : "" }
        leave.isHidden = closes
        rule.isHidden = !l.over
        if window != nil { NSAccessibility.post(element: l.first ?? l, notification: .layoutChanged, userInfo: [.uiElements: [l.first ?? l]]) }
    }
    private func tell() {
        guard let h = story(page) else { return }
        paper.tell(h)
        for case let l as StoryLeaf in leaves.values { l.tell(paper.told[l.story.link]) }
        if paper.told[h.link] != nil, let n = story(page + 1) { paper.tell(n) } // so it is there by the time you are
        rule.isHidden = !here.over
    }

    // MARK: Turning the page

    func turn(_ n: Int) { go(page + n) }
    func go(_ i: Int) {
        guard i != page, (0..<count).contains(i) else { return }
        let slot = here.slot + (i > page ? 1 : -1)
        bring(i, slot)
        page = i; chosen = nil
        at.to = CGFloat(slot) * Self.stride
        land()
        move()
    }
    private func move() {
        guard Feel.on, window?.isVisible == true else {
            settle()
            if Stage.moves, let l = here.layer { Print.show(l, over: 0.18) } // no travel, only a soft change
            return
        }
        put()
        guard link == nil else { return }
        layoutSubtreeIfNeeded(); window?.displayIfNeeded(); CATransaction.flush() // drawn before the first step
        last = nil
        link = displayLink(target: self, selector: #selector(tock))
        link?.add(to: .main, forMode: .common)
    }
    @objc private func tock(_ l: CADisplayLink) {
        let dt = last.map { l.targetTimestamp - $0 } ?? l.duration
        last = l.targetTimestamp
        guard window?.isVisible == true else { return settle() }
        step(CGFloat(max(0, min(dt, 1 / 30))))
    }
    func step(_ dt: CGFloat) { at.step(dt); if at.rests() { settle() } else { put() } }
    var resting: Bool { link == nil && !held }
    /// Straight to the end, with only the page you are on left.
    func settle() {
        link?.invalidate(); link = nil
        at.settle()
        for (i, l) in leaves where i != page { l.removeFromSuperview(); leaves[i] = nil }
        put()
    }
    private func put() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        for l in leaves.values {
            let x = CGFloat(l.slot) * Self.stride - at.x
            l.isHidden = abs(x) >= Self.stride - 0.5
            l.layer?.setAffineTransform(CGAffineTransform(translationX: x, y: 0))
            l.layer?.opacity = Float(max(0, 1 - abs(x) / (Self.stride * 0.85)))
        }
        CATransaction.commit()
    }

    // MARK: Two fingers sideways

    private enum Way { case unsure, side, other }
    private var way = Way.other, held = false, gone = CGPoint.zero, from: CGFloat = 0, speed: CGFloat = 0, then: TimeInterval = 0
    /// True when it was for turning the page and not for reading further down.
    func wheel(_ e: NSEvent) -> Bool {
        guard e.hasPreciseScrollingDeltas else { return false }
        if e.phase.contains(.began) { way = .unsure; gone = .zero; speed = 0; then = e.timestamp }
        if !e.momentumPhase.isEmpty { return way == .side }
        if e.phase.contains(.ended) || e.phase.contains(.cancelled) {
            if held { let still = e.timestamp - then > 0.08; release(still ? 0 : speed) }
            return way == .side
        }
        guard way != .other else { return false }
        if way == .unsure {
            gone.x += e.scrollingDeltaX; gone.y += e.scrollingDeltaY
            guard hypot(gone.x, gone.y) > 3 else { return true }
            way = abs(gone.x) > abs(gone.y) * 1.2 ? .side : .other
            if way == .other { return false }
        }
        let dt = max(1 / 240, e.timestamp - then); then = e.timestamp
        speed = speed * 0.6 - e.scrollingDeltaX / CGFloat(dt) * 0.4
        drag(-e.scrollingDeltaX)
        return true
    }
    /// The page goes with your fingers. At either end it gives a little and no more.
    func drag(_ by: CGFloat) {
        if !held {
            held = true
            link?.invalidate(); link = nil; at.v = 0
            let s = here.slot
            for n in [-1, 1] where (0..<count).contains(page + n) { bring(page + n, s + n) }
            from = at.x - CGFloat(s) * Self.stride // caught on its way, it goes on from there
            gone.x = 0
        }
        gone.x += by
        let to = from + gone.x, edge = to < 0 ? page == 0 : page == count - 1
        let x = edge ? 60 * to / (abs(to) + 160) : max(-Self.stride, min(Self.stride, to))
        if Feel.on { at.x = CGFloat(here.slot) * Self.stride + x; put() }
    }
    func release(_ speed: CGFloat) {
        held = false
        let n = gone.x > 120 || gone.x > 12 && speed > 350 ? 1 : gone.x < -120 || gone.x < -12 && speed < -350 ? -1 : 0
        if n != 0, (0..<count).contains(page + n) { Touch.feel(.notch); go(page + n) } else { at.to = CGFloat(here.slot) * Self.stride; if Feel.on { move() } else { settle() } }
        // As fast as it was let go, but never past the page it lands on.
        if link != nil { let left = at.to - at.x; at.v = left > 0 ? max(0, min(speed, at.pull * left)) : min(0, max(speed, at.pull * left)) }
    }
    override func scrollWheel(with event: NSEvent) { if !wheel(event) { super.scrollWheel(with: event) } }
    override func swipe(with event: NSEvent) { if event.deltaX != 0 { turn(event.deltaX < 0 ? 1 : -1) } }

    // MARK: Keys

    override var acceptsFirstResponder: Bool { true }
    override var focusRingType: NSFocusRingType { get { .none } set {} }
    /// The keys come here first. That does not take the keyboard from anyone: the window only has it when you gave it.
    override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); if let window { window.makeFirstResponder(self) } }
    override func keyDown(with event: NSEvent) {
        guard event.modifierFlags.intersection([.command, .control, .option]).isEmpty else { return super.keyDown(with: event) }
        switch event.keyCode {
        case 123: turn(-1)
        case 124: if let chosen, page == 0 { go(chosen + 1) } else { turn(1) }
        case 125, 126: down(event.keyCode == 125 ? 1 : -1)
        case 36, 76: if let chosen, page == 0 { acts.tap(); go(chosen + 1) } else { (next.isHidden ? done : next).performClick(nil) }
        case 53: acts.done()
        default: super.keyDown(with: event)
        }
    }
    private func down(_ n: Int) {
        guard let f = here as? FrontLeaf, !list.isEmpty else { return here.nudge(CGFloat(n) * 80) }
        chosen = max(0, min(list.count - 1, chosen.map { $0 + n } ?? (n > 0 ? 0 : list.count - 1)))
        f.mark(chosen)
    }
}

/// Setting words on a page.
enum Print {
    static func words(_ s: String, _ font: NSFont, _ color: NSColor, gap: CGFloat = 0, _ side: NSTextAlignment = .left) -> NSTextField {
        let t = NSTextField(wrappingLabelWithString: s), p = NSMutableParagraphStyle()
        p.lineSpacing = gap; p.alignment = side; p.lineBreakStrategy = .pushOut
        t.attributedStringValue = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: p])
        t.isSelectable = false
        return t
    }
    /// For reading: the serif that comes with the Mac.
    static func serif(_ size: CGFloat) -> NSFont {
        let f = NSFont.systemFont(ofSize: size)
        return f.fontDescriptor.withDesign(.serif).flatMap { NSFont(descriptor: $0, size: size) } ?? f
    }
    /// Words come up where they are and never travel.
    static func show(_ l: CALayer, over seconds: Double = 0.3, after: Double = 0) {
        guard Stage.moves else { return }
        let a = CABasicAnimation(keyPath: "opacity")
        a.fromValue = 0; a.duration = seconds; a.beginTime = after > 0 ? CACurrentMediaTime() + after : 0
        a.fillMode = .backwards; a.timingFunction = .init(name: .easeOut)
        l.add(a, forKey: "show")
    }
}

/// A line as thin as the screen can draw.
final class Hairline: NSView {
    override func draw(_ dirtyRect: NSRect) { (Touch.firm ? NSColor.secondaryLabelColor : .separatorColor).setFill(); bounds.fill() }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// One page of the booklet. It only scrolls when there is more on it than fits.
class Leaf: NSScrollView {
    final class Ground: NSView { override var isFlipped: Bool { true } }
    let ground = Ground()
    weak var book: Booklet?
    var slot = 0
    /// How far down it is filled.
    private(set) var y: CGFloat = 16
    var first: NSView? { ground.subviews.first }

    init(_ book: Booklet) {
        self.book = book
        super.init(frame: NSRect(x: 0, y: 0, width: Booklet.stride, height: 100))
        wantsLayer = true
        drawsBackground = false; borderType = .noBorder
        automaticallyAdjustsContentInsets = false
        hasVerticalScroller = true; autohidesScrollers = true; scrollerStyle = .overlay
        horizontalScrollElasticity = .none
        documentView = ground
    }
    required init?(coder: NSCoder) { fatalError() }
    override var acceptsFirstResponder: Bool { false }
    override func scrollWheel(with event: NSEvent) { if book?.wheel(event) != true, over { super.scrollWheel(with: event) } }

    @discardableResult func add(_ t: NSTextField, to v: NSView? = nil, x: CGFloat = Booklet.side, width: CGFloat = Booklet.wide, after gap: CGFloat = 0) -> NSTextField {
        y += gap
        let w = width + 4, h = ceil(t.cell!.cellSize(forBounds: NSRect(x: 0, y: 0, width: w, height: 10_000)).height)
        t.frame = NSRect(x: x - 2, y: y, width: w, height: h) // a label keeps two points free on either side
        (v ?? ground).addSubview(t)
        y += h
        return t
    }
    func add(line gap: CGFloat, to v: NSView? = nil) {
        y += gap
        let l = Hairline(frame: NSRect(x: Booklet.side, y: y, width: Booklet.wide, height: 0.5))
        (v ?? ground).addSubview(l)
        y += 0.5
    }
    /// A quiet button lines up with the text by its words, not its edge.
    func put(_ b: NSView, to v: NSView? = nil, x: CGFloat = Booklet.side - 8, y: CGFloat) {
        let v = v ?? ground
        b.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(b)
        NSLayoutConstraint.activate([b.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: x), b.topAnchor.constraint(equalTo: v.topAnchor, constant: y)])
    }
    func skip(_ n: CGFloat) { y += n }
    func back(to n: CGFloat) { y = n }
    /// More on it than fits.
    var over: Bool { y > bounds.height }
    func close() {
        ground.frame = NSRect(x: 0, y: 0, width: Booklet.stride, height: over ? y + 14 : bounds.height)
        verticalScrollElasticity = over ? .allowed : .none
    }
    func nudge(_ n: CGFloat) { scroll(to: contentView.bounds.minY + n) }
    func scroll(to y: CGFloat) {
        let y = max(0, min(ground.frame.height - contentView.bounds.height, y))
        guard Feel.on else { contentView.setBoundsOrigin(NSPoint(x: 0, y: y)); return reflectScrolledClipView(contentView) }
        NSAnimationContext.runAnimationGroup { c in
            c.duration = 0.35; c.timingFunction = .init(controlPoints: 0.2, 0.8, 0.2, 1)
            contentView.animator().setBoundsOrigin(NSPoint(x: 0, y: y))
        } completionHandler: { [weak self] in self.map { $0.reflectScrolledClipView($0.contentView) } }
    }
}

/// All the headlines, the first one large.
final class FrontLeaf: Leaf {
    private var rows: [HeadlineRow] = []
    init(_ book: Booklet, _ list: [Headline], waiting: Bool, read: Set<URL>, now: Date) {
        super.init(book)
        let name = add(Print.words("News", roundedFont(15, .bold), .labelColor))
        name.setAccessibilityRole(.init(rawValue: "AXHeading"))
        let day = Print.words(now.formatted(.dateTime.weekday(.wide).month(.wide).day()), .systemFont(ofSize: 12), .secondaryLabelColor, .right)
        let was = y; back(to: name.frame.minY + 2); add(day, x: Booklet.side + 120, width: Booklet.wide - 120); back(to: was)
        add(line: 9)
        guard !list.isEmpty else {
            add(Print.words(waiting ? "On its way" : "No news today", roundedFont(22, .bold), waiting ? .tertiaryLabelColor : .labelColor), after: 18)
            return
        }
        skip(4)
        for (i, h) in list.enumerated() {
            if i > 0 { add(line: 0) }
            let r = HeadlineRow(h, now: now, lead: i == 0, read: read.contains(h.link)) { [weak book] in book?.go(i + 1) }
            put(r, x: Booklet.side - HeadlineRow.inset, y: y)
            skip(r.high)
            rows.append(r)
        }
    }
    required init?(coder: NSCoder) { fatalError() }
    func mark(_ i: Int?) {
        for (n, r) in rows.enumerated() { r.at = n == i }
        if let i, over { ground.scrollToVisible(rows[i].frame) }
    }
}

/// One headline with its source and its age, set on the page itself. A click tells the rest right here.
final class HeadlineRow: SoftButton {
    static let width: CGFloat = 392, inset: CGFloat = 12, wide = Booklet.wide + 2 * inset
    let high: CGFloat
    private let line: NSAttributedString, from: NSAttributedString, tall: CGFloat, wash = CALayer()
    /// The arrow keys are on it.
    var at = false { didSet { if at != oldValue { feel(near: hot, down: down); if at { NSAccessibility.post(element: self, notification: .focusedUIElementChanged) } } } }
    override var corner: CGFloat { 10 }

    init(_ h: Headline, now: Date, lead: Bool = false, read: Bool = false, press: @escaping () -> Void) {
        let p = NSMutableParagraphStyle(); p.lineSpacing = lead ? 1 : 2; p.lineBreakStrategy = .pushOut
        line = NSAttributedString(string: h.title, attributes: [.font: roundedFont(lead ? h.title.count > 100 ? 19 : 22 : 15, lead ? .bold : .semibold), .foregroundColor: read ? NSColor.secondaryLabelColor : .labelColor, .paragraphStyle: p])
        from = NSAttributedString(string: "\(h.source), \(h.ago(now))", attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor])
        tall = ceil(line.boundingRect(with: NSSize(width: Booklet.wide, height: 1000), options: .usesLineFragmentOrigin).height)
        high = tall + (lead ? 51 : 41)
        super.init(h.title, press: press)
        layer!.addSublayer(wash)
        wash.opacity = 0; wash.cornerRadius = corner
        setAccessibilityLabel("\(h.title). \(from.string)")
        setAccessibilityHelp(read ? "Read" : "Opens the short version")
        size(Self.wide, high)
    }
    required init?(coder: NSCoder) { fatalError() }
    /// The page darkens a touch under the pointer. The words stay as they are.
    override func feel(near: Bool, down: Bool) {
        CATransaction.begin(); CATransaction.setAnimationDuration(down ? 0 : near ? 0.1 : 0.25)
        wash.opacity = down ? 1 : near || at ? 0.6 : 0
        CATransaction.commit()
    }
    override func draw(_ dirtyRect: NSRect) {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        wash.frame = bounds.insetBy(dx: 0, dy: 2)
        wash.backgroundColor = CGColor(gray: Touch.dark(effectiveAppearance) ? 1 : 0, alpha: Touch.dark(effectiveAppearance) ? 0.1 : 0.065)
        CATransaction.commit()
        let pad = (bounds.height - tall - 20) / 2
        line.draw(with: NSRect(x: Self.inset, y: bounds.height - pad - tall, width: Booklet.wide, height: tall), options: .usesLineFragmentOrigin)
        from.draw(at: NSPoint(x: Self.inset, y: pad))
    }
}

/// One story: the headline, who has it, a few sentences, and the rest folded away.
final class StoryLeaf: Leaf {
    let story: Headline
    private let others: [Headline], open: (URL) -> Void, tap: () -> Void
    private let byline: NSTextField
    private var waiting: NSTextField?, body: NSTextField?, more: FoldButton?, extra: NSView?, told: Told?
    private var top: CGFloat = 0

    init(_ book: Booklet, _ h: Headline, now: Date, others: [Headline], open: @escaping (URL) -> Void, tap: @escaping () -> Void) {
        story = h; self.others = others; self.open = open; self.tap = tap
        byline = Print.words("\(h.source), \(h.ago(now))", .systemFont(ofSize: 12), .secondaryLabelColor)
        super.init(book)
        let n = h.title.count
        add(Print.words(h.title, roundedFont(n > 120 ? 20 : n > 75 ? 23 : 27, .bold), .labelColor, gap: 1)).setAccessibilityRole(.init(rawValue: "AXHeading"))
        add(byline, after: 10)
        skip(20)
        top = y
    }
    required init?(coder: NSCoder) { fatalError() }

    /// What there is to say so far. Whatever is on the page already stays as it is. `still` is for a page that is not in view yet.
    func tell(_ t: Told?, still: Bool = false) {
        // Some newsrooms ask for their own words. There is nothing to wait for then.
        let own = Brief.sources(story, others).isEmpty
        if body == nil {
            if own || t != nil { say(t?.brief, still) }
            else if waiting == nil {
                let w = add(Print.words("Making it short…", Print.serif(17), .tertiaryLabelColor))
                back(to: top)
                if let l = w.layer ?? { w.wantsLayer = true; return w.layer }() { Print.show(l, after: 0.5) } // often it is there before that
                waiting = w
            }
        }
        if body != nil, more == nil, let t, t.whole {
            told = t
            // With nothing else to say there is nothing to fold away.
            let b = t.known.isEmpty && others.isEmpty ? full() : FoldButton("More on this") { [weak self] in self?.fold() }
            put(b, y: y + 14); skip(14 + 26)
            more = b
            if !still, let l = b.layer { Print.show(l) }
            close()
        }
    }
    private func say(_ brief: String?, _ still: Bool) {
        waiting?.removeFromSuperview(); waiting = nil
        let s = brief ?? story.gist, none = s.isEmpty
        let b = add(Print.words(none ? "\(story.source) sent only the headline." : s, Print.serif(s.count > 420 ? 15 : 17), none ? .secondaryLabelColor : .labelColor, gap: s.count > 420 ? 5 : 6))
        body = b
        var new: [NSView] = [b]
        if brief != nil { // after the words that are there already, so none of them move
            let x = byline.attributedStringValue.size().width
            let t = Print.words(". Shortened on this Mac", .systemFont(ofSize: 12), .secondaryLabelColor)
            t.frame = NSRect(x: byline.frame.minX + x, y: byline.frame.minY, width: Booklet.wide - x + 4, height: byline.frame.height)
            t.setAccessibilityLabel("Shortened on this Mac")
            ground.addSubview(t)
            new.append(t)
        }
        close()
        if !still { for v in new { v.wantsLayer = true; if let l = v.layer { Print.show(l, over: 0.35) } } }
    }

    private var folded: CGFloat = 0
    private func fold() {
        tap()
        guard let more else { return }
        more.open.toggle()
        if let extra {
            self.extra = nil
            back(to: folded)
            if contentView.bounds.minY > 0 { scroll(to: 0) }
            let gone = { [weak self] in extra.removeFromSuperview(); self?.close(); self?.book?.needsLayout = true }
            guard Stage.moves else { return gone() }
            NSAnimationContext.runAnimationGroup({ $0.duration = 0.12; extra.animator().alphaValue = 0 }, completionHandler: gone)
            return
        }
        folded = y
        let v = Ground(); v.wantsLayer = true
        back(to: 0)
        unfold(v)
        let high = y
        v.frame = NSRect(x: 0, y: folded, width: Booklet.stride, height: high)
        ground.addSubview(v)
        back(to: folded + high)
        extra = v
        close()
        if let l = v.layer { Print.show(l, over: 0.25) }
        // Only as far as it takes to see it, and never past the button you just pressed.
        if over { scroll(to: min(y + 14 - bounds.height, folded - 44)) }
    }
    private func unfold(_ v: NSView) {
        let small = NSFont.systemFont(ofSize: 13)
        func entry(_ name: String, _ text: String, _ link: (String, URL)? = nil) {
            let n = add(Print.words(name, roundedFont(13, .semibold), .labelColor), to: v, after: 14)
            if let link {
                let b = BubbleButton(link.0, filled: false) { [open, tap] in tap(); open(link.1) }
                b.toolTip = "Opens in your browser. The text is free to use under CC BY-SA 4.0."
                put(b, to: v, x: Booklet.side + n.attributedStringValue.size().width + 2, y: n.frame.midY - 12)
            }
            add(Print.words(text, small, .secondaryLabelColor, gap: 2), to: v, after: 2)
        }
        add(line: 8, to: v)
        for k in told?.known ?? [] { entry(k.name, k.text, ("Wikipedia", k.link)) }
        for o in others.prefix(2) { entry(o.source, o.title) }
        // Whose words these are.
        let from = told?.brief == nil ? story.gist.isEmpty ? nil : "In \(story.source)'s own words." : "Shortened from " + Game.list(Brief.sources(story, others).map(\.name)) + "."
        skip(12)
        put(full(), to: v, y: y)
        if let from { let was = y; back(to: was + 5.5); add(Print.words(from, .systemFont(ofSize: 12), .secondaryLabelColor, .right), to: v, x: Booklet.side + 120, width: Booklet.wide - 120); back(to: max(y, was + 26)) } else { skip(26) }
    }
    private func full() -> FoldButton {
        let b = FoldButton("Full article", "arrow.up.right") { [open, tap, story] in tap(); open(story.link) }
        b.toolTip = "Opens in your browser"
        return b
    }
}

/// Words with a small arrow after them: one that turns when what they stand for is open, or one that leads out of the app.
final class FoldButton: SoftButton {
    private var face: QuietFace!
    private let sign: String
    private let arrow = CALayer()
    var open = false { didSet { setAccessibilityExpanded(open); turn() } }
    private var words: NSAttributedString { NSAttributedString(string: title, attributes: [.font: roundedFont(13, .semibold), .foregroundColor: NSColor.labelColor]) }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    init(_ title: String, _ sign: String = "chevron.down", press: @escaping () -> Void) {
        self.sign = sign
        super.init(title, press: press)
        face = QuietFace(in: layer!)
        layer!.addSublayer(arrow)
        if sign == "chevron.down" { setAccessibilityExpanded(false) }
        size(ceil(words.size().width) + 34, 26)
    }
    required init?(coder: NSCoder) { fatalError() }
    private func turn() { arrow.spring(to: open ? CATransform3DMakeRotation(.pi, 0, 0, 1) : CATransform3DIdentity, stiffness: 300, damping: 26) }
    override func draw(_ dirtyRect: NSRect) {
        let k = window?.backingScaleFactor ?? 2, w = words.size()
        face.draw(self, surface: bounds, scale: k) { [words] b in words.draw(at: NSPoint(x: 8, y: b.midY - w.height / 2)) }
        guard let i = symbol(sign, 9, .bold, .secondaryLabelColor) else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        arrow.contentsScale = k
        arrow.bounds = CGRect(origin: .zero, size: i.size)
        arrow.position = CGPoint(x: 8 + w.width + 11, y: bounds.midY - 0.5)
        arrow.contents = Touch.picture(i.size, scale: k) { i.draw(in: $0) }
        CATransaction.commit()
    }
}

/// After the last story. There is no more, and that is the point.
final class EndLeaf: Leaf {
    private let paper = NSImageView(), words: [NSTextField]
    override init(_ book: Booklet) {
        words = [Print.words("That's the news", roundedFont(22, .bold), .labelColor, .center)]
        super.init(book)
        paper.image = Icon.at(92, "paper", small: true)
        paper.setAccessibilityElement(false)
        for w in words { ground.addSubview(w) }
        ground.addSubview(paper)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func close() {
        super.close()
        let mid = (bounds.height / 2 + 12).rounded()
        paper.frame = NSRect(x: (Booklet.stride - 92) / 2, y: mid - 116, width: 92, height: 92)
        words[0].frame = NSRect(x: Booklet.side, y: mid - 4, width: Booklet.wide, height: 28)
    }
}

// MARK: Topics

/// What to follow: a plain list to tick.
final class TopicsList: NSView {
    private final class Ground: NSView { override var isFlipped: Bool { true } }
    override var isFlipped: Bool { true }
    init(_ on: @escaping () -> [Topic], high: CGFloat, toggle: @escaping (Topic) -> Void, done: @escaping () -> Void) {
        super.init(frame: .zero)
        var y: CGFloat = 16
        func add(_ t: NSTextField, _ gap: CGFloat) {
            y += gap
            let h = ceil(t.cell!.cellSize(forBounds: NSRect(x: 0, y: 0, width: Booklet.wide + 4, height: 10_000)).height)
            t.frame = NSRect(x: -2, y: y, width: Booklet.wide + 4, height: h)
            addSubview(t); y += h
        }
        let head = Print.words("Pick your topics", roundedFont(26, .bold), .labelColor); head.setAccessibilityRole(.init(rawValue: "AXHeading"))
        add(head, 0)
        y += 12
        for (i, t) in Topic.allCases.enumerated() {
            if i > 0 { let l = Hairline(frame: NSRect(x: 0, y: y, width: Booklet.wide, height: 0.5)); addSubview(l); y += 0.5 }
            let r = TopicRow(t, on: on().contains(t)) { r in toggle(t); r.on = on().contains(t) }
            r.translatesAutoresizingMaskIntoConstraints = false
            addSubview(r)
            NSLayoutConstraint.activate([r.leadingAnchor.constraint(equalTo: leadingAnchor, constant: -HeadlineRow.inset), r.topAnchor.constraint(equalTo: topAnchor, constant: y)])
            y += TopicRow.high
        }
        add(Print.words("Pip gets stories from the news sites, and looks up who they're about on Wikipedia. Both see an ordinary visit from your Mac, and nothing else about you.", .systemFont(ofSize: 12), .secondaryLabelColor, gap: 2), 14)
        let b = BubbleButton("Done", press: done)
        b.translatesAutoresizingMaskIntoConstraints = false
        addSubview(b)
        NSLayoutConstraint.activate([widthAnchor.constraint(equalToConstant: Booklet.wide), heightAnchor.constraint(equalToConstant: max(high, y + Booklet.foot).rounded()),
                                     b.trailingAnchor.constraint(equalTo: trailingAnchor), b.bottomAnchor.constraint(equalTo: bottomAnchor)])
    }
    required init?(coder: NSCoder) { fatalError() }
}

/// A topic with a tick. As many as you like.
final class TopicRow: SoftButton {
    static let high: CGFloat = 38
    private let wash = CALayer(), tick = CALayer()
    var on: Bool { didSet { guard on != oldValue else { return }; setAccessibilityValue(on ? 1 : 0); mark() } }
    override var corner: CGFloat { 10 }
    init(_ t: Topic, on: Bool, press: @escaping (TopicRow) -> Void) {
        self.on = on
        weak var me: TopicRow?
        super.init(t.title) { me.map(press) }
        me = self
        layer!.addSublayer(wash); layer!.addSublayer(tick)
        wash.opacity = 0; wash.cornerRadius = corner
        setAccessibilityRole(.checkBox); setAccessibilityLabel(t.title); setAccessibilityValue(on ? 1 : 0)
        size(HeadlineRow.wide, Self.high)
        mark(at: 0)
    }
    required init?(coder: NSCoder) { fatalError() }
    private func mark(at seconds: Double = 0.14) {
        CATransaction.begin(); CATransaction.setAnimationDuration(Stage.moves ? seconds : 0)
        tick.opacity = on ? 1 : 0
        CATransaction.commit()
        if seconds > 0 { tick.spring(to: on ? CATransform3DIdentity : CATransform3DMakeScale(0.6, 0.6, 1), stiffness: 420, damping: 26) }
    }
    override func feel(near: Bool, down: Bool) {
        CATransaction.begin(); CATransaction.setAnimationDuration(down ? 0 : near ? 0.1 : 0.25)
        wash.opacity = down ? 1 : near ? 0.6 : 0
        CATransaction.commit()
    }
    override func draw(_ dirtyRect: NSRect) {
        let dark = Touch.dark(effectiveAppearance), t = NSAttributedString(string: title, attributes: [.font: roundedFont(15, .semibold), .foregroundColor: NSColor.labelColor])
        t.draw(at: NSPoint(x: HeadlineRow.inset, y: bounds.midY - t.size().height / 2))
        guard let i = symbol("checkmark", 14, .bold, Look.accentWords) else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        wash.frame = bounds.insetBy(dx: 0, dy: 1)
        wash.backgroundColor = CGColor(gray: dark ? 1 : 0, alpha: dark ? 0.1 : 0.065)
        tick.bounds = CGRect(origin: .zero, size: i.size)
        tick.position = CGPoint(x: bounds.maxX - HeadlineRow.inset - i.size.width / 2, y: bounds.midY)
        tick.contents = Touch.picture(i.size, scale: window?.backingScaleFactor ?? 2) { i.draw(in: $0) }
        CATransaction.commit()
    }
}
