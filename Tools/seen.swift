import AppKit
// Watches for any window of a test program on the screen, for so many seconds.
let end = Date(timeIntervalSinceNow: Double(CommandLine.arguments[1])!); var seen = Set<String>()
while Date() < end { for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? [] { let n = w[kCGWindowOwnerName as String] as? String ?? ""; if n.hasPrefix("test") { seen.insert("\(n) layer \(w[kCGWindowLayer as String] ?? "") \(w[kCGWindowBounds as String] ?? "")") } }; usleep(100_000) }
print(seen.isEmpty ? "nothing of the tests on the screen" : seen.sorted().joined(separator: "\n"))
