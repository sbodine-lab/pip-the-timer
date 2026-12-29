import AppKit

/// What someone can pick for the paper. The real days in Moments.swift follow the same choice.
enum Topic: String, CaseIterable {
    case business, culture, politics, technology, world, science, sports
    var title: String { switch self { case .politics: "US politics"; case .culture: "Pop culture"; default: rawValue.prefix(1).uppercased() + rawValue.dropFirst() } }
}

/// One headline, word for word as its publisher wrote it.
struct Headline: Equatable {
    let title: String, link: URL, source: String, at: Date, topic: Topic
    /// The line or two the publisher put under it, word for word. Empty when there is none.
    var gist = ""
    func ago(_ now: Date) -> String {
        let m = Int(now.timeIntervalSince(at) / 60)
        return m < 2 ? "just now" : m < 60 ? "\(m) min ago" : m < 1440 ? "\(m / 60) h ago" : m < 2880 ? "1 day ago" : "\(m / 1440) days ago"
    }
}

/// A public feed whose terms allow a headline with its source and a link to the article. What each one says, and which were left out and why, is in PAPER.md.
struct Feed: Hashable {
    let topic: Topic, source: String
    /// The publisher's own site. A link to anywhere else is dropped.
    let site: String
    let url: String
    /// Only these parts of the site, where a feed has more in it than its topic.
    var only: [String] = []

    static let all = [
        Feed(topic: .business, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/moneyheadlines"),
        Feed(topic: .business, source: "Fox Business", site: "foxbusiness.com", url: "https://moxie.foxbusiness.com/google-publisher/latest.xml", only: ["markets", "economy", "technology", "business-leaders", "lifestyle", "politics", "fox-news-tech"]),
        Feed(topic: .business, source: "Sky News", site: "news.sky.com", url: "https://feeds.skynews.com/feeds/rss/business.xml"),
        Feed(topic: .business, source: "Federal Reserve", site: "federalreserve.gov", url: "https://www.federalreserve.gov/feeds/press_monetary.xml"),
        Feed(topic: .business, source: "CBC News", site: "cbc.ca", url: "https://www.cbc.ca/webfeed/rss/rss-business", only: ["news/business"]),
        Feed(topic: .culture, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/entertainmentheadlines"),
        Feed(topic: .culture, source: "RTÉ", site: "rte.ie", url: "https://www.rte.ie/feeds/rss/?index=/entertainment/", only: ["entertainment"]),
        Feed(topic: .culture, source: "TechCrunch", site: "techcrunch.com", url: "https://techcrunch.com/category/media-entertainment/feed/"),
        Feed(topic: .culture, source: "Sky News", site: "news.sky.com", url: "https://feeds.skynews.com/feeds/rss/entertainment.xml"),
        Feed(topic: .culture, source: "CBC News", site: "cbc.ca", url: "https://www.cbc.ca/webfeed/rss/rss-arts", only: ["news/entertainment"]),
        Feed(topic: .politics, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/politicsheadlines"),
        Feed(topic: .politics, source: "PBS News", site: "pbs.org", url: "https://www.pbs.org/newshour/feeds/rss/politics", only: ["newshour/politics"]),
        Feed(topic: .politics, source: "Fox News", site: "foxnews.com", url: "https://moxie.foxnews.com/google-publisher/politics.xml", only: ["politics"]),
        Feed(topic: .technology, source: "TechCrunch", site: "techcrunch.com", url: "https://techcrunch.com/feed/"),
        Feed(topic: .technology, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/technologyheadlines"),
        Feed(topic: .technology, source: "Sky News", site: "news.sky.com", url: "https://feeds.skynews.com/feeds/rss/technology.xml"),
        Feed(topic: .world, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/internationalheadlines"),
        Feed(topic: .world, source: "CBC News", site: "cbc.ca", url: "https://www.cbc.ca/webfeed/rss/rss-world", only: ["news"]),
        Feed(topic: .world, source: "Sky News", site: "news.sky.com", url: "https://feeds.skynews.com/feeds/rss/world.xml"),
        Feed(topic: .science, source: "Phys.org", site: "phys.org", url: "https://phys.org/rss-feed/breaking/"),
        Feed(topic: .science, source: "ScienceDaily", site: "sciencedaily.com", url: "https://www.sciencedaily.com/rss/top/science.xml"),
        Feed(topic: .science, source: "NASA", site: "nasa.gov", url: "https://www.nasa.gov/news-release/feed/"),
        Feed(topic: .sports, source: "ESPN", site: "espn.com", url: "https://www.espn.com/espn/rss/news"),
        Feed(topic: .sports, source: "ABC News", site: "abcnews.com", url: "https://abcnews.com/abcnews/sportsheadlines"),
        Feed(topic: .sports, source: "CBC Sports", site: "cbc.ca", url: "https://www.cbc.ca/webfeed/rss/rss-sports", only: ["sports"]),
    ]
}

/// A few real headlines for a break. Off until someone picks a topic. Nothing is asked for except when a break starts or
/// the paper is opened, never while a session runs, and each feed at most once an hour. Nothing is written down but the topics.
final class Paper {
    enum Answer { case data(Data), nothing
        /// No connection, so nobody was asked.
        case offline
    }
    /// The tests put their own here, so they never go online.
    var load: (Feed, @escaping (Answer) -> Void) -> Void = Fetch.go
    var feeds = Feed.all
    var now: () -> Date = Date.init
    /// A session runs. Whoever asks, nothing goes out.
    var busy: () -> Bool = { false }
    /// Something new to show on the open page.
    var changed: () -> Void = {}

    private let defaults: UserDefaults
    init(defaults: UserDefaults) { self.defaults = defaults }

    var topics: [Topic] {
        get { let s = defaults.stringArray(forKey: "paper.topics") ?? []; return Topic.allCases.filter { s.contains($0.rawValue) } }
        set {
            defaults.set(Topic.allCases.filter(newValue.contains).map(\.rawValue), forKey: "paper.topics")
            answer(); settle(); button?.tell(); changed()
        }
    }
    func toggle(_ t: Topic) { topics = topics.contains(t) ? topics.filter { $0 != t } : topics + [t] }
    /// The one in Settings, which says what is picked.
    weak var button: TopicsButton?

    // MARK: The question

    /// Asked during one break, and never again.
    private(set) var offers = false
    func offerSeen() { defaults.set(true, forKey: "paper.asked") }
    func answer() { offers = false; offerSeen() }
    func breakBegan() {
        offers = topics.isEmpty && !defaults.bool(forKey: "paper.asked")
        fetch()
    }
    func workBegan() { offers = false }

    // MARK: Getting it

    static let hour = 3600.0
    /// What each feed had and when it was asked. Only here, and gone when the app closes.
    private var got: [Feed: (asked: Date, lines: [Headline])] = [:]
    private var waiting: [Feed: Date] = [:]
    var loading: Bool { !waiting.isEmpty }
    /// What is on the page: five at most.
    private(set) var page: [Headline] = []
    /// Who else has a story, by its link.
    private(set) var others: [URL: [String]] = [:]
    /// And how each of them put it.
    private(set) var company: [URL: [Headline]] = [:]
    /// What was put together about a story, until the app closes. Nil while it is on its way.
    private(set) var told: [URL: Told] = [:]
    private var telling: Set<URL> = []
    /// Who was introduced already, and where. Nobody has to be told twice in one paper who Nvidia is.
    private var met: [String: URL] = [:]
    /// Longer than this and the newsroom's own words will do. Who it is about has less time, once the words are there.
    static let writing = 7.0, looking = 2.5
    /// The short version and who it is about. Asked for when a story is opened, and for the one after it.
    func tell(_ h: Headline) {
        guard !busy(), told[h.link] == nil, telling.insert(h.link).inserted else { return }
        var brief: String?, known: [Known]?, wrote = false, asking = true
        var again: (Bool) -> Void = { _ in }
        let end = { [weak self] (late: Bool) in
            guard let self, telling.contains(h.link), late || wrote else { return }
            let whole = late || known != nil
            if whole { telling.remove(h.link); again = { _ in } } else { DispatchQueue.main.asyncAfter(deadline: .now() + Self.looking) { again(true) } }
            let new = (known ?? []).filter { self.met[$0.name] == nil }
            for k in new { met[k.name] = h.link }
            told[h.link] = Told(brief: brief, known: new, whole: whole)
            if !asking { changed() } // or the page that asks would be made twice
        }
        again = end
        Brief.of(h, company[h.link] ?? []) { brief = $0; wrote = true; end(false) }
        Known.about(h) { known = $0; end(false) }
        asking = false
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.writing) { end(true) }
    }
    /// What stands in the town: what most newsrooms have, each in a scene of its own. Up to three.
    private(set) var stories: [Story] = []

    func fetch() {
        guard !topics.isEmpty, !busy() else { return }
        let now = now(), due = feeds.filter { f in topics.contains(f.topic) && waiting[f] == nil && (got[f].map { abs(now.timeIntervalSince($0.asked)) >= Self.hour } ?? true) }
        for f in due { waiting[f] = now }
        for f in due {
            load(f) { [weak self] answer in
                var lines: [Headline] = [], asked: Date? = now
                switch answer {
                case .data(let d): lines = Self.read(d, f, now)
                case .nothing: break
                case .offline: asked = nil
                }
                let finish = { [weak self] in self?.came(f, asked.map { ($0, lines) }) ?? () }
                if Thread.isMainThread { finish() } else { DispatchQueue.main.async(execute: finish) }
            }
        }
        if due.isEmpty, !loading { settle() }
    }
    private func came(_ f: Feed, _ what: (asked: Date, lines: [Headline])?) {
        guard waiting.removeValue(forKey: f) != nil else { return }
        got[f] = what
        if !loading { settle(); changed() }
    }
    /// A topic that was taken off stays out of the page, but a feed keeps its hour, so off and on again does not ask twice.
    private func settle() {
        let t = topics, all = got.filter { t.contains($0.key.topic) }.flatMap(\.value.lines)
        company = Talk.company(all); others = company.mapValues { $0.map(\.source) }
        page = Self.mix(all, now: now(), talk: others)
        stories = Self.scenes(all, now: now(), talk: others)
    }
    /// The most talked about first, and then whatever topic has none yet. No two alike, and nothing sad.
    static func scenes(_ all: [Headline], now: Date, talk: [URL: [String]]) -> [Story] {
        var out: [Story] = [], left = mix(all.filter { !Scene.isGrim($0) }, now: now, limit: 30, talk: talk).map(Story.init)
        while out.count < 3, !left.isEmpty {
            func rank(_ s: Story) -> [Int] { let h = s.headline!; return [out.filter { $0.headline!.topic == h.topic }.count - min(2, talk[h.link]?.count ?? 0), -Int(h.at.timeIntervalSince1970)] }
            let next = left.min { rank($0).lexicographicallyPrecedes(rank($1)) }!
            out.append(next)
            let near = Talk.words(next.line)
            left.removeAll { $0.scene == next.scene || Talk.words($0.line).intersection(near).count >= 2 }
        }
        return out
    }

    // MARK: Reading a feed

    static let kept = 12, oldest = 48 * 3600.0
    /// Two days, and five for pop culture, where fewer things happen and they are talked about for longer.
    static func oldest(_ t: Topic) -> Double { t == .culture ? 5 * 86400 : oldest }
    /// The newest few straight news stories in a feed. A feed that is broken or odd gives nothing.
    static func read(_ data: Data, _ f: Feed, _ now: Date) -> [Headline] {
        var out: [Headline] = []
        for i in FeedReader.read(data) {
            guard let title = plain(i.title), let link = safe(i.link, f), let at = date(i.date), isNews(title, link, i.tags) else { continue }
            let age = now.timeIntervalSince(at)
            guard age > -3600, age < oldest(f.topic) else { continue } // a clock a little ahead is fine, tomorrow's date is not
            out.append(Headline(title: title, link: link, source: f.source, at: min(at, now), topic: f.topic, gist: gist(i.about, under: title)))
        }
        return Array(out.sorted { $0.at > $1.at }.prefix(kept))
    }

    /// What it is about, in the publisher's words. Nothing is cut short: a whole article is no summary, and half a sentence isn't one either.
    static func gist(_ raw: String, under title: String) -> String {
        guard let s = plain(decoded(raw), 30...700), s.lowercased() != title.lowercased(), !["…", "...", "[…]", "[...]"].contains(where: s.hasSuffix), !s.contains("appeared first on") else { return "" }
        return s
    }

    /// Words only: no tags, no codes, no characters that hide or turn text around. Nothing is cut short; what does not fit is left out.
    static func plain(_ raw: String, _ long: ClosedRange<Int> = 12...180) -> String? {
        func bare(_ s: String) -> String { s.replacingOccurrences(of: "</?[A-Za-z][^<>]*>", with: "", options: .regularExpression) }
        let s = bare(decoded(bare(raw)))
        let clean = String(String.UnicodeScalarView(s.unicodeScalars.compactMap { c in
            switch c.properties.generalCategory {
            case .control, .lineSeparator, .paragraphSeparator, .spaceSeparator: return " "
            case .format, .privateUse, .surrogate, .unassigned: return nil
            default: return c
            }
        })).split(separator: " ").joined(separator: " ")
        guard long.contains(clean.count), clean.unicodeScalars.count < clean.count * 2, clean.contains(where: \.isLetter),
              clean.range(of: "&#?[A-Za-z0-9]{2,8};", options: .regularExpression) == nil else { return nil }
        return clean
    }
    private static let names = ["amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ", "ndash": "–", "mdash": "—", "lsquo": "‘", "rsquo": "’", "ldquo": "“", "rdquo": "”", "hellip": "…",
                                "bull": "•", "middot": "·", "pound": "£", "euro": "€", "yen": "¥", "cent": "¢", "deg": "°", "eacute": "é", "egrave": "è", "aacute": "á", "iacute": "í", "oacute": "ó", "uacute": "ú", "ntilde": "ñ", "ccedil": "ç", "ouml": "ö", "uuml": "ü", "auml": "ä"]
    static func decoded(_ s: String) -> String {
        guard s.contains("&") else { return s }
        var out = "", rest = s[...]
        while let a = rest.firstIndex(of: "&") {
            out += rest[..<a]
            let tail = rest[rest.index(after: a)...].prefix(10)
            if let end = tail.firstIndex(of: ";") {
                let name = String(tail[..<end]), code = name.hasPrefix("#x") || name.hasPrefix("#X") ? UInt32(name.dropFirst(2), radix: 16) : name.hasPrefix("#") ? UInt32(name.dropFirst()) : nil
                if let c = names[name] ?? code.flatMap(Unicode.Scalar.init).map({ String($0) }) { out += c; rest = rest[rest.index(after: end)...]; continue }
            }
            out += "&"
            rest = rest[rest.index(after: a)...]
        }
        return out + rest
    }

    /// A plain secure link on the publisher's own site, or nothing.
    static func safe(_ raw: String, _ f: Feed) -> URL? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard s.count < 600, let c = URLComponents(string: s), c.scheme?.lowercased() == "https", c.user == nil, c.password == nil, c.port == nil,
              let host = c.host?.lowercased(), within(host, f.site), let url = c.url else { return nil }
        let path = url.path.drop { $0 == "/" }
        return f.only.isEmpty || f.only.contains { path.hasPrefix($0 + "/") } ? url : nil
    }
    static func within(_ host: String, _ site: String) -> Bool { host == site || host.hasSuffix("." + site) }

    private static let zones = ["GMT": "+0000", "UTC": "+0000", "UT": "+0000", "Z": "+0000", "EST": "-0500", "EDT": "-0400", "CST": "-0600", "CDT": "-0500", "MST": "-0700", "MDT": "-0600", "PST": "-0800", "PDT": "-0700", "BST": "+0100"]
    private static let mail: [DateFormatter] = ["d MMM yyyy HH:mm:ss Z", "d MMM yyyy HH:mm Z"].map { let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = $0; f.isLenient = false; return f }
    /// "Thu, 24 Dec 2026 14:40:59 -0500", with a zone in numbers or letters, or "2026-12-24T19:40:59Z". No zone, no date: it could be off by half a day.
    static func date(_ raw: String) -> Date? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard s.count < 48 else { return nil }
        if s.dropFirst(4).first == "-" {
            let f = ISO8601DateFormatter()
            for o in [ISO8601DateFormatter.Options.withInternetDateTime, [.withInternetDateTime, .withFractionalSeconds]] { f.formatOptions = o; if let d = f.date(from: s) { return d } }
            return nil
        }
        var words = s.split(separator: " ").map(String.init)
        if words.first?.hasSuffix(",") == true { words.removeFirst() }
        if let z = words.last.flatMap({ zones[$0.uppercased()] }) { words[words.count - 1] = z }
        let t = words.joined(separator: " ")
        return mail.lazy.compactMap { $0.date(from: t) }.first
    }

    // MARK: What is news

    private static let places: Set<String> = ["opinion", "opinions", "commentary", "editorial", "editorials", "analysis", "column", "columns", "columnists", "live", "live-news", "live-updates", "liveblog", "live-blog", "video", "videos", "watch",
        "photos", "pictures", "gallery", "galleries", "image-article", "podcast", "podcasts", "audio", "radio", "blog", "blogs", "sponsored", "sponsor", "partner", "partners", "paid", "shopping", "deals", "reviews", "review", "quiz", "newsletter", "newsletters", "show", "events"]
    private static let kinds = ["soaps", "opinion", "commentary", "analysis", "editorial", "column", "op-ed", "sponsored", "sponsor", "partner content", "paid content", "advertisement", "live", "live blog", "live updates", "video", "videos", "photos", "podcast", "podcasts", "review", "reviews", "deals", "apod", "events", "newsletter", "product-recalls"]
    private static let starts = ["opinion", "analysis", "commentary", "editorial", "column", "op-ed", "review", "watch", "video", "live", "photos", "in photos", "in pictures", "pictures", "podcast", "listen", "movie review", "film review", "tv review", "album review", "music review", "book review", "what's on", "what’s on", "recap", "sponsored", "quiz", "apod", "follow live", "letters"]
    private static let first: Set<String> = ["why", "how", "what", "here's", "here’s", "inside", "should", "in defense of"]
    /// The same few rules for every source, about the kind of piece and never about what it says: no opinion, live pages, videos,
    /// pictures, adverts, recalls or explainers, no questions, and nothing that shouts in capitals.
    static func isNews(_ title: String, _ link: URL, _ tags: [String]) -> Bool {
        let t = title.lowercased()
        if link.pathComponents.contains(where: { places.contains($0.lowercased()) }) || link.path.lowercased().contains("live-updates") { return false }
        if tags.contains(where: { $0.lowercased().split(separator: "/").contains { kinds.contains($0.trimmingCharacters(in: .whitespaces)) } }) { return false }
        if starts.contains(where: { s in t.hasPrefix(s) && [":", " |", " -", " –", " —"].contains { t.dropFirst(s.count).hasPrefix($0) } }) { return false }
        if t.hasPrefix("follow live") || t.contains("timeline") || t.contains("explained") || t.hasPrefix("watch live") || t.contains("live updates") || t.contains("live blog") || t.contains("top headlines") { return false }
        if t.contains("?") || first.contains(where: { t.hasPrefix($0 + " ") }) { return false }
        let head = title.split(separator: ":", maxSplits: 1).first.map(String.init) ?? title // all of it, when there is no colon
        return !(head.filter(\.isLetter).count > 5 && head == head.uppercased())
    }

    // MARK: Putting the page together

    /// Five at most. Whoever has had the fewest goes next, first by topic and then by source, so no one fills the page. Today before yesterday, what several newsrooms have before what only one has, then the newest.
    static func mix(_ all: [Headline], now: Date, limit: Int = 5, talk: [URL: [String]] = [:]) -> [Headline] {
        var left = all.filter { now.timeIntervalSince($0.at) < oldest($0.topic) }.sorted { ($0.at, $1.title) > ($1.at, $0.title) }, out: [Headline] = []
        while out.count < limit, !left.isEmpty {
            func rank(_ h: Headline) -> [Int] { [out.filter { $0.topic == h.topic }.count, now.timeIntervalSince(h.at) > 86400 ? 1 : 0, -(talk[h.link]?.count ?? 0), out.filter { $0.source == h.source }.count] }
            let i = left.indices.min { rank(left[$0]).lexicographicallyPrecedes(rank(left[$1])) }! // the first of the best is the newest
            let next = left.remove(at: i)
            out.append(next)
            left.removeAll { same($0, next) }
        }
        return out.sorted { $0.at > $1.at }
    }
    /// The same story twice: one link, or nearly the same words. "Senate passes the farm bill" and "House passes the farm bill" are two.
    static func same(_ a: Headline, _ b: Headline) -> Bool {
        if a.link.host == b.link.host, a.link.path == b.link.path { return true }
        func words(_ s: String) -> [String] { s.lowercased().replacingOccurrences(of: ".", with: "").split { !$0.isLetter && !$0.isNumber }.map(String.init) }
        let x = words(a.title), y = words(b.title)
        if x == y { return true }
        let p = Set(x.filter { $0.count > 3 }), q = Set(y.filter { $0.count > 3 }), shared = p.intersection(q).count
        return shared >= 5 && Double(shared) >= 0.7 * Double(min(p.count, q.count))
    }
}

/// Takes the few fields the paper needs out of RSS or Atom. A feed that declares anything of its own, goes too deep or is broken gives nothing.
final class FeedReader: NSObject, XMLParserDelegate {
    struct Item { var title = "", link = "", date = "", about = "", tags: [String] = [] }
    private var items: [Item] = [], now: Item?, depth = 0, at = 0, field: String?, text = "", hostile = false
    static let most = 120, deepest = 32, longest = 2000
    private static let fields: Set<String> = ["title", "link", "pubDate", "published", "updated", "dc:date", "category", "description", "summary"]

    static func read(_ data: Data) -> [Item] {
        guard !data.isEmpty, data.count <= Fetch.limit else { return [] }
        let p = XMLParser(data: data), r = FeedReader()
        p.shouldResolveExternalEntities = false
        p.externalEntityResolvingPolicy = .never
        p.delegate = r
        return (p.parse() || r.items.count >= most) && !r.hostile ? r.items : []
    }
    private func refuse(_ p: XMLParser) { hostile = true; p.abortParsing() }
    func parser(_ p: XMLParser, foundInternalEntityDeclarationWithName name: String, value: String?) { refuse(p) }
    func parser(_ p: XMLParser, foundExternalEntityDeclarationWithName name: String, publicID: String?, systemID: String?) { refuse(p) }
    func parser(_ p: XMLParser, foundUnparsedEntityDeclarationWithName name: String, publicID: String?, systemID: String?, notationName: String?) { refuse(p) }
    func parser(_ p: XMLParser, resolveExternalEntityName name: String, systemID: String?) -> Data? { refuse(p); return nil }

    func parser(_ p: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
        depth += 1
        if depth > Self.deepest { return refuse(p) }
        if now == nil {
            if name == "item" || name == "entry" { now = Item(); at = depth }
        } else if depth == at + 1, Self.fields.contains(name) {
            field = name; text = ""
            if name == "link", let href = a["href"], a["rel"] ?? "alternate" == "alternate", now!.link.isEmpty { now!.link = href }
            if name == "category", let term = a["term"] { now!.tags.append(term) }
        }
    }
    func parser(_ p: XMLParser, foundCharacters s: String) { if field != nil, text.count <= Self.longest { text += s } }
    func parser(_ p: XMLParser, foundCDATA d: Data) { if field != nil, text.count <= Self.longest { text += String(decoding: d, as: UTF8.self) } }
    func parser(_ p: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        defer { depth -= 1 }
        guard var i = now else { return }
        if depth == at {
            items.append(i); now = nil
            if items.count >= Self.most { p.abortParsing() }
        } else if depth == at + 1, let f = field {
            let t = text.count > Self.longest ? "" : text
            switch f {
            case "title": if i.title.isEmpty { i.title = t }
            case "link": if i.link.isEmpty { i.link = t }
            case "description", "summary": if i.about.isEmpty { i.about = t }
            case "category": if i.tags.count < 40, !t.isEmpty { i.tags.append(t) }
            case "updated": if i.date.isEmpty { i.date = t }
            default: i.date = t // when it came out, not when it was last touched
            }
            now = i; field = nil
        }
    }
}

/// One plain question to one news site: no cookies, nothing kept, and a name that says only "a news reader".
final class Fetch: NSObject, URLSessionDataDelegate {
    static let limit = 2_000_000, patience = 8.0
    private let feed: Feed, done: (Paper.Answer) -> Void
    private var data = Data(), fine = false
    private init(_ feed: Feed, _ done: @escaping (Paper.Answer) -> Void) { self.feed = feed; self.done = done }

    static var quiet: URLSessionConfiguration {
        let c = URLSessionConfiguration.ephemeral
        c.httpCookieStorage = nil; c.httpShouldSetCookies = false; c.httpCookieAcceptPolicy = .never
        c.urlCache = nil; c.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        c.urlCredentialStorage = nil
        c.timeoutIntervalForRequest = patience; c.timeoutIntervalForResource = patience
        c.waitsForConnectivity = false
        return c
    }
    static func request(_ url: URL) -> URLRequest {
        var r = URLRequest(url: url)
        r.setValue("NewsReader/1.0", forHTTPHeaderField: "User-Agent")
        r.setValue("en", forHTTPHeaderField: "Accept-Language") // otherwise the Mac's own languages would go along
        r.setValue("application/rss+xml, application/atom+xml, application/xml, text/xml", forHTTPHeaderField: "Accept")
        return r
    }
    static func go(_ feed: Feed, _ done: @escaping (Paper.Answer) -> Void) {
        guard let url = URL(string: feed.url), url.scheme == "https" else { return done(.nothing) }
        let s = URLSession(configuration: quiet, delegate: Fetch(feed, done), delegateQueue: nil)
        s.dataTask(with: request(url)).resume()
        s.finishTasksAndInvalidate()
    }
    /// Another address is only followed when it is secure and the same publisher's.
    static func follows(_ url: URL?, _ feed: Feed) -> Bool {
        guard let url, url.scheme?.lowercased() == "https", url.user == nil, url.port == nil, let host = url.host?.lowercased() else { return false }
        return Paper.within(host, feed.site) || host == URL(string: feed.url)?.host
    }

    func urlSession(_ s: URLSession, task: URLSessionTask, willPerformHTTPRedirection r: HTTPURLResponse, newRequest: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(Self.follows(newRequest.url, feed) ? newRequest : nil)
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didReceive c: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        completionHandler(c.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust ? .performDefaultHandling : .cancelAuthenticationChallenge, nil)
    }
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive r: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        fine = (r as? HTTPURLResponse)?.statusCode == 200 && r.expectedContentLength <= Int64(Self.limit)
        completionHandler(fine ? .allow : .cancel)
    }
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive d: Data) {
        data.append(d)
        if data.count > Self.limit { fine = false; data = Data(); dataTask.cancel() }
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didCompleteWithError e: Error?) {
        let unreached: [URLError.Code] = [.notConnectedToInternet, .dataNotAllowed, .internationalRoamingOff, .cannotFindHost, .dnsLookupFailed]
        done(e == nil && fine ? .data(data) : (e as? URLError).map { unreached.contains($0.code) } == true ? .offline : .nothing)
    }
}

// MARK: What you see

/// The folded paper next to Pip.
final class FoldedPaper: StandingButton {
    init(press: @escaping () -> Void) {
        super.init("News", says: "News, a few short stories", on: false, press: press)
        toolTip = "News"
        size(66, 60)
    }
    required init?(coder: NSCoder) { fatalError() }
    override var corner: CGFloat { 12 }
    override func draw(_ dirtyRect: NSRect) {
        thing.place(NSRect(x: (bounds.width - 58) / 2, y: 2, width: 58, height: 58), Icon.at(58, "paper", small: true).cgImage(forProposedRect: nil, context: nil, hints: nil))
    }
}

/// What a story is about, as it stands in the town.
final class SceneView: StandingButton {
    private let scene: CGImage?
    override var lift: CGFloat { 7 }
    override var corner: CGFloat { 20 }
    init(_ s: Scene, side: CGFloat, press: @escaping () -> Void) {
        scene = Self.picture(s)
        super.init("", says: "A picture for this story", on: false, press: press)
        size(side * 1.25, side)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        guard let scene else { return }
        let r = Self.fit(scene, bounds.insetBy(dx: 4, dy: 4))
        thing.place(r, scene)
    }
    /// By day and without snow, cut to its edges.
    static func picture(_ s: Scene) -> CGImage? {
        let noon = Weather.snowyDay.clear
        guard let i = TownArt.image(s.art, noon) else { return nil }
        let e = TownArt.extent(s.art, noon), w = CGFloat(i.width), h = CGFloat(i.height)
        return i.cropping(to: CGRect(x: e.minX * w, y: (1 - e.maxY) * h, width: e.width * w, height: e.height * h))
    }
    static func fit(_ i: CGImage, _ r: NSRect) -> NSRect {
        let k = min(r.width / CGFloat(i.width), r.height / CGFloat(i.height)), s = NSSize(width: CGFloat(i.width) * k, height: CGFloat(i.height) * k)
        return NSRect(x: r.midX - s.width / 2, y: r.midY - s.height / 2, width: s.width, height: s.height)
    }
    /// Into a view whose top is up.
    static func draw(_ i: CGImage, in r: NSRect, _ c: CGContext) {
        let r = fit(i, r)
        NSImage(cgImage: i, size: r.size).draw(in: r, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high.rawValue])
    }
}

/// A topic to pick. As many as you like.
final class TopicTile: SoftButton {
    private let on: Bool
    private var face: QuietFace!
    override var corner: CGFloat { 21 }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    init(_ t: Topic, on: Bool, width: CGFloat, press: @escaping () -> Void) {
        self.on = on
        super.init(t.title, press: press)
        face = QuietFace(in: layer!, rests: on ? 0 : 1)
        setAccessibilityRole(.checkBox)
        setAccessibilityLabel(t.title)
        setAccessibilityValue(on ? 1 : 0)
        size(width, 42)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        let dark = Touch.dark(effectiveAppearance)
        face.draw(self, surface: bounds, scale: window?.backingScaleFactor ?? 2) { b in
            if on { Touch.well(b, radius: corner, dark: dark, fill: accent.withAlphaComponent(0.12)) }
            NSAttributedString(string: title, attributes: [.font: roundedFont(13, .semibold), .foregroundColor: on ? accent : NSColor.labelColor]).center(in: b)
        }
    }
}

/// The topics as a menu, for Settings. What is picked is written on it.
final class TopicsButton: NSPopUpButton, NSMenuDelegate {
    private unowned let app: AppDelegate
    init(_ app: AppDelegate) {
        self.app = app
        super.init(frame: .zero, pullsDown: true)
        menu!.delegate = self
        menuNeedsUpdate(menu!)
        toolTip = "Choose topics to get up to five headlines on a break, and big stories in your town."
        setAccessibilityLabel("News")
        app.paper.button = self
    }
    required init?(coder: NSCoder) { fatalError() }
    static func words(_ t: [Topic]) -> String {
        t.isEmpty ? "Off" : t.count == Topic.allCases.count ? "Every topic" : t.count <= 2 ? t.map(\.title).joined(separator: " and ") : "\(t.count) topics"
    }
    func tell() { menu!.items.first?.title = Self.words(app.paper.topics); synchronizeTitleAndSelectedItem() }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let p = app.paper
        menu.addItem(NSMenuItem(title: Self.words(p.topics), action: nil, keyEquivalent: ""))
        for t in Topic.allCases { menu.addItem(ActionItem(t.title, on: p.topics.contains(t)) { [app] in p.toggle(t); app.sounds.play(.tap) }) }
        guard !p.topics.isEmpty else { return }
        menu.addItem(.separator())
        menu.addItem(ActionItem("Turn Off") { [app] in p.topics = []; app.sounds.play(.tap) })
    }
}
