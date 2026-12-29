import AppKit

/// What a story in the news looks like in the town. Pictures from Art/town-news.py, and the rocket that is there already.
enum Scene: String, CaseIterable {
    case chip, robot, phone, car, latenight, premiere, concert, star, trophy, gavel, files, pen, capitol, podium, globe, bull, bear, deal, coins, rocket, stand
    var art: String { self == .rocket ? "rocket" : "news-" + rawValue }

    /// Words that point to it. The headline counts three times as much as the line under it.
    private static let words: [(Scene, String)] = [
        (.chip, "nvidia,chip,chips,chipmaker,chipmakers,semiconductor,semiconductors,amd,intel,tsmc,gpu,gpus,data center,data centers,micron"),
        (.robot, "ai,openai,chatgpt,anthropic,chatbot,chatbots,robot,robots,artificial intelligence,altman,humanoid"),
        (.phone, "apple,iphone,app,apps,tiktok,meta,google,smartphone,samsung,android,software,cyberattack,hackers,hacked,youtube,microsoft,amazon,internet,snapchat"),
        (.car, "tesla,ev,evs,ford,gm,toyota,automaker,automakers,car,cars,vehicle,vehicles,rivian,waymo,auto,truck,trucks,robotaxi"),
        (.latenight, "kimmel,colbert,fallon,seth meyers,late night,late-night,talk show,tonight show,snl,saturday night live,comedian,comedy,podcast,daily show,conan,john oliver,letterman,the view"),
        (.premiere, "film,films,movie,movies,box office,oscar,oscars,hollywood,netflix,disney,hbo,trailer,sequel,premiere,premieres,director,streaming,series,emmy,emmys,golden globes,marvel,avengers,warner,paramount,pixar,screenplay,sitcom,reboot"),
        (.concert, "album,albums,song,songs,singer,concert,concerts,grammy,grammys,musician,rapper,band,music,billboard,beyonce,taylor swift,bad bunny,guitarist,drummer,country star,pop star,festival,coachella,spotify"),
        (.star, "actor,actress,celebrity,celebrities,married,wedding,engaged,engagement,dating,kardashian,royal,royals,prince,princess,king charles,divorce,couple,influencer,fashion,red carpet,met gala,supermodel,reality star"),
        (.trophy, "nfl,nba,mlb,nhl,wnba,championship,playoff,playoffs,quarterback,super bowl,touchdown,finals,world cup,olympic,olympics,fifa,coach,wins title,bowl game,world series,final four,ncaa,home run,knicks,lakers,chiefs,yankees,dodgers,bears,cowboys"),
        (.gavel, "lawsuit,lawsuits,sues,sued,suing,judge,court,trial,jury,verdict,charges,charged,charge,indicted,indictment,guilty,sentenced,appeal,settlement,prosecutors,fraud,antitrust,supreme court,illegally,illegal,ruling,arrested"),
        (.files, "files,documents,records,investigation,investigators,probe,inquiry,leaked,epstein,subpoena,unsealed,scandal,whistleblower,redacted"),
        (.pen, "veto,vetoes,vetoed,vetoing,signs,signed,sign,signing,executive order,executive orders,bill,law,treaty,pardon,pardons"),
        (.capitol, "congress,senate,senator,senators,lawmakers,midterm,midterms,election,elections,vote,votes,voters,democrats,republicans,shutdown,house speaker,impeach,impeachment,ballot,legislation,sworn in"),
        (.podium, "president,trump,white house,governor,mayor,campaign,prime minister,press secretary,vance,cabinet,administration,pentagon"),
        (.globe, "tariff,tariffs,sanctions,cuba,havana,china,russia,ukraine,nato,embassy,foreign,ceasefire,united nations,taiwan,iran,israel,venezuela,canada,mexico,greenland,europe,european,military,diplomats,summit,beijing,moscow"),
        (.deal, "merger,mergers,merge,acquire,acquires,acquisition,buyout,takeover,deal,deals,bid,stake,ipo,private equity,investment bank,investment banks,investment banking"),
        (.coins, "fed,federal reserve,interest rates,rates,rate,inflation,bank,banks,mortgage,economy,economic,jobs report,unemployment,prices,dollar,bitcoin,crypto,taxes,tax,goldman,goldman sachs,jpmorgan,retail,spending,billionaire,profit,profits,earnings,layoffs"),
        (.rocket, "nasa,spacex,astronaut,astronauts,moon,mars,orbit,rocket,rockets,satellite,satellites,space station,spacecraft,blue origin"),
    ]
    private static let market = " stock | stocks | shares | dow | nasdaq | wall street | s&p | futures | market | markets "
    private static let up = " rise | rises | rose | gain | gains | rally | rallies | soar | soars | surge | surges | climb | climbs | jump | jumps | record | high | highs | higher | up "
    private static let down = " fall | falls | fell | slip | slips | drop | drops | slump | slumps | plunge | plunges | tumble | tumbles | sink | sinks | lower | down | slide | slides | retreat | selloff | sell-off "
    private static let lists = words.map { ($0.0, $0.1.split(separator: ",").map { " \($0) " }) }
    /// Where a story goes that gives nothing away.
    private static let usual: [Topic: [Scene]] = [.business: [.coins, .deal], .culture: [.star, .premiere, .concert, .latenight], .politics: [.podium, .capitol, .pen], .technology: [.phone, .robot, .chip], .world: [.globe], .science: [.stand, .rocket], .sports: [.trophy]]

    /// Only the words, with a space around each.
    static func bare(_ s: String) -> String {
        let t = s.lowercased().replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: "'s", with: "")
        return " " + String(t.map { $0.isLetter || $0.isNumber || $0 == "&" || $0 == "-" ? $0 : " " }).split(separator: " ").joined(separator: " ") + " "
    }
    private static func any(_ list: String, _ s: String) -> Bool { list.split(separator: "|").contains { s.contains($0) } }

    private static func first(_ list: String, _ s: String) -> Int? { list.split(separator: "|").compactMap { s.range(of: $0).map { s.distance(from: s.startIndex, to: $0.lowerBound) } }.min() }

    static func of(_ h: Headline) -> Scene {
        let title = bare(h.title), gist = bare(h.gist)
        // Which way it goes is the first word about it: "Stocks rise as rates fall" is a good day.
        if any(market, title) { let d = first(down, title), u = first(up, title); if d != nil || u != nil { return (d ?? .max) < (u ?? .max) ? .bear : .bull } }
        let near = usual[h.topic] ?? []
        var best = near.first ?? .stand, most = 0
        for (scene, list) in lists {
            let n = list.reduce(0) { $0 + (title.contains($1) ? 6 : 0) + (gist.contains($1) ? 2 : 0) }
            guard n > 0 else { continue }
            let all = n + (near.contains(scene) ? 1 : 0)
            if all > most { best = scene; most = all }
        }
        return best
    }

    private static let deadly = " killed | kills | kill | killing | dead | death | deaths | deadly | dies | died | dying | murder | murdered | murders | shooting | shootings | massacre | suicide | overdose | victims | funeral | hostage | hostages | bodies | casualties | wounded | genocide | slain | stabbing | stabbed | fatal | fatally | bombing | famine | obituary | mourns | mourn | in memoriam | paralyzed "
    private static let cruel = " rape | raped | assault | assaulted | abuse | abused | abuser | trafficking | cancer | injured | crash | crashes | crashed | crashing | wildfire | earthquake | kidnapped "
    /// Nobody's worst day becomes something to look at in a small happy town. These are in the paper only.
    static func isGrim(_ h: Headline) -> Bool { let t = bare(h.title); return any(deadly, t) || any(deadly, bare(h.gist)) || any(cruel, t) }
}

/// Something from the real world that stands in the town for a while: a story in the news, or a day everybody knows about.
struct Story: Equatable {
    let scene: Scene, line: String, source: String, link: URL
    var headline: Headline?
    init(_ h: Headline) { scene = Scene.of(h); line = h.title; source = h.source; link = h.link; headline = h }
    init(_ scene: Scene, _ m: Moment) { self.scene = scene; line = m.line; source = ""; link = m.link }
}

/// Which stories several newsrooms have at once. That is what people are talking about, and no one here has to decide it.
enum Talk {
    private static let empty: Set<String> = Set("about after again against also been before being between could does down during each from have having here into just made make makes more most much only other over said says same should some such than that their them then there these they this those through under until very were what when where which while will with would year years week weeks month months today first last news told according people percent million billion report reports latest come comes move moves part role release released back still even take takes time times near amid among show shows star stars head three four five wednesday thursday friday saturday sunday monday tuesday donald".split(separator: " ").map(String.init))
    static func words(_ s: String) -> Set<String> {
        Set(Scene.bare(s).split(whereSeparator: { $0 == " " || $0 == "-" }).filter { $0.count > 3 }.map { w in w.count > 4 && w.hasSuffix("s") ? String(w.dropLast()) : String(w) }.filter { !empty.contains($0) && !empty.contains($0 + "s") })
    }
    /// The other newsrooms that have the same story, for each one that has company.
    static func others(_ all: [Headline]) -> [URL: [String]] { company(all).mapValues { $0.map(\.source) } }
    /// One headline from each of them.
    static func company(_ all: [Headline]) -> [URL: [Headline]] {
        let titles = all.map { words($0.title) }, whole = all.indices.map { titles[$0].union(words(all[$0].gist)) }
        var often: [String: Int] = [:]
        for w in whole { for x in w { often[x, default: 0] += 1 } }
        let n = Double(max(2, all.count)), full = log(n)
        /// A word nearly every story has says little, and a rare one a lot.
        func weight(_ w: String) -> Double { log(n / Double(often[w] ?? 1)) / full }
        var out: [URL: [Headline]] = [:]
        for i in all.indices {
            var with: [Headline] = []
            for j in all.indices where j != i && all[j].source != all[i].source && !with.contains(where: { $0.source == all[j].source }) {
                let shared = titles[i].intersection(whole[j]).union(titles[j].intersection(whole[i]))
                guard shared.count >= 3, titles[i].intersection(titles[j]).count >= 1, shared.reduce(0, { $0 + weight($1) }) >= 1.45 else { continue }
                with.append(all[j])
            }
            if !with.isEmpty { out[all[i].link] = with }
        }
        return out
    }
}

extension TownScene {
    /// The front of the island grows a little for what is in the news.
    static let square: CGFloat = 2.5
    /// How many fit side by side in front of the houses.
    static func room(_ width: CGFloat) -> Int { min(3, max(1, Int(width / 2.3))) }

    func makeNews() {
        let all = visitors.news.filter { TownArt.image($0.scene.art, weather) != nil }.prefix(Self.room(land.width)), step = min(3.1, land.width / CGFloat(max(1, all.count)))
        for (i, s) in all.enumerated() {
            let x = land.midX + (CGFloat(i) - CGFloat(all.count - 1) / 2) * step, y = land.minY + 1.2
            shadow(x, y, 0.95, z: -0.1)
            let l = stand(s.scene.art, x, y, -0.1)
            world.addSublayer(l)
            if weather.dark { warm(x, y, 3.6, 2.4, z: 0.5, 4 + Double(i)) }
            found.append(Found(layer: l, body: TownArt.extent(s.scene.art, weather), line: s.line, link: s.link, from: s.source.isEmpty ? nil : s.source))
        }
    }
}
