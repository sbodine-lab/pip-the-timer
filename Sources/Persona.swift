import AppKit

/// How Pip talks, moves and sounds. He stays the same Pip: on your side, never mean, and never louder than the moment.
/// Whoever never chose has the first one, which is how he always was.
enum Persona: String, CaseIterable {
    case bubbly, calm, hype, strict, deadpan, fancy, sergeant
    static var now = Persona.bubbly

    var title: String { switch self { case .sergeant: "Drill Sergeant"; default: rawValue.capitalized } }
    /// What he is like, in a few words.
    var about: String {
        switch self {
        case .bubbly: "Happy to be here"
        case .calm: "Soft voice, no rush"
        case .hype: "Your loudest fan"
        case .strict: "Small but firm"
        case .deadpan: "Thrilled, you can tell"
        case .fancy: "At your service"
        case .sergeant: "Gets you moving"
        }
    }
    /// The look on his face when he introduces himself.
    var face: Mood { switch self { case .bubbly: .hello; case .calm: .rest; case .hype: .cheer; case .strict: .work; case .deadpan: .doubt; case .fancy: .happy; case .sergeant: .push } }
    /// On top of what the ball he is wearing does.
    var nature: Nature {
        switch self {
        case .bubbly: Nature()
        case .calm: Nature(hop: 0.6, float: 1.2, weight: 1.25, lap: 1.12)
        case .hype: Nature(hop: 1.35, bounces: 1, soft: 1.15, weight: 0.8, lap: 0.9)
        case .strict: Nature(hop: 0.55, soft: 0.6, weight: 1.2)
        case .deadpan: Nature(hop: 0.35, soft: 0.8, weight: 1.45, lap: 1.18)
        case .fancy: Nature(hop: 0.75, soft: 0.8, float: 1.2, lap: 1.08)
        case .sergeant: Nature(hop: 1.05, soft: 0.7, float: 0.85, weight: 1.1, lap: 0.92)
        }
    }
    /// How high his two little knocks are.
    var pitch: Double { switch self { case .bubbly: 1; case .calm: 0.8; case .hype: 1.22; case .strict: 0.9; case .deadpan: 0.66; case .fancy: 1.08; case .sergeant: 0.74 } }

    // MARK: What he says

    struct Script {
        /// The first words, and what comes under them.
        var hello: String, intro: String
        var rush: String, house: String
        /// At the desk: on a break, with the day done, a goal finished, and before the very first.
        var rest: [String], done: [String], doneTown: [String], flag: [String], first: String
        /// The start of a day, in the town that has a name and otherwise by the clock.
        var town: [String], night: String, morning: [String], noon: [String], evening: [String]
        /// After a break nobody came back from, five times. Without a second line it's the reason to come back, and "PAST" is how long ago the break ended.
        var fetch: [(String, String?)], back: String
        /// With a timer running and you somewhere else, the first, second and third time.
        var stray: [String], over: String, ride: String, shut: String
        /// Off for a walk, a game that went better than ever, and the sites that stay shut.
        var walk: String, best: String, door: String
        /// The end of a small start, each time it goes on, and what asks for the first step.
        var tiny: String, roll: [String]
        /// When little has happened by the afternoon, by five and by the evening, and when something is due today.
        var nudge: [String]
        /// Under it: that a slow day is fine, then what comes of doing a little now.
        var kind: [String]
    }
    var script: Script { Self.scripts[self]! }

    /// Anything with "TOWN" or "NAME" in it.
    static func fill(_ s: String, _ what: String) -> String { s.replacingOccurrences(of: "TOWN", with: what).replacingOccurrences(of: "NAME", with: what) }

    private static let scripts: [Persona: Script] = [
        .bubbly: Script(
            hello: "Hi, I'm Pip!", intro: "I'll keep time while you work.",
            rush: "Here we go.", house: "Our first house!",
            rest: ["Stretch your legs. I'll wait here.", "Take your time.", "Snack time. I packed a whole watermelon.", "Look out the window for a bit."],
            done: ["That's the day. Nicely done.", "All done. I did a victory lap for us.", "Good day. Go enjoy your evening."],
            doneTown: ["I'll turn out the lights in TOWN.", "TOWN had a good day, thanks to you.", "All quiet in TOWN. Nice work."],
            flag: ["You finished it. That flag's yours.", "Done, just like you said.", "One finished thing. Feels good."],
            first: "What should we start with?",
            town: ["Good to be back in TOWN.", "TOWN looks nice today.", "Morning light suits TOWN."], night: "Still up? I'll keep you company.",
            morning: ["Good morning. Ready when you are.", "Hi again. I saved you a seat.", "New day. Let's do one good thing."],
            noon: ["Good to see you.", "I saved you the seat by the window.", "I had a nap and dreamed we owned a bakery."],
            evening: ["I left the desk lamp on.", "A quiet hour is a good hour.", "One more, or call it a day. Both are fine."],
            fetch: [("Break's over", nil), ("Ready to go back?", "PAST"), ("Let's go together.", "Just ten minutes to get back into it."), ("Still here for you.", "PAST"), ("I'll be at the desk.", "Come over when you're ready.")], back: "You're already back.",
            stray: ["This way.", "I saved your spot.", "Back to it?"], over: "Break's over", ride: "Back to work we go.", shut: "NAME can wait.",
            walk: "It's nice out. I checked.", best: "Your best yet!", door: "Pick a site and I'll block it.",
            tiny: "What's the tiniest first step?", roll: ["That's one!", "You're rolling.", "Look at you go."],
            nudge: ["Shall we do one?", "Still time for one.", "One small one tonight?", "Let's get ahead of it."],
            kind: ["A slow start still counts.", "Ten minutes now, an easy evening later.", "You'll be glad you did."]),
        .calm: Script(
            hello: "Hi. I'm Pip.", intro: "We can take this slowly.",
            rush: "Here we go, softly.", house: "A little house.",
            rest: ["Take a slow breath.", "No rush.", "Look at something far away for a while.", "Tea might be nice."],
            done: ["That was enough.", "The rest can wait until tomorrow.", "Well done. Now rest."],
            doneTown: ["TOWN is quiet now.", "The lights are low in TOWN.", "TOWN is asleep. Nicely done."],
            flag: ["Finished. Let that sink in.", "You saw it through.", "That one's done."],
            first: "Pick one small thing.",
            town: ["TOWN is just how you left it.", "Good to see you in TOWN.", "A soft sort of day in TOWN."], night: "It's late. I'll keep my voice down.",
            morning: ["Good light this morning.", "One thing at a time today.", "The day is new. No need to rush it."],
            noon: ["There's still time.", "The chair by the window is free.", "A quiet afternoon."],
            evening: ["The lamp's on.", "One soft hour, then we'll see.", "The day is winding down. So can you."],
            fetch: [("The break's over.", nil), ("I came to walk you back.", "PAST"), ("Side by side, then.", "Ten minutes. We can stop after that."), ("Whenever you're ready.", "PAST"), ("I'll be at the desk.", "The lamp's on.")], back: "You're back.",
            stray: ["This way.", "Your spot's still here.", "Let's go back."], over: "The break's over.", ride: "A slow walk back.", shut: "Not NAME today.",
            walk: "Go slowly. It's all still out there.", best: "Your best so far.", door: "Pick a site. I'll close it quietly.",
            tiny: "What's one small thing?", roll: ["One small thing.", "Easy does it.", "This feels good."],
            nudge: ["The day has room left.", "One quiet one?", "A little before bed?", "Let's start softly."],
            kind: ["No harm done. The day is still here.", "A little now, and tonight is yours.", "One small thing is enough."]),
        .hype: Script(
            hello: "I'm Pip. Let's go!", intro: "You work, I cheer.",
            rush: "Fast forward!", house: "First one on the board!",
            rest: ["Water, then round two.", "Shake it out.", "Halftime. I brought orange slices.", "You earned this one."],
            done: ["That's the day. Huge.", "Full street! Look at that.", "Big day. We need a bigger shelf."],
            doneTown: ["TOWN is on its feet.", "Big win for TOWN.", "TOWN is talking about you."],
            flag: ["You called it and you did it!", "That's a highlight.", "Finished strong."],
            first: "First one. Pick it and go!",
            town: ["Big day in TOWN.", "TOWN is ready when you are.", "Home game in TOWN."], night: "Night game. I like it.",
            morning: ["Up early. Love to see it.", "Clean slate. Let's use it.", "First play of the day. What is it?"],
            noon: ["Second half. This is where you shine.", "Plenty of day left.", "I've got a good feeling about this hour."],
            evening: ["One good one before the buzzer.", "Finish strong, then rest.", "Under the lights. Let's go."],
            fetch: [("Halftime's over!", nil), ("Coach wants you back in.", "PAST"), ("Let's run it together.", "Ten minutes, full speed. Then we'll see."), ("Fourth quarter.", "PAST"), ("I'll hold your spot.", "I'm at the desk when you're ready.")], back: "Already back. Love it.",
            stray: ["Back in the game!", "Your spot's open.", "Eyes on the ball. That's me."], over: "And we're back!", ride: "Fast lane. Hold on!", shut: "NAME? Not this game.",
            walk: "Fresh air. Go get it.", best: "New record!", door: "Pick a site. I'm on defense.",
            tiny: "What's the first tiny play?", roll: ["One! Again?", "You're on a roll.", "Unstoppable."],
            nudge: ["Second wind!", "Let's steal one!", "One under the lights?", "Clock's on. We've got this!"],
            kind: ["Slow first half? Happens to the best.", "One good one and tonight is all yours.", "Future you is already cheering."]),
        .strict: Script(
            hello: "Pip. Your timer.", intro: "We'll start on time.",
            rush: "Moving along.", house: "One house. Approved.",
            rest: ["Break approved.", "Stand up. Drink water.", "Rest properly. It's on the schedule.", "Step away from the screen, please."],
            done: ["Day complete. Well done.", "That was good work. I mean it.", "Everything on the list is done."],
            doneTown: ["TOWN is in order. So are you.", "Lights out in TOWN. Good work.", "TOWN runs on time because of you."],
            flag: ["You said it and you did it.", "Finished. Noted, in ink.", "Goal met."],
            first: "One thing. Which one?",
            town: ["TOWN is open.", "TOWN starts on time today.", "All present in TOWN."], night: "It's late. Make it count, then bed.",
            morning: ["On time. I like that.", "Good morning. Hardest thing first.", "The desk is ready."],
            noon: ["This hour is reserved for you.", "Lunch is over.", "Phone away. Let's begin."],
            evening: ["One focused hour, then you're free.", "One more, done well.", "Finish what's open. Leave the rest."],
            fetch: [("Break's over. Back to it.", nil), ("It's time.", "PAST"), ("This is me being firm.", "Ten minutes. Then we'll talk."), ("I'm still here.", "PAST"), ("I'll be at the desk.", "On time, as usual.")], back: "Already at your desk. Good.",
            stray: ["Not now.", "This way, please.", "We had a plan."], over: "Break's over.", ride: "Back to your desk.", shut: "NAME is closed.",
            walk: "Shoes on. Ten minutes outside.", best: "A new best. Recorded.", door: "Pick a site. It stays shut.",
            tiny: "Name one small step.", roll: ["Step one, done.", "Carry on.", "Very good."],
            nudge: ["Time to begin.", "One before dinner.", "One, then you're free.", "This comes first."],
            kind: ["The morning is over. The day isn't.", "Do one now and the evening is yours.", "Slow days are allowed. So is one good hour."]),
        .deadpan: Script(
            hello: "I'm Pip. I'm a ball.", intro: "I also keep time.",
            rush: "Whee.", house: "It's a house.",
            rest: ["Nothing is happening. It's lovely.", "Take a break. I'll be doing the same thing.", "I'm going to look at a wall.", "Enjoy it. I'll try to contain myself."],
            done: ["That's the day. This is my thrilled face.", "Done. We should tell someone.", "You're finished. I'm almost moved."],
            doneTown: ["TOWN clapped. Two people and a duck.", "TOWN is proud. It said so quietly.", "Nothing left to do in TOWN. Good."],
            flag: ["Finished. I blinked twice.", "You did the thing you said. Rare.", "It has a flag now."],
            first: "Pick something. I'm free.",
            town: ["TOWN. Still standing.", "Another day in TOWN.", "Traffic in TOWN is light."], night: "It's late. Even the moon looks tired.",
            morning: ["The sun came back. Show-off.", "I'm awake. That's my update.", "Morning. It happens."],
            noon: ["It's the afternoon. No one can stop it.", "I saved you a seat. There was no competition.", "I dreamed about a spreadsheet. It was fine."],
            evening: ["I turned the lamp on. Big day for me.", "Evening. Top three time of day.", "The moon's out. Nobody asked."],
            fetch: [("Break's over. Tragic.", nil), ("Hi. It's the clock.", "PAST"), ("I walked all this way.", "Ten minutes. We can both complain."), ("Still me.", "PAST"), ("I'll be at the desk.", "I have nowhere else to be.")], back: "Oh. You're working. Nice.",
            stray: ["Interesting. Anyway.", "Your work misses you.", "That was fun. Come on."], over: "Break's over. Tragic.", ride: "Free ride. Don't tip.", shut: "NAME. Bold. No.",
            walk: "Outside. Big room, blue ceiling.", best: "Your best yet. I nearly moved.", door: "Pick a site. I'll be the door.",
            tiny: "What's the least we can do?", roll: ["Huh. It worked.", "Suspiciously good.", "Is this fun?"],
            nudge: ["It's me. And the clock.", "The day kept going. Odd.", "One, then pajamas.", "It has a time. I checked."],
            kind: ["Slow day. I've had worse. I'm a ball.", "Work now, couch later. The couch agreed.", "Future you says thanks. Flatly."]),
        .fancy: Script(
            hello: "Pip, at your service.", intro: "I shall keep the time.",
            rush: "Allow me to hurry it along.", house: "A fine first house.",
            rest: ["Your break is served.", "Do put your feet up.", "I shall mind the clock.", "Some fresh air, perhaps?"],
            done: ["Splendid. That will be all for today.", "A very fine day's work.", "I shall dim the lamps."],
            doneTown: ["TOWN sends its regards.", "The lamps are lit in TOWN, for you.", "A fine day for TOWN."],
            flag: ["Finished, and with style.", "I shall have that one framed.", "Beautifully done."],
            first: "What shall it be first?",
            town: ["Welcome home to TOWN.", "TOWN awaits you.", "TOWN is looking its best."], night: "A late supper of work. Very well.",
            morning: ["Good morning. The desk is ready.", "Your day, lightly toasted.", "The sun has arrived. I let it in."],
            noon: ["Your window seat is ready.", "Good afternoon. Shall we?", "I've kept the afternoon free."],
            evening: ["The lamp is lit.", "A quiet hour, perhaps.", "Good evening. One more, or shall I close up?"],
            fetch: [("Your work is served.", nil), ("Pardon me. It's time.", "PAST"), ("I must insist. Politely.", "Ten minutes, and then we shall see."), ("Forgive me. It's me again.", "PAST"), ("I shall be at the desk.", "No rush at all.")], back: "Ah. Already at it.",
            stray: ["This way, if I may.", "I've kept your place.", "Your desk is asking for you."], over: "Your break has concluded.", ride: "Your carriage.", shut: "NAME is not receiving.",
            walk: "The weather is quite agreeable.", best: "A new best. Distinguished.", door: "Pick a site. I shall mind the door.",
            tiny: "Something small to start?", roll: ["Well begun.", "Marvelous pace.", "Simply splendid."],
            nudge: ["Might I suggest one?", "A little before supper?", "One by lamplight?", "If I may, this one first."],
            kind: ["A slow start is no trouble at all.", "One now, and the evening is entirely yours.", "Tomorrow will thank you."]),
        .sergeant: Script(
            hello: "Pip, reporting for duty!", intro: "Let's get you moving.",
            rush: "Double time!", house: "House secured.",
            rest: ["At ease.", "Water. That's an order.", "Recover. You'll need it.", "Stretch it out."],
            done: ["Mission complete. Go rest.", "Dismissed. Proud of you.", "Good work today."],
            doneTown: ["TOWN is secure. You did that.", "TOWN salutes you.", "Lights out in TOWN."],
            flag: ["Objective taken!", "You said you would, and you did.", "Flag's up. Well earned."],
            first: "Smallest step first. Go.",
            town: ["Roll call in TOWN. You're here. Good.", "TOWN is up. So are we.", "Boots on the ground in TOWN."], night: "Just us and the owls. Good.",
            morning: ["Up and at it.", "You got up. That's the first win.", "Morning. Pick a hill."],
            noon: ["The couch can wait.", "The middle is where it counts.", "You're not tired. You're warmed up."],
            evening: ["One more push, then blankets.", "Finish the day right.", "Quiet now. Focus."],
            fetch: [("Break's over. Move out!", nil), ("I marched here to get you.", "PAST"), ("On your feet. Both of us.", "Ten minutes. Anybody can do ten."), ("I don't leave people behind.", "PAST"), ("I'll hold the position.", "I'm at the desk. Come find me.")], back: "Already in position. Good.",
            stray: ["Off course. Follow me.", "Wrong hill.", "Nobody gets left behind."], over: "Break's over. Move out!", ride: "Get in. We're going!", shut: "NAME? Negative.",
            walk: "Outside. March.", best: "New best. Outstanding!", door: "Name the site. I'll guard the gate.",
            tiny: "Smallest step. Name it.", roll: ["One down. More?", "Keep moving.", "Outstanding!"],
            nudge: ["Fall in. One round.", "Daylight's burning.", "Last push of the day.", "Eyes on the target."],
            kind: ["Rough start. Happens to everyone.", "One now and tonight you rest.", "You never have to do it all. Just one."]),
    ]

    /// What he says while you choose: hello first, and with every tap something else he would say.
    func sample(_ n: Int) -> (words: String, mood: Mood) {
        let s = script, all = [(s.hello + " " + s.intro, face), (s.done[0], .cheer), (s.fetch[1].0, .happy), (s.morning[0], face), (s.flag[0], .cheer), (s.rest[0], .rest), (s.stray[2], .doubt), (s.noon[0], face), (s.done[1], .cheer), (s.morning[1], face)]
        let (words, mood) = all[n % all.count]
        return (words, self == .deadpan ? .doubt : self == .calm && mood == .cheer ? .rest : mood)
    }
}

extension Nature {
    static func * (a: Nature, b: Nature) -> Nature { Nature(hop: a.hop * b.hop, bounces: max(a.bounces, b.bounces), soft: a.soft * b.soft, float: a.float * b.float, weight: a.weight * b.weight, lap: a.lap * b.lap) }
}

extension AppDelegate {
    var persona: Persona {
        get { Persona.now }
        set {
            Persona.now = newValue; defaults.set(newValue.rawValue, forKey: "pip.persona")
            sounds.voice = newValue.pitch
            settings.refresh(); today.refresh()
        }
    }
    func loadPersona() { Persona.now = Persona(rawValue: defaults.string(forKey: "pip.persona") ?? "") ?? .bubbly; sounds.voice = Persona.now.pitch }
    /// Whether that was ever asked. Someone who had Pip before there was a choice hears about it once.
    var personaAsked: Bool { get { defaults.object(forKey: "pip.persona") != nil } set { if newValue, !personaAsked { defaults.set(Persona.now.rawValue, forKey: "pip.persona") } } }
}

// MARK: Choosing

/// Pip next to a speech bubble. He says one line, letter by letter, in the space it needs from the start, so nothing moves.
final class Talker: NSView {
    static let size = NSSize(width: 500, height: 158)
    let pip: PipView
    private let words = NSTextField(wrappingLabelWithString: ""), bubble = CAShapeLayer()
    private var line = "", shown = 0, clock: Timer?
    private let font = roundedFont(19, .semibold)
    var onTap: () -> Void = {}
    private(set) var said = ""

    init(wearing: [String]) {
        var tap: () -> Void = {}
        pip = PipView(Persona.now.face, wearing, side: 132) { tap() }
        super.init(frame: NSRect(origin: .zero, size: Self.size))
        tap = { [weak self] in self?.onTap() }
        widthAnchor.constraint(equalToConstant: Self.size.width).isActive = true
        heightAnchor.constraint(equalToConstant: Self.size.height).isActive = true
        wantsLayer = true
        layer!.addSublayer(bubble)
        pip.translatesAutoresizingMaskIntoConstraints = true
        pip.setFrameOrigin(NSPoint(x: 4, y: 0))
        addSubview(pip)
        words.isSelectable = false; words.alignment = .left; words.maximumNumberOfLines = 4
        words.frame = NSRect(x: 184, y: 34, width: 288, height: 100)
        addSubview(words)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layout() { super.layout(); shape() }
    override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); shape(); write() }
    private var high: CGFloat = 60
    private func shape() {
        let box = CGRect(x: 160, y: 92 - high / 2, width: 332, height: high), p = CGMutablePath(), dark = Touch.dark(effectiveAppearance)
        p.addRoundedRect(in: box, cornerWidth: 22, cornerHeight: 22)
        // The pointer, down to Pip.
        let foot = max(box.minY + 16, 74)
        p.move(to: CGPoint(x: box.minX + 10, y: foot + 14)); p.addQuadCurve(to: CGPoint(x: box.minX - 15, y: foot - 10), control: CGPoint(x: box.minX - 1, y: foot + 6))
        p.addQuadCurve(to: CGPoint(x: box.minX + 10, y: foot - 8), control: CGPoint(x: box.minX, y: foot - 10)); p.closeSubpath()
        CATransaction.begin(); CATransaction.setDisableActions(true)
        bubble.path = p; bubble.fillRule = .nonZero
        bubble.fillColor = (dark ? NSColor(white: 1, alpha: 0.11) : NSColor(white: 0, alpha: 0.055)).cgColor
        CATransaction.commit()
    }

    /// `quietly` for a page that is only drawn again.
    func say(_ s: (words: String, mood: Mood), quietly: Bool = false) {
        clock?.invalidate(); clock = nil
        line = s.words; said = s.words; pip.mood = s.mood
        setAccessibilityElement(true); setAccessibilityRole(.staticText); setAccessibilityLabel("Pip says: " + line)
        let need = NSAttributedString(string: line, attributes: [.font: font]).boundingRect(with: NSSize(width: 284, height: 400), options: [.usesLineFragmentOrigin]).height
        let was = high; high = min(140, max(58, ceil(need) + 32))
        words.frame = NSRect(x: 182, y: 92 - ceil(need) / 2 - 1, width: 292, height: ceil(need) + 2)
        shape()
        if Feel.on, !quietly, was != high { let a = CASpringAnimation(keyPath: "transform.scale.y"); a.fromValue = was / high; a.toValue = 1; a.damping = 24; a.stiffness = 320; a.duration = 0.4; bubble.anchorPoint = .zero; bubble.add(a, forKey: nil) }
        guard Feel.on, !quietly else { shown = line.count; return write() }
        shown = 0; write()
        let t = Timer(timeInterval: 0.024, repeats: true) { [weak self] t in
            guard let self, window != nil else { return t.invalidate() }
            shown += 1; write()
            if shown >= line.count { t.invalidate() }
        }
        RunLoop.main.add(t, forMode: .common); clock = t
    }
    private func write() {
        let a = NSMutableAttributedString(string: line, attributes: [.font: font, .foregroundColor: NSColor.labelColor])
        let from = line.prefix(shown).utf16.count
        a.addAttribute(.foregroundColor, value: NSColor.clear, range: NSRange(location: from, length: line.utf16.count - from))
        words.attributedStringValue = a
    }
}

/// One of them: a small Pip with the look he has, his name and what he is like.
final class PersonaTile: StandingButton {
    let persona: Persona
    private let on: Bool, wearing: [String]
    override var corner: CGFloat { 18 }
    init(_ p: Persona, on: Bool, wearing: [String], press: @escaping () -> Void) {
        persona = p; self.on = on; self.wearing = wearing
        super.init(p.title, says: p.title + ". " + p.about, on: on, press: press)
        size(134, 78)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        if on { Touch.well(bounds.insetBy(dx: 1, dy: 1), radius: corner, dark: Touch.dark(effectiveAppearance), fill: accent.withAlphaComponent(0.12)) }
        func put(_ s: String, _ f: NSFont, _ c: NSColor, _ y: CGFloat) { let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c]); a.draw(at: NSPoint(x: (bounds.width - a.size().width) / 2, y: isFlipped ? bounds.height - y - a.size().height : y)) }
        put(persona.title, roundedFont(13.5, .semibold), on ? Look.accentWords : .labelColor, 7)
        thing.place(NSRect(x: (bounds.width - 52) / 2, y: isFlipped ? 0 : bounds.height - 53, width: 52, height: 52), Icon.fit(52, "persona \(persona.face) " + wearing.joined(separator: "+")) { Pip.picture(self.persona.face, self.wearing) }.cgImage(forProposedRect: nil, context: nil, hints: nil))
    }
}

/// Everything there is to choose from, with Pip acting it out. In the welcome and, by itself, from Settings.
final class PersonaPicker: NSView {
    static let size = NSSize(width: 560, height: 352)
    private let app: AppDelegate, talker: Talker
    private var tiles: [PersonaTile] = [], turn = 0
    var words: String { talker.said }
    init(_ app: AppDelegate) {
        self.app = app; talker = Talker(wearing: app.game.wearing)
        super.init(frame: NSRect(origin: .zero, size: Self.size))
        widthAnchor.constraint(equalToConstant: Self.size.width).isActive = true; heightAnchor.constraint(equalToConstant: Self.size.height).isActive = true
        wantsLayer = true
        for v in [talker] { v.translatesAutoresizingMaskIntoConstraints = false; addSubview(v) }
        NSLayoutConstraint.activate([talker.centerXAnchor.constraint(equalTo: centerXAnchor), talker.topAnchor.constraint(equalTo: topAnchor)])
        talker.onTap = { [weak self] in guard let self else { return }; app.sounds.play(.pip); turn += 1; talker.say(app.persona.sample(turn)); talker.pip.hop() }
        lay()
        talker.say(app.persona.sample(0))
    }
    required init?(coder: NSCoder) { fatalError() }
    private func lay() {
        tiles.forEach { $0.removeFromSuperview() }
        let all = Persona.allCases, wide: CGFloat = 134, gap: CGFloat = 6
        tiles = all.enumerated().map { i, p in
            let row = i / 4, n = row == 0 ? 4 : all.count - 4, left = (Self.size.width - CGFloat(n) * (wide + gap) + gap) / 2
            let t = PersonaTile(p, on: p == app.persona, wearing: app.game.wearing) { [weak self] in self?.choose(p) }
            t.translatesAutoresizingMaskIntoConstraints = true
            t.frame = NSRect(x: (left + CGFloat(i % 4) * (wide + gap)).rounded(), y: row == 0 ? 86 : 0, width: wide, height: 78)
            addSubview(t); return t
        }
    }
    /// Whoever is picked says hello, in his own way.
    func choose(_ p: Persona) {
        app.persona = p; turn = 0
        lay(); app.sounds.play(.pip)
        talker.say(p.sample(0)); talker.pip.hop()
    }
}
