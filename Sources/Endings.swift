import AppKit

/// What happens around the timer when the time is up. It comes from behind the timer, takes three seconds, lets every click
/// through and is gone. Nothing depends on luck: the same ending looks the same every time.
enum Ending: String, CaseIterable {
    /// The one that goes with the theme, another one each time, and the eight there are.
    case theme, any, confetti, fireworks, planes, bubbles, balloons, tape, stars, petals, none
    static let real: [Ending] = [.confetti, .fireworks, .planes, .bubbles, .balloons, .tape, .stars, .petals]
    var title: String {
        switch self {
        case .theme: "Goes with the theme"; case .any: "Surprise me"; case .planes: "Paper planes"; case .tape: "Ticker tape"; case .stars: "Shooting stars"; case .none: "Nothing"
        default: rawValue.capitalized
        }
    }
    /// The one to show for real. `n` counts the times, so nothing comes twice in a row.
    func pick(_ t: Theme, _ n: Int) -> Ending? {
        switch self {
        case .none: nil
        case .any: Self.real[(n * 5 + 2) % Self.real.count]
        case .theme: Self.of(t)
        default: self
        }
    }
    static func of(_ t: Theme) -> Ending {
        switch t {
        case .skyline, .neon, .cobalt, .thunder, .ember, .pumpkin: .fireworks
        case .coldbrew, .tide, .puddle, .lagoon, .bubblegum, .cocoa, .sandbar: .bubbles
        case .ticker, .mono, .caramel: .tape
        case .notebook, .cloud, .denim, .snow: .planes
        case .nighttrain, .orbit, .comet, .aurora, .moon, .horizon, .phantom: .stars
        case .blossom, .lavender, .matcha, .maple, .plum, .apple, .wheat, .pine: .petals
        case .citrus, .melon, .clay, .frost: .balloons
        case .original, .gameday, .vinyl, .christmas: .confetti
        }
    }
    static func colors(_ t: Theme) -> [Int] {
        switch t {
        case .gameday: let c = TeamColors.now; return [c.first, c.second, c.first, c.second, 0xFFFFFF]
        case .original, .snow, .mono, .vinyl: return [0xFA4761, 0xFFB547, 0x46C08B, 0x4C8DFF, 0xA878F0]
        case .ticker: return [0x5BE39C, 0xFFFFFF, 0x2FA86E, 0xF6F1E3]
        case .neon: return [0xFF5FA8, 0x5BE3F0, 0xB07CFF, 0xFFE07A]
        case .notebook: return [0xFFFFFF, 0xFBE48A, 0xCFE0F3, 0xFFFFFF]
        default: let l = Look.of(t), p = t.paint; return [l.accent, p.left, l.air ?? p.end, 0xFFFFFF, p.end]
        }
    }
}

/// One thing in the air: where it is at any moment, worked out from the moment alone.
struct Bit {
    enum Kind { case paper, spark, plane, bubble, balloon, tape, star, petal }
    struct Pose { var x = 0.0, y = 0.0, turn = 0.0, wide = 1.0, tall = 1.0, alpha = 0.0 }
    let kind: Kind, color: Int, size: CGSize, start: Double, life: Double, at: (Double) -> Pose
}

enum Air {
    static let long = 3.2
    /// Numbers that look like luck and never change.
    private struct Dice { var s: UInt64; mutating func roll() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double(s >> 33) / Double(1 << 31) } ; mutating func from(_ a: Double, _ b: Double) -> Double { a + (b - a) * roll() } }

    /// The part of the screen it happens in: around the timer, and moved over to where there is space when that stands in a corner.
    static func room(_ home: CGRect, in screen: CGRect, big: Bool) -> CGRect {
        guard !big else { return screen }
        let size = CGSize(width: min(screen.width, max(700, home.width + 420)), height: min(screen.height, home.height + 400))
        return CGRect(x: min(max(home.midX - size.width / 2, screen.minX), screen.maxX - size.width), y: min(max(home.minY - 80, screen.minY), screen.maxY - size.height), width: size.width, height: size.height)
    }

    /// Everything in one ending. `home` is the timer inside `room`, and `big` is for a whole day that is done.
    static func bits(_ e: Ending, room: CGSize, home: CGRect, colors: [Int], big: Bool) -> [Bit] {
        var d = Dice(s: 77), out: [Bit] = []
        let W = room.width, H = room.height, cx = home.midX, cy = home.midY, k = big ? 2.2 : 1.0
        // Where the space is, seen from the timer: 1 is all on the right, or all above it.
        let ahead = (W - 2 * cx) / W, above = (H - 2 * cy) / H, far = big ? W * 0.5 : 330
        func color(_ i: Int) -> Int { colors[i % colors.count] }
        func fade(_ t: Double, _ life: Double, _ last: Double = 0.5) -> Double { t < 0 || t > life ? 0 : min(1, min(t / 0.06, (life - t) / last)) }
        /// Which way the next one goes: to both sides, but mostly to where there is space.
        func side(_ i: Int) -> Double { let q = Double((i * 37 + 11) % 100) / 100; return q < 0.5 + ahead * 0.55 ? 1 : -1 }
        /// Spread over the whole width, evenly, but never in a row.
        func across(_ i: Int, _ n: Int) -> Double { W * ((Double((i * 13) % n) + d.from(0.1, 0.9)) / Double(n)) }
        switch e {
        case .confetti:
            let up = above > -0.2
            for i in 0..<Int(90 * k) {
                let s = side(i), a = up ? d.from(0.25, 1.35) : d.from(-0.75, 0.55), v = d.from(0.9, 2.3) * far, x0 = cx + s * home.width * d.from(0.05, 0.46), y0 = cy, spin = d.from(5, 13), lean = d.from(-4, 4), life = d.from(2.1, 3.0), drag = d.from(1.9, 2.6), fall = d.from(60, 130), flat = i % 3 == 0
                out.append(Bit(kind: .paper, color: color(i), size: flat ? CGSize(width: 6, height: 12) : CGSize(width: 10, height: 7), start: d.from(0, 0.14), life: life) { t in
                    let g = (1 - exp(-drag * t)) / drag
                    return .init(x: x0 + s * v * cos(a) * g + 9 * sin(t * 3 + spin), y: y0 + v * sin(a) * g - fall * max(0, t - g), turn: lean * t, wide: 1, tall: cos(spin * t), alpha: fade(t, life))
                })
            }
        case .fireworks:
            let n = big ? 9 : 5
            for i in 0..<n {
                let x = W * ((Double((i * 2) % n) + 0.5) / Double(n)) + d.from(-14, 14), top = H * (big ? d.from(0.55, 0.88) : i % 2 == 0 ? d.from(0.62, 0.74) : d.from(0.32, 0.46)), t0 = Double(i) * (big ? 0.2 : 0.27), up = 0.38
                out.append(Bit(kind: .spark, color: 0xFFF3D6, size: CGSize(width: 5, height: 5), start: t0, life: up) { t in let q = min(1, t / up), o = 1 - (1 - q) * (1 - q); return .init(x: cx + (x - cx) * o, y: cy + (top - cy) * o, alpha: fade(t, up, 0.06)) })
                let reach = d.from(74, 98) * (big ? 1.7 : 1), rays = big ? 25 : 20
                for ring in 0..<3 { for r in 0..<rays - ring * 5 {
                    let a = (Double(r) + Double(ring) * 0.33) / Double(rays - ring * 5) * 2 * .pi, v = reach * [1, 0.66, 0.36][ring], life = d.from(1.05, 1.45), size = ring == 2 ? CGSize(width: 5, height: 5) : CGSize(width: 12, height: 4)
                    out.append(Bit(kind: .spark, color: ring == 2 ? 0xFFF3D6 : color(i + ring), size: size, start: t0 + up, life: life) { t in
                        let g = 1 - exp(-3.6 * t), thin = max(0.35, 1 - 0.7 * t / life)
                        return .init(x: x + cos(a) * v * g, y: top + sin(a) * v * g - 30 * t * t, turn: a, wide: thin, tall: max(0.6, thin), alpha: fade(t, life, 0.7))
                    })
                } }
            }
        case .planes:
            for i in 0..<(big ? 18 : 10) {
                let s = side(i), v = d.from(0.42, 0.78) * far, lift = above * d.from(20, 130) * (big ? 2 : 1) + d.from(-26, 34), dip = d.from(10, 28), w = d.from(1.5, 2.6), y0 = cy + d.from(-10, 16), p = d.from(0, 1), life = d.from(2.2, 2.8), size = d.from(25, 36)
                func way(_ t: Double) -> (Double, Double) { (cx + s * v * t, y0 + lift * t - dip * sin(w * t * 2 + p * 3)) }
                out.append(Bit(kind: .plane, color: color(i), size: CGSize(width: size, height: size * 0.62), start: Double(i) * (big ? 0.05 : 0.09), life: life) { t in
                    let a = way(t), b = way(t + 0.02)
                    return .init(x: a.0, y: a.1, turn: atan2((b.1 - a.1) * s, (b.0 - a.0) * s), wide: s, tall: 1, alpha: fade(t, life))
                })
            }
        case .bubbles:
            let n = Int(40 * k)
            for i in 0..<n {
                let x0 = across(i, n), v = d.from(0.12, 0.26) * H, sway = d.from(5, 14), w = d.from(1.6, 3), p = d.from(0, 6), s = d.from(10, 34) * (big ? 1.4 : 1), life = d.from(1.6, 2.7), y0 = H * d.from(0.05, 0.6)
                out.append(Bit(kind: .bubble, color: color(i), size: CGSize(width: s, height: s), start: d.from(0, 0.6), life: life) { t in
                    let pop = max(0, (t - life + 0.12) / 0.12) // and gone, a little wider than it was
                    return .init(x: x0 + sway * sin(w * t + p), y: y0 + v * t, wide: min(1, t * 5) * (1 + 0.35 * pop), tall: min(1, t * 5) * (1 + 0.35 * pop), alpha: t < 0 || t > life ? 0 : 1 - pop)
                })
            }
        case .balloons:
            let n = big ? 22 : 12
            for i in 0..<n {
                let x0 = across(i, n), v = d.from(0.30, 0.42) * H, sway = d.from(4, 9), p = d.from(0, 6), s = d.from(27, 37) * (big ? 1.4 : 1), y0 = H * d.from(-0.12, 0.12)
                out.append(Bit(kind: .balloon, color: color(i), size: CGSize(width: s, height: s * 2), start: d.from(0, 0.35), life: 2.9) { t in .init(x: x0 + sway * sin(1.7 * t + p), y: y0 + v * t, turn: 0.09 * cos(1.7 * t + p), alpha: fade(t, 2.9, 0.6)) })
            }
        case .tape:
            let n = Int(44 * k)
            for i in 0..<n {
                let x0 = across(i, n), y0 = H * d.from(0.8, 1.1), v = d.from(0.22, 0.38) * H, sway = d.from(8, 20), w = d.from(1.8, 3.4), p = d.from(0, 6), life = d.from(2.0, 2.9), long = d.from(32, 62)
                out.append(Bit(kind: .tape, color: color(i), size: CGSize(width: 8, height: long), start: d.from(0, 0.5), life: life) { t in .init(x: x0 + sway * sin(w * t + p), y: y0 - v * t, turn: 0.35 * cos(w * t + p), wide: 0.55 + 0.45 * cos(3 * t + p), tall: 1, alpha: fade(t, life)) })
            }
        case .stars:
            let n = big ? 24 : 15
            for i in 0..<n {
                let x0 = W * (Double((i * 7) % n) / Double(n) * 0.9 - 0.12), y0 = H * d.from(0.42, 1.0), v = d.from(0.42, 0.6) * W, a = -0.42, life = d.from(0.75, 1.05), long = d.from(80, 130) * (big ? 1.5 : 1)
                out.append(Bit(kind: .star, color: i % 3 == 0 ? color(i) : 0xFFE9B0, size: CGSize(width: long, height: 7), start: Double(i) * (big ? 0.1 : 0.14), life: life) { t in .init(x: x0 + v * cos(a) * t, y: y0 + v * sin(a) * t, turn: a, wide: min(1, t * 6), tall: 1, alpha: fade(t, life, 0.4)) })
            }
        case .petals:
            let n = Int(48 * k)
            for i in 0..<n {
                let x0 = across(i, n) - 40, y0 = H * d.from(0.7, 1.08), v = d.from(0.15, 0.28) * H, wind = d.from(18, 58), sway = d.from(8, 20), w = d.from(1.4, 2.6), p = d.from(0, 6), life = d.from(2.2, 3.0), s = d.from(11, 18), spin = d.from(1, 3)
                out.append(Bit(kind: .petal, color: color(i), size: CGSize(width: s, height: s * 0.74), start: d.from(0, 0.45), life: life) { t in .init(x: x0 + wind * t + sway * sin(w * t + p), y: y0 - v * t, turn: p + spin * t, wide: 1, tall: 0.45 + 0.55 * abs(cos(w * t + p)), alpha: fade(t, life)) })
            }
        case .theme, .any, .none: break
        }
        // Nothing is cut off at the edge of the room. It gets lighter on the way there.
        return out.map { b in Bit(kind: b.kind, color: b.color, size: b.size, start: b.start, life: b.life) { t in
            var p = b.at(t); let edge = min(p.x, W - p.x, p.y, H - p.y) - Double(b.size.height) * 0.3; p.alpha *= min(1, max(0, edge / 34)); return p
        } }
    }

    /// What one of them looks like.
    static func picture(_ b: Bit) -> CGImage? {
        let c = Look.color(b.color), light = c.blended(withFraction: 0.35, of: .white)!, deep = c.blended(withFraction: 0.22, of: .black)!, s = b.size
        return Touch.picture(s, scale: 2) { r in
            switch b.kind {
            case .paper: c.setFill(); NSBezierPath(roundedRect: r, xRadius: 1.5, yRadius: 1.5).fill()
            case .spark: c.setFill(); NSBezierPath(ovalIn: r).fill()
            case .plane:
                func tri(_ p: [(CGFloat, CGFloat)], _ color: NSColor) { let q = NSBezierPath(); for (i, x) in p.enumerated() { let at = NSPoint(x: r.width * x.0, y: r.height * x.1); if i == 0 { q.move(to: at) } else { q.line(to: at) } }; q.close(); color.setFill(); q.fill() }
                tri([(1, 0.62), (0, 1), (0.28, 0.5)], light); tri([(1, 0.62), (0.28, 0.5), (0.36, 0.02)], deep); tri([(1, 0.62), (0.28, 0.5), (0.1, 0.18)], c)
            case .bubble:
                let q = NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)); c.withAlphaComponent(0.20).setFill(); q.fill(); light.withAlphaComponent(0.95).setStroke(); q.lineWidth = max(1, s.width * 0.055); q.stroke()
                NSColor.white.withAlphaComponent(0.85).setFill(); NSBezierPath(ovalIn: NSRect(x: r.width * 0.24, y: r.height * 0.60, width: r.width * 0.2, height: r.height * 0.15)).fill()
            case .balloon:
                let w = r.width, top = NSRect(x: 1, y: r.height - w * 1.16, width: w - 2, height: w * 1.14), string = NSBezierPath()
                string.move(to: NSPoint(x: w / 2, y: top.minY)); string.curve(to: NSPoint(x: w / 2, y: 1), controlPoint1: NSPoint(x: w * 0.72, y: top.minY * 0.66), controlPoint2: NSPoint(x: w * 0.3, y: top.minY * 0.33))
                NSColor(white: 0.55, alpha: 0.8).setStroke(); string.lineWidth = 1; string.stroke()
                NSGradient(starting: light, ending: c)?.draw(in: NSBezierPath(ovalIn: top), relativeCenterPosition: NSPoint(x: -0.3, y: 0.4))
                let knot = NSBezierPath(); knot.move(to: NSPoint(x: w / 2, y: top.minY + 2)); knot.line(to: NSPoint(x: w / 2 - 3, y: top.minY - 3)); knot.line(to: NSPoint(x: w / 2 + 3, y: top.minY - 3)); knot.close(); deep.setFill(); knot.fill()
            case .tape:
                let q = NSBezierPath(), w = r.width; q.move(to: NSPoint(x: w * 0.3, y: 1)); var y: CGFloat = 1, i = 0
                while y < r.height - 1 { let n = min(r.height - 1, y + 9); q.curve(to: NSPoint(x: w * 0.3 + (i % 2 == 0 ? w * 0.4 : 0), y: n), controlPoint1: NSPoint(x: w * (i % 2 == 0 ? 0.1 : 0.9), y: y + 3), controlPoint2: NSPoint(x: w * (i % 2 == 0 ? 0.9 : 0.1), y: n - 3)); y = n; i += 1 }
                c.setStroke(); q.lineWidth = 2.6; q.lineCapStyle = .round; q.stroke()
            case .star:
                let q = NSBezierPath(); q.move(to: NSPoint(x: 0, y: r.midY)); q.line(to: NSPoint(x: r.width - 4, y: r.midY + 1.7)); q.line(to: NSPoint(x: r.width - 4, y: r.midY - 1.7)); q.close()
                NSGradient(starting: c.withAlphaComponent(0), ending: c)?.draw(in: q, angle: 0); c.setFill(); NSBezierPath(ovalIn: NSRect(x: r.width - 6, y: 0, width: 6, height: 6)).fill()
            case .petal:
                let q = NSBezierPath(); q.move(to: NSPoint(x: 0, y: r.midY)); q.curve(to: NSPoint(x: r.width, y: r.midY), controlPoint1: NSPoint(x: r.width * 0.3, y: r.height * 1.25), controlPoint2: NSPoint(x: r.width * 0.9, y: r.height * 1.05)); q.curve(to: NSPoint(x: 0, y: r.midY), controlPoint1: NSPoint(x: r.width * 0.9, y: -r.height * 0.05), controlPoint2: NSPoint(x: r.width * 0.3, y: -r.height * 0.25)); q.close()
                NSGradient(starting: c, ending: light)?.draw(in: q, angle: 20)
            }
        }
    }
}

/// The clear window it happens in, right behind the timer.
final class Celebration {
    private var panel: NSPanel?, link: CADisplayLink?, began: CFTimeInterval?
    private var bits: [(Bit, CALayer)] = []
    private(set) var showing: Ending?
    var window: NSWindow? { panel }

    /// `behind` is the timer. False when there is nothing to show, or no room for it.
    @discardableResult func show(_ e: Ending?, behind: NSWindow, theme: Theme, big: Bool, runs: Bool = true) -> Bool {
        stop()
        guard let e, Ending.real.contains(e), let screen = behind.screen ?? NSScreen.main, behind.isVisible, !runs || !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion && Feel.on else { return false }
        let f = behind.frame, room = Air.room(f, in: screen.frame, big: big)
        guard room.width > 80, room.height > 80 else { return false }
        let p = NSPanel(contentRect: room, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false; p.backgroundColor = .clear; p.hasShadow = false; p.ignoresMouseEvents = true; p.hidesOnDeactivate = false; p.isReleasedWhenClosed = false; p.animationBehavior = .none
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
        p.setAccessibilityElement(false)
        let v = NSView(frame: NSRect(origin: .zero, size: room.size)); v.wantsLayer = true
        p.contentView = v
        p.level = behind.level
        let home = f.offsetBy(dx: -room.minX, dy: -room.minY)
        var made: [String: CGImage] = [:]
        CATransaction.begin(); CATransaction.setDisableActions(true)
        for b in Air.bits(e, room: room.size, home: home, colors: Ending.colors(theme), big: big) {
            let key = "\(b.kind) \(b.color) \(Int(b.size.width * 2)) \(Int(b.size.height * 2))", l = StillLayer()
            if made[key] == nil { made[key] = Air.picture(b) }
            l.contents = made[key]; l.bounds = CGRect(origin: .zero, size: b.size); l.opacity = 0
            v.layer!.addSublayer(l); bits.append((b, l))
        }
        CATransaction.commit()
        panel = p; showing = e
        p.order(.below, relativeTo: behind.windowNumber)
        guard runs else { return true }
        link = v.displayLink(target: self, selector: #selector(tick)); link?.add(to: .main, forMode: .common)
        // Also when nothing is drawn, like with the screen off.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self, weak p] in if let self, let p, panel === p { stop() } }
        return true
    }
    func stop() { link?.invalidate(); link = nil; began = nil; bits = []; panel?.orderOut(nil); panel = nil; showing = nil }
    @objc private func tick(_ l: CADisplayLink) {
        let from = began ?? l.timestamp; began = from
        let t = l.timestamp - from
        if t > Air.long + 0.6 { return stop() }
        place(t)
    }
    /// Everything where it is at one moment.
    func place(_ t: Double) {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        for (b, l) in bits {
            let q = b.at(t - b.start)
            l.opacity = Float(q.alpha)
            guard q.alpha > 0 else { continue }
            l.position = CGPoint(x: q.x, y: q.y)
            l.setAffineTransform(CGAffineTransform(rotationAngle: q.turn).scaledBy(x: q.wide, y: q.tall))
        }
        CATransaction.commit()
    }
}

extension AppDelegate {
    /// What is picked for when the time is up.
    var ending: Ending {
        get { Ending(rawValue: defaults.string(forKey: "ending") ?? "") ?? .theme }
        set { defaults.set(newValue.rawValue, forKey: "ending") }
    }
    /// The time is up, or it was finished sooner. A whole day done gets the whole screen.
    func celebrate(big: Bool = false) {
        guard panel.isVisible, Calls.known != true else { return }
        let n = defaults.integer(forKey: "ending.count"); defaults.set(n + 1, forKey: "ending.count")
        party.show(ending.pick(view.theme, n), behind: panel, theme: view.theme, big: big)
    }
}
