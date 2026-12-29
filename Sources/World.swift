import AppKit

/// The places a town can be in. You are in one until it is built, and seasons and holidays come over it by themselves.
/// Everything here is data: what stands on the island, what is in the air, the sky, and what Pip keeps from it.
enum World: String, CaseIterable {
    case lights, sweets, puddles, bloom, clouds, beach, camp, moon, orchard, mushroom, railway, christmas
    /// Real cities.
    case chicago, losangeles, newyork, nashville, sanfrancisco
    /// A college town.
    case campus
    static let year = Array(allCases.prefix(12)), cities = Array(allCases[12..<17]), spots = cities + [.campus]
    /// The name of the city, where it is one.
    var city: String? { Self.cities.contains(self) ? title : nil }

    var title: String {
        switch self {
        case .lights: "Northern Lights"
        case .sweets: "Sugar Town"
        case .puddles: "Puddle Days"
        case .bloom: "Blossom"
        case .clouds: "Cloud Kingdom"
        case .beach: "Beach Days"
        case .camp: "Summer Camp"
        case .moon: "Moon Base"
        case .orchard: "Apple Orchard"
        case .mushroom: "Mushroom Wood"
        case .railway: "Little Railway"
        case .christmas: "Christmas"
        case .chicago: "Chicago"
        case .losangeles: "Los Angeles"
        case .newyork: "New York"
        case .nashville: "Nashville"
        case .sanfrancisco: "San Francisco"
        case .campus: "Ann Arbor"
        }
    }
    /// What drifts through the air by day and by night. Rain is a kind of weather and comes on some days only.
    enum Air: String { case none, snow, sprinkles, petals, seeds, gulls, fireflies, stars, leaves, steam, spores }
    var air: (day: Air, night: Air) {
        switch self {
        case .lights, .christmas: (.snow, .snow)
        case .sweets: (.sprinkles, .sprinkles)
        case .puddles: (.none, .none)
        case .bloom: (.petals, .petals)
        case .clouds: (.seeds, .none)
        case .beach: (.gulls, .none)
        case .camp: (.none, .fireflies)
        case .moon: (.stars, .stars)
        case .orchard: (.leaves, .none)
        case .mushroom: (.leaves, .spores)
        case .railway: (.leaves, .steam)
        case .losangeles: (.gulls, .none)
        case .chicago, .newyork, .nashville, .sanfrancisco, .campus: (.none, .none) // what the season brings
        }
    }
    /// The sky and the water, from the front of the water up to the top of the sky.
    var day: [Int] {
        switch self {
        case .lights: [0x8EC3DD, 0xB5DCEB, 0xEAF5FB, 0x9FC3EA]
        case .sweets: [0xF7B7CF, 0xFAD0DE, 0xFFF1E6, 0xBFE3F2]
        case .puddles: [0x6FA9BE, 0x9CC7D2, 0xE3EEF0, 0x93B4CC]
        case .bloom: [0x74C3D8, 0xA6DDE4, 0xFDEBF0, 0xA9CFF2]
        case .clouds: [0x9FCDF6, 0xC9E3FA, 0xFFF1DF, 0x5FA8F0]
        case .beach: [0x2FBFC9, 0x6FDCD8, 0xFFF4DC, 0x5CB8F5]
        case .camp: [0x4F9FA8, 0x84C2BE, 0xF6F0D2, 0x7DB9E6]
        case .moon: [0x2A2550, 0x3B3468, 0x544A86, 0x120E2C]
        case .orchard: [0x6FB4C6, 0xA5D3D6, 0xFFE9C4, 0x9CC6E8]
        case .mushroom: [0x5F9CA2, 0x9CC6B6, 0xFCE4C0, 0xA9B4E2]
        case .railway: [0x6FA5BE, 0xA8CBD5, 0xFFE0C4, 0xA9C0E4]
        case .christmas: [0x8CC4DE, 0xB8DEED, 0xF0F7FF, 0xC2DEF7]
        case .chicago: [0x4FA3C4, 0x8CC6DA, 0xEEF6FA, 0x8DBDEB]
        case .losangeles: [0x3FB4C6, 0x8AD6D6, 0xFFE3C8, 0x8CC3F0]
        case .newyork: [0x5B9CB8, 0x97C2D3, 0xF3EFEA, 0x93BAE4]
        case .nashville: [0x5FAFB4, 0x9FD0C8, 0xFFEBD2, 0x92C4EA]
        case .sanfrancisco: [0x5E9DB2, 0xA3C6CF, 0xF4F1EC, 0xA4C2DE]
        case .campus: [0x5AA6BC, 0x9BCFD2, 0xFFEFD6, 0x93C2EC]
        }
    }
    var night: [Int] {
        switch self {
        case .lights: [0x14284F, 0x1D3A63, 0x2C5577, 0x0A1030]
        case .sweets: [0x5A3A78, 0x7A4F92, 0xA86FA5, 0x2B1B4D]
        case .puddles: [0x1B2F4A, 0x294561, 0x3C5872, 0x111C33]
        case .bloom: [0x22305E, 0x3A4579, 0x6C5A8E, 0x131A3C]
        case .clouds: [0x3A4A82, 0x4F5F9C, 0x6C74B0, 0x121A44]
        case .beach: [0x0E3B5C, 0x17547A, 0x2A6B8C, 0x0A1838]
        case .camp: [0x102A3C, 0x1C4250, 0x33606A, 0x0A1530]
        case .moon: [0x17142F, 0x211C42, 0x322B5C, 0x07060F]
        case .orchard: [0x2A2E55, 0x40406B, 0x74527A, 0x171A3A]
        case .mushroom: [0x1D2146, 0x2F2F5E, 0x4B3D70, 0x0F0F2A]
        case .railway: [0x232C4C, 0x35406A, 0x5C4E72, 0x12172F]
        case .christmas: [0x1A2957, 0x293D75, 0x3D4585, 0x12173B]
        case .chicago: [0x142A4C, 0x204068, 0x37557F, 0x0B1330]
        case .losangeles: [0x2A2A5C, 0x47407A, 0x8A5A86, 0x141638]
        case .newyork: [0x1A2648, 0x2C3B66, 0x4E4E80, 0x0D1230]
        case .nashville: [0x22284F, 0x3B3E70, 0x74527F, 0x11163A]
        case .sanfrancisco: [0x1C2C48, 0x324764, 0x58627F, 0x101A32]
        case .campus: [0x1D2A50, 0x35426E, 0x6A5580, 0x10163A]
        }
    }
    /// The beach around the island, by day and by night, where it is not plain sand.
    var shore: (day: Int, night: Int)? {
        switch self {
        case .sweets: (0xF6D9B0, 0x6E587E)
        case .moon: (0xA3A1BC, 0x4B4870)
        case .mushroom: (0xC9A988, 0x4C4560)
        default: nil
        }
    }
    /// Cloud Kingdom hangs over a bank of clouds and Moon Base stands on a dusty plain. Everywhere else there is water.
    var sea: Bool { self != .clouds && self != .moon }
    /// It rains on one day in this many, or never.
    var rain: Int { switch self { case .puddles: 2; case .bloom, .orchard, .mushroom, .railway, .chicago, .newyork, .nashville, .campus: 6; case .sanfrancisco: 9; default: 0 } }
    /// Roofs and trees wear the snowy pictures. In Sugar Town that is icing.
    var white: Bool { [.lights, .sweets, .christmas].contains(self) }
    /// Winter in Chicago, in New York and on campus is white. The other cities hardly see any.
    func white(in month: Int) -> Bool { white || [.chicago, .newyork, .campus].contains(self) && [12, 1, 2].contains(month) }
    /// What stands where trees would, each as often as it is listed. Pictures from Art/make-town.py and Art/town-worlds.py.
    var trees: [String] {
        switch self {
        case .lights: ["pine", "pine", "oak"]
        case .sweets: ["lolly", "lolly-b", "gumdrop", "cane"]
        case .puddles: ["oak", "pine", "oak"]
        case .bloom: ["oak-p", "oak-p", "tulips"]
        case .clouds: ["oak", "puff", "pine"]
        case .beach: ["palm", "palm", "palm-b"]
        case .camp: ["pine", "pine", "oak"]
        case .moon: ["moonrock", "crystal", "moonrock"]
        case .orchard: ["appletree", "appletree", "oak-f"]
        case .mushroom: ["shroom", "shroom-b", "oak-f"]
        case .railway: ["oak-f", "pine", "oak-f"]
        case .christmas: ["litpine", "litpine", "litpine", "oak", "oak"]
        case .chicago, .newyork, .campus: ["oak", "oak", "oak", "pine"] // as the season has them
        case .nashville: ["oak"]
        case .losangeles: ["palm", "palm-b", "palm"]
        case .sanfrancisco: ["pine", "oak", "pine"]
        }
    }
    /// The one big thing by the water, and the smaller ones around the island.
    var landmark: String {
        switch self {
        case .lights: "igloo"
        case .sweets: "gingerbread"
        case .puddles: "bigduck"
        case .bloom: "cherry"
        case .clouds: "aerostat"
        case .beach: "sandcastle"
        case .camp: "campfire"
        case .moon: "dome"
        case .orchard: "scarecrow"
        case .mushroom: "bigshroom"
        case .railway: "station"
        case .christmas: "bigtree"
        case .chicago: "bean"
        case .losangeles: "hillsign"
        case .newyork: "liberty"
        case .nashville: "guitar"
        case .sanfrancisco: "goldengate"
        case .campus: "a2-tower"
        }
    }
    var pieces: [String] {
        switch self {
        case .lights: ["penguin", "iceberg"]
        case .sweets: ["donut", "gumdrop"]
        case .puddles: ["umbrella", "paperboat"]
        case .bloom: ["tulips", "swan"]
        case .clouds: ["aerostat-b", "aerostat-c", "kite"]
        case .beach: ["parasol", "surfboards"]
        case .camp: ["tent", "tent-b", "canoe"]
        case .moon: ["rover0", "rover1", "rover2", "rover3", "dish", "crater", "earth"]
        case .orchard: ["crates", "hay", "tractor"]
        case .mushroom: ["hedgehog", "stump"]
        case .railway: ["loco0", "loco1", "loco2", "loco3", "wagon0", "wagon1", "wagon2", "wagon3"]
        case .christmas: ["snowman", "sleigh"]
        case .chicago: ["skyline-chicago", "hotdog", "tourboat"]
        case .losangeles: ["skyline-losangeles", "tacotruck", "lifeguard"]
        case .newyork: ["skyline-newyork", "bigscreen", "pretzel"]
        case .nashville: ["skyline-nashville", "boot", "honkytonk"]
        case .sanfrancisco: ["skyline-sanfrancisco", "cablecar", "houses"]
        case .campus: ["skyline-campus", "a2-cart", "a2-cube", "a2-marquee", "a2-hall", "a2-law", "a2-bowl"]
        }
    }
    /// Its own ground instead of grass, where there is one ("ground-moon").
    var ground: String { [.sweets, .beach, .moon, .orchard, .mushroom].contains(self) ? "ground-" + rawValue : "ground" }

    /// Said at the top of the page while nothing stands there yet.
    var hello: String {
        switch self {
        case .lights: "Look up tonight"
        case .sweets: "Please don't lick the houses"
        case .puddles: "Boots on"
        case .bloom: "Everything's in bloom"
        case .clouds: "Mind the edge"
        case .beach: "Shoes off"
        case .camp: "The campfire's lit"
        case .moon: "Welcome to the moon"
        case .orchard: "Apples are in"
        case .mushroom: "Mind the mushrooms"
        case .railway: "All aboard"
        case .christmas: "The tree's up"
        case .chicago: "Hold on to your hat"
        case .losangeles: "Windows down"
        case .newyork: "Look up"
        case .nashville: "Turn it up"
        case .sanfrancisco: "Bring a sweater"
        case .campus: "Class is in"
        }
    }
    /// Finish one session while a world is here and Pip keeps this from it. Not every world has something.
    var outfit: Gift? { Gift.worlds.first { $0.from == .world(self) } }
}

extension Game {
    /// Whether the holidays come to your town. The seasons always do. Saved where the worlds were, so 2 is still none of them.
    var holidays: Bool {
        get { store.integer(forKey: "holiday") != 2 }
        set { store.set(newValue ? 0 : 2, forKey: "holiday") }
    }
    /// The place the town is in.
    var world: World? { stops.last!.place }
    /// The town as it is this minute.
    var weather: Weather { weather(at: stops.count - 1) }

    /// A session was finished: the guest can be asked back from now on.
    func remember(_ at: Date) { meet(Guest.now(at)) }
}

extension AppDelegate {
    func setHolidays(_ on: Bool) {
        game.holidays = on
        decorate()
        sounds.play(.tap)
        today.refresh()
        settings.refresh()
    }
}
