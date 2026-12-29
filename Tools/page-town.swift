import AppKit

// The town for the website, one picture for each month by day and one by night, drawn by the app's own town. Run Tools/page-town.sh.
// No window is opened, no sound is made, and no settings are read or written: it makes the town and draws it into a file.

/// Every picture has the same frame, so the island is always in the same place. See-through all round.
/// The middle of the island, on the water, is at 700, 480 of 1400 x 800, and one unit of the 3D world is 72 dots. Drawn twice as large here.
enum PageFrame { static let size = CGSize(width: 1400, height: 800), middle = CGPoint(x: 700, y: 480), unit: CGFloat = 72, twice: CGFloat = 2 }

func pagePictures(_ out: String, only: [String]) {
    let frame = PageFrame.size, unit = PageFrame.unit, twice = PageFrame.twice
    _ = NSApplication.shared
    Stage.moves = false
    // The same town in all of them. `s` is how long it took, which makes a building small or grand, `n` picks its color, and nil is a landmark for a finished day.
    let made: [(icon: String, s: Double, n: Int, flag: Bool)?] = [
        ("home", 1500, 0, false), ("shop", 3000, 0, false), ("school", 2400, 1, false), ("tower", 3000, 0, false),
        ("home", 3000, 1, false), ("home", 2400, 2, true), ("library", 1500, 0, false), nil,
        ("cabin", 1500, 0, false), ("studio", 2400, 0, false), ("lab", 2400, 0, true), ("bank", 2400, 1, false),
        ("home", 2400, 0, false), nil, nil,
    ]
    var marks = ["wheel", "balloon", "castle"].makeIterator()
    let things: [TownScene.Thing] = made.map { m in
        guard let m else { return (marks.next() ?? "balloon", false, nil) }
        return (m.icon, m.flag, Session(at: Date(timeIntervalSince1970: 1_800_000_000 + Double(m.n)), seconds: m.s, label: "", icon: m.icon, flag: m.flag))
    }
    for month in 1...12 { for night in [false, true] {
        let name = String(format: "%02d", month) + (night ? "-night" : "")
        guard only.isEmpty || only.contains(name) else { continue }
        autoreleasepool {
            // The month's own world, never a guest, the small thing of the day or another holiday. Christmas is a world of its own.
            let date = Calendar.current.date(from: DateComponents(year: 2027, month: month, day: 15, hour: night ? 23 : 13))!, world = World.on(date)
            Weather.clock = { date }
            var w = Weather(date, holiday: world == .christmas ? .christmas : nil, world: world); w.rain = false; w.bow = false; w.newYear = false; w.air = .none
            let v = TownScene(things, best: 2, size: NSSize(width: 1300, height: 1000), weather: w, pip: nil, rising: nil), all = v.layer!
            all.cornerRadius = 0; all.masksToBounds = false
            for other in all.sublayers! where other !== v.world { other.isHidden = true } // the sky behind, and the edge of the box in front
            // From the town's own picture to this one.
            let to = v.world.affineTransform(), scale = unit / (TownScene.unit * to.a) * twice, mid = TownScene.flat(v.land.midX, v.land.midY, -0.5).applying(to)
            let page = to.concatenating(CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: PageFrame.middle.x * twice - mid.x * scale, ty: (frame.height - PageFrame.middle.y) * twice - mid.y * scale))
            let room = CGRect(x: 0, y: 0, width: frame.width * twice, height: frame.height * twice).insetBy(dx: 4 * twice, dy: 4 * twice)
            for l in v.world.sublayers! where l.zPosition >= 600 { l.isHidden = true } // the page moves what flies by itself
            for l in v.world.sublayers! where l.zPosition == -725 { l.isHidden = true } // the craters far around it
            if world == .clouds { // the rock under it is less deep here, so all of it is in the picture
                let deep = 1.3 + 0.24 * min(v.land.width, v.land.height), less: CGFloat = 0.36
                for l in v.world.sublayers! where l.zPosition <= -730 && l.zPosition > -750 { l.setAffineTransform(CGAffineTransform(translationX: 0, y: (-730 - l.zPosition) / 14 * deep * less * 0.891 * TownScene.unit)) }
            }
            if let b = world.boat, b.hasPrefix("aerostat"), let i = TownArt.image(b, w) { for f in v.found where f.layer.contents as! CGImage? === i { f.layer.isHidden = true } } // it goes places
            // Whatever would be cut off at the edge stays out.
            for f in v.found {
                let l = f.layer, e = CGRect(x: l.bounds.width * f.body.minX, y: l.bounds.height * f.body.minY, width: l.bounds.width * f.body.width, height: l.bounds.height * f.body.height)
                guard l.superlayer === v.world, !l.isHidden, !room.contains(l.convert(e, to: v.world).applying(page)) else { continue }
                l.isHidden = true
                print("\(name): left out, too close to the edge: \(l.convert(e, to: v.world).applying(page).integral)")
            }
            let c = CGContext(data: nil, width: Int(frame.width * twice), height: Int(frame.height * twice), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.interpolationQuality = .high
            c.concatenate(to.inverted().concatenating(page))
            all.render(in: c)
            try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/\(name).png"))
        }
    } }
}

pagePictures(CommandLine.arguments[1], only: Array(CommandLine.arguments.dropFirst(2)))
exit(0)
