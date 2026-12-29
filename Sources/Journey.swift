import AppKit

// The trip. One place at a time: every finished session helps to put up what the place is known for, one thing after the other.
// When all of it stands you pick one of two places to go to next. Nothing is ever locked away again, and nothing gets lost.

/// Something a place is known for. `art` is what appears when it is done, and `takes` how many sessions that is.
struct Work: Equatable { var name: String, art: [String], takes: Int }

extension World {
    /// Where the trip goes when nothing else is picked. December's tree comes to wherever you are, so Christmas is not on it.
    static let route: [World] = [.campus, .chicago, .bloom, .newyork, .beach, .nashville, .orchard, .sanfrancisco, .railway, .losangeles, .camp, .clouds, .sweets, .puddles, .mushroom, .lights, .moon]

    /// In the order they go up. The first ones are quick.
    var works: [Work] {
        func w(_ name: String, _ takes: Int, _ art: String...) -> Work { Work(name: name, art: art, takes: takes) }
        switch self {
        case .campus: return [w("Coffee cart", 1, "a2-cart"), w("Cube", 1, "a2-cube"), w("Movie palace", 2, "a2-marquee"), w("Main hall", 2, "a2-hall"), w("Law quad", 3, "a2-law"), w("Bell tower", 3, "a2-tower"), w("Football stadium", 4, "a2-bowl"), w("Rest of town", 4, "skyline-campus")]
        case .chicago: return [w("Hot dog stand", 2, "hotdog"), w("Tour boat", 3, "tourboat"), w("Bean", 4, "bean"), w("Skyline", 5, "skyline-chicago")]
        case .losangeles: return [w("Lifeguard tower", 2, "lifeguard"), w("Taco truck", 3, "tacotruck"), w("Sign on the hill", 4, "hillsign"), w("Skyline", 5, "skyline-losangeles")]
        case .newyork: return [w("Pretzel cart", 2, "pretzel"), w("Big screen", 3, "bigscreen"), w("Statue", 4, "liberty"), w("Skyline", 5, "skyline-newyork")]
        case .nashville: return [w("Giant boot", 2, "boot"), w("Honky-tonk", 3, "honkytonk"), w("Guitar", 4, "guitar"), w("Skyline", 5, "skyline-nashville")]
        case .sanfrancisco: return [w("Painted houses", 2, "houses"), w("Cable car", 3, "cablecar"), w("Bridge", 4, "goldengate"), w("Skyline", 5, "skyline-sanfrancisco")]
        case .lights: return [w("Penguin", 2, "penguin"), w("Icebergs", 3, "iceberg"), w("Igloo", 5, "igloo")]
        case .sweets: return [w("Donut", 2, "donut"), w("Gumdrop", 3, "gumdrop"), w("Gingerbread house", 5, "gingerbread")]
        case .puddles: return [w("Umbrella", 2, "umbrella"), w("Paper boats", 3, "paperboat"), w("Big duck", 5, "bigduck")]
        case .bloom: return [w("Tulips", 2, "tulips"), w("Swans", 3, "swan"), w("Cherry tree", 5, "cherry")]
        case .clouds: return [w("Kite", 2, "kite"), w("Airships", 3, "aerostat-b", "aerostat-c"), w("Great airship", 5, "aerostat")]
        case .beach: return [w("Parasol", 2, "parasol"), w("Surfboards", 3, "surfboards"), w("Sandcastle", 5, "sandcastle")]
        case .camp: return [w("Tent", 2, "tent"), w("Second tent", 2, "tent-b"), w("Canoe", 3, "canoe"), w("Campfire", 4, "campfire")]
        case .moon: return [w("Dish", 4, "dish"), w("Dome", 7, "dome")]
        case .orchard: return [w("Apple crates", 2, "crates"), w("Hay", 2, "hay"), w("Tractor", 3, "tractor"), w("Scarecrow", 4, "scarecrow")]
        case .mushroom: return [w("Hedgehog", 2, "hedgehog"), w("Stump", 3, "stump"), w("Giant mushroom", 5, "bigshroom")]
        case .railway: return [w("Station", 4, "station"), w("Train", 6, "loco0")]
        case .christmas: return []
        }
    }
    /// These stand on plots of their own next to the town, the others along the shore.
    var plots: [String] { self == .campus ? works.flatMap(\.art).filter { !$0.hasPrefix("skyline") } : [] }
}

/// One stop on the trip, and since when you are there. `most` is the most sessions it has seen, so removing one tears nothing down.
struct Stop: Equatable { var place: World, since: Double, most = 0 }

/// How far a place has come.
struct Progress: Equatable {
    var place: World, built: [Work], next: Work?
    /// Sessions in the next one so far, and how many it still takes.
    var have = 0, left = 0
    var done: Bool { next == nil }
    var part: Double { next.map { Double(have) / Double($0.takes) } ?? 0 }

    init(_ place: World, _ sessions: Int) {
        self.place = place; built = []
        var n = sessions
        for w in place.works {
            if n >= w.takes { n -= w.takes; built.append(w) } else { next = w; have = n; left = w.takes - n; return }
        }
    }
}

extension Game {
    /// Every place so far, the one you are in last.
    var stops: [Stop] {
        get {
            let saved = (store.array(forKey: "journey") as? [[String: Any]] ?? []).compactMap { d -> Stop? in
                guard let w = World(rawValue: d["place"] as? String ?? ""), let at = d["since"] as? Double else { return nil }
                return Stop(place: w, since: at, most: d["most"] as? Int ?? 0)
            }
            // Whatever was built before there was a trip is a head start in the first place.
            return saved.isEmpty ? [Stop(place: World.route[0], since: 0)] : saved
        }
        set { store.set(newValue.map { ["place": $0.place.rawValue, "since": $0.since, "most": $0.most] as [String: Any] }, forKey: "journey") }
    }
    /// The stop a session belongs to.
    func stop(of s: Session) -> Int { stops.lastIndex { $0.since <= s.at.timeIntervalSince1970 } ?? 0 }
    func sessions(at stop: Int) -> [Session] {
        let all = stops, from = stop == 0 ? -.infinity : all[stop].since, to = stop + 1 < all.count ? all[stop + 1].since : .infinity
        return sessions.filter { let t = $0.at.timeIntervalSince1970; return t >= from && t < to }
    }
    func progress(at stop: Int) -> Progress { let s = stops[stop]; return Progress(s.place, max(s.most, sessions(at: stop).count)) }
    var progress: Progress { progress(at: stops.count - 1) }

    /// The two places to pick from. The one you leave out is there again the next time.
    var ahead: [World] { Self.ahead(stops.map(\.place)) }
    static func ahead(_ been: [World]) -> [World] {
        // Once you have been everywhere it starts over, with the ones you were in longest ago.
        let new = World.route.filter { !been.contains($0) }, again = World.route.filter { been.contains($0) && $0 != been.last }.sorted { been.lastIndex(of: $0)! < been.lastIndex(of: $1)! }
        return Array((new + again).prefix(2))
    }
    /// Off to the next one, with an island that has nothing on it yet. Only when this one is done.
    @discardableResult
    func move(to w: World) -> Bool {
        guard progress.done, ahead.contains(w) else { return false }
        var all = stops
        all[all.count - 1].most = max(all.last!.most, sessions(at: all.count - 1).count)
        // Never before the last thing that was built, whatever the clock says.
        all.append(Stop(place: w, since: max(now().timeIntervalSince1970, (sessions.last?.at.timeIntervalSince1970 ?? 0) + 0.001)))
        stops = all
        store.set(0, forKey: "town.seen")
        return true
    }
    /// Where it all begins, as long as nothing has.
    func begin(in w: World) { guard sessions.isEmpty, stops.count == 1 else { return }; stops = [Stop(place: w, since: 0)] }

    /// A session came in. Keeps count, and says what went up because of it.
    func advance(before: Progress) -> Work? {
        var all = stops
        let n = sessions(at: all.count - 1).count
        if n > all[all.count - 1].most { all[all.count - 1].most = n; stops = all }
        let new = progress
        return new.built.count > before.built.count ? new.built.last : nil
    }

    /// The town as it is this minute, or an earlier one as you left it.
    func weather(at stop: Int, _ date: Date? = nil) -> Weather {
        let p = progress(at: stop)
        return Weather(date ?? Weather.clock(), holiday: holiday, world: p.place).with(p)
    }
}

extension Weather {
    func with(_ p: Progress) -> Weather {
        var w = self
        w.stands = Set(p.built.flatMap(\.art)); w.raising = Set(p.next?.art ?? []); w.risen = p.part
        return w
    }
    /// How much of something there is to see: all of it, part of it while it is going up, or nothing yet.
    func seen(_ name: String) -> Double {
        guard let stands, !stands.contains(name), let world, world.works.contains(where: { $0.art.contains(name) }) else { return 1 }
        return raising.contains(name) ? risen : 0
    }
}

extension AppDelegate {
    func travel(to w: World) {
        guard game.move(to: w) else { return }
        decorate()
        sounds.play(.day)
        today.arrived()
        settings.refresh()
    }
}

/// What is going up, how far it is, and what it still takes.
final class WorkBar: SoftButton {
    private let p: Progress, art: CGImage?
    private var face: QuietFace!
    override var corner: CGFloat { 16 }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }

    static func words(_ p: Progress) -> (String, String) {
        guard let w = p.next else { return (p.place.title + " is finished", "Pick where to go next") }
        return (w.name, p.left == 1 ? "1 more session" : "\(p.left) more sessions")
    }
    init(_ p: Progress, width: CGFloat, press: @escaping () -> Void) {
        self.p = p
        art = TownArt.cut(p.next?.art.first ?? p.place.landmark)
        super.init("", press: press)
        let w = Self.words(p)
        setAccessibilityLabel(w.0 + ", " + w.1)
        face = QuietFace(in: layer!)
        size(width, 58)
    }
    required init?(coder: NSCoder) { fatalError() }
    override var wantsUpdateLayer: Bool { false }
    override func draw(_ dirtyRect: NSRect) {
        let words = Self.words(p), tint = accent, soft = NSColor.labelColor.withAlphaComponent(0.12)
        face.draw(self, surface: bounds.insetBy(dx: 1, dy: 1), scale: window?.backingScaleFactor ?? 2) { b in
            let box = NSRect(x: 12, y: 6, width: 52, height: b.height - 12)
            if let art, let c = NSGraphicsContext.current?.cgContext {
                let r = SceneView.fit(art, box), part = p.next == nil ? 1 : CGFloat(p.part)
                c.saveGState(); c.setAlpha(0.28); c.draw(art, in: r); c.restoreGState()
                if part > 0 { c.saveGState(); c.clip(to: CGRect(x: r.minX, y: r.minY, width: r.width, height: r.height * part)); c.draw(art, in: r); c.restoreGState() }
            }
            let x: CGFloat = 76, end = b.width - 16
            let big = NSAttributedString(string: words.0, attributes: [.font: roundedFont(14, .semibold), .foregroundColor: NSColor.labelColor])
            let small = NSAttributedString(string: words.1, attributes: [.font: roundedFont(12, .medium), .foregroundColor: NSColor.secondaryLabelColor])
            guard let next = p.next else {
                big.draw(at: NSPoint(x: x, y: b.midY + 1)); small.draw(at: NSPoint(x: x, y: b.midY - 17)); return
            }
            big.draw(at: NSPoint(x: x, y: b.midY + 2)); small.draw(at: NSPoint(x: end - small.size().width, y: b.midY + 3))
            // One piece for every session it takes.
            let gap: CGFloat = 4, w = (end - x - gap * CGFloat(next.takes - 1)) / CGFloat(next.takes)
            for i in 0..<next.takes {
                (i < p.have ? tint : soft).setFill()
                NSBezierPath(roundedRect: NSRect(x: x + CGFloat(i) * (w + gap), y: b.midY - 13, width: w, height: 7), xRadius: 3.5, yRadius: 3.5).fill()
            }
        }
    }
}

extension TownArt {
    /// A picture cut to its edges, by day.
    static func cut(_ name: String) -> CGImage? {
        let noon = Weather.snowyDay.clear, e = extent(name, noon)
        return image(name, noon).flatMap { i in let w = CGFloat(i.width), h = CGFloat(i.height); return i.cropping(to: CGRect(x: e.minX * w, y: (1 - e.maxY) * h, width: e.width * w, height: e.height * h)) }
    }
}

/// Just a picture, standing on nothing.
final class PictureView: NSView {
    private let art: CGImage?
    init(_ art: CGImage?, _ size: NSSize) {
        self.art = art
        super.init(frame: NSRect(origin: .zero, size: size))
        widthAnchor.constraint(equalToConstant: size.width).isActive = true; heightAnchor.constraint(equalToConstant: size.height).isActive = true
        wantsLayer = true
        setAccessibilityElement(true); setAccessibilityRole(.image)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) { if let art { NSGraphicsContext.current?.cgContext.draw(art, in: SceneView.fit(art, bounds)) } }
}
