import EventKit
import Foundation

/// The big things coming up, typed the way you would say them: "essay Jan 14", "final exam in 3 days".
/// They can also be picked out of the Mac's own calendar, which includes Google's when that account is added to it.
final class Deadlines {
    /// `timed` is when the hour in `day` was said too, not only the date.
    struct Deadline: Equatable { var title: String, day: Date, label: String, timed = false }
    private let defaults: UserDefaults
    var calendar = Calendar.current, now: () -> Date = Date.init
    private var all: [Deadline]

    init(defaults: UserDefaults) {
        self.defaults = defaults
        all = []
        load()
    }
    func load() {
        all = (defaults.array(forKey: "deadlines") as? [[String: Any]] ?? []).compactMap {
            guard let t = $0["title"] as? String, let d = $0["day"] as? Double else { return nil }
            return Deadline(title: t, day: Date(timeIntervalSince1970: d), label: $0["label"] as? String ?? "", timed: $0["timed"] as? Bool ?? false)
        }
    }
    private func save() { defaults.set(all.map { ["title": $0.title, "day": $0.day.timeIntervalSince1970, "label": $0.label, "timed": $0.timed] as [String: Any] }, forKey: "deadlines") }

    /// Soonest first. One that has passed is gone by itself.
    var coming: [Deadline] { all.filter { !over($0) }.sorted { $0.day < $1.day } }
    /// The one that matters for this kind of work, or else the soonest of all.
    func next(for label: String) -> Deadline? { coming.first { $0.label == label } ?? coming.first }
    private func over(_ d: Deadline) -> Bool { days(d) < 0 || d.timed && d.day < now() }
    func days(_ d: Deadline) -> Int { calendar.dateComponents([.day], from: calendar.startOfDay(for: now()), to: calendar.startOfDay(for: d.day)).day ?? 0 }

    func add(_ d: Deadline) {
        all.removeAll { $0.title.lowercased() == d.title.lowercased() || over($0) }
        all.append(d)
        save()
    }
    func remove(_ d: Deadline) { all.removeAll { $0 == d }; save() }

    func when(_ d: Deadline) -> String {
        let at = d.timed ? " at " + hour(d.day) : ""
        return switch days(d) { case 0: "today" + at; case 1: "tomorrow" + at; case let n where n < 21: "in \(n) days"; case let n: "in \(Int((Double(n) / 7).rounded())) weeks" }
    }
    /// "5 PM", "5:30 PM", and noon by its name.
    private func hour(_ t: Date) -> String {
        let h = calendar.component(.hour, from: t), m = calendar.component(.minute, from: t)
        if h == 12, m == 0 { return "noon" }; if h == 23, m == 59 { return "midnight" }
        return "\(h % 12 == 0 ? 12 : h % 12)" + (m == 0 ? "" : String(format: ":%02d", m)) + (h < 12 ? " AM" : " PM")
    }
    func line(_ d: Deadline) -> String { (days(d) < 2 ? named(d) : d.title) + " " + when(d) }
    /// "Essay is", "Finals are".
    private func named(_ d: Deadline) -> String { d.title + (d.title.hasSuffix("s") && !["ss", "us", "is", "cs"].contains(d.title.suffix(2)) ? " are" : " is") }
    /// Keep the date clear and offer a little company when it is close.
    func nudge(_ d: Deadline) -> String {
        let n = days(d), t = named(d)
        switch n {
        case 0: return "\(t) \(when(d)). I'm with you."
        case 1: return "\(t) \(when(d)). Let's take it one step at a time."
        default: return "\(t) in \(n) days."
        }
    }

    // MARK: Reading what was typed

    func read(_ typed: String, label: String) -> Deadline? {
        var text = typed.trimmingCharacters(in: .whitespacesAndNewlines), day: Date?
        let today = calendar.startOfDay(for: now()), hour = takeHour(from: &text)
        if let m = text.firstMatch(of: #/(?i)\bin (\d+|a|an|one|two|three|four|five|six) (day|week|month)s?\b/#) {
            let words = ["a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6]
            let n = Int(m.1) ?? words[m.1.lowercased()] ?? 1
            day = calendar.date(byAdding: m.2.lowercased() == "month" ? .month : .day, value: m.2.lowercased() == "week" ? min(n, 500) * 7 : min(n, 3000), to: today)
            text.removeSubrange(m.range)
        } else if let m = text.firstMatch(of: #/(?i)\b(today|tonight|tomorrow|tmrw)\b/#) {
            day = calendar.date(byAdding: .day, value: m.1.lowercased().hasPrefix("tod") || m.1.lowercased() == "tonight" ? 0 : 1, to: today)
            text.removeSubrange(m.range)
        } else if let m = text.firstMatch(of: #/(?i)\b(next )?(sun|mon|tue|wed|thu|fri|sat)(day|s|sday|nesday|rs|rsday|urday)?\s*$/#),
                  let i = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"].firstIndex(of: m.2.lowercased()) {
            // The coming one. "Next Friday" is the Friday after this week's.
            var ahead = (i + 1 - calendar.component(.weekday, from: today) + 7) % 7
            if ahead == 0 { ahead = 7 } else if m.1 != nil, i >= calendar.component(.weekday, from: today) { ahead += 7 }
            day = calendar.date(byAdding: .day, value: ahead, to: today)
            text.removeSubrange(m.range)
        } else if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue),
                  let m = detector.matches(in: text, range: NSRange(text.startIndex..., in: text)).last, let r = Range(m.range, in: text), let date = m.date {
            day = calendar.startOfDay(for: date)
            // "Jan 14" said in December means the next one.
            while let d = day, d < today, let later = calendar.date(byAdding: .year, value: 1, to: d) { day = later }
            text.removeSubrange(r)
        }
        // An hour alone is today, or tomorrow once it has gone by.
        if day == nil, let hour { day = calendar.date(bySettingHour: hour.h, minute: hour.m, second: 0, of: now()).map { $0 > now() ? today : calendar.date(byAdding: .day, value: 1, to: today)! } }
        guard let day else { return nil }
        text = text.replacing(#/(?i)\s+(is|due|on|by|at|for|this|next|the)\s*$/#, with: "").replacing(#/(?i)\s+(is|due|on|by|this|next)\s*$/#, with: "")
        text = text.trimmingCharacters(in: CharacterSet(charactersIn: " ,.:;-–—"))
        return Deadline(title: text.isEmpty ? "The big day" : text.prefix(1).uppercased() + String(text.dropFirst().prefix(39)), day: hour.flatMap { calendar.date(bySettingHour: $0.h, minute: $0.m, second: 0, of: day) } ?? day, label: label, timed: hour != nil)
    }

    /// "at 5pm", "by 5:30 pm", "17:00" and "by noon", taken out of what was typed.
    private func takeHour(from text: inout String) -> (h: Int, m: Int)? {
        if let m = text.firstMatch(of: #/(?i)\b(?:(?:at|by|before|due|from)\s+)?(\d{1,2})(?:[:.](\d{2}))?\s*(a|p)\.?m\b\.?/#), let h = Int(m.1), (1...12).contains(h) {
            let min = m.2.flatMap { Int($0) } ?? 0
            guard min < 60 else { return nil }
            text.removeSubrange(m.range)
            return (h % 12 + (m.3.lowercased() == "p" ? 12 : 0), min)
        }
        if let m = text.firstMatch(of: #/(?i)\b(?:(?:at|by|before|due|from)\s+)?([01]?\d|2[0-3]):([0-5]\d)\b/#), let h = Int(m.1), let min = Int(m.2) { text.removeSubrange(m.range); return (h, min) }
        if let m = text.firstMatch(of: #/(?i)\b(?:at|by|before)\s+(noon|midnight)\b/#) { let noon = m.1.lowercased() == "noon"; text.removeSubrange(m.range); return noon ? (12, 0) : (23, 59) }
        return nil
    }

    // MARK: The calendar

    private lazy var store = EKEventStore()
    static var allowed: Bool { EKEventStore.authorizationStatus(for: .event) == .fullAccess }
    static var refused: Bool { [.denied, .restricted, .writeOnly].contains(EKEventStore.authorizationStatus(for: .event)) }
    func ask(_ done: @escaping (Bool) -> Void) { store.requestFullAccessToEvents { ok, _ in DispatchQueue.main.async { done(ok) } } }

    /// Only things that sound like one: an exam, an interview, something due. Looked at when you ask, never kept.
    func found(label: String) -> [Deadline] {
        guard Self.allowed, let end = calendar.date(byAdding: .day, value: 90, to: now()) else { return [] }
        var seen = Set(all.map { $0.title.lowercased() })
        return store.events(matching: store.predicateForEvents(withStart: now(), end: end, calendars: nil))
            .sorted { $0.startDate < $1.startDate }
            .filter { Self.sounds($0.title ?? "") && seen.insert($0.title.lowercased()).inserted }
            .prefix(12).map { Deadline(title: String($0.title.prefix(40)), day: $0.startDate, label: label, timed: !$0.isAllDay) }
    }
    static func sounds(_ title: String) -> Bool {
        title.contains(#/(?i)\b(due|deadline|exams?|final|finals|midterms?|quiz|test|interview|superday|application|apply|submit|submission|presentation|pitch|case comp\w*|case competition|project|paper|essay|launch|closes)\b/#)
    }
}
