import AppKit

// See test.sh for what there is to run.

setvbuf(stdout, nil, _IONBF, 0)
var failures = 0, skipped = 0
func check<T: Equatable>(_ got: T, _ want: T, _ what: String) {
    if got != want { failures += 1; print("FAIL \(what): got \(got), want \(want)") }
}
/// While the Mac is locked no window gets the keyboard and nothing on the screen moves, so these cannot be checked then.
let locked = (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"] as? Bool ?? false
func checkAwake<T: Equatable>(_ got: T, _ want: T, _ what: String) { if locked { skipped += 1 } else { check(got, want, what) } }
func wait(_ s: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: s)) }
func result(_ what: String) {
    print(failures == 0 ? "All \(what) checks passed" : "\(failures) failed")
    if skipped > 0 { print("  \(skipped) skipped, because the Mac is locked") }
}

let suite = "local.simpletimer.tests.\(getpid())"
UserDefaults().removePersistentDomain(forName: suite)
let store = UserDefaults(suiteName: suite)!
Game.account = { "Alex Morgan" } // nobody's real name in a picture

// What macOS can be asked for, to see how it looks: SOLID=1 less transparency, FIRM=1 more contrast.
Touch.firmOverride = ProcessInfo.processInfo.environment["FIRM"].map { _ in true }

// Whether someone really is on a call right now is none of the checks' business.
Calls.pretend = false

// Nothing comes up on the screen of whoever is working here, takes the keyboard or a shortcut, or shows in the menu bar. ONSCREEN=1 shows it all.
let hidden = ProcessInfo.processInfo.environment["ONSCREEN"] == nil && ProcessInfo.processInfo.environment["PHOTO"] == nil
if hidden { PaperWindows.install(); HotKeys.takes = false; AppDelegate.inMenuBar = false }

// Nor does a check look anything up, or have anything written that comes out different every time.
let realLook = Known.look, realWrite = Brief.write
Known.look = { $1(nil) }; Brief.write = { $1(nil) }
func setLive() { Known.look = realLook; Brief.write = realWrite }

switch CommandLine.arguments.dropFirst().first {
case "work": work()
case "year": townYear(); result("year")
case "firms": firms(); result("firms")
case "dates": savedAndDated(); result("dates")
case "rewards": rewards(); result("reward")
case "trip": tripPictures(CommandLine.arguments[2])
case "page": pageTowns(CommandLine.arguments[2])
case "journey": journey(); nudges(); result("journey and nudge")
case "cost": cost()
case "gallery": gallery(CommandLine.arguments[2])
case "sheets": sheets(CommandLine.arguments[2])
case "themes": themeList(CommandLine.arguments[2])
case "worlds": worlds(CommandLine.arguments[2], only: CommandLine.arguments.dropFirst(3).first)
case "ui": ui()
case "use": use()
case "feel": feel()
case "saved": saved(CommandLine.arguments[2], CommandLine.arguments[3])
case "hands": hands(CommandLine.arguments[2])
case "moves": moves(CommandLine.arguments[2])
case "sounds":
    let folder = URL(fileURLWithPath: CommandLine.arguments[2])
    for s in Sfx.allCases { for t in 0..<SoundBoard.takes(s) { try! SoundBoard.wav(SoundBoard.samples(s, take: t)).write(to: folder.appendingPathComponent("click-\(s)-\(t).wav")) } }
    for a in Alarm.allCases { try! SoundBoard.wav(SoundBoard.samples(a)).write(to: folder.appendingPathComponent("alarm-\(a).wav")) }
case "setup": setupPictures(CommandLine.arguments[2])
case "settings": settingsPictures(CommandLine.arguments[2])
case "paper": paperLive()
case "breaks": breaks(CommandLine.arguments.dropFirst(2).first)
case "briefs": briefsLive()
default: logic()
}
UserDefaults().removePersistentDomain(forName: suite)
exit(failures == 0 ? 0 : 1)
