import AppKit

/// Pip's window on the lock: a small guard that runs on the Mac by itself (`Lock/`), with or without this app.
/// Pip can read what it says and leave it a note. Only the guard decides, so quitting or changing Pip opens nothing.
enum Lock {
    struct State: Decodable, Equatable {
        enum Phase: String, Decodable { case locked, waiting, ready, open }
        var phase: Phase, left: Double, wait: Double, groups: [String], added: [String], sites: [String], words: [String], endings: [String]
        var shut: Bool { phase != .open }

        /// What to call the site this host belongs to, or nil when it isn't locked. Most of the list is better left unnamed.
        func site(_ host: String) -> String? {
            guard shut else { return nil }
            if let s = sites.first(where: { host == $0 || host.hasSuffix("." + $0) }) {
                if added.contains(s) || Focus.site(s).name != s { return s }
                if let known = ["instagram", "pinterest"].first(where: s.contains) { return known + ".com" }
                return Self.unnamed
            }
            return words.contains(where: host.contains) || endings.contains { host.hasSuffix("." + $0) } ? Self.unnamed : nil
        }
        static let unnamed = "this one"

        /// What is behind it, by name. A whole kind of site is one of them.
        var names: [String] {
            let known = ["instagram": "Instagram", "pinterest": "Pinterest", "x": "X", "adult": "Adult sites"]
            return groups.map { known[$0] ?? $0 } + added.map { Focus.site($0).name }
        }
        var title: String {
            switch phase {
            case .locked: "Locked"
            case .waiting: "Can open in \(Self.long(left))"
            case .ready: "Ready to open"
            case .open: "Open for \(Self.long(left))"
            }
        }
        static func long(_ s: Double) -> String {
            let m = Int((s / 60).rounded(.up)), d = m / 1440, h = m % 1440 / 60
            return d > 0 ? "\(d)d \(h)h" : h > 0 ? "\(h)h \(m % 60)m" : "\(m)m"
        }
    }

    static let folder = "/Library/Application Support/Pip Lock"
    private static var seen: (stamp: timespec, node: UInt64, state: State?)?
    /// Read again only when it changed.
    static func now() -> State? {
        var s = stat()
        guard stat(folder + "/status.json", &s) == 0 else { seen = nil; return nil }
        if let seen, seen.node == s.st_ino, seen.stamp.tv_sec == s.st_mtimespec.tv_sec, seen.stamp.tv_nsec == s.st_mtimespec.tv_nsec { return seen.state }
        let state = FileManager.default.contents(atPath: folder + "/status.json").flatMap { try? JSONDecoder().decode(State.self, from: $0) }
        seen = (s.st_mtimespec, s.st_ino, state)
        return state
    }
    @discardableResult static func leave(_ note: String, _ text: String = "") -> Bool {
        FileManager.default.createFile(atPath: folder + "/asks/" + note, contents: Data(text.utf8))
    }
}

/// What can be done with it, and the questions that go with that. It lives in Blocked Sites (`SitesWindow.swift`).
final class LockDesk {
    static let promise = "I still want this"
    private unowned let app: AppDelegate
    /// The guard heard it, or will within a moment.
    var said: () -> Void = {}
    init(_ app: AppDelegate) { self.app = app }

    /// Locking is always easy. Opening is as slow as it was meant to be.
    func acts(_ s: Lock.State) -> [(title: String, run: () -> Void)] {
        switch s.phase {
        case .locked: [("Ask to Open…", { [weak self] in self?.ask(s) })]
        case .waiting: [("Keep Locked", { [weak self] in self?.send("keep") })]
        case .ready: [("Open for an Hour…", { [weak self] in self?.open() }), ("Keep Locked", { [weak self] in self?.send("keep") })]
        case .open: [("Remove the Lock…", { [weak self] in self?.remove() }), ("Lock Again Now", { [weak self] in self?.send("keep") })]
        }
    }
    static func about(_ s: Lock.State) -> String {
        switch s.phase {
        case .locked: "Shut in every browser, Pip open or not. Opening takes \(days(s.wait))."
        case .waiting: "Everything stays shut until then. You can still change your mind."
        case .ready: "Open it for an hour in the next \(Lock.State.long(s.left)), or it just stays shut."
        case .open: "After that it locks by itself."
        }
    }
    static func days(_ wait: Double) -> String { let d = Int((wait / 86400).rounded()); return d > 1 ? "\(d) days" : "a day" }

    private func send(_ note: String, _ text: String = "") {
        app.sounds.play(Lock.leave(note, text) ? .tap : .reject)
        // The guard looks every two seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.said() }
    }
    private func alert(_ title: String, _ text: String, _ yes: String, _ no: String, field: NSTextField? = nil) -> Bool {
        let a = NSAlert()
        a.messageText = title; a.informativeText = text
        a.accessoryView = field
        a.addButton(withTitle: no); a.addButton(withTitle: yes)
        a.window.initialFirstResponder = field
        a.window.level = .modalPanel
        return a.runModal() == .alertSecondButtonReturn
    }
    private func ask(_ s: Lock.State) {
        if alert("Ask to open?", "\(app.blocker.words)\n\nEverything stays locked for \(Int(s.wait / 3600)) more hours. Then you have 12 hours to come back and open it for an hour.", "Ask", "Keep Locked") { send("ask") }
    }
    private func open() {
        let f = NSTextField(frame: NSRect(x: 0, y: 0, width: 240, height: 24)); f.placeholderString = Self.promise
        guard alert("Open for an hour?", "\(app.blocker.words)\n\nStill sure? Type “\(Self.promise)”.", "Open", "Keep Locked", field: f) else { return }
        guard f.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == Self.promise.lowercased() else { return app.sounds.play(.reject) }
        send("open")
    }
    private func remove() {
        if alert("Remove the lock?", "Every locked site opens for good. To lock them again, you install it again.", "Remove", "Keep the Lock") { send("remove") }
    }
    func add(_ host: String, _ s: Lock.State) {
        if alert("Lock \(Focus.site(host).name)?", "It stays shut in every browser, even when Pip is closed. Opening it again takes \(Self.days(s.wait)).", "Lock", "Cancel") { send("add", host) }
    }
}
