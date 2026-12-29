import AppKit

/// A little model of a building, cast after hours of the same kind of work. It stands on the shelf from then on, whatever happens to the town.
struct Model: Equatable {
    enum Cast: Int, CaseIterable {
        case porcelain = 1, copper = 5, silver = 15, gold = 50
        var name: String { "\(self)" }
        /// From the darkest crease to the brightest edge.
        fileprivate var colors: [Int] {
            switch self {
            case .porcelain: [0x4A689F, 0x9DB1D3, 0xD6DFEE, 0xF1F5FB, 0xFFFFFF]
            case .copper: [0x2F1108, 0x99472A, 0xD98258, 0xFFCBA8, 0xFFF3E8]
            case .silver: [0x1C2026, 0x78828D, 0xBAC2CB, 0xEDF1F5, 0xFFFFFF]
            case .gold: [0x3A1E04, 0xB57A14, 0xF0BE3E, 0xFFE9A0, 0xFFFBEA]
            }
        }
    }
    let icon: String, cast: Cast
    var id: String { icon + ".\(cast.rawValue)" }
    init(_ icon: String, _ cast: Cast) { self.icon = icon; self.cast = cast }
    init?(id: String) {
        let p = id.split(separator: ".")
        guard p.count == 2, let c = Int(p[1]).flatMap(Cast.init) else { return nil }
        self.init(String(p[0]), c)
    }
    /// "A copper library".
    var title: String { "A \(cast.name) \(Game.building(named: icon).lowercased())" }

    /// The casting is one picture in plain gray for each building, and its metal is laid over that.
    func picture(_ side: CGFloat) -> NSImage {
        Icon.fit(side, "model " + id) { [icon, cast] in
            let gray = Icon.image("model-" + icon), from = gray.size.width > 1 ? gray : Icon.image(icon)
            guard let cg = from.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return from }
            let w = cg.width, h = cg.height, sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
            guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let data = c.data else { return from }
            c.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
            let table = (0..<256).map { n -> (Double, Double, Double) in
                let at = Double(n) / 255 * 4, i = min(3, Int(at)), f = at - Double(i), a = cast.colors[i], b = cast.colors[i + 1]
                func mix(_ s: Int) -> Double { Double(a >> s & 255) * (1 - f) + Double(b >> s & 255) * f }
                return (mix(16), mix(8), mix(0))
            }
            let p = data.bindMemory(to: UInt8.self, capacity: w * h * 4)
            for i in stride(from: 0, to: w * h * 4, by: 4) where p[i + 3] > 0 {
                let a = Double(p[i + 3]) / 255, light = (0.3 * Double(p[i]) + 0.59 * Double(p[i + 1]) + 0.11 * Double(p[i + 2])) / a, m = table[min(255, Int(light))]
                p[i] = UInt8(min(255, m.0 * a)); p[i + 1] = UInt8(min(255, m.1 * a)); p[i + 2] = UInt8(min(255, m.2 * a))
            }
            return c.makeImage().map { NSImage(cgImage: $0, size: NSSize(width: w, height: h)) } ?? from
        }
    }
}

extension Game {
    private static let shelfKey = "shelf.have"
    private var casts: [Model] {
        get { (store.stringArray(forKey: Self.shelfKey) ?? []).compactMap(Model.init) }
        set { store.set(newValue.map(\.id), forKey: Self.shelfKey) }
    }
    /// Seconds at one building, all of them together.
    private var spent: [String: Double] { sessions.reduce(into: [:]) { $0[$1.icon, default: 0] += $1.seconds } }
    private var due: [Model] {
        let time = spent
        return Self.buildings.flatMap { b in Model.Cast.allCases.filter { time[b.icon, default: 0] >= Double($0.rawValue) * 3600 - 30 }.map { Model(b.icon, $0) } }
    }
    /// A town from before the shelf finds it filled already.
    func fillShelf() { if store.object(forKey: Self.shelfKey) == nil, !sessions.isEmpty { casts = due } }
    /// What the work just done brought. Only the finest one of a building has its moment.
    func castNew() -> Model? {
        let own = casts, new = due.filter { !own.contains($0) }
        guard !new.isEmpty else { return nil }
        casts = own + new
        return new.filter { $0.icon == sessions.last?.icon }.last ?? new.last
    }
    /// What stands on the shelf: the finest of each building, in the order they came.
    var shelf: [Model] {
        var best: [Model] = []
        for m in casts { if let i = best.firstIndex(where: { $0.icon == m.icon }) { if m.cast.rawValue > best[i].cast.rawValue { best[i] = m } } else { best.append(m) } }
        return best
    }
    func hours(at icon: String) -> String {
        let h = spent[icon, default: 0] / 3600
        return h < 1.5 ? "1 hour" : "\(Int(h.rounded(.down))) hours"
    }
    func place(_ icon: String) -> String { icon == "home" ? "at home" : icon == "balloon" ? "in the balloon" : icon == "school" ? "at school" : "at the " + Self.building(named: icon).lowercased() }
}

/// One of them, to be looked at from closer by.
final class ModelView: StandingButton {
    private let model: Model, side: CGFloat
    override var lift: CGFloat { side > 100 ? 7 : 4 }
    override var corner: CGFloat { 14 }
    init(_ m: Model, side: CGFloat, says: String, press: @escaping () -> Void) {
        model = m; self.side = side
        super.init("", says: says, on: false, press: press)
        toolTip = says
        setFrameSize(NSSize(width: side, height: side))
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) { thing.place(bounds.insetBy(dx: 2, dy: 2), model.picture(side - 4).cgImage(forProposedRect: nil, context: nil, hints: nil)) }
    /// It comes down from above and settles.
    func arrive() {
        guard Feel.on else { return }
        let a = CASpringAnimation(keyPath: "transform.translation.y")
        a.fromValue = 150; a.toValue = 0; a.stiffness = 210; a.damping = 15; a.duration = min(a.settlingDuration, 1.1)
        thing.body.add(a, forKey: "arrive")
    }
}

/// Boards of pale wood with the models on them.
final class ModelShelf: NSView {
    private let boards: [NSRect]
    init(_ all: [Model], width: CGFloat, side: CGFloat, columns: Int, words: (Model) -> String, press: @escaping (Model) -> Void) {
        let rows = (all.count + columns - 1) / columns, step = side + 14, high = CGFloat(rows) * step
        boards = (0..<rows).map { NSRect(x: 0, y: high - CGFloat($0 + 1) * step, width: width, height: 9) }
        super.init(frame: NSRect(x: 0, y: 0, width: width, height: high))
        widthAnchor.constraint(equalToConstant: width).isActive = true
        heightAnchor.constraint(equalToConstant: high).isActive = true
        for (i, m) in all.enumerated() {
            let row = i / columns, inRow = min(columns, all.count - row * columns), room = width / CGFloat(columns), left = (width - room * CGFloat(inRow)) / 2
            let v = ModelView(m, side: side, says: words(m)) { press(m) }
            v.setFrameOrigin(NSPoint(x: (left + room * CGFloat(i % columns) + (room - side) / 2).rounded(), y: boards[row].maxY - 5))
            addSubview(v)
        }
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        let dark = Touch.dark(effectiveAppearance)
        for b in boards {
            NSGraphicsContext.saveGraphicsState()
            let s = NSShadow(); s.shadowColor = NSColor(white: 0, alpha: dark ? 0.5 : 0.16); s.shadowBlurRadius = 5; s.shadowOffset = NSSize(width: 0, height: -2); s.set()
            let p = NSBezierPath(roundedRect: b.insetBy(dx: 4, dy: 0).offsetBy(dx: 0, dy: 1).insetBy(dx: 0, dy: 1), xRadius: 3.5, yRadius: 3.5)
            Look.color(dark ? 0x8A6A4A : 0xD9B48A).setFill(); p.fill()
            NSGraphicsContext.restoreGraphicsState()
            NSGradient(starting: Look.color(dark ? 0xA07E5A : 0xEFD2AE), ending: Look.color(dark ? 0x7C5E40 : 0xCFA679))!.draw(in: p, angle: -90)
        }
    }
}
