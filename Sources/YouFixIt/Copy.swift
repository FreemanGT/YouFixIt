import Foundation

/// Every user-facing string. Plain words, no jargon, no em-dashes, no emoji, no exclamation marks.
enum Copy {
    // Menu bar tooltip and VoiceOver, one string per icon state.
    static let tipCalm = "YouFixIt, your Mac feels fine"
    static let tipScanning = "YouFixIt, taking a first look"
    static let tipWorking = "YouFixIt, tidying up"
    static func tipFindings(_ n: Int, _ bytes: UInt64) -> String { "YouFixIt, \(things(n)) to tidy, about \(Format.size(bytes))" }
    static func tipPaused(until: Date) -> String { "YouFixIt, paused until \(Format.clock(until))" }

    // Header.
    static let headerCalm = "Your Mac feels fine."
    static let headerLight = "A few things are idling in the background."
    static let headerHeavy = "Your Mac is working hard. Here's what you can let go."
    static let headerScanning = "Taking a first look around…"
    static let headerWorking = "Tidying up…"
    static func headerDone(_ bytes: UInt64) -> String { "Freed up \(Format.size(bytes))" }
    static let subDone = "Your Mac has more room to breathe."
    static let subDoneNothing = "Nothing needed closing after all."
    static func headerPaused(until: Date) -> String { "Taking a break until \(Format.clock(until))." }
    static let headerEmpty = "Nothing to tidy."
    static let subEmpty = "Your Mac is doing great."
    static let subLight = "Nothing changes until you press the button."
    static let subHeavy = "Letting these go helps right away."

    // Sections.
    static let sectionRunning = "Running now"
    static let sectionSpace = "Taking up space"
    static let sectionKnow = "Good to know"

    // Rows.
    // Why lines fit one row at 11 pt, so they stay short and specific.
    static func whyIdleSim(runtime: String, since: Date?) -> String {
        since.map { "\(runtime), idle since \(Format.clock($0))" } ?? "\(runtime), nothing is using it"
    }
    static func whyIdleApp(since: Date) -> String { "Untouched since \(Format.clock(since))" }
    /// "Port 3120 in Real Woo AI, from a finished coding session".
    static func whyDevServer(port: Int?, place: String?) -> String {
        switch (port, place) {
        case let (port?, place?): "Port \(port) in \(place), from a finished coding session"
        case let (port?, nil): "Port \(port), from a finished coding session"
        case let (nil, place?): "In \(place), from a finished coding session"
        default: "From a finished coding session"
        }
    }
    static func serverGroup(_ n: Int) -> String { "\(n) leftover servers" }
    static func whyServerGroup(low: Int?, high: Int?) -> String {
        switch (low, high) {
        case let (low?, high?) where low != high: "Ports \(low) to \(high), from finished coding sessions"
        case let (low?, _): "Port \(low), from finished coding sessions"
        default: "From finished coding sessions"
        }
    }
    /// "Gradle daemon" reads as "Gradle starts a fresh one on the next build".
    static func whyDaemon(_ name: String) -> String { "\(name.replacingOccurrences(of: " daemon", with: "")) starts a fresh one on the next build" }
    static let whyTestBrowser = "Left by a script, holds no tabs"
    /// "Google Chrome" reads as "Chrome (test copy)": the brand word only costs room.
    static func testCopy(_ name: String) -> String { "\(name.replacingOccurrences(of: "Google ", with: "")) (test copy)" }
    static func whyDerivedData(_ bytes: UInt64) -> String { "Xcode rebuilds this when needed" }
    static let whyDeviceSupport = "Xcode copies these again when needed"
    static let whyDevCache = "Tools refill this as they need it"
    static let whyOrphanCache = "Left behind by a removed app"
    static func whyInstaller(_ bytes: UInt64) -> String { "An installer you already used" }
    static let whyUnavailableSims = "Their iOS version is gone"
    static let whyIdleVM = "No containers running, nothing using it"
    static let whyServiceIdle = "Nothing is using it. Stays off until you start it again."
    static func finishedWorktrees(_ project: String) -> String { "Finished worktrees in \(project)" }
    static func whyFinishedWorktrees(_ n: Int, ended: Int = 0) -> String {
        "\(n == 1 ? "1 copy" : "\(n) copies") whose work is already merged. \(sessionsNote(n, ended: ended))"
    }
    /// Moving a worktree takes its folder from any Claude session that used it; the session itself stays in the sidebar.
    /// Copies locked by a Claude session that has ended say so instead: the lock no longer holds them.
    private static func sessionsNote(_ n: Int, ended: Int = 0) -> String {
        if ended > 0 {
            if ended == n { return n == 1 ? "Its lock is from a Claude session that has ended." : "Their locks are from Claude sessions that have ended." }
            return ended == 1 ? "1 has a lock from a Claude session that has ended." : "\(ended) have locks from Claude sessions that have ended."
        }
        return n == 1 ? "A Claude session that used it loses its folder." : "Claude sessions that used them lose their folders."
    }
    static let npxName = "Old npx downloads"
    static func whyNpx(_ n: Int) -> String { "\(n == 1 ? "1 package" : "\(n) packages") unused for two weeks, npx fetches them again" }
    static let claudeTempName = "Claude scratch folders"
    static func whyClaudeTemp(_ n: Int) -> String { "\(n == 1 ? "1 folder" : "\(n) folders") from sessions that ended days ago" }
    static let claudeTempWorkName = "Claude scratch folders with git work"
    static func whyClaudeTempWork(_ n: Int) -> String {
        "\(n == 1 ? "1 folder holds a git copy" : "\(n) folders hold git copies") with work that may exist nowhere else, like commits on no branch. Look through \(n == 1 ? "it" : "them") first."
    }
    static func estimate(_ bytes: UInt64) -> String { "about \(Format.size(bytes))" }
    static let keep = "Keep"
    static func keepTip(_ name: String) -> String { "Never suggest \(name)" }
    static func kept(_ name: String) -> String { "Won't suggest \(name) again." }
    static let hide = "Hide"
    static func hideTip(_ name: String) -> String { "Never mention \(name)" }
    static func hidden(_ name: String) -> String { "Won't mention \(name) again." }
    static let undo = "Undo"
    static let undoCaption = "You can undo for the next minute."
    static let stillOpen = "Still open"
    static let putBack = "Put back"
    static let bootAgain = "Boot again"
    static let reopen = "Reopen"
    static let startAgain = "Start again"

    // Primary button.
    static let tidyUp = "Tidy up"
    static let nothingSelected = "Nothing selected"
    static func frees(memory: UInt64, space: UInt64) -> String {
        switch (memory > 0, space > 0) {
        case (true, true): "Frees about \(Format.size(memory)) of memory and \(Format.size(space)) of space"
        case (true, false): "Frees about \(Format.size(memory)) of memory"
        case (false, true): "Frees about \(Format.size(space)) of space"
        default: ""
        }
    }

    // Good to know buttons. A trailing "…" means a window or a question comes first.
    static func verb(_ action: Finding.Action) -> String {
        switch action {
        case .quitApp: "Quit"
        case .quitApps(let apps):
            apps.count == 1 && appName(apps[0].name).count <= 13 ? "Quit \(appName(apps[0].name))" : apps.count == 1 ? "Quit 1 idle app" : "Quit \(apps.count) idle apps"
        case .shutdownSim: "Shut down"
        case .sigterm, .sigtermAll, .stopService: "Stop"
        case .endSessions: "Close quiet ones"
        case .trash, .trashAll: "Move to Trash"
        case .deleteUnavailableSims: "Remove"
        case .stopBackup: "Skip this backup"
        case .restart: "Restart…"
        case .emptyTrash: "Empty Trash…"
        case .deleteRuntime, .deleteDevice: "Remove…"
        }
    }
    /// The filled button of the inline confirm.
    static func confirmVerb(_ action: Finding.Action) -> String { action == .emptyTrash ? "Empty Trash" : "Remove" }
    /// What the inline confirm says. Emptying takes everything in the Trash, not only what YouFixIt put there.
    static func confirmNote(_ action: Finding.Action) -> String {
        action == .emptyTrash ? "Everything in the Trash goes for good, not only what YouFixIt put there. This can't be undone." : "This can't be undone."
    }
    static let cancel = "Cancel"
    /// The line under Good to know after a button did its work.
    static func acted(_ action: Finding.Action, name: String, freed: UInt64) -> String {
        let tail = freed > 0 ? ", freed \(Format.size(freed))." : "."
        switch action {
        case .quitApp: return "Quit \(name)\(tail)"
        case .quitApps(let apps): return quitApps(apps.map { appName($0.name) }, freed: freed)
        case .shutdownSim, .sigterm, .sigtermAll, .stopService: return "Stopped \(name)\(tail)"
        case .endSessions: return "Closed the quiet sessions\(tail)"
        case .trash, .trashAll: return "Moved \(name) to the Trash."
        case .stopBackup: return "Skipped this backup."
        case .restart: return "The Restart window is open."
        case .emptyTrash: return "Emptied the Trash\(tail)"
        case .deleteRuntime, .deleteDevice, .deleteUnavailableSims: return "Removed \(name)\(tail)"
        }
    }

    // Outcomes.
    static func askedToSave(_ name: String) -> String { "\(name) asked to save first, so it stayed open." }
    static func stayedOpen(_ name: String) -> String { "\(name) didn't want to close, so it stayed as it was." }
    static func couldNotClose(_ name: String) -> String { "Couldn't close \(name). You can quit it from its own menu." }
    static func couldNotMove(_ name: String) -> String { "Couldn't move \(name) to the Trash." }
    static let refusedSystem = "Part of macOS, so it stays."
    static let refusedEssential = "Something you rely on, so it stays."
    static let refusedInUse = "You're using it right now, so it stays."
    static let refusedDialog = "It has a dialog open, so it stays."
    static let refusedAudio = "It's playing audio, so it stays."
    static let refusedKept = "On your Always keep list."
    static let refusedBusy = "It's busy with something, so it stays."
    static let refusedConnected = "Something is connected to it, so it stays."
    static let refusedChanges = "It holds work that isn't saved anywhere else, so it stays."
    static let refusedRecent = "It was worked on in the last day, so it stays."
    static let refusedUnmerged = "Its work isn't merged yet, so it stays."
    static let refusedTerminal = "It holds terminal sessions, so it stays."
    static func refusedAppOpen(_ name: String) -> String { "\(name) is open, so its cache stays. Quit it first." }
    static let backupFailed = "Time Machine didn't stop. You can skip the backup from its menu."
    static let restartFailed = "Couldn't open the Restart window. Restart from the Apple menu instead."
    static let emptyTrashFailed = "Couldn't empty the Trash. Allow YouFixIt to control Finder in Privacy & Security, Automation."
    static func removeFailed(_ name: String) -> String { "Couldn't remove \(name). Xcode can remove it from its settings." }

    // Good to know.
    static let spotlight = "Spotlight is building its search index. It finishes on its own."
    static let spotlightLink = "Open Spotlight settings"
    static let photos = "Photos is looking through your library. It finishes on its own, mostly while charging."
    static let timeMachine = "Time Machine is backing up. Skipping this one is fine, the next backup runs on schedule."
    static let update = "macOS is downloading an update."
    static let updateLink = "Open Software Update"
    static func tabs(_ browser: String, _ n: Int, _ bytes: UInt64) -> String {
        "\(browser) has about \(n) tabs open (\(Format.size(bytes))). Closing the ones you're done with helps. Tabs are never closed for you."
    }
    /// `quiet` names up to three project folders whose sessions have gone quiet; `more` says the list was cut;
    /// `closable` says the row has a button that closes them.
    static func claude(_ n: Int, _ bytes: UInt64, quiet: [String], more: Bool, closable: Bool) -> String {
        let open = "\(n) Claude sessions are open (\(Format.size(bytes)))."
        let list = quiet.joined(separator: ", ") + (more ? " and more" : "")
        switch (quiet.isEmpty, closable) {
        case (true, false): return "\(n) Claude coding sessions are open (\(Format.size(bytes))). Closing finished ones in Claude's sidebar frees memory."
        case (true, true): return "\(open) Some have been quiet for half an hour. Closing them keeps their chats."
        case (false, true): return "\(open) Quiet for half an hour: \(list). Closing keeps their chats."
        case (false, false): return "\(open) Quiet ones: \(list). Close finished ones from the sidebar."
        }
    }
    static func showApp(_ name: String) -> String { "Show \(name)" }
    static let showFolder = "Show in Finder"
    static let activityMonitorLink = "Open Activity Monitor"
    static let serviceConnected = "Running from Homebrew, and something is connected to it right now."
    static let serviceBusy = "Running from Homebrew, and busy right now."
    /// "31 GB of 48 GB in use, which is normal: your Mac isn't short of memory. Biggest: Chrome Beta 5.8 GB, Aside 5 GB, Claude 4.6 GB."
    /// `idle` names the apps the row's button quits.
    /// Fits the line under 140 characters: fewer biggest apps first, then the idle ones as a count.
    static func memory(used: UInt64, total: UInt64, short: Bool, holders: [(name: String, bytes: UInt64)], idle: [String]) -> String {
        let head = short
            ? "\(Format.size(used)) of \(Format.size(total)) in use. Memory is running short, so your Mac is juggling."
            : "\(Format.size(used)) of \(Format.size(total)) in use, which is normal: your Mac isn't short of memory."
        // A size never breaks across lines ("8.4" here, "GB" on the next).
        func biggest(_ n: Int) -> String {
            n == 0 ? "" : " Biggest: " + holders.prefix(n).map { "\(appName($0.name)) \(Format.size($0.bytes).replacingOccurrences(of: " ", with: "\u{00A0}"))" }
                .joined(separator: ", ") + "."
        }
        let names = idle.isEmpty ? "" : " Idle: \(list(idle.count > 3 ? idle.prefix(2).map(appName) + ["\(idle.count - 2) more"] : idle.map(appName)))."
        let count = idle.isEmpty ? "" : idle.count == 1 ? " One app sits idle." : " \(idle.count) apps sit idle."
        let most = min(holders.count, idle.isEmpty ? 3 : 2)
        let tries = (0...most).reversed().map { biggest($0) + names } + (0...most).reversed().map { biggest($0) + count }
        return head + (tries.first { head.count + $0.count < 140 } ?? count)
    }
    /// What the Memory button did: "Quit Figma, freed 900 MB.", "Quit 4 apps, freed 2 GB."
    static func quitApps(_ names: [String], freed: UInt64) -> String {
        let tail = freed > 0 ? ", freed \(Format.size(freed))." : "."
        return "Quit \(names.count <= 2 ? list(names) : "\(names.count) apps")\(tail)"
    }
    static let appsGone = "Those apps were already closed."
    static func moreStayed(_ n: Int) -> String { n == 1 ? "1 more stayed open." : "\(n) more stayed open." }
    /// One app the Memory button left open, and why: "Notion: You're using it right now, so it stays."
    static func heldApp(_ name: String, _ why: String) -> String { "\(name): \(why)" }
    /// An app as a sentence names it: without the brand word, and without the invisible marks some names carry (WhatsApp's).
    static func appName(_ name: String) -> String {
        let shown = String(String.UnicodeScalarView(name.unicodeScalars.filter { $0.properties.generalCategory != .format }))
        return shown.replacingOccurrences(of: "Google ", with: "").trimmingCharacters(in: .whitespaces)
    }
    /// "A", "A and B", "A, B and C".
    static func list(_ items: [String]) -> String {
        guard items.count > 1 else { return items.first ?? "" }
        return items.dropLast().joined(separator: ", ") + " and " + items[items.count - 1]
    }
    static let backlog = "Lots of programs are waiting their turn. Closing idle ones clears the queue."
    static let drawing = "Drawing all those windows is hard work. Fewer open windows means a smoother Mac."
    static let warm = "Your Mac is running warm. That's normal while it works hard, it cools down when things settle."
    static func loginLaunches(_ n: Int) -> String { "\(n) apps opened by themselves when you logged in. You can pick which ones in Login Items." }
    static let loginLink = "Open Login Items"
    static func longUptime(_ days: Int) -> String { "Your Mac has been on for \(days) days. A restart gives it a fresh start." }
    static func otherLeftover(_ name: String, _ bytes: UInt64) -> String { "A \(name) program left running after its session ended. Stop it if you don't need it." }
    static let liveTestBrowser = "A script is running a browser right now. It closes when the script is done."
    static func trashSize(_ bytes: UInt64) -> String { "The Trash holds \(Format.size(bytes)). Emptying it gives that space back for good." }
    static func trashMoved(_ bytes: UInt64) -> String { "YouFixIt moved \(Format.size(bytes)) to the Trash. The space comes back once the Trash is emptied." }
    static let trashLink = "Open Trash"
    static func oldRuntime(_ name: String, _ bytes: UInt64) -> String { "The \(name) simulator hasn't been used in months. Xcode downloads it again if you ever need it." }
    static func oldDevice(_ name: String, _ bytes: UInt64) -> String { "The test iPhone \(name) hasn't been used in months. Removing it deletes the apps and data on it." }
    static func vmApp(_ name: String, _ bytes: UInt64) -> String { "\(name) is holding \(Format.size(bytes)) for a virtual machine. Shut the machine down inside \(name) when you're done." }
    static let brewProgram = "Started from Homebrew and left running in the background. Stop it if you're not using it."
    static let menuBarApp = "A menu bar app sitting quiet in the background. Quit it if you don't need it right now."
    static func busyProgram(_ name: String) -> String { "\(name) has been working hard for a few minutes. If you're not waiting on it, quitting it gives the Mac a breather." }
    static func leftoverWatcher(_ bytes: UInt64) -> String { "Left over from a coding session and serving nothing. Stop it if you don't need it." }
    static let connectedServer = "Still running from a coding session, and something is connected to it right now."
    static let notebook = "A notebook server left running. Its notebooks may hold unsaved work, so save them before you stop it."
    static func leftoverDatabase(place: String?) -> String {
        place.map { "Left running by a coding session in \($0). Nothing is connected over the network." }
            ?? "Left running by a coding session. Nothing is connected over the network."
    }
    /// "Vorssaint has kept your Mac awake for 23 hours."
    static func keepingAwake(_ name: String, for seconds: TimeInterval) -> String {
        let hours = Int(seconds / 3600)
        let span = hours >= 48 ? "\(hours / 24) days" : hours >= 2 ? "\(hours) hours" : "an hour"
        return "\(name) has kept your Mac awake for \(span), so it can't sleep to save power."
    }
    static func otherCache(_ bytes: UInt64) -> String { "Holds \(Format.size(bytes)) of downloaded tool data. Some tools need reinstalling after it's cleared, so it's your call." }
    static func appCacheName(_ app: String) -> String { "\(app) cache" }
    static func appCache(_ app: String) -> String { "\(app) keeps downloaded data here and fetches it again when needed. It can go while \(app) is closed." }
    static func appCacheOpen(_ app: String) -> String { "\(app) keeps downloaded data here and fetches it again when needed. Quit \(app) first to clear it." }
    static func unmergedWorktrees(_ project: String) -> String { "Unmerged worktrees in \(project)" }
    static func whyUnmergedWorktrees(_ n: Int, local: Bool, ended: Int = 0) -> String {
        let copies = n == 1 ? "1 copy" : "\(n) copies"
        let kept = n == 1 ? "its branch keeps" : "their branches keep"
        return local ? "\(copies) with unmerged commits \(kept), plus local files that go too. \(sessionsNote(n, ended: ended))"
            : "\(copies) with unmerged commits, which \(kept). \(sessionsNote(n, ended: ended))"
    }
    static func localWorktrees(_ project: String) -> String { "Worktrees with local files in \(project)" }
    static func whyLocalWorktrees(_ n: Int, ended: Int = 0) -> String {
        "\(n == 1 ? "1 merged copy" : "\(n) merged copies") holding local files like .env, which go to the Trash with \(n == 1 ? "it" : "them"). \(sessionsNote(n, ended: ended))"
    }
    static func dirtyWorktrees(_ project: String) -> String { "Worktrees with unsaved work in \(project)" }
    static func whyDirtyWorktrees(_ n: Int) -> String {
        "\(n == 1 ? "1 quiet copy holds" : "\(n) quiet copies hold") work found nowhere else, like uncommitted changes. Look through them before removing any."
    }
    static func lowDisk(_ free: UInt64) -> String { "Only \(Format.size(free)) of space is left. The things above are the quickest way to make room." }

    // Ask Claude. The question is plain text for Claude, and for anyone who reads it before it is sent.
    static let askAll = "Ask Claude"
    static let askAllTip = "Ask Claude about everything listed here"
    static let askTip = "Ask Claude what this is and whether it's safe to let go"
    static let askOne = "YouFixIt, a menu bar app that tidies my Mac, listed the item below. In plain words: what is it, and is it safe for me to let it go?"
    static func askMany(_ n: Int) -> String {
        "YouFixIt, a menu bar app that tidies my Mac, listed the \(n) items below. For each one, in plain words: what is it, and is it safe for me to let it go? "
            + "Start each answer with a verdict: safe to let go, check first, or keep. For something that is only information, say what it means."
    }
    static let askHow = "How YouFixIt acts: folders it clears go to the Trash first, apps are quit the normal way so they can ask to save, programs get a polite stop signal, "
        + "and nothing is ever force-quit. Only buttons that say so delete anything for good."
    static let askEnd = "Tell me what I would lose and what to check first, if anything. Keep it short. I'll act with YouFixIt's own buttons."
    /// What the chat opens with when the question is too long for a link and waits on the clipboard.
    static func askPaste(_ n: Int) -> String {
        "YouFixIt's full question about \(n == 1 ? "this item" : "these \(n) items") is too long to fill in here, so it's on the clipboard. "
            + "Press Command-V to paste it below, then send.\n\n"
    }
    static func askWhere(_ group: Finding.Group, bytes: UInt64, disk: Bool) -> String {
        let place = switch group {
        case .running: "Suggested to close, under Running now."
        case .space: "Suggested to clear, under Taking up space."
        case .know: "Mentioned under Good to know."
        }
        guard bytes > 0 else { return place }
        return "\(place) \(disk ? "Takes about \(Format.size(bytes)) of disk space." : "Holds about \(Format.size(bytes)) of memory.")"
    }
    static func askSays(_ why: String) -> String { "YouFixIt says: \(why)" }
    /// What the row's own button would do, in the words of its done line and its confirm.
    static func askButton(_ action: Finding.Action?) -> String {
        switch action {
        case nil: "It has no button. YouFixIt only explains it."
        case .quitApp: "Its button quits the app the normal way. It can be opened again."
        case .quitApps(let apps): apps.count == 1 ? "Its button quits \(appName(apps[0].name)) the normal way. It can be opened again."
            : "Its button quits \(list(apps.map { appName($0.name) })) the normal way, so each can ask to save. They can be opened again."
        case .shutdownSim: "Its button shuts the simulator down. It can be started again."
        case .sigterm: "Its button asks the program to stop."
        case .sigtermAll(let targets): targets.count == 1 ? "Its button asks the program to stop." : "Its button asks each of these programs to stop."
        case .endSessions: "Its button closes the quiet Claude sessions. Their chats are kept."
        case .stopService: "Its button stops the Homebrew service and takes it off the login list. It can be started again."
        case .trash: "Its button moves the folder to the Trash."
        case .trashAll(let targets): targets.count == 1 ? "Its button moves the folder to the Trash." : "Its button moves these folders to the Trash."
        case .deleteUnavailableSims: "Its button removes these simulators for good."
        case .stopBackup: "Its button skips this backup. The next one runs on schedule."
        case .restart: "Its button opens the Mac's Restart window, which still asks first."
        case .emptyTrash: "Its button empties the Trash for good, everything in it, not only what YouFixIt put there."
        case .deleteRuntime: "Its button deletes this simulator runtime for good. Xcode can download it again."
        case .deleteDevice: "Its button deletes this simulator and the apps and data on it for good."
        }
    }
    static func askCommand(_ line: String) -> String { "Command: \(line)" }
    static func askPorts(_ ports: [Int]) -> String {
        ports.count == 1 ? "Listens on port \(ports[0])" : "Listens on ports \(ports.map { String($0) }.joined(separator: ", "))"
    }
    static func askCwd(_ path: String) -> String { "Working folder: \(path)" }
    static func askSince(_ date: Date) -> String { "Running since \(Format.clock(date))" }
    static func askApp(_ bundleID: String, path: String?) -> String { path.map { "App: \(bundleID), at \($0)" } ?? "App: \(bundleID)" }
    static func askFolder(_ path: String) -> String { "Folder: \(path)" }
    /// "Folders: 43, in ~/Ai Projects/Shop/.claude/worktrees. The biggest: agent-a1 (3 GB), site-v2 (2.6 GB)".
    static func askFolders(_ n: Int, in parent: String, biggest: [String]) -> String {
        "Folders: \(n), in \(parent)." + (biggest.isEmpty ? "" : " The biggest: \(biggest.joined(separator: ", ")).")
    }
    static func askRuntime(_ id: String) -> String { "Runtime: \(id)" }
    static func askAndMore(_ n: Int) -> String { "And \(n) more like these" }

    // Footer and settings.
    static func checked(ago: Date?) -> String { ago.map { "Checked \(Format.ago($0))" } ?? "Checking…" }
    static func pausedUntil(_ date: Date) -> String { "Paused until \(Format.clock(date))" }
    static let resume = "Resume"
    static let pauseTip = "Pause for an hour"
    static let settingsTip = "Settings"
    static let back = "Back"
    static let openAtLogin = "Open at login"
    static let softSounds = "Soft sounds"
    static let playSample = "Play sample"
    static let notifications = "Notifications"
    static let notificationsCaption = "A short note when your Mac is struggling"
    static let nudgeMe = "Nudge me"
    static let nudgeStruggling = "When my Mac is struggling"
    static let nudgeDaily = "At most once a day"
    static let nudgeNever = "Never"
    static let alwaysKeep = "Always keep"
    static let alwaysKeepCaption = "Never suggested, even when idle"
    static let alwaysKeepEmpty = "Nothing here yet. Press Keep on a suggestion to add it."
    static let remove = "Remove"
    static let pauseHour = "Pause for an hour"
    static let quit = "Quit YouFixIt"

    // Welcome.
    static let welcome1 = "YouFixIt sits in your menu bar and keeps an eye on your Mac."
    static let welcome2 = "When something you're not using is slowing it down, it suggests one button press."
    static let welcome3 = "Nothing changes until you press it."
    static let neverHeading = "It never:"
    static let never1 = "Deletes your files on its own. Anything it clears goes to the Trash first, and emptying the Trash is always your call."
    static let never2 = "Closes what you're working in."
    static let never3 = "Touches your browser tabs."
    static let startWatching = "Start watching"

    // Notification.
    static let noteTitle = "A few things are weighing down your Mac"
    static func noteBody(_ n: Int, _ bytes: UInt64) -> String { "Closing \(n) idle \(n == 1 ? "thing" : "things") would free about \(Format.size(bytes)). Open YouFixIt to see them." }

    // Accessibility.
    static func a11yInclude(_ name: String, _ bytes: UInt64) -> String { "Include \(name), about \(Format.size(bytes))" }
    static func a11yKeep(_ name: String) -> String { "Keep \(name), never suggest it" }
    static func a11yHide(_ name: String) -> String { "Hide \(name), never mention it" }
    static func a11yAsk(_ name: String) -> String { "Ask Claude about \(name)" }
    static func a11yAct(_ verb: String, _ name: String) -> String { "\(verb.replacingOccurrences(of: "…", with: "")) \(name)" }
    static func a11yTidy(_ n: Int, _ bytes: UInt64) -> String { "Tidy up \(things(n)), frees about \(Format.size(bytes))" }
    static func a11yClosing(_ name: String) -> String { "\(name), closing" }
    static func a11yClosed(_ name: String) -> String { "\(name), closed" }
    static func a11yWorking(_ name: String) -> String { "\(name), working" }

    static func things(_ n: Int) -> String { n == 1 ? "1 thing" : "\(n) things" }
}

/// Shared number and date wording, so the same reading never shows up two ways.
enum Format {
    static func size(_ bytes: UInt64) -> String {
        let mb = Double(bytes) / 1_048_576
        guard mb >= 1000 else { return "\(Int(mb.rounded())) MB" }
        let gb = mb / 1024
        // "9 GB" and "22 GB", but "1.3 GB": one decimal only when it says something.
        let whole = gb >= 10 || abs(gb - gb.rounded()) < 0.05
        return String(format: whole ? "%.0f GB" : "%.1f GB", gb)
    }

    static func clock(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return date.formatted(date: .omitted, time: .shortened) }
        if cal.isDateInYesterday(date) { return "yesterday" }
        return date.formatted(.dateTime.weekday(.wide))
    }

    static func ago(_ date: Date) -> String {
        let s = max(0, -date.timeIntervalSinceNow)
        if s < 90 { return "just now" }
        if s < 3600 { return "\(Int(s / 60)) min ago" }
        if s < 86_400 { return "\(Int(s / 3600)) h ago" }
        return clock(date)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let m = Int(seconds / 60)
        if m < 60 { return "\(m) min" }
        return m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(m % 60) min"
    }
}
