import AppKit

/// One tiny step and a few minutes. When they are up that is something done, with a building to show for it, and one click goes on
/// a little longer each time. It is all one stretch: the same building, growing.
struct Roll: Equatable {
    /// What was meant to be done, in seconds, and how often it went on.
    let planned: Double
    var round = 0
    /// How much longer, the first time and the times after that.
    static let ladder = [600.0, 900, 1500]
    var next: Double { Self.ladder[min(round, Self.ladder.count - 1)] }

    /// The last word, when it is over.
    static func words(planned: Double, did: Double) -> String {
        func min(_ s: Double) -> Int { max(1, Int((s / 60).rounded())) }
        return did >= planned * 1.5 ? "Planned \(min(planned)), did \(min(did))" : "\(min(did)) min. That counts."
    }

    /// First steps that are hard to say no to, for each kind of work.
    static func ideas(_ kind: String) -> [String] {
        switch kind {
        case "Classes": ["Open the assignment", "Read one page", "Do problem 1"]
        case "Exams": ["Make five flashcards", "Redo one problem", "Skim one page"]
        case "Writing", "Journalism", "Research": ["Open the doc", "Write one bad sentence", "Fix one paragraph"]
        case "Coding", "Startup": ["Open the file", "Fix one tiny bug", "Write the next to-do"]
        case "Job search": ["Fix one resume line", "Say hi to one person", "Read one job post"]
        case "Work", "Consulting", "Business", "Law", "Markets", "Money": ["Open the file", "Fix one slide", "Answer one email"]
        case "Email": ["Answer one email", "Delete ten", "Write one first line"]
        case "Home": ["Put away five things", "Start the laundry", "Clear one corner"]
        case "Fitness", "Sports": ["Put the shoes on", "Stretch one thing", "Fill the water bottle"]
        case "Reading": ["Read one page", "Find the bookmark", "Read one paragraph"]
        case "Design", "Video", "Music", "Making": ["Open the project", "Make one rough one", "Fix one small thing"]
        case "Medicine", "Science", "Languages", "History": ["Learn three words", "Read one page", "Make five flashcards"]
        default: ["Open it", "Do the easiest bit", "Write a tiny list"]
        }
    }
}

extension Ask {
    /// The end of a small start: more is the main one, and stopping is just as fine.
    static func roll(_ r: Roll) -> Ask {
        let all = Persona.now.script.roll, m = Int(r.next / 60)
        return Ask(text: all[min(r.round, all.count - 1)], yes: "\(m) more", no: "Stop here", yesTip: "Keep going for \(m) minutes. Your building grows.", noTip: "Finish here. It all counts.", mood: .cheer, rolls: true)
    }
}

extension AppDelegate {
    func startSmall(_ step: String, minutes: Int = 5) {
        let t = step.trimmingCharacters(in: .whitespacesAndNewlines)
        planBreak(false)
        startTimer(Double(minutes) * 60, remember: false, aim: t.isEmpty ? "A small start" : t)
        roll = Roll(planned: Double(minutes) * 60)
    }
    /// What the timer asks at the end.
    var question: Ask? { aims.now == nil ? nil : roll.map(Ask.roll) ?? .done }
    /// One more, while it is going well.
    func rollOn() {
        guard let r = roll, aims.now != nil, model.finished else { return }
        party.stop(); tray.hide()
        aims.again(worked: model.worked)
        roll!.round += 1
        model.start(r.next, remember: false)
        sounds.play(.start)
        giveBackFocus()
    }
}
