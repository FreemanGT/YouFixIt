import AppKit
import SwiftUI

// Command-line modes run before any UI exists.

if CommandLine.arguments.contains("--selftest") {
    MainActor.assumeIsolated { runSelfTest() }
}

if let i = CommandLine.arguments.firstIndex(of: "--snapshot") {
    let dir = CommandLine.arguments.dropFirst(i + 1).first ?? "snapshots"
    // The real AppKit run loop, so main-actor continuations land on the main thread (dispatchMain does not guarantee that for AppKit).
    NSApplication.shared.setActivationPolicy(.accessory)
    Task { @MainActor in
        await Snapshot.run(into: URL(fileURLWithPath: dir, isDirectory: true))
        exit(0)
    }
    NSApplication.shared.run()
}

/// `--scan [--window N] [--apply ID [--then-undo] [--confirm]] [--explain PID] [--ask ID|all [--open]]`: sample this Mac and
/// print findings as text. KNOW+ rows are Good to know rows with a button; `--apply` runs one the way pressing it does (busy
/// and recently used no longer hold it back). One that can't be undone, and Restart, also need `--confirm`. `--ask` prints
/// the question Ask Claude would hand over for one row, or for every row once the disk is measured; `--open` also opens it.
if CommandLine.arguments.contains("--scan") {
    // Line by line, so a scan cut short (or piped to a file) never loses its last block.
    setvbuf(stdout, nil, _IOLBF, 0)
    let args = CommandLine.arguments
    let window = args.firstIndex(of: "--window").flatMap { args.count > $0 + 1 ? TimeInterval(args[$0 + 1]) : nil }
    let apply = args.firstIndex(of: "--apply").flatMap { args.count > $0 + 1 ? args[$0 + 1] : nil }
    let thenUndo = args.contains("--then-undo")
    let confirmed = args.contains("--confirm")
    let explain = args.firstIndex(of: "--explain").flatMap { args.count > $0 + 1 ? pid_t(args[$0 + 1]) : nil }
    let ask = args.firstIndex(of: "--ask").flatMap { args.count > $0 + 1 && !args[$0 + 1].hasPrefix("-") ? args[$0 + 1] : nil }
    let openAsk = args.contains("--open")
    if args.contains("--ask"), ask == nil {
        print("--ask needs a row ID (as --scan prints it) or all")
        exit(1)
    }
    NSApplication.shared.setActivationPolicy(.accessory)
    Task { @MainActor in
        let engine = Engine()
        if let window {
            engine.tuning.idle = window
            engine.tuning.appIdle = window
            engine.tuning.sustain = min(window, 120)
            // The other waits keep their proportion to the 600 s idle window.
            engine.tuning.orphanAge = window * 1.5
            engine.tuning.sessionQuiet = window * 3
            engine.tuning.awakeHold = window * 6
        }
        engine.popoverOpen = true   // 5 s cadence
        engine.start()
        let started = Date()
        var lastPrinted = ""
        while true {
            try? await Task.sleep(for: .seconds(5))
            let s = engine.latestSample
            let lines = engine.findings.map { f in
                let kind = f.actionable ? (f.group == .space ? "SPACE" : "ACT  ") : (f.offer ? "KNOW+" : "KNOW ")
                let verb = f.offer ? f.action.map { "  [\(Copy.verb($0))]" } ?? "" : ""
                return "  \(kind) \(f.id)  \(f.name)  \(f.why)  \(f.bytes > 0 ? Copy.estimate(f.bytes) : "")\(verb)"
            }
            let head = "mood \(engine.mood)  procs \(s?.procs.count ?? 0)  cpu \(Int((s?.cpuBusy ?? 0) * 100))%  load \(Int(s?.load1 ?? 0))  mem \(Format.size(s?.memUsed ?? 0))  compressed \(Format.size(s?.compressed ?? 0))  pressure \(s?.pressure ?? 0)  sims \(s?.sims.count ?? 0)  spike \(engine.spike.active)  history \(Int(Date().timeIntervalSince(started)))s"
            let text = ([head] + lines).joined(separator: "\n")
            if text != lastPrinted {
                print(text)
                lastPrinted = text
            }
            if let explain, let s, let p = s.procs[explain] {
                // Why one process is, or is not, a row: everything the rules look at for it.
                let h = engine.samples
                let tree = s.tree(explain)
                print("explain \(explain) \(p.name) \(p.path) ppid \(p.ppid) uid \(p.uid) age \(Int(s.at.timeIntervalSince(p.start)))s orphan \(Rules.orphans(s).contains { $0.pid == explain }) job \(s.jobs[explain] ?? "-") app \(s.app(explain)?.bundleID ?? "-")")
                print("  tree \(tree.map { "\($0.pid):\($0.name)" }.joined(separator: " "))")
                print("  listening \(tree.filter { s.listening.contains($0.pid) }.map(\.pid)) ports \(Rules.ports(of: tree, in: s)) clients \(tree.compactMap { q in s.clients[q.pid].map { "\(q.pid)=\($0)" } })")
                print("  cpu idle-window \(String(format: "%.4f", Rules.avgCPU(explain, h, engine.tuning.idle))) max60 \(String(format: "%.4f", Rules.maxCPU(explain, h, 60))) spans \(Rules.spans(h, engine.tuning.idle)) footprint \(Format.size(s.footprint(of: explain)))")
                print("  args \(s.args[explain] ?? []) cwd \(s.cwd[explain] ?? "-") key \(Rules.serverKey(p, in: s))")
            }
            if let ask {
                let rows = ask == "all" ? engine.findings : engine.findings.filter { $0.id == ask }
                let ready = ask == "all" ? engine.diskReady && Rules.spans(engine.samples, engine.tuning.idle) : !rows.isEmpty
                if ready {
                    guard !rows.isEmpty else { print("nothing to ask about"); exit(0) }
                    let h = Ask.handoff(rows, sample: s, app: true)
                    let q = h.message
                    print("question for \(rows.count) \(rows.count == 1 ? "row" : "rows"), \(q.count) characters, app link \(Ask.url(q, app: true).absoluteString.count) characters:\n")
                    print(q)
                    if let list = h.clipboard { print("on the clipboard, \(list.count) characters:\n\n\(list)") }
                    if openAsk {
                        engine.ask(rows)
                        print("\nopened a new Claude chat with it")
                    }
                    exit(0)
                }
            }
            if let apply, let target = engine.findings.first(where: { $0.id == apply && $0.offer }) {
                if target.action?.irreversible == true || target.action == .restart, !confirmed {
                    print("\(target.id) can't be taken back; add --confirm to run it")
                    exit(1)
                }
                print("applying \(target.id) as a Good to know button")
                await engine.act(target)
                print("  \(target.name): \(engine.knowOutcome[target.id].map { "\($0)" } ?? "no outcome")")
                if let line = engine.acted { print("  \(line.text)") }
                if thenUndo {
                    try? await Task.sleep(for: .seconds(2))
                    print("undoing (undoable \(engine.acted?.undoable ?? false))")
                    await engine.undoAct()
                }
                exit(0)
            }
            if let apply, let target = engine.findings.first(where: { $0.id == apply && $0.actionable }) {
                print("applying \(target.id)")
                engine.selected = [target.id]
                await engine.clean()
                for row in engine.result?.rows ?? [] { print("  \(row.finding.name): \(row.outcome)") }
                print("  freed memory \(Format.size(engine.result?.freedMemory ?? 0)), space \(Format.size(engine.result?.freedSpace ?? 0))")
                if thenUndo {
                    try? await Task.sleep(for: .seconds(2))
                    print("undoing (canUndo \(engine.canUndo))")
                    await engine.undo()
                }
                exit(0)
            }
            if let waiting = apply ?? ask, Date().timeIntervalSince(started) > (window ?? 600) * 2 + 120 {
                print("gave up waiting for \(waiting)")
                exit(1)
            }
        }
    }
    NSApplication.shared.run()
}

// The app.

struct YouFixItApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            PopoverView(engine: delegate.engine)
        } label: {
            IconLabel(icon: delegate.icon, engine: delegate.engine)
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let engine = Engine()
    let icon = StatusIcon()

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: [Sound.enabledKey: true, Nudge.modeKey: Nudge.Mode.struggling.rawValue])
        if let i = CommandLine.arguments.firstIndex(of: "--mock"), i + 1 < CommandLine.arguments.count {
            engine.startMock(named: CommandLine.arguments[i + 1])
        } else {
            replaceOtherCopies()
            warnIfNotInstalled()
            engine.start()
            Notifier.shared.install()
            Notifier.shared.requestAuthorization(atLaunch: true)
        }
        icon.follow(engine)
        Welcome.showIfNeeded()
    }

    /// Opening the app again while it runs shows the welcome again, which is the only window it has.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        Welcome.show()
        return false
    }

    /// Newest launch wins, so the copy in /Applications replaces one still running from the disk image.
    private func replaceOtherCopies() {
        guard let id = Bundle.main.bundleIdentifier else { return }
        let me = ProcessInfo.processInfo.processIdentifier
        for other in NSRunningApplication.runningApplications(withBundleIdentifier: id) where other.processIdentifier != me {
            other.terminate()
        }
    }

    private func warnIfNotInstalled() {
        let path = Bundle.main.bundlePath
        guard path.hasPrefix("/Volumes/") || path.contains("/AppTranslocation/") else { return }
        NSApp.activate()
        let alert = NSAlert()
        alert.messageText = "Move YouFixIt to Applications"
        alert.informativeText = "It's running from the download right now. Drag it into your Applications folder and open it from there so it keeps working after a restart."
        alert.runModal()
    }
}

MainActor.assumeIsolated { YouFixItApp.main() }
