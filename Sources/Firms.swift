import AppKit

/// Somewhere you want to work, and how far along it is. Each one has an office in the city it is in, and the office gets bigger as you get further.
/// The list is yours: it is on this Mac only, and nothing here looks anything up.
struct Firm: Equatable {
    enum Stage: Int, CaseIterable { case list, applied, talking, interview, final, offer }
    var name: String, city: String, stage = Stage.list

    /// What people in that line of work call it.
    static func title(_ s: Stage, at firm: String) -> String {
        switch s {
        case .list: "On the list"
        case .applied: "Applied"
        case .talking: "Talking"
        case .interview: "Interview"
        case .final: banks.contains(firm) ? "Superday" : "Final round"
        case .offer: "Offer"
        }
    }
    var step: String { Self.title(stage, at: name) }
    var art: String {
        let size = switch stage { case .list, .applied: 1; case .talking, .interview: 2; case .final: 3; case .offer: 4 }
        return "office\(size)" + ["", "-b", "-c"][Int(name.unicodeScalars.reduce(0) { $0 + $1.value }) % 3]
    }
    var world: World? { World.cities.first { $0.city == city } }

    // MARK: The ones it knows

    typealias Known = (name: String, also: [String], cities: [String])
    /// Banks by the offices they list themselves, checked in December 2026. A city is only where it starts: any other can be picked.
    private static let banking: [(String, String, String)] = [
        ("Goldman Sachs", "gs|goldman", "New York|Chicago|Los Angeles|San Francisco|Houston"),
        ("Morgan Stanley", "", "New York|Los Angeles|San Francisco|Houston"),
        ("JPMorgan", "jpm|jp morgan|j.p. morgan|chase", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Dallas"),
        ("Bank of America", "bofa|baml|merrill|merrill lynch", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Charlotte|Minneapolis|Miami"),
        ("Citi", "citigroup|citibank", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston"),
        ("Barclays", "barcap", "New York|Chicago|Los Angeles|San Francisco|Houston"),
        ("UBS", "credit suisse", "New York|Chicago|Los Angeles|San Francisco"),
        ("Deutsche Bank", "", "New York|Chicago|San Francisco|Boston"),
        ("Wells Fargo", "wfs", "New York|Chicago|Los Angeles|San Francisco|Houston|Charlotte|Washington DC"),
        ("RBC", "rbc capital markets|royal bank of canada", "New York|San Francisco|Houston"),
        ("BMO", "bmo capital markets", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Minneapolis"),
        ("Jefferies", "jef", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Charlotte|Dallas"),
        ("Evercore", "evr|isi|evercore isi", "New York|Chicago|San Francisco|Houston|Boston|Dallas|Richmond|Washington DC"),
        ("Centerview", "cvp|centerview partners", "New York|San Francisco"),
        ("Lazard", "laz", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Charlotte|Minneapolis"),
        ("PJT Partners", "pjt", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston"),
        ("Moelis", "moelis & company", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Dallas|Washington DC"),
        ("Perella Weinberg", "pwp|perella", "New York|Chicago|Los Angeles|San Francisco|Houston"),
        ("Qatalyst", "qatalyst partners", "San Francisco"),
        ("Guggenheim", "guggenheim securities|gugg", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Atlanta|Richmond"),
        ("Rothschild", "rothschild & co", "New York|Los Angeles|Houston|Boston"),
        ("Houlihan Lokey", "hl|hlhz|hli|houlihan", "Los Angeles|New York|Chicago|San Francisco|Houston|Boston|Atlanta|Charlotte|Dallas|Minneapolis|Miami|Washington DC"),
        ("William Blair", "blair", "Chicago|New York|Los Angeles|San Francisco|Boston|Atlanta|Charlotte"),
        ("Baird", "rw baird|robert w. baird", "Chicago|New York|San Francisco|Houston|Boston|Charlotte|Milwaukee|Washington DC"),
        ("Piper Sandler", "piper|piper jaffray", "Minneapolis|New York|Chicago|San Francisco|Boston|Atlanta|Charlotte"),
        ("Raymond James", "rj|rayjay", "New York|Chicago|Los Angeles|Nashville|San Francisco|Houston|Boston|Atlanta|Charlotte|Dallas|Washington DC"),
        ("Stifel", "kbw|keefe bruyette & woods|miller buckfire|eaton partners", "New York|Chicago|Los Angeles|San Francisco|Houston|Boston|Atlanta|Richmond"),
        ("Lincoln International", "lincoln", "Chicago|New York|Los Angeles|San Francisco|Atlanta|Dallas|Richmond|Washington DC"),
        ("Harris Williams", "hw|harris williams & co", "Richmond|New York|Chicago|San Francisco|Boston|Charlotte|Minneapolis|Washington DC"),
        ("Stephens", "stephens inc", "New York|Chicago|Nashville|Boston|Atlanta|Charlotte|Dallas|Washington DC"),
        ("Truist Securities", "truist|suntrust|suntrust robinson humphrey|strh|bb&t", "Atlanta|New York|Chicago|Los Angeles|Nashville|San Francisco|Houston|Boston|Charlotte|Dallas|Miami|Washington DC"),
        ("KeyBanc", "kbcm|keybanc capital markets|cain brothers", "New York|Chicago|San Francisco|Boston|Charlotte"),
        ("TD Cowen", "cowen|td securities", "New York|San Francisco|Houston|Boston|Dallas"),
        ("Oppenheimer", "opco|opy", "New York|San Francisco|Miami"),
        ("Mizuho", "greenhill|mizuho greenhill", "New York|Chicago|San Francisco|Houston"),
        ("Nomura", "greentech|nomura greentech", "New York|San Francisco"),
        ("Macquarie", "macquarie capital|macq", "New York|Chicago|Los Angeles"),
        ("Leerink", "leerink partners|svb leerink|svb securities", "Boston|New York|Los Angeles|Nashville|San Francisco|Charlotte|Miami"),
        ("Intrepid", "intrepid investment bankers|mufg", "Los Angeles|New York|Chicago|Nashville|San Francisco|Charlotte"),
        ("Fifth Third Securities", "fifth third|coker capital|h2c", "New York|Chicago|Nashville|Atlanta|Charlotte"),
        ("Ziegler", "b.c. ziegler", "Chicago|New York|Nashville|San Francisco|Milwaukee|Minneapolis|Richmond"),
        ("Greenwich Capital Group", "gcg|greenwich", "New York|Nashville"),
        ("PNFP Capital Markets", "pinnacle|pinnacle financial|pnfp|fidus partners", "Nashville|Charlotte"),
        ("Harpeth Capital", "harpeth", "Nashville"),
        ("Brentwood Capital Advisors", "bca|brentwood capital", "Nashville"),
        ("Hyde Park Capital", "hyde park", "Nashville|San Francisco"),
        ("XLCS Partners", "xlcs", "Nashville"),
        ("Silvermark Partners", "silvermark", "Nashville"),
        ("Bailey & Company", "bailey|bailey & co", "Nashville"),
        ("B. Riley Securities", "b riley|focalpoint|focalpoint partners", "Los Angeles"),
        ("Solomon Partners", "solomon|pj solomon", "New York|Chicago|Miami"),
        ("Capstone Partners", "capstone|capstone headwaters|tm capital", "Boston|New York|Chicago|Atlanta|Dallas"),
        ("BGL", "brown gibbons lang", "Chicago|New York|Los Angeles|Boston"),
    ]
    /// Consulting, accounting and tech, with their big American offices.
    private static let others: [(String, String, String)] = [
        ("McKinsey", "mckinsey & company|mbb", "New York|Chicago|San Francisco|Los Angeles|Houston|Boston|Dallas|Atlanta|Washington DC"),
        ("BCG", "boston consulting group|mbb", "Boston|New York|Chicago|San Francisco|Los Angeles|Houston|Dallas|Atlanta|Washington DC"),
        ("Bain", "bain & company|mbb", "Boston|New York|Chicago|San Francisco|Los Angeles|Houston|Dallas|Atlanta|Washington DC"),
        ("Deloitte", "big four|big 4|monitor deloitte", "New York|Chicago|San Francisco|Los Angeles|Nashville|Houston|Boston|Dallas|Atlanta|Charlotte|Washington DC"),
        ("PwC", "strategy&|big four|big 4|pricewaterhousecoopers", "New York|Chicago|San Francisco|Los Angeles|Nashville|Houston|Boston|Dallas|Atlanta|Charlotte|Washington DC"),
        ("EY", "ernst & young|ey-parthenon|parthenon|big four|big 4", "New York|Chicago|San Francisco|Los Angeles|Nashville|Houston|Boston|Dallas|Atlanta|Charlotte|Washington DC"),
        ("KPMG", "big four|big 4", "New York|Chicago|San Francisco|Los Angeles|Nashville|Houston|Boston|Dallas|Atlanta|Charlotte|Washington DC"),
        ("Accenture", "", "New York|Chicago|San Francisco|Los Angeles|Houston|Boston|Dallas|Atlanta|Washington DC"),
        ("OpenAI", "", "San Francisco|New York"),
        ("Anthropic", "", "San Francisco|New York"),
        ("Nvidia", "", "San Francisco"),
        ("Google", "alphabet|youtube|deepmind", "San Francisco|New York|Chicago|Los Angeles"),
        ("Meta", "facebook|instagram", "San Francisco|New York|Los Angeles"),
        ("Apple", "", "San Francisco|New York|Los Angeles"),
        ("Amazon", "aws", "Seattle|New York|San Francisco|Los Angeles|Nashville"),
        ("Microsoft", "linkedin", "Seattle|San Francisco|New York"),
        ("Netflix", "", "Los Angeles|San Francisco|New York"),
        ("Salesforce", "slack", "San Francisco|New York|Chicago"),
        ("Stripe", "", "San Francisco|New York|Chicago"),
        ("Databricks", "", "San Francisco|New York"),
        ("Oracle", "", "Nashville|San Francisco"),
    ]
    private static let banks = Set(banking.map(\.0))
    static let known: [Known] = (banking + others).map { ($0.0, $0.1.split(separator: "|").map(String.init), $0.2.split(separator: "|").map(String.init)) }
    static let cities = World.cities.map { $0.city! } + ["Atlanta", "Boston", "Charlotte", "Dallas", "Houston", "Miami", "Minneapolis", "Richmond", "Seattle", "Washington DC"]

    /// What fits what was typed so far, best first.
    static func matching(_ typed: String, limit: Int = 3) -> [Known] {
        let t = typed.trimmingCharacters(in: .whitespaces).lowercased()
        guard !t.isEmpty else { return [] }
        func rank(_ k: Known) -> Int? {
            let n = k.name.lowercased()
            if n == t || k.also.contains(t) { return 0 }
            if n.hasPrefix(t) { return 1 }
            if k.also.contains(where: { $0.hasPrefix(t) }) { return 2 }
            return n.split(separator: " ").contains { $0.hasPrefix(t) } ? 3 : nil
        }
        return known.enumerated().compactMap { i, k in rank(k).map { ($0, i, k) } }.sorted { ($0.0, $0.1) < ($1.0, $1.1) }.prefix(limit).map(\.2)
    }
    /// The one meant by a whole name, however it is written.
    static func named(_ typed: String) -> Known? {
        let t = typed.trimmingCharacters(in: .whitespaces).lowercased()
        return known.first { $0.name.lowercased() == t } ?? { let all = known.filter { $0.also.contains(t) }; return all.count == 1 ? all[0] : nil }()
    }
    /// Whether this is about them: the whole name, or another one they go by.
    func isIn(_ text: String) -> Bool {
        let t = Scene.bare(text)
        return ([name] + (Self.named(name)?.also ?? []).filter { !$0.hasPrefix("big ") && $0 != "mbb" }).contains { t.contains(Scene.bare($0)) }
    }
}

extension Game {
    var firms: [Firm] {
        get { (store.array(forKey: "firms") as? [[String: Any]] ?? []).compactMap { d in
            guard let n = d["name"] as? String, let c = d["city"] as? String else { return nil }
            return Firm(name: n, city: c, stage: Firm.Stage(rawValue: d["stage"] as? Int ?? 0) ?? .list)
        } }
        set { store.set(newValue.map { ["name": $0.name, "city": $0.city, "stage": $0.stage.rawValue] as [String: Any] }, forKey: "firms") }
    }
    /// A new one starts in the city the town is in, if it has an office there.
    @discardableResult
    func addFirm(_ typed: String) -> Firm? {
        let known = Firm.named(typed), name = known?.name ?? Self.tidy(typed, 28)
        guard !name.isEmpty, !firms.contains(where: { $0.name.lowercased() == name.lowercased() }) else { return nil }
        let here = world?.city, all = known?.cities ?? []
        let f = Firm(name: name, city: here.flatMap { all.isEmpty || all.contains($0) ? $0 : nil } ?? all.first ?? "New York")
        firms.append(f)
        return f
    }
    func change(_ f: Firm, _ how: (inout Firm) -> Void) { if let i = firms.firstIndex(where: { $0.name == f.name }) { var all = firms; how(&all[i]); firms = all } }
}

/// One of them in the town: its building, the name on it, and what to say about it.
struct Office: Equatable { var name: String, art: String, line: String, from: String }

extension AppDelegate {
    /// "Superday in 5 days, 3 hours of work", as far as there is something to say.
    func about(_ f: Firm, step: Bool = true) -> String {
        let date = deadlines.coming.first { f.isIn($0.title) }, spent = aims.records.filter { f.isIn($0.text) }.reduce(0) { $0 + $1.spent }
        var parts = step ? [f.step] : []
        if let date {
            var what = date.title
            for n in [f.name] + (Firm.named(f.name)?.also ?? []) { if let r = what.range(of: n, options: .caseInsensitive) { what.removeSubrange(r); break } }
            what = what.trimmingCharacters(in: CharacterSet(charactersIn: " ,:-"))
            if what.lowercased() == f.step.lowercased() { parts = [] }
            parts.append((what.isEmpty ? "Next" : what.prefix(1).uppercased() + what.dropFirst()) + " " + deadlines.when(date))
        }
        if spent >= 60 { parts.append(Postcard.hours(spent) + " of work") }
        return parts.joined(separator: ", ")
    }
    /// Every one of them, wherever the town is.
    var offices: [Office] { game.firms.map { Office(name: $0.name, art: $0.art, line: $0.name + ", " + $0.city, from: about($0)) } }
}

extension TownScene {
    /// The empty board on the front of a building: its middle, and how wide and high it is. From Art/town-cities.py.
    private static let boards: [String: (x: CGFloat, y: CGFloat, z: CGFloat, wide: CGFloat, high: CGFloat)] = [
        "office1": (0, -0.56, 1.41, 1.50, 0.34), "office2": (0, -0.55, 2.69, 1.36, 0.34), "office3": (0, -0.57, 2.83, 1.08, 0.34), "office4": (0, -0.52, 3.11, 1.28, 0.34), "bigscreen": (0, -0.395, 1.37, 1.22, 1.32),
    ]
    /// Blocks to the left of the first one, so nothing that stands already has to move.
    static func officeBlocks(_ n: Int, high: Int) -> [(Int, Int)] { (0..<((n + 3) / 4)).map { (-1 - $0 / high, $0 % high) } }
    /// Where the n-th one stands.
    static func officeSpot(_ n: Int, high: Int) -> CGPoint {
        let b = officeBlocks(n + 1, high: high).last!, p = [(1, -1), (-1, -1), (1, 1), (-1, 1)][n % 4]
        return CGPoint(x: CGFloat(b.0) * block + CGFloat(p.0) * 1.04, y: CGFloat(b.1) * block + CGFloat(p.1) * 1.04)
    }
    /// Words on the board of a building, lying in its wall.
    func write(_ s: String, on l: CALayer, _ name: String, lines: Int = 1, ink: NSColor = NSColor(srgbRed: 0.13, green: 0.18, blue: 0.32, alpha: 1)) {
        let plain = name.hasSuffix("-b") || name.hasSuffix("-c") ? String(name.dropLast(2)) : name
        guard let b = Self.boards[plain] else { return }
        let u = Self.unit, k = l.bounds.width / (TownArt.span(name) * u), many: CGFloat = 4, size = CGSize(width: b.wide * 0.9 * u * many, height: b.high * (lines == 1 ? 0.86 : 0.9) * u * many)
        let p = NSMutableParagraphStyle(); p.alignment = .center; p.lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
        func text(_ n: CGFloat) -> NSAttributedString { NSAttributedString(string: s, attributes: [.font: roundedFont(n, .bold), .foregroundColor: ink, .paragraphStyle: p]) }
        func high(_ t: NSAttributedString) -> CGFloat { t.boundingRect(with: CGSize(width: size.width, height: 10_000), options: .usesLineFragmentOrigin).height }
        let longest = s.components(separatedBy: " ").max { $0.count < $1.count } ?? s
        var n: CGFloat = lines == 1 ? size.height * 0.8 : 44
        while n > 15, lines == 1 ? text(n).size().width > size.width || text(n).size().height > size.height : high(text(n)) > size.height || NSAttributedString(string: longest, attributes: [.font: roundedFont(n, .bold)]).size().width > size.width { n -= 1 }
        let t = text(n), tall = lines == 1 ? t.size().height : min(size.height, high(t)), w = CALayer()
        w.contents = Touch.picture(size) { r in t.draw(with: CGRect(x: 0, y: (r.height - tall) / 2, width: r.width, height: tall), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine]) }
        w.minificationFilter = .trilinear
        w.bounds = CGRect(origin: .zero, size: size)
        let at = Self.flat(b.x, b.y, b.z)
        w.position = CGPoint(x: l.bounds.width * l.anchorPoint.x + at.x * k, y: l.bounds.height * l.anchorPoint.y + at.y * k)
        w.setAffineTransform(CGAffineTransform(a: 0.866 * k / many, b: -0.227 * k / many, c: 0, d: 0.891 * k / many, tx: 0, ty: 0))
        l.addSublayer(w)
    }
    func makeOffices() {
        for (n, o) in visitors.offices.enumerated() {
            let at = Self.officeSpot(firstOffice + n, high: rows)
            guard TownArt.image(o.art, weather) != nil else { continue }
            shadow(at.x, at.y, 1.25)
            let l = stand(o.art, at.x, at.y)
            write(o.name, on: l, o.art)
            world.addSublayer(l)
            found.append(Found(layer: l, body: TownArt.extent(o.art, weather), line: o.line, from: o.from))
        }
    }
}

/// One of your companies: its building, its name and where things are. A click has everything to do with it.
final class FirmRow: SoftButton {
    private let firm: Firm, about: String, art: CGImage?
    private var face: QuietFace!
    override var corner: CGFloat { 14 }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    init(_ f: Firm, about: String, press: @escaping () -> Void) {
        firm = f; self.about = about
        let noon = Weather.snowyDay.clear, i = TownArt.image(f.art, noon), e = TownArt.extent(f.art, noon)
        art = i.flatMap { i in let w = CGFloat(i.width), h = CGFloat(i.height); return i.cropping(to: CGRect(x: e.minX * w, y: (1 - e.maxY) * h, width: e.width * w, height: e.height * h)) }
        super.init(f.name, press: press)
        face = QuietFace(in: layer!)
        setAccessibilityLabel("\(f.name), \(f.city). \(f.step). \(about)")
        size(HeadlineRow.width, 56)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        face.draw(self, surface: bounds, scale: window?.backingScaleFactor ?? 2) { b in
            if let art, let c = NSGraphicsContext.current?.cgContext { SceneView.draw(art, in: NSRect(x: 12, y: 5, width: 46, height: b.height - 10), c) }
            let step = NSAttributedString(string: firm.step, attributes: [.font: roundedFont(12, .semibold), .foregroundColor: NSColor.secondaryLabelColor]), wide = step.size().width
            let p = NSMutableParagraphStyle(); p.lineBreakMode = .byTruncatingTail
            NSAttributedString(string: firm.name, attributes: [.font: roundedFont(14, .semibold), .foregroundColor: NSColor.labelColor, .paragraphStyle: p]).draw(in: NSRect(x: 70, y: 11, width: b.width - 70 - 26 - wide, height: 18))
            NSAttributedString(string: firm.city + (about.isEmpty ? "" : ", " + about.prefix(1).lowercased() + about.dropFirst()), attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor, .paragraphStyle: p]).draw(in: NSRect(x: 70, y: 30, width: b.width - 86, height: 16))
            step.draw(at: NSPoint(x: b.width - 16 - wide, y: 12))
        }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        face.slab.cornerRadius = corner
        face.slab.shadowPath = CGPath(roundedRect: bounds, cornerWidth: corner, cornerHeight: corner, transform: nil)
        CATransaction.commit()
    }
}

/// Somewhere to live, by its landmark.
final class PlaceTile: StandingButton {
    private let art: CGImage?, name: String, on: Bool
    override var lift: CGFloat { 6 }
    override var corner: CGFloat { 18 }
    convenience init(_ w: World, on: Bool, press: @escaping () -> Void) { self.init(w.landmark, w.title, says: w.title, on: on, NSSize(width: 150, height: 140), press: press) }
    init(_ id: String, _ name: String, says: String, on: Bool, _ s: NSSize = NSSize(width: 160, height: 160), press: @escaping () -> Void) {
        self.name = name; self.on = on
        let noon = Weather.snowyDay.clear, i = TownArt.image(id, noon), e = TownArt.extent(id, noon)
        art = i.flatMap { i in let w = CGFloat(i.width), h = CGFloat(i.height); return i.cropping(to: CGRect(x: e.minX * w, y: (1 - e.maxY) * h, width: e.width * w, height: e.height * h)) }
        super.init("", says: says, on: on, press: press)
        size(s.width, s.height)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        if on { Touch.well(bounds.insetBy(dx: 1, dy: 1), radius: corner, dark: Touch.dark(effectiveAppearance), fill: accent.withAlphaComponent(0.12)) }
        let words = NSAttributedString(string: name, attributes: [.font: roundedFont(13, .semibold), .foregroundColor: on ? accent : NSColor.labelColor])
        let top = isFlipped
        words.draw(at: NSPoint(x: (bounds.width - words.size().width) / 2, y: top ? bounds.height - 26 : 10))
        guard let art else { return }
        thing.place(SceneView.fit(art, NSRect(x: 14, y: top ? 10 : 34, width: bounds.width - 28, height: bounds.height - 44)), art)
    }
}
