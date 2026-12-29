import AppKit

/// What someone is up to. More than one can be true: plenty of people in college are looking for a job as well.
/// It only changes what is suggested, never what there is.
enum Life: String, CaseIterable {
    case college, work, search
    var title: String { switch self { case .college: "In college"; case .work: "Working"; case .search: "Job hunting" } }
    var art: String { switch self { case .college: "quad"; case .work: "office3"; case .search: "lighthouse" } }
    /// The kinds of work that come with it, picked already on the next page.
    var kinds: [String] { switch self { case .college: ["Classes", "Exams"]; case .work: ["Work"]; case .search: ["Job search"] } }
}

extension AppDelegate {
    var life: Set<Life> {
        get { Set((defaults.stringArray(forKey: "you.life") ?? []).compactMap(Life.init)) }
        set { defaults.set(Life.allCases.filter(newValue.contains).map(\.rawValue), forKey: "you.life") }
    }

    /// How long was spent on something with a date: every goal with its name in it, from the last few months.
    func spent(on d: Deadlines.Deadline) -> Double {
        aims.records.filter { $0.at > d.day.addingTimeInterval(-120 * 86400) && Deadlines.about(d.title, $0.text) }.reduce(0) { $0 + $1.spent }
    }
    /// "In 3 days, 2 hours in".
    func about(_ d: Deadlines.Deadline) -> String {
        let s = spent(on: d), when = deadlines.when(d)
        return when.prefix(1).uppercased() + when.dropFirst() + (s >= 60 ? ", " + Postcard.hours(s) + " in" : "")
    }
    /// The one to start with: of what comes in the next two weeks, the one with the least time in it for how close it is.
    var suggested: Deadlines.Deadline? {
        let near = deadlines.coming.filter { deadlines.days($0) <= 14 }
        guard near.count > 1 else { return deadlines.coming.first }
        return near.min { a, b in
            func weight(_ d: Deadlines.Deadline) -> Double { (spent(on: d) / 3600 + 1) * Double(deadlines.days(d) + 1) }
            return (weight(a), a.day) < (weight(b), b.day)
        }
    }
    /// A timer for it, under its own kind of work where that is still there.
    func study(_ d: Deadlines.Deadline, minutes: Double? = nil) {
        if let l = game.labels.first(where: { $0.name == d.label }) { game.label = l }
        planBreak(false)
        startTimer(minutes.map { $0 * 60 } ?? usualTime, remember: minutes != nil, aim: d.title)
    }
}

extension Deadlines {
    /// Every word of the name is in there: "Bio midterm" and "Flashcards for the bio midterm".
    static func about(_ title: String, _ text: String) -> Bool {
        func words(_ s: String) -> Set<String> { Set(s.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)).subtracting(["the", "a", "for", "my", "of", "and"]) }
        let t = words(title)
        return !t.isEmpty && t.isSubset(of: words(text))
    }
    static func isExam(_ title: String) -> Bool { title.contains(#/(?i)\b(exams?|final|finals|midterms?|quiz|test)\b/#) }
    /// Three or more in the next eight days is a week of its own.
    var crunch: Bool { coming.filter { days($0) <= 8 && Self.isExam($0.title) }.count >= 3 }
    var headline: String {
        guard crunch else { return "What's coming" }
        return coming.contains { days($0) <= 8 && $0.title.contains(#/(?i)\bfinals?\b/#) } ? "Finals week" : "Exam week"
    }
}

/// One thing with a date: the day on a sheet from a calendar, its name, and how much is in it.
final class DateRow: SoftButton {
    private let name: String, about: String, day: Date, near: Bool
    private var face: QuietFace!
    override var corner: CGFloat { 14 }
    override func feel(near: Bool, down: Bool) { face.feel(near: near, down: down) }
    init(_ d: Deadlines.Deadline, about: String, near: Bool, press: @escaping () -> Void) {
        name = d.title; self.about = about; day = d.day; self.near = near
        super.init(d.title, press: press)
        face = QuietFace(in: layer!)
        setAccessibilityLabel("\(d.title). \(about)")
        size(HeadlineRow.width, 56)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        face.draw(self, surface: bounds, scale: window?.backingScaleFactor ?? 2) { b in
            let sheet = NSRect(x: 12, y: 8, width: 40, height: 40), f = DateFormatter()
            func words(_ format: String) -> String { f.setLocalizedDateFormatFromTemplate(format); return f.string(from: day) }
            NSColor.labelColor.withAlphaComponent(0.07).setFill(); NSBezierPath(roundedRect: sheet, xRadius: 9, yRadius: 9).fill()
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath(roundedRect: sheet, xRadius: 9, yRadius: 9).addClip()
            (near ? accent : NSColor.secondaryLabelColor.withAlphaComponent(0.55)).setFill(); NSRect(x: sheet.minX, y: sheet.minY, width: 40, height: 14).fill()
            NSGraphicsContext.restoreGraphicsState()
            func middle(_ s: String, _ font: NSFont, _ c: NSColor, _ y: CGFloat) { let a = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: c]); a.draw(at: NSPoint(x: sheet.midX - a.size().width / 2, y: y)) }
            middle(words("MMM").uppercased(), roundedFont(9, .bold), .white, sheet.minY + 1.5)
            middle(String(Calendar.current.component(.day, from: day)), roundedFont(17, .bold), .labelColor, sheet.minY + 16)
            let p = NSMutableParagraphStyle(); p.lineBreakMode = .byTruncatingTail
            NSAttributedString(string: name, attributes: [.font: roundedFont(14, .semibold), .foregroundColor: NSColor.labelColor, .paragraphStyle: p]).draw(in: NSRect(x: 66, y: 11, width: b.width - 82, height: 18))
            NSAttributedString(string: about, attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor, .paragraphStyle: p]).draw(in: NSRect(x: 66, y: 30, width: b.width - 82, height: 16))
        }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        face.slab.cornerRadius = corner
        face.slab.shadowPath = CGPath(roundedRect: bounds, cornerWidth: corner, cornerHeight: corner, transform: nil)
        CATransaction.commit()
    }
}
