import AppKit
import Network
import ServiceManagement

func localDate(_ date: Date) -> String {
    date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
}

@MainActor
final class App: NSObject, NSApplicationDelegate {
    var isOnline: Bool?
    var check: Task<Void, Never>?
    let network = NWPathMonitor()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_: Notification) {
        item.menu = NSMenu()
        showNoSignal("圏外です。つながるのを待ってます")
        network.pathUpdateHandler = { path in
            let isOnline = path.status == .satisfied
            Task { @MainActor in self.networkChanged(isOnline) }
        }
        network.start(queue: .main)
        Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { _ in
            MainActor.assumeIsolated { self.water() }
        }
    }

    func networkChanged(_ isOnline: Bool) {
        if isOnline == self.isOnline { return }
        self.isOnline = isOnline
        water()
    }

    @objc func water() {
        check?.cancel()
        guard isOnline == true else { return showNoSignal("圏外です。つながるのを待ってます") }
        check = Task {
            let today = localDate(.now)
            let days = try? await Task.detached { try fetchDays(until: today) }.value
            if Task.isCancelled { return }
            if let days {
                show(Grass(days: days, today: today))
            } else {
                showNoSignal("GitHub から返事がない。gh のログイン、切れてない？")
            }
        }
    }

    func show(_ grass: Grass) {
        item.button?.title = grass.label
        resetMenu()
        addText("\(grass.stage.title)（\(grass.count)日連続）")
        addText("「\(grass.line)」")
        item.menu?.addItem(.separator())
        addText("今日の水やり　\(grass.today)回")
        if grass.ancestor > 0 { addText("🪦 先代の草　享年 \(grass.ancestor)日") }
        addText("最後に確認　\(Date.now.formatted(date: .omitted, time: .shortened))")
        item.menu?.addItem(.separator())
        addActions()
    }

    func showNoSignal(_ line: String) {
        item.button?.title = "📡"
        resetMenu()
        addText("「\(line)」")
        item.menu?.addItem(.separator())
        addActions()
    }

    func resetMenu() {
        item.menu?.removeAllItems()
        addText("tsuzuiteru \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
        item.menu?.addItem(.separator())
    }

    func addText(_ title: String) {
        item.menu?.addItem(withTitle: title, action: nil, keyEquivalent: "")
    }

    func addActions() {
        item.menu?.addItem(withTitle: "今すぐ確認", action: #selector(water), keyEquivalent: "r")
        item.menu?.addItem(withTitle: "GitHub を開く", action: #selector(openGitHub), keyEquivalent: "")
        let login = NSMenuItem(title: "ログイン時に起動", action: #selector(toggleLogin), keyEquivalent: "")
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        item.menu?.addItem(login)
        item.menu?.addItem(withTitle: "終了", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    @objc func toggleLogin(_ login: NSMenuItem) {
        if login.state == .on {
            try? SMAppService.mainApp.unregister()
        } else {
            try? SMAppService.mainApp.register()
        }
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    @objc func openGitHub() {
        NSWorkspace.shared.open(URL(string: "https://github.com")!)
    }
}

let app = App()
NSApplication.shared.delegate = app
NSApplication.shared.run()
