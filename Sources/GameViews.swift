import AppKit

/// A game on the break page: a rounded field with something to do in it. It moves only while it is played, and stops when nobody can see it.
class GameView: NSView {
    static let size = NSSize(width: 380, height: 300)
    let field = CALayer()
    private let line = NSTextField(labelWithString: ""), under = NSTextField(labelWithString: "")
    private var link: CADisplayLink?, last: CFTimeInterval?
    /// Told once at the end of a round, with what it came to.
    var onDone: (Int) -> Void = { _ in }
    var play: (Sfx) -> Void = { _ in }
    /// A round that is going can be finished after the break. Another one can not.
    var mayStart: () -> Bool = { true }
    /// The best so far, for the words. 0 is none yet.
    var best = 0
    override var isFlipped: Bool { false }
    override var acceptsFirstResponder: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var focusRingType: NSFocusRingType { get { .none } set {} }

    init(high: CGFloat = GameView.size.height) {
        super.init(frame: NSRect(x: 0, y: 0, width: Self.size.width, height: high))
        wantsLayer = true
        widthAnchor.constraint(equalToConstant: Self.size.width).isActive = true
        heightAnchor.constraint(equalToConstant: high).isActive = true
        field.frame = bounds; field.cornerRadius = 22; field.cornerCurve = .continuous; field.masksToBounds = true
        layer!.addSublayer(field)
        for (l, size, y) in [(line, CGFloat(17), high - 38), (under, 12, high - 56)] {
            l.font = roundedFont(size, .bold); l.alignment = .center; l.textColor = .labelColor
            l.frame = NSRect(x: 10, y: y, width: bounds.width - 20, height: size * 1.4)
            l.wantsLayer = true; l.layer!.zPosition = 50
            addSubview(l)
        }
        under.font = roundedFont(12, .medium); under.textColor = .secondaryLabelColor
        setAccessibilityElement(true); setAccessibilityRole(.group)
    }
    required init?(coder: NSCoder) { fatalError() }

    func say(_ s: String, _ small: String = "") {
        line.stringValue = s; under.stringValue = small
        setAccessibilityLabel([s, small].filter { !$0.isEmpty }.joined(separator: ". "))
    }
    var said: (String, String) { (line.stringValue, under.stringValue) }
    /// Called on every frame while it runs.
    func pass(_ dt: Double) {}
    /// A click on the field, or the space bar.
    func tap(_ p: NSPoint) {}
    func again() {}
    var over: Bool { false }

    func run(_ on: Bool) {
        if on, link == nil, window != nil {
            last = nil
            link = displayLink(target: self, selector: #selector(tick))
            link?.add(to: .main, forMode: .common)
        } else if !on { link?.invalidate(); link = nil }
    }
    var running: Bool { link != nil }
    @objc private func tick(_ l: CADisplayLink) {
        guard window?.occlusionState.contains(.visible) == true else { last = nil; return }
        defer { last = l.timestamp }
        guard let last else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        pass(l.timestamp - last)
        CATransaction.commit()
    }
    override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); if window == nil { run(false) } else { dress(); woke() } }
    /// It is on a page again.
    func woke() {}
    override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); dress() }
    var dark: Bool { Touch.dark(effectiveAppearance) }
    func dress() { CATransaction.begin(); CATransaction.setDisableActions(true); field.backgroundColor = Look.color(dark ? 0x26262B : 0xF2F4F7).cgColor; CATransaction.commit() }

    override func mouseDown(with event: NSEvent) { window?.makeFirstResponder(self); tap(convert(event.locationInWindow, from: nil)) }
    override func keyDown(with event: NSEvent) {
        if event.charactersIgnoringModifiers == " ", !event.isARepeat { tap(NSPoint(x: CGFloat.nan, y: 0)) } else { super.keyDown(with: event) }
    }
    override func accessibilityPerformPress() -> Bool { tap(NSPoint(x: CGFloat.nan, y: 0)); return true }
    func record(_ n: Int, _ what: String) -> String { n > best && best > 0 ? Persona.now.script.best : best > 0 ? "Your best is \(max(best, n))" : what }
}

/// A flat-lit picture of something for a game, made once.
private func pane(_ r: CGRect, _ color: Int, _ round: CGFloat = 5) -> StillLayer {
    let l = StillLayer()
    l.frame = r; l.backgroundColor = Look.color(color).cgColor; l.cornerRadius = round
    return l
}

// MARK: Tower

final class TowerView: GameView {
    private(set) var game = Tower()
    private let world = CALayer(), moving = CALayer(), pip = CALayer()
    private static let floor: CGFloat = 26, ground: CGFloat = 34, colors = [0xFA6E7A, 0xF7B267, 0xF6D860, 0x8CC98B, 0x6FB7D8, 0x8E9BE0, 0xC993D6]
    override var over: Bool { game.over }

    init() {
        super.init()
        world.frame = bounds
        field.addSublayer(world)
        pip.contentsGravity = .resizeAspect
        again()
    }
    required init?(coder: NSCoder) { fatalError() }
    /// Who sits on top once it stands.
    var friend: NSImage? { didSet { pip.contents = friend } }

    override func again() {
        game = Tower()
        CATransaction.begin(); CATransaction.setDisableActions(true)
        world.sublayers?.forEach { $0.removeFromSuperlayer() }
        world.sublayerTransform = CATransform3DIdentity
        let land = pane(CGRect(x: -20, y: -60, width: bounds.width + 40, height: 60 + Self.ground), 0x9CC97A, 0)
        world.addSublayer(land)
        world.addSublayer(built(game.floors[0], 0))
        world.addSublayer(moving)
        next()
        CATransaction.commit()
        say("Tower", "Click or press Space to set a floor down")
        if window != nil { run(true) }
    }
    override func woke() { if !game.over { run(true) } }

    private func built(_ f: Tower.Floor, _ n: Int) -> CALayer {
        let w = CGFloat(f.wide), l = CALayer()
        l.frame = CGRect(x: bounds.midX + CGFloat(f.x) - w / 2, y: Self.ground + CGFloat(n) * Self.floor, width: w, height: Self.floor)
        paint(l, w, n)
        return l
    }
    /// A floor with its windows and a lighter line along the top.
    private func paint(_ l: CALayer, _ w: CGFloat, _ n: Int) {
        l.sublayers?.forEach { $0.removeFromSuperlayer() }
        l.addSublayer(pane(CGRect(x: 0, y: 0.5, width: w, height: Self.floor - 1), Self.colors[n % Self.colors.count], 4))
        let edge = pane(CGRect(x: 0, y: Self.floor - 5, width: w, height: 4.5), 0xFFFFFF, 3); edge.opacity = 0.35
        l.addSublayer(edge)
        let many = max(0, Int((w - 8) / 18)), start = (w - CGFloat(many) * 18 + 8) / 2
        for i in 0..<many { l.addSublayer(pane(CGRect(x: start + CGFloat(i) * 18, y: 6, width: 10, height: 11), 0xFFF6DC, 2.5)) }
    }
    private func next() {
        let w = CGFloat(game.top.wide)
        moving.bounds = CGRect(x: 0, y: 0, width: w, height: Self.floor)
        paint(moving, w, game.floors.count)
        place()
    }
    private func place() { moving.position = CGPoint(x: bounds.midX + CGFloat(game.swing), y: Self.ground + (CGFloat(game.floors.count) + 0.5) * Self.floor + 16) }

    override func pass(_ dt: Double) { game.pass(dt); place() }
    override func tap(_ p: NSPoint) {
        guard !game.over else { if mayStart() { again() }; return }
        let n = game.floors.count, how = game.drop()
        CATransaction.begin(); CATransaction.setDisableActions(true)
        if let c = game.cut { fall(built(c, n)) }
        if how == .missed {
            moving.removeFromSuperlayer(); run(false)
            sit()
            CATransaction.commit()
            play(.reject)
            say(game.count == 1 ? "1 floor" : "\(game.count) floors", record(game.count, "Click to build another"))
            return onDone(game.count)
        }
        let f = built(game.top, n)
        world.insertSublayer(f, below: moving)
        if Feel.on {
            let a = CASpringAnimation(keyPath: "position.y"); a.fromValue = f.position.y + 16; a.toValue = f.position.y; a.stiffness = 900; a.damping = 26; a.duration = 0.35
            f.add(a, forKey: "land")
        }
        if how == .neat { glow(f) }
        next()
        CATransaction.commit()
        play(how == .neat ? .land : .tap)
        say("\(game.count)", "")
        climb()
    }
    /// The view goes up with it.
    private func climb() {
        let up = max(0, CGFloat(game.floors.count) * Self.floor + Self.ground - 170)
        CATransaction.begin(); CATransaction.setAnimationDuration(Feel.on ? 0.3 : 0)
        world.sublayerTransform = CATransform3DMakeTranslation(0, -up, 0)
        CATransaction.commit()
    }
    private func glow(_ l: CALayer) {
        guard Feel.on else { return }
        let g = pane(l.bounds, 0xFFFFFF, 4); l.addSublayer(g); g.opacity = 0
        let a = CABasicAnimation(keyPath: "opacity"); a.fromValue = 0.8; a.toValue = 0; a.duration = 0.4; g.add(a, forKey: "glow")
    }
    private func fall(_ l: CALayer) {
        world.addSublayer(l)
        l.opacity = 0
        guard Feel.on else { return l.removeFromSuperlayer() }
        let y = CABasicAnimation(keyPath: "position.y"), o = CABasicAnimation(keyPath: "opacity"), r = CABasicAnimation(keyPath: "transform.rotation.z"), all = CAAnimationGroup()
        y.byValue = -220; o.fromValue = 1; o.toValue = 0; r.toValue = l.position.x > bounds.midX ? -1.2 : 1.2
        all.animations = [y, o, r]; all.duration = 0.7; all.timingFunction = .init(name: .easeIn)
        l.add(all, forKey: "fall")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { l.removeFromSuperlayer() }
    }
    private func sit() {
        guard game.count > 0 else { return }
        pip.frame = CGRect(x: bounds.midX + CGFloat(game.top.x) - 27, y: Self.ground + CGFloat(game.floors.count) * Self.floor - 7, width: 54, height: 54)
        world.addSublayer(pip)
    }
}

// MARK: Pairs

final class PairsView: GameView {
    private(set) var game: Pairs
    private var cards: [CALayer] = [], fronts: [CALayer] = [], shut: DispatchWorkItem?
    private let pictures: () -> [String]
    private static let card = NSSize(width: 74, height: 70), gap: CGFloat = 10
    override var over: Bool { game.over }

    init(pictures: @escaping () -> [String]) {
        self.pictures = pictures
        game = Pairs(pictures())
        super.init(high: 322)
        lay()
    }
    required init?(coder: NSCoder) { fatalError() }

    override func again() { shut?.cancel(); game = Pairs(pictures()); lay() }
    private func place(_ i: Int) -> CGRect {
        let c = Self.card, g = Self.gap, left = (bounds.width - 4 * c.width - 3 * g) / 2
        return CGRect(x: left + CGFloat(i % 4) * (c.width + g), y: 14 + CGFloat(2 - i / 4) * (c.height + g), width: c.width, height: c.height)
    }
    private func lay() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        cards.forEach { $0.removeFromSuperlayer() }; cards = []; fronts = []
        for i in game.cards.indices {
            let l = CALayer(), front = CALayer()
            l.frame = place(i); l.cornerRadius = 14; l.cornerCurve = .continuous
            front.frame = l.bounds.insetBy(dx: 9, dy: 7); front.contentsGravity = .resizeAspect
            front.contents = Icon.at(56, game.cards[i]).cgImage(forProposedRect: nil, context: nil, hints: nil)
            l.addSublayer(front); field.addSublayer(l)
            cards.append(l); fronts.append(front)
        }
        CATransaction.commit()
        show()
        say("Pairs", "Find two of each")
    }
    override func dress() { super.dress(); if !cards.isEmpty { show() } }
    private func show() {
        CATransaction.begin(); CATransaction.setAnimationDuration(Feel.on ? 0.18 : 0)
        for (i, l) in cards.enumerated() {
            let open = game.found.contains(i) || game.up.contains(i)
            l.backgroundColor = open ? Look.color(dark ? 0x3A3A41 : 0xFFFFFF).cgColor : accent.cgColor
            l.opacity = game.found.contains(i) ? 0.55 : 1
            fronts[i].opacity = open ? 1 : 0
            l.borderWidth = 0.5; l.borderColor = NSColor(white: dark ? 1 : 0, alpha: 0.12).cgColor
        }
        CATransaction.commit()
    }
    func turn(_ i: Int) {
        shut?.cancel()
        let how = game.turn(i)
        guard how != .no else { return }
        play(how == .pair ? .land : .tap)
        show()
        say(game.turns == 0 ? "Pairs" : game.turns == 1 ? "1 turn" : "\(game.turns) turns")
        setAccessibilityLabel("\(i / 4 + 1), \(i % 4 + 1): \(Game.building(named: game.cards[i]))")
        if game.over {
            say("All of them, in \(game.turns) turns", game.turns < best && best > 0 ? Persona.now.script.best : best > 0 ? "Your best is \(min(best, game.turns))" : "Click to play again")
            return onDone(game.turns)
        }
        if how == .miss {
            let w = DispatchWorkItem { [weak self] in self?.game.close(); self?.show() }
            shut = w; DispatchQueue.main.asyncAfter(deadline: .now() + 1.1, execute: w)
        }
    }
    override func tap(_ p: NSPoint) {
        if game.over { if mayStart() { again() }; return }
        guard !p.x.isNaN else { return }
        if let i = game.cards.indices.first(where: { place($0).insetBy(dx: -4, dy: -4).contains(p) }) { turn(i) }
    }
}

// MARK: Keep-up

final class KeepUpView: GameView {
    private(set) var game = KeepUp()
    private let ball = CALayer(), shade = CALayer()
    override var over: Bool { game.over }
    /// Pip as he is now, without what might fall off.
    var friend: NSImage? { didSet { ball.contents = friend } }

    init() {
        super.init()
        shade.contents = Touch.ground
        for l in [shade, ball] { field.addSublayer(l) }
        ball.contentsGravity = .resizeAspect
        again()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func again() {
        game = KeepUp()
        say("Keep-up", "Click under Pip to keep him in the air")
        place()
        if window != nil { run(true) }
    }
    override func woke() { if !game.over { run(true) } }
    private func place() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        let s = CGFloat(KeepUp.size) * 2.35
        ball.bounds = CGRect(x: 0, y: 0, width: s, height: s); ball.position = CGPoint(x: game.x, y: game.y)
        ball.setAffineTransform(CGAffineTransform(rotationAngle: -CGFloat(game.turn)))
        let far = CGFloat(max(0, game.y - KeepUp.size)) / 260, w = 78 * (1 - far * 0.45)
        shade.frame = CGRect(x: CGFloat(game.x) - w / 2, y: 1, width: w, height: 13); shade.opacity = Float(0.9 - far * 0.6)
        CATransaction.commit()
    }
    override func pass(_ dt: Double) {
        game.pass(dt); place()
        guard game.over else { return }
        run(false)
        play(.land)
        say(game.count == 1 ? "1 in a row" : "\(game.count) in a row", record(game.count, "Click to go again"))
        onDone(game.count)
    }
    override func tap(_ p: NSPoint) {
        if game.over { if mayStart() { again() }; return }
        // Space is a tap right under him.
        guard game.tap(p.x.isNaN ? game.x : p.x, p.x.isNaN ? game.y - 20 : p.y) else { return }
        play(.pip)
        say("\(game.count)")
    }
}

// MARK: Five letters

final class LettersView: GameView {
    private(set) var game: Letters
    /// Whether something is a word. The Mac's own dictionary knows.
    var known: (String) -> Bool = { w in NSSpellChecker.shared.checkSpelling(of: w, startingAt: 0, language: "en", wrap: false, inSpellDocumentWithTag: 0, wordCount: nil).location == NSNotFound }
    /// What was tried so far, to keep for later today.
    var onTry: ([String]) -> Void = { _ in }
    private static let box: CGFloat = 34, gap: CGFloat = 5, rows = ["qwertyuiop", "asdfghjkl", "↩zxcvbnm⌫"]
    override var over: Bool { game.over }

    init(_ game: Letters) {
        self.game = game
        super.init(high: 432)
        field.isHidden = true
        setAccessibilityRole(.textField)
        tell()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func dress() { needsDisplay = true }

    private func tell() {
        let left = Letters.goes - game.tries.count
        say(game.found ? ["In one. How?", "In two", "In three", "In four", "In five", "In six. Phew"][game.tries.count - 1] : game.over ? "It was “\(game.word)”" : "Five letters",
            game.over ? "A new word tomorrow" : game.tries.isEmpty ? "One word a day. Type a guess and press Return" : left == 1 ? "One go left" : "\(left) goes left")
        needsDisplay = true
    }
    private func color(_ m: Letters.Mark?) -> NSColor {
        switch m { // told apart by how light they are as well
        case .right: Look.color(dark ? 0x3E9C63 : 0x2E8653)
        case .near: Look.color(dark ? 0xD9A93A : 0xF0BE4B)
        case .no: Look.color(dark ? 0x4A4A50 : 0x8A8C93)
        case nil: Look.color(dark ? 0x3A3A41 : 0xFFFFFF)
        }
    }
    private func ink(_ m: Letters.Mark?) -> NSColor { m == .near ? Look.color(0x3B2A05) : m == nil ? .labelColor : .white }
    private func key(_ r: Int, _ i: Int) -> NSRect {
        let row = Array(Self.rows[r]), w: CGFloat = 31, g: CGFloat = 5, extra: CGFloat = r == 2 ? 18 : 0
        let whole = CGFloat(row.count) * (w + g) - g + extra * 2, x = (bounds.width - whole) / 2 + CGFloat(i) * (w + g) + (i > 0 ? extra : 0)
        return NSRect(x: x, y: 88 - CGFloat(r) * 42, width: w + (i == 0 || i == row.count - 1 ? extra : 0), height: 37)
    }
    override func draw(_ dirtyRect: NSRect) {
        func put(_ s: String, _ r: NSRect, _ size: CGFloat, _ fill: NSColor, _ word: NSColor, line: Bool) {
            let p = NSBezierPath(roundedRect: r.insetBy(dx: 0.5, dy: 0.5), xRadius: 8, yRadius: 8)
            fill.setFill(); p.fill()
            if line { NSColor(white: dark ? 1 : 0, alpha: 0.16).setStroke(); p.stroke() }
            NSAttributedString(string: s, attributes: [.font: roundedFont(size, .bold), .foregroundColor: word]).center(in: r)
        }
        let b = Self.box, g = Self.gap, left = (bounds.width - 5 * b - 4 * g) / 2
        for row in 0..<Letters.goes {
            let done = row < game.tries.count, w = Array(done ? game.tries[row] : row == game.tries.count ? game.typed : ""), marks = done ? Letters.marks(game.tries[row], game.word) : []
            for i in 0..<5 {
                let m = done ? marks[i] : nil
                put(i < w.count ? String(w[i]).uppercased() : "", NSRect(x: left + CGFloat(i) * (b + g), y: 336 - CGFloat(row) * (b + g), width: b, height: b), 17, color(m), ink(m), line: m == nil)
            }
        }
        let keys = game.keys
        for (r, row) in Self.rows.enumerated() { for (i, c) in row.enumerated() { let m = keys[c]; put(String(c).uppercased(), key(r, i), 14, color(m), ink(m), line: m == nil) } }
    }

    func press(_ c: Character) {
        guard !game.over else { return }
        switch c {
        case "⌫": game.back(); play(.down)
        case "↩":
            switch game.go(known) {
            case .short: play(.reject); say("Five letters", "It needs all five")
            case .unknown: play(.reject); say("Five letters", "I don't know that one")
            case .tried: play(.reject); say("Five letters", "You tried that one")
            case .fine:
                onTry(game.tries); tell()
                let word = game.tries.last!, said = zip(word, Letters.marks(word, game.word)).map { "\($0): \($1 == .right ? "right place" : $1 == .near ? "in the word" : "no")" }
                NSAccessibility.post(element: self, notification: .announcementRequested, userInfo: [.announcement: said.joined(separator: ", "), .priority: NSAccessibilityPriorityLevel.high.rawValue])
                play(game.over ? .land : .tap)
                if game.over { onDone(game.found ? game.tries.count : 0) }
            }
        default: game.type(c); play(.up)
        }
        needsDisplay = true
    }
    override func tap(_ p: NSPoint) {
        guard !p.x.isNaN else { return }
        for (r, row) in Self.rows.enumerated() { for (i, c) in row.enumerated() where key(r, i).insetBy(dx: -2, dy: -2).contains(p) { return press(c) } }
    }
    override func keyDown(with event: NSEvent) {
        guard event.modifierFlags.intersection([.command, .control]).isEmpty else { return super.keyDown(with: event) }
        switch event.keyCode {
        case 36, 76: press("↩")
        case 51: press("⌫")
        default: if let c = event.characters?.lowercased().first, c.isLetter, c.isASCII { press(c) } else { super.keyDown(with: event) }
        }
    }
    override func accessibilityValue() -> Any? { game.typed }
}
