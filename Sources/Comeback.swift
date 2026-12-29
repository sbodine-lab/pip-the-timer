import AppKit

/// After a break nobody came back from. Pip says so, comes again a few times and a little firmer each time, and rings for someone
/// who is away from the Mac. A new session ends it, and so does "Done for now". On a day that is finished already he comes only once.
struct Comeback: Equatable {
    /// When he comes, in seconds after the break. After the last time he leaves you be.
    static let times = [75.0, 210, 390, 600, 840]
    /// `ask` is for someone who is at their work already and only forgot the clock.
    enum Act: Equatable { case wait, ring, ask, fetch(Int), stop }
    /// How often he came or rang so far, and when that was last.
    var round = 0, last = 0.0
    /// Rang into an empty room. The first touch after that brings him.
    var rang = false, asked = false
    /// The day is done, so he says it once and leaves it at that.
    var once = false

    /// One look. `since` is how long the break has been over, `idle` how long nobody touched the Mac.
    mutating func act(since: Double, idle: Double, place: Focus.Whereabouts, call: Bool?) -> Act {
        guard round < (once ? 1 : Self.times.count) else { return .stop }
        guard call == false else { return .wait } // he can wait until you hang up
        if rang, idle < 6 { rang = false; return come(since) }
        if place == .back, idle < 40 {
            guard !asked, since >= Self.times[0] else { return .wait }
            asked = true; last = since
            return .ask
        }
        // Somewhere he knows you drift to: that doesn't need the whole wait.
        let due = place == .drifting ? min(Self.times[round], round == 0 ? 30 : last + 60) : Self.times[round]
        guard since >= due, round == 0 || since >= last + 60 else { return .wait } // never right after each other, also when a call held him up
        guard idle < 40 else { if once { return .stop }; rang = true; round += 1; last = since; return .ring }
        return come(since)
    }
    private mutating func come(_ since: Double) -> Act {
        defer { round = min(Self.times.count, round + 1); last = since }
        return .fetch(min(round, Self.times.count - 1))
    }

    static func words(_ round: Int, minutes: Int, why: String) -> (title: String, reason: String, look: Mood) {
        let past = minutes < 2 ? "The break ended a minute ago." : "The break ended \(minutes) minutes ago."
        let r = min(max(round, 0), times.count - 1), (title, more) = Persona.now.script.fetch[r]
        return (title, more == nil ? why : more == "PAST" ? past : more!, r == 0 ? .happy : r == times.count - 1 ? .rest : .doubt)
    }
}

extension AppDelegate {
    /// Whether Pip comes at all once a break is over.
    var pipFetches: Bool {
        get { defaults.object(forKey: "pip.fetches") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "pip.fetches"); if !newValue { stopFetching() } }
    }
    func startFetching() {
        stopFetching()
        guard pipFetches else { return }
        comeback = Comeback(once: game.goalMet); overAt = model.ticks.now()
        let t = Timer(timeInterval: 3, repeats: true) { [weak self] _ in self?.fetchNow() }
        t.tolerance = 0.5
        RunLoop.main.add(t, forMode: .common)
        fetching = t
    }
    func stopFetching() { fetching?.invalidate(); fetching = nil; comeback = nil; whereNow = .unknown }

    /// One look at whether you are back.
    func fetchNow() {
        guard var c = comeback else { return }
        if model.running || model.held { return stopFetching() }
        // A new time is being typed or picked right now.
        guard carrier.step == .none, !view.holding, !(panel.isKeyWindow && !view.field.stringValue.isEmpty) else { return }
        focus.whereabouts { [weak self] in self?.whereNow = $0 }
        let since = model.ticks.now() - overAt, hands = carrier.hands
        let act = c.act(since: since, idle: min(hands.pressed, hands.moved), place: whereNow, call: Calls.known)
        comeback = c
        switch act {
        case .wait: break
        case .stop: stopFetching()
        case .ring: sounds.playAlarm(); DispatchQueue.main.asyncAfter(deadline: .now() + 12) { [weak self] in if self?.comeback?.rang == true, self?.model.finished != true { self?.sounds.stopAlarm() } }
        case .ask: come((persona.script.back, "Shall I start the clock?", .happy), takes: false)
        case .fetch(let n):
            if !model.finished { sounds.stopAlarm() }
            come(Comeback.words(n, minutes: Int(since / 60), why: reasonBack), takes: n > 0)
        }
    }
    var reasonBack: String {
        if let d = deadlines.next(for: game.label.name) { return deadlines.nudge(d) }
        if game.goalMet { return "Your day is done already. This one is extra." }
        return game.target - game.today.count == 1 ? "One to go today." : "I saved your spot."
    }
    private func come(_ w: (title: String, reason: String, look: Mood), takes: Bool) {
        let work = focus.on ? focus.work.flatMap { $0.gone ? nil : $0 } : nil
        let minutes = Int((usualTime / 60).rounded())
        carrier.show(.init(title: w.title, reason: w.reason, look: w.look, stays: 14), from: panel.frame, takes: takes && pipTakesPointer && work != nil, patience: 45,
                     when: { [weak self] in self?.comeback == nil || self?.model.running == true ? .never : .still(Carrier.pause) },
                     target: { work.flatMap { Carrier.window(of: $0.app) } },
                     acts: [("Start \(minutes) min", { [weak self] in self?.backToIt() }), ("Done for now", { [weak self] in self?.enoughForNow() })]) { if takes { work?.open() } }
    }
    func backToIt() {
        stopFetching()
        game.onBreak = false
        startTimer(usualTime, remember: false)
    }
    func enoughForNow() {
        stopFetching()
        if model.finished { stopAlarm() }
        sounds.play(.tap)
    }
}
