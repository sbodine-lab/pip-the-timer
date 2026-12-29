import AppKit

/// The themes that show the time as something that happens: lights in a city, a record, a train. Each is one idea, drawn flat and
/// low enough that the time can be read over it. Nothing moves but what the time moves.
final class BigIdea: CALayer {
    private let a = StillShape(), b = StillShape(), c = StillShape(), d = StillShape(), dot = StillLayer()
    static let themes: Set<Theme> = [.skyline, .coldbrew, .vinyl, .ticker, .notebook, .gameday, .neon, .nighttrain]

    override init() { super.init(); for l in [a, b, c, d, dot] { addSublayer(l) } }
    override init(layer: Any) { super.init(layer: layer) }
    required init?(coder: NSCoder) { fatalError() }
    override func action(forKey event: String) -> CAAction? { nil }

    /// `left` is the part of the time that is still there, `on` whether there is a time at all.
    func draw(_ theme: Theme, _ s: CGSize, left: CGFloat, on: Bool, finished: Bool, busy: Bool = false) {
        isHidden = finished || !Self.themes.contains(theme)
        guard !isHidden, s.width > 4, s.height > 4 else { return }
        for l in [a, b, c, d] { l.path = nil; l.fillColor = nil; l.strokeColor = nil; l.lineWidth = 0; l.opacity = 1; l.strokeEnd = 1; l.lineCap = .round; l.lineJoin = .round; l.lineDashPattern = nil; l.shadowOpacity = 0 }
        dot.isHidden = true
        let w = s.width, h = s.height, gone = on ? 1 - left : 0.27, p = theme.paint
        func fill(_ l: StillShape, _ color: Int, _ path: CGPath, _ alpha: Float = 1) { l.path = path; l.fillColor = Look.color(color).cgColor; l.opacity = alpha }
        func line(_ l: StillShape, _ color: Int, _ path: CGPath, _ wide: CGFloat, _ alpha: Float = 1) { l.path = path; l.strokeColor = Look.color(color).cgColor; l.lineWidth = wide; l.opacity = alpha }
        switch theme {
        case .skyline:
            // Every bit of the time that is gone has put on another light.
            let (city, windows) = Self.city(s), lit = Int((gone * CGFloat(windows.count)).rounded(.down)), dark = CGMutablePath(), bright = CGMutablePath()
            for (i, r) in windows.enumerated() { (i < lit ? bright : dark).addRect(r) }
            fill(a, p.left, city); fill(b, 0x1B2748, dark); fill(c, 0xF2C46D, bright)
        case .coldbrew:
            // The glass is full, and it is drunk as the time goes. The ice comes down with it.
            let y = h * (on ? 0.06 + 0.86 * left : 0.7), ice = h * 0.17, cubes = CGMutablePath()
            fill(a, p.left, CGPath(rect: CGRect(x: 0, y: 0, width: w, height: y), transform: nil))
            fill(b, 0xEAD3B8, CGPath(rect: CGRect(x: 0, y: y - max(1.5, h * 0.05), width: w, height: max(1.5, h * 0.05)), transform: nil))
            for (at, turn) in [(0.09, 0.3), (0.91, -0.22), (0.82, 0.5)] as [(CGFloat, CGFloat)] {
                let t = CGAffineTransform(translationX: w * at, y: max(ice * 0.45, y - ice * 0.32)).rotated(by: turn)
                cubes.addRoundedRect(in: CGRect(x: -ice / 2, y: -ice / 2, width: ice, height: ice), cornerWidth: ice * 0.25, cornerHeight: ice * 0.25, transform: t)
            }
            fill(c, 0xFFFFFF, cubes, 0.72)
        case .vinyl:
            // The needle goes from the edge to the label, and what it has still to play is lighter.
            let o = CGPoint(x: w - h * 0.30, y: h * 0.5), whole = h * 1.02, label = h * 0.24, needle = label + (whole - label) * (on ? left : 0.73), rings = CGMutablePath()
            func disc(_ r: CGFloat) -> CGRect { CGRect(x: o.x - r, y: o.y - r, width: r * 2, height: r * 2) }
            fill(a, 0x232328, CGPath(ellipseIn: disc(whole), transform: nil)); fill(b, p.left, CGPath(ellipseIn: disc(needle), transform: nil))
            for i in 1..<7 { rings.addEllipse(in: disc(label + (whole - label) * CGFloat(i) / 7)) }
            line(c, 0x141416, rings, max(0.5, h * 0.012), 0.55); c.fillColor = nil
            fill(d, 0xC2404E, CGPath(ellipseIn: disc(label), transform: nil))
            let n = max(3, h * 0.075); dot.isHidden = false; dot.frame = CGRect(x: o.x - needle * 0.8 - n / 2, y: o.y + needle * 0.6 - n / 2, width: n, height: n); dot.cornerRadius = n / 2; dot.backgroundColor = Look.color(0xF3E9DD).cgColor
        case .ticker:
            // A line that is drawn as you work. It has its bad moments, and it ends at the top.
            let n = Self.climb.count - 1, at = min(CGFloat(n), gone * CGFloat(n)), path = CGMutablePath(), under = CGMutablePath()
            func point(_ x: CGFloat) -> CGPoint { let i = min(n - 1, Int(x)), t = x - CGFloat(i), v = Self.climb[i] + (Self.climb[i + 1] - Self.climb[i]) * t; return CGPoint(x: w * x / CGFloat(n), y: h * (0.12 + 0.72 * v)) }
            under.move(to: .zero)
            for i in 0...Int(at) { let q = point(CGFloat(i)); if i == 0 { path.move(to: q) } else { path.addLine(to: q) }; under.addLine(to: q) }
            let tip = point(at); path.addLine(to: tip); under.addLine(to: tip); under.addLine(to: CGPoint(x: tip.x, y: 0)); under.closeSubpath()
            fill(a, p.left, under, 0.75); line(b, 0x2FA86E, path, max(1.5, h * 0.035)); b.fillColor = nil
            let r = max(4, h * 0.11); dot.isHidden = false; dot.frame = CGRect(x: min(w - r, max(0, tip.x - r / 2)), y: tip.y - r / 2, width: r, height: r); dot.cornerRadius = r / 2; dot.backgroundColor = Look.color(0x5BE39C).cgColor
        case .notebook:
            // A marker over the line. It comes off as the time goes, and the page is clean at the end.
            let rules = CGMutablePath(), mark = CGMutablePath(), x = w * (on ? left : 0.73), step = h / 5
            for i in 1..<5 { rules.move(to: CGPoint(x: 0, y: step * CGFloat(i))); rules.addLine(to: CGPoint(x: w, y: step * CGFloat(i))) }
            mark.move(to: CGPoint(x: 0, y: h * 0.17)); mark.addLine(to: CGPoint(x: x - h * 0.05, y: h * 0.17)); mark.addLine(to: CGPoint(x: x + h * 0.05, y: h * 0.83)); mark.addLine(to: CGPoint(x: 0, y: h * 0.83)); mark.closeSubpath()
            fill(a, p.left, mark); line(b, 0xBFD3EA, rules, max(0.75, h * 0.014)); b.fillColor = nil
            let edge = CGMutablePath(); edge.move(to: CGPoint(x: h * 0.2, y: 0)); edge.addLine(to: CGPoint(x: h * 0.2, y: h)); line(c, 0xF0A7A0, edge, max(0.75, h * 0.014))
        case .gameday:
            // A field in your colors, with a line every tenth of the way. The time left is what is still to run.
            let yards = CGMutablePath(), short = CGMutablePath()
            fill(a, p.left, CGPath(rect: CGRect(x: 0, y: 0, width: w * (on ? left : 0.73), height: h), transform: nil))
            for i in 1..<10 { let x = w * CGFloat(i) / 10; yards.move(to: CGPoint(x: x, y: 0)); yards.addLine(to: CGPoint(x: x, y: h * 0.16)); yards.move(to: CGPoint(x: x, y: h * 0.84)); yards.addLine(to: CGPoint(x: x, y: h)) }
            for i in 0..<50 where i % 5 != 0 { let x = w * CGFloat(i) / 50; for y in [CGFloat(0), h * 0.94] { short.move(to: CGPoint(x: x, y: y)); short.addLine(to: CGPoint(x: x, y: y + h * 0.06)) } }
            for (l, q, k) in [(b, yards, 0.022), (c, short, 0.012)] as [(StillShape, CGPath, CGFloat)] { line(l, p.ink, q, max(0.75, h * k), 0.45); l.lineCap = .butt }
        case .neon:
            // One tube around the edge. What is lit is what is left.
            let r = BackgroundView.cornerRadius(h), i = max(2.5, h * 0.075), wide = max(1.5, h * 0.045), tube = Self.tube(CGRect(x: i, y: i, width: w - i * 2, height: h - i * 2), max(2, r - i * 0.6))
            line(a, 0x3A2A5C, tube, wide); line(b, 0xFF5FA8, tube, wide); line(c, 0xFFD3E6, tube, wide * 0.32)
            for l in [a, b, c] { l.fillColor = nil }
            for l in [b, c] { l.strokeEnd = on ? left : 0.73 }
            b.shadowColor = Look.color(0xFF3F96).cgColor; b.shadowRadius = h * 0.09; b.shadowOpacity = 0.95; b.shadowOffset = .zero
        case .nighttrain:
            // It leaves on the left, and it is in when the time is up.
            let rail = h * 0.13, car = CGSize(width: h * 0.34, height: h * 0.19), gap = h * 0.035, long = car.width * 3 + gap * 2, x = (w - long - h * 0.12) * gone + h * 0.06, hills = CGMutablePath(), train = CGMutablePath(), panes = CGMutablePath()
            hills.move(to: .zero)
            for i in 0...40 { let t = CGFloat(i) / 40; hills.addLine(to: CGPoint(x: w * t, y: h * (0.27 + 0.10 * sin(t * 7.2 + 0.6) + 0.05 * sin(t * 15)))) }
            hills.addLine(to: CGPoint(x: w, y: 0)); hills.closeSubpath()
            for n in 0..<3 {
                let r = CGRect(x: x + CGFloat(n) * (car.width + gap), y: rail, width: car.width, height: car.height), k = car.height * 0.3
                if n == 2 { train.move(to: CGPoint(x: r.minX, y: r.minY)); train.addLine(to: CGPoint(x: r.maxX + k, y: r.minY)); train.addQuadCurve(to: CGPoint(x: r.maxX - k, y: r.maxY), control: CGPoint(x: r.maxX + k * 0.6, y: r.maxY)); train.addLine(to: CGPoint(x: r.minX, y: r.maxY)); train.closeSubpath() } else { train.addRoundedRect(in: r, cornerWidth: k * 0.5, cornerHeight: k * 0.5) }
                for m in 0..<3 { panes.addRect(CGRect(x: r.minX + car.width * (0.12 + 0.28 * CGFloat(m)), y: r.minY + car.height * 0.42, width: car.width * 0.18, height: car.height * 0.32)) }
            }
            fill(a, 0x1D2A4E, hills); let track = CGMutablePath(); track.move(to: CGPoint(x: 0, y: rail - h * 0.015)); track.addLine(to: CGPoint(x: w, y: rail - h * 0.015)); line(b, 0x3E5284, track, max(1, h * 0.022))
            // The buttons stand right over it, so it goes into the dark while they are there.
            fill(c, 0x5E79B8, train, busy ? 0.35 : 1); fill(d, 0xF6CB82, panes, busy ? 0.2 : 1)
        default: break
        }
    }

    /// Ups and downs on the way to the top, always the same ones.
    private static let climb: [CGFloat] = [0.05, 0.12, 0.09, 0.2, 0.17, 0.28, 0.22, 0.19, 0.31, 0.38, 0.34, 0.45, 0.41, 0.36, 0.48, 0.56, 0.52, 0.63, 0.58, 0.55, 0.67, 0.74, 0.7, 0.81, 0.78, 0.88, 0.84, 0.93, 1]

    /// Houses side by side, low where the time stands and higher at the ends, and all their windows from left to right.
    private static var kept: (CGSize, CGPath, [CGRect])?
    private static func city(_ s: CGSize) -> (CGPath, [CGRect]) {
        if let kept, kept.0 == s { return (kept.1, kept.2) }
        let h = s.height, unit = h * 0.085, all = CGMutablePath(); var x: CGFloat = 0, i = 0, windows: [CGRect] = []
        while x < s.width {
            let r = Double((i * 7919 + 13) % 97) / 97, far = abs(x / s.width - 0.5) * 2, cols = 2 + (i * 5) % 3, rows = max(1, min(6, Int((1.4 + r * 2 + Double(far * far) * 3.2).rounded())))
            let wide = unit * (CGFloat(cols) + 0.6), high = unit * (CGFloat(rows) + 0.7)
            all.addRect(CGRect(x: x, y: 0, width: wide, height: high))
            for c in 0..<cols { for q in 0..<rows { let b = CGRect(x: x + unit * (0.5 + CGFloat(c)), y: unit * (0.5 + CGFloat(q)), width: unit * 0.52, height: unit * 0.5); if b.maxX < s.width { windows.append(b) } } }
            x += wide + unit * 0.25; i += 1
        }
        windows.sort { ($0.minX, $0.minY) < ($1.minX, $1.minY) }
        kept = (s, all, windows)
        return (all, windows)
    }
    /// Once round, clockwise from the middle of the top.
    private static func tube(_ r: CGRect, _ k: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: r.midX, y: r.maxY))
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY), tangent2End: CGPoint(x: r.maxX, y: r.minY), radius: k)
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.minY), tangent2End: CGPoint(x: r.minX, y: r.minY), radius: k)
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.minY), tangent2End: CGPoint(x: r.minX, y: r.maxY), radius: k)
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.maxY), tangent2End: CGPoint(x: r.maxX, y: r.maxY), radius: k)
        p.closeSubpath()
        return p
    }
}

/// The two colors of Game Day: your school's, your team's, or any two you like.
struct TeamColors: Equatable {
    var first: Int, second: Int
    static let usual = TeamColors(first: 0xC23B3B, second: 0x1C2745)
    static let ready: [(String, TeamColors)] = [("Red and navy", usual), ("Blue and gold", .init(first: 0xF2BE2E, second: 0x16305C)), ("Red and white", .init(first: 0xB92B36, second: 0xFBFAF8)), ("Orange and blue", .init(first: 0xE2682A, second: 0x17335F)),
                                               ("Green and white", .init(first: 0x1E7145, second: 0xFAFBF8)), ("Purple and gold", .init(first: 0x57318A, second: 0xF0C24B)), ("Black and gold", .init(first: 0xD9B45B, second: 0x1C1C1E)), ("Light blue and white", .init(first: 0x7DB3DE, second: 0xFAFCFE)), ("Maroon and gray", .init(first: 0x7E2A3A, second: 0xD5D7DA))]
    static var now = usual

    /// White or dark, whichever can be read on both of them. When neither can, the first one moves toward the other side until one can.
    var fit: (first: Int, second: Int, ink: Int) {
        for i in 0...20 {
            for ink in [0xFFFFFF, 0x1A1A1E] {
                // The second one stays, and the first gives way to the words.
                let to = ink == 0xFFFFFF ? 0 : 0xFFFFFF, a = Look.between(first, to, Double(i) / 20), b = Look.between(second, to, Double(max(0, i - 8)) / 20)
                if Look.contrast(a, ink) >= 3.05, Look.contrast(b, ink) >= 3.05, a != b { return (a, b, ink) }
            }
        }
        return (Self.usual.first, Self.usual.second, 0xFFFFFF)
    }
    /// Which of the two stands out on both pages, for buttons.
    var accent: Int {
        func least(_ v: Int) -> Double { min(Look.contrast(v, 0xFFFFFF) / 4.5, Look.contrast(v, 0x1E1E1E) / 2.5) }
        let best = [first, second].max { least($0) < least($1) }!
        // Dark enough for the white page, and not so dark that it is lost on the dark one.
        return (0...40).lazy.flatMap { i in [Look.between(best, 0, Double(i) / 40), Look.between(best, 0xFFFFFF, Double(i) / 40)] }.first { least($0) >= 1 } ?? 0xFA4761
    }
    static func load(_ d: UserDefaults) { let v = d.array(forKey: "gameday") as? [Int]; now = v.flatMap { $0.count == 2 && $0.allSatisfy { 0...0xFFFFFF ~= $0 } ? TeamColors(first: $0[0], second: $0[1]) : nil } ?? usual }
    func save(_ d: UserDefaults) { d.set([first, second], forKey: "gameday"); Self.now = self }
}
