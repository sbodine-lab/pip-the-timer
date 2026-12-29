import Foundation

// The four small games for a break. Only the rules are here, without a window or a clock, so they can be checked by themselves.
// They are over in a minute or two, or when the break is. Nothing is won but the best so far.

/// Floors swing by, and a tap sets one down. What hangs over falls off.
struct Tower {
    struct Floor: Equatable { var x: Double, wide: Double }
    static let wide = 100.0, field = 300.0, near = 3.5
    private(set) var floors = [Floor(x: 0, wide: Tower.wide)]
    private(set) var time = 0.0, over = false
    /// How many in a row landed right on top. Three give a little width back.
    private(set) var neat = 0
    /// The piece that fell off last, for the picture.
    private(set) var cut: Floor?
    var count: Int { floors.count - 1 }
    var top: Floor { floors.last! }

    /// The middle of the floor that is on its way. It goes a little faster as the tower grows, up to a point.
    var swing: Double {
        let far = (Self.field - top.wide) / 2, lap = max(1.5, 2.7 - Double(count) * 0.045)
        let k = (time / lap).truncatingRemainder(dividingBy: 1), side = count % 2 == 0 ? -1.0 : 1.0
        return side * far * (k < 0.5 ? 1 - 4 * k : 4 * k - 3)
    }
    mutating func pass(_ dt: Double) { if !over { time += min(0.1, max(0, dt)) } }

    enum Landing { case neat, cut, missed }
    @discardableResult mutating func drop() -> Landing {
        guard !over else { return .missed }
        let at = swing, base = top, off = at - base.x
        cut = nil
        if abs(off) <= Self.near {
            neat += 1
            floors.append(Floor(x: base.x, wide: neat >= 3 ? min(Self.wide, base.wide + 6) : base.wide))
            time = 0
            return .neat
        }
        neat = 0
        let left = base.wide - abs(off)
        guard left > 4 else { cut = Floor(x: at, wide: base.wide); over = true; return .missed }
        floors.append(Floor(x: base.x + off / 2, wide: left))
        cut = Floor(x: base.x + (off > 0 ? 1 : -1) * (base.wide + abs(off)) / 2, wide: abs(off))
        time = 0
        return .cut
    }
}

/// Twelve cards, six pictures, two of each.
struct Pairs {
    private(set) var cards: [String], found: Set<Int> = [], up: [Int] = [], turns = 0
    var over: Bool { found.count == cards.count }

    init(_ pictures: [String], shuffled: ([String]) -> [String] = { $0.shuffled() }) { cards = shuffled(pictures + pictures) }

    enum Turn { case no, first, pair, miss }
    /// Two that don't match stay up until the next card is turned.
    @discardableResult mutating func turn(_ i: Int) -> Turn {
        guard cards.indices.contains(i), !found.contains(i) else { return .no }
        if up.count == 2 { up = [] } else if up.contains(i) { return .no }
        up.append(i)
        guard up.count == 2 else { return .first }
        turns += 1
        guard cards[up[0]] == cards[up[1]] else { return .miss }
        found.formUnion(up); up = []
        return .pair
    }
    mutating func close() { if up.count == 2 { up = [] } }
}

/// Pip is in the air, and a tap under him keeps him there. Up is up, and the floor is at 0.
struct KeepUp {
    static let wide = 380.0, high = 252.0, size = 34.0
    private(set) var x = KeepUp.wide / 2, y = 200.0, across = 0.0, up = 0.0, turn = 0.0
    private(set) var count = 0, over = false, begun = false
    /// He falls a little faster as it goes on.
    var pull: Double { 520 + Double(min(count, 40)) * 9 }

    /// True when he was close enough to be reached. Tapped on his left, he goes to the right.
    @discardableResult mutating func tap(_ px: Double, _ py: Double) -> Bool {
        guard !over, hypot(px - x, py - y) < Self.size * 1.9 else { return false }
        begun = true
        count += 1
        up = (2 * pull * max(70, min(190, Self.high - 60 - y + 60))).squareRoot()
        across = max(-190, min(190, (x - px) * 5.5 + across * 0.35))
        return true
    }
    mutating func pass(_ dt: Double) {
        guard begun, !over else { return }
        var left = min(0.1, max(0, dt))
        while left > 0 { // in short steps, so he never goes through a wall
            let t = min(left, 1 / 120); left -= t
            up -= pull * t
            x += across * t; y += up * t; turn += across / Self.size * t
            if x < Self.size { x = Self.size; across = abs(across) * 0.8 } else if x > Self.wide - Self.size { x = Self.wide - Self.size; across = -abs(across) * 0.8 }
            if y > Self.high - Self.size, up > 0 { y = Self.high - Self.size; up = -up * 0.3 }
            if y <= Self.size { y = Self.size; over = true; return }
        }
    }
}

/// One word of five letters a day, the same for everybody, and six goes at it.
struct Letters {
    enum Mark: Int { case no, near, right }
    static let goes = 6
    let word: String
    private(set) var tries: [String] = []
    var typed = ""
    var found: Bool { tries.last == word }
    var over: Bool { found || tries.count == Self.goes }

    init(_ word: String, tries: [String] = []) { self.word = word; self.tries = Array(tries.filter { $0.count == 5 }.prefix(Self.goes)) }
    /// The word for a day, by its number. The list is gone through in an order that doesn't show.
    static func of(_ day: Int) -> String {
        let n = words.count, i = ((day % n) + n) % n
        return words[(i * 137 + 59) % n]
    }

    mutating func type(_ c: Character) { if !over, typed.count < 5, let l = c.lowercased().first, l.isASCII, l.isLetter { typed.append(l) } }
    mutating func back() { if !typed.isEmpty { typed.removeLast() } }
    enum Answer { case short, unknown, tried, fine }
    /// `known` says whether it is a word at all.
    mutating func go(_ known: (String) -> Bool) -> Answer {
        guard !over, typed.count == 5 else { return .short }
        guard !tries.contains(typed) else { return .tried }
        guard Self.words.contains(typed) || known(typed) else { return .unknown }
        tries.append(typed); typed = ""
        return .fine
    }

    /// A letter that is in the word once is marked once, and the one in its place goes first.
    static func marks(_ guess: String, _ word: String) -> [Mark] {
        let g = Array(guess), w = Array(word)
        var out = [Mark](repeating: .no, count: g.count), left: [Character: Int] = [:]
        for i in w.indices { if i < g.count, g[i] == w[i] { out[i] = .right } else { left[w[i], default: 0] += 1 } }
        for i in g.indices where out[i] != .right { if let n = left[g[i]], n > 0 { out[i] = .near; left[g[i]] = n - 1 } }
        return out
    }
    /// The best there is to know about each letter so far.
    var keys: [Character: Mark] {
        var out: [Character: Mark] = [:]
        for t in tries { for (c, m) in zip(t, Self.marks(t, word)) where m.rawValue > out[c]?.rawValue ?? -1 { out[c] = m } }
        return out
    }

    /// Everyday words, none of them sad or rude.
    static let words: [String] = """
        about above actor adapt agent agree ahead alarm album alert alien align alive allow alone along amber angle apple apply apron arena argue arise aside audio award aware bacon badge bagel
        baker basic basin beach beard begin being below bench berry birch birds black blank blend block bloom board bonus boost booth brain brand brave bread break brick brief bring broad brook
        broom brown brush build bunch cabin cable camel candy canoe cargo carry carve catch cedar chain chair chalk charm chart chase cheap check cheek cheer chess chest chief child chime choir
        chose civic claim class clean clear clerk click cliff climb clock close cloth cloud clown coach coast cocoa coral couch count court cover crane cream creek crisp cross crowd crown crust
        curve cycle daily dairy daisy dance debut delay depth diary diner doubt dough draft drama dream dress drift drink drive eager eagle early earth easel eight elbow elect empty enjoy enter
        entry equal event every exact extra fable faith fancy favor feast fence ferns ferry fetch fever field fifty final first flair flame flash fleet float flock floor flour fluid flute focus
        forge forty forum found frame fresh front frost fruit funny giant given glass gleam globe glove going grace grade grain grand grant grape graph grass great green greet grill group grove
        guard guess guest guide habit happy haste hatch haven hazel heart hedge hello honey honor horse hotel house human humor ideal image index inner input ivory jelly jewel joint jolly juice
        juicy kayak knack knock known label large laser later laugh layer learn lemon level light lilac limit logic loyal lucky lunar lunch magic major maker mango maple march marsh match maybe
        mayor medal melon mercy merit merry metal meter might minor mixer model month moose motor motto mount mouse mouth movie music never night noble noise north novel nurse ocean offer often
        olive onion opera orbit order other otter outer owner paint panda panel paper party pasta patch pause peace peach pearl pedal penny phone photo piano piece pilot pinch pitch pixel pizza
        place plaid plain plane plant plate plaza point polar porch pound power press pride prime print prize proof proud puppy quack queen quest quick quiet quilt quite quote radar radio raise
        ranch range rapid reach ready realm relax reply rider ridge right river roast robin robot rocky roomy round route royal rugby ruler salad salsa sauce scale scarf scene scent scoop score
        scout seven shade shape share sharp sheep shelf shell shine shiny shirt shore short shown shrub siren skate skill sleek sleep slice slide slope small smart smell smile smoke snack solar
        solid solve sound south space spare spark speak speed spell spice spoon sport spray squad stack stage stair stamp stand stare start state steam steel steep stick still stone stool store
        storm story stove straw study style sugar suite sunny super surge sweet swift swing table taste teach thank theme there thick thing think third three thumb tiger title toast today token
        topic torch total touch tower track trade trail train treat trend trick truck trust truth tulip twice twist uncle under union unite until upper urban usual vault vivid vocal voice voter
        wagon water whale wheat wheel where while whole witty world worth write yacht young youth zebra
        """.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
}
