import AppKit

/// What there is to do on a break without leaving Pip. All of it ends by itself.
enum Pastime: String, CaseIterable {
    case walk, stretch, breathe, news, tower, pairs, keepup, letters
    var title: String {
        switch self {
        case .walk: "Walk"; case .stretch: "Stretch"; case .breathe: "Breathe"; case .news: "News"
        case .tower: "Tower"; case .pairs: "Pairs"; case .keepup: "Keep-up"; case .letters: "Five letters"
        }
    }
    var about: String {
        switch self {
        case .walk: "Leave the Mac"; case .stretch: "Two minutes"; case .breathe: "One minute"; case .news: "The short version"
        case .tower: "Stack floors"; case .pairs: "Find two of each"; case .keepup: "Don't drop Pip"; case .letters: "One word a day"
        }
    }
    var icon: String { self == .news ? "paper" : "room-" + rawValue }
    static let away: [Pastime] = [.walk, .stretch, .breathe, .news], games: [Pastime] = [.tower, .pairs, .keepup, .letters]
}

/// One thing to do, as a picture with its name and a word about it.
final class PastimeTile: StandingButton {
    private let icon: String
    static let size = NSSize(width: 92, height: 92)
    override var corner: CGFloat { 18 }
    init(_ p: Pastime, press: @escaping () -> Void) {
        icon = p.icon
        super.init(p.title, says: "\(p.title). \(p.about)", on: false, press: press)
        size(Self.size.width, Self.size.height)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        thing.place(NSRect(x: (bounds.width - 62) / 2, y: 24, width: 62, height: 62), Icon.at(62, icon, small: true).cgImage(forProposedRect: nil, context: nil, hints: nil))
        let a = NSAttributedString(string: title, attributes: [.font: roundedFont(13, .semibold), .foregroundColor: NSColor.labelColor])
        a.draw(at: NSPoint(x: (bounds.width - a.size().width) / 2, y: 5))
    }
}

/// The break page and what is open on it. A game that is going stays the same one when the page around it is made again.
final class BreakRoom {
    private unowned let app: AppDelegate
    private let defaults: UserDefaults
    private(set) var open: Pastime?, view: NSView?
    /// Out for a walk: Pip keeps the spot, and calls a little longer when it is over.
    private(set) var walk: Walk?
    init(app: AppDelegate, defaults: UserDefaults) { self.app = app; self.defaults = defaults }

    /// The page comes up when a break starts.
    var greets: Bool {
        get { defaults.object(forKey: "room.greets") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "room.greets") }
    }

    // MARK: The best so far

    private var bests: [String: Int] { defaults.dictionary(forKey: "room.best") as? [String: Int] ?? [:] }
    func best(_ p: Pastime) -> Int { bests[p.rawValue] ?? 0 }
    /// Pairs is better with fewer turns.
    func done(_ p: Pastime, _ n: Int) {
        let was = best(p)
        guard n > 0, was == 0 || (p == .pairs ? n < was : n > was) else { return }
        defaults.set(bests.merging([p.rawValue: n]) { $1 }, forKey: "room.best")
    }
    private var day: Int { Calendar.current.ordinality(of: .day, in: .era, for: Daily.day(app.game.now(), .current)) ?? 0 }
    var letters: Letters {
        let kept = defaults.dictionary(forKey: "room.letters"), today = kept?["day"] as? Int == day
        return Letters(Letters.of(day), tries: today ? kept?["tries"] as? [String] ?? [] : [])
    }

    // MARK: Opening one

    func enter(_ p: Pastime) -> NSView {
        if open == p, let view { return view }
        leave()
        open = p
        let v: NSView
        switch p {
        case .tower: let t = TowerView(); t.friend = Pip.picture(.cheer, app.game.wearing); v = game(t, p)
        case .keepup: let k = KeepUpView(); k.friend = Pip.picture(.happy, app.game.wearing.filter { Gift.of($0)?.spot == .skin || $0.hasPrefix("tone-") }); v = game(k, p)
        case .pairs: v = game(PairsView { [app] in Self.six(app.game) }, p)
        case .letters:
            let l = LettersView(letters)
            l.onTry = { [weak self] t in guard let self else { return }; defaults.set(["day": day, "tries": t] as [String: Any], forKey: "room.letters") }
            v = game(l, p)
        case .stretch: v = Guide(Guide.stretches, pip: friend(.happy), play: { [app] in app.sounds.play($0) })
        case .breathe: v = Guide(Guide.breaths, pip: friend(.rest), play: { [app] in app.sounds.play($0) })
        case .walk:
            let w = Walk(hands: app.carrier.hands, now: { [app] in app.model.ticks.now() })
            walk = w
            v = WalkView(w, pip: friend(.rest))
        case .news: v = NSView()
        }
        view = v
        return v
    }
    func leave() {
        (view as? GameView)?.run(false); (view as? Guide)?.stop(); (view as? WalkView)?.stop()
        open = nil; view = nil; walk = nil
    }
    private func game(_ g: GameView, _ p: Pastime) -> GameView {
        g.best = best(p)
        g.play = { [app] in app.sounds.play($0) }
        g.mayStart = { [weak app] in app?.resting ?? false }
        g.onDone = { [weak self, weak g] n in guard let self else { return }; done(p, n); g?.best = best(p) }
        return g
    }
    private func friend(_ m: Mood) -> PipView { PipView(m, app.game.wearing, side: 150) { [app] in app.sounds.play(.pip) } }
    /// Six buildings that look nothing alike, your own first.
    private static func six(_ g: Game) -> [String] {
        var out: [String] = []
        for i in g.town.map(\.icon).shuffled() + ["home", "school", "lighthouse", "cinema", "castle", "balloon", "shop", "gym"].shuffled() where !out.contains(i) && out.count < 6 { out.append(i) }
        return out
    }
}

// MARK: Stretch and breathe

/// A few steps, one after the other, with Pip doing them too. It goes on by itself, and a click goes on sooner.
final class Guide: NSView {
    struct Step: Equatable { var words: String, about: String, seconds: Double, move: Move?, big: CGFloat = 1 }
    static let stretches = [
        Step(words: "Reach for the ceiling", about: "As tall as you get", seconds: 20, move: .stretch),
        Step(words: "Roll your shoulders", about: "Slowly, backwards", seconds: 20, move: .roll),
        Step(words: "Ear to shoulder", about: "One side, then the other", seconds: 20, move: .sway),
        Step(words: "Open and close your hands", about: "They typed all of that", seconds: 15, move: .puff),
        Step(words: "Look out of a window", about: "Find the farthest thing you can see", seconds: 20, move: .peek),
        Step(words: "Stand up and shake it out", about: "All of you", seconds: 15, move: .shake),
    ]
    /// In for four, hold for four, out for six. Four times.
    static let breaths = (0..<4).flatMap { i in [
        Step(words: "Breathe in", about: i == 0 ? "Through your nose" : "", seconds: 4, move: nil, big: 1.16),
        Step(words: "Hold", about: "", seconds: 4, move: nil, big: 1.16),
        Step(words: "Breathe out", about: i == 0 ? "Longer than you took it in" : "", seconds: 6, move: nil, big: 0.92),
    ] }
    let steps: [Step]
    private(set) var at = 0, left: Double, over = false
    private let pip: PipView, words = NSTextField(labelWithString: ""), about = NSTextField(labelWithString: ""), track = CALayer(), bar = CALayer()
    private var timer: Timer?, last = 0.0, moved = 0.0
    private let play: (Sfx) -> Void

    init(_ steps: [Step], pip: PipView, play: @escaping (Sfx) -> Void) {
        self.steps = steps; self.pip = pip; self.play = play
        left = steps[0].seconds
        super.init(frame: NSRect(x: 0, y: 0, width: 380, height: 300))
        wantsLayer = true
        widthAnchor.constraint(equalToConstant: 380).isActive = true
        heightAnchor.constraint(equalToConstant: 300).isActive = true
        pip.translatesAutoresizingMaskIntoConstraints = true
        pip.setFrameOrigin(NSPoint(x: (380 - pip.frame.width) / 2, y: 116))
        addSubview(pip)
        for (l, size, y) in [(words, CGFloat(22), CGFloat(56)), (about, 14, 32)] {
            l.font = roundedFont(size, size > 20 ? .bold : .medium); l.alignment = .center
            l.frame = NSRect(x: 0, y: y, width: 380, height: size * 1.45)
            addSubview(l)
        }
        about.textColor = .secondaryLabelColor
        track.frame = CGRect(x: 90, y: 10, width: 200, height: 5); track.cornerRadius = 2.5
        bar.cornerRadius = 2.5; bar.anchorPoint = .zero
        track.addSublayer(bar); layer!.addSublayer(track)
        tell()
    }
    required init?(coder: NSCoder) { fatalError() }
    override var mouseDownCanMoveWindow: Bool { false }
    private var whole: Double { steps.reduce(0) { $0 + $1.seconds } }

    private func tell() {
        words.stringValue = over ? "There" : steps[at].words
        about.stringValue = over ? "That's better" : steps[at].about
        // Pip breathes along.
        guard steps[at].move == nil, Feel.on, !over else { return }
        CATransaction.begin(); CATransaction.setAnimationDuration(steps[at].seconds); CATransaction.setAnimationTimingFunction(.init(name: .easeInEaseOut))
        let k = steps[at].big, w = pip.bounds.width, h = pip.bounds.height
        pip.layer?.setAffineTransform(CGAffineTransform(translationX: w / 2 * (1 - k), y: h * 0.4 * (1 - k)).scaledBy(x: k, y: k))
        CATransaction.commit()
    }
    func pass(_ dt: Double) {
        guard !over else { return }
        left -= dt; moved += dt
        if let m = steps[at].move, moved > 3.2 { moved = 0; if Feel.on { pip.finish(.small(m)) } }
        if left <= 0 { next() }
        let gone = steps[..<at].reduce(0) { $0 + $1.seconds } + (over ? 0 : steps[at].seconds - left)
        CATransaction.begin(); CATransaction.setDisableActions(true)
        track.backgroundColor = NSColor(white: Touch.dark(effectiveAppearance) ? 1 : 0, alpha: 0.1).cgColor; bar.backgroundColor = accent.cgColor
        bar.bounds = CGRect(x: 0, y: 0, width: 200 * (over ? 1 : gone / whole), height: 5)
        CATransaction.commit()
    }
    func next() {
        guard !over else { return }
        if at + 1 == steps.count { over = true; stop(); play(.land); pip.mood = .happy; if Feel.on { pip.layer?.setAffineTransform(.identity); pip.lap() } } else {
            at += 1; left = steps[at].seconds; moved = 2.6
            if steps[at].move != nil { play(.tap) }
        }
        tell()
    }
    func stop() { timer?.invalidate(); timer = nil }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        stop()
        guard window != nil, !over else { return }
        last = ProcessInfo.processInfo.systemUptime; moved = 2.4
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self else { return }
            let now = ProcessInfo.processInfo.systemUptime
            pass(min(1, now - last)); last = now
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        pass(0)
    }
    override func mouseDown(with event: NSEvent) { if steps[at].move != nil { next() } }
}

// MARK: Walk

/// Whether someone who went for a walk has really left, and for how long. It goes by the mouse and the keys, and by nothing else.
final class Walk {
    private let hands: Hands, now: () -> Double
    private let from: Double
    /// Since when nobody has touched the Mac. Nil while someone is here.
    private(set) var left: Double?
    /// How long the walk took, once they are back.
    private(set) var took: Double?
    static let gone = 45.0
    init(hands: Hands, now: @escaping () -> Double) { self.hands = hands; self.now = now; from = now() }
    var idle: Double { min(hands.moved, hands.pressed) }
    var out: Bool { left != nil }
    /// Asked every few seconds.
    func look() {
        let i = min(idle, now() - from)
        if left == nil { if i >= Self.gone { left = now() - i; took = nil } } else if i < 8, let l = left { took = now() - l - i; left = nil }
    }
    var words: (String, String) {
        let p = Persona.now.script
        if out { return ("Out for a walk", "") }
        if let took { let m = Int((took / 60).rounded()); return ("There you are.", m < 1 ? "" : m == 1 ? "You were out for a minute." : "You were out for \(m) minutes.") }
        return now() - from < 60 ? ("Off you go", "I'll call when it's time.") : ("Still here?", p.walk)
    }
}
final class WalkView: NSView {
    private let walk: Walk, pip: PipView, words = NSTextField(labelWithString: ""), about = NSTextField(labelWithString: "")
    private var timer: Timer?
    init(_ w: Walk, pip: PipView) {
        walk = w; self.pip = pip
        super.init(frame: NSRect(x: 0, y: 0, width: 380, height: 260))
        widthAnchor.constraint(equalToConstant: 380).isActive = true
        heightAnchor.constraint(equalToConstant: 260).isActive = true
        pip.translatesAutoresizingMaskIntoConstraints = true
        pip.setFrameOrigin(NSPoint(x: (380 - pip.frame.width) / 2, y: 88))
        addSubview(pip)
        for (l, size, y) in [(words, CGFloat(26), CGFloat(36)), (about, 14, 10)] {
            l.font = roundedFont(size, size > 20 ? .bold : .medium); l.alignment = .center
            l.frame = NSRect(x: 0, y: y, width: 380, height: size * 1.4)
            addSubview(l)
        }
        about.textColor = .secondaryLabelColor
        tell()
    }
    required init?(coder: NSCoder) { fatalError() }
    func tell() {
        walk.look()
        let (a, b) = walk.words
        if words.stringValue != a { words.stringValue = a }
        if about.stringValue != b { about.stringValue = b }
        let m: Mood = walk.out ? .wait : walk.took == nil ? .rest : .cheer
        if pip.mood != m { pip.mood = m; if m == .cheer, Feel.on { pip.hop() } }
    }
    func stop() { timer?.invalidate(); timer = nil }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        stop()
        guard window != nil else { return }
        let t = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.tell() }
        RunLoop.main.add(t, forMode: .common); timer = t
    }
}
