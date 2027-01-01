import AppKit
import Network
import ServiceManagement

func localDate(_ date: Date) -> String {
    date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
}

@MainActor
final class App: NSObject, NSApplicationDelegate {
    var days: [Day] = []
    var checked = ""
    var isOnline: Bool?
    let network = NWPathMonitor()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_: Notification) {
        item.button?.title = "🌱 …"
        item.menu = NSMenu()
        addText("GitHub につながるのを待っています")
        item.menu?.addItem(.separator())
        addActions()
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
        Task {
            let today = localDate(.now)
            let fetched = isOnline == true ? try? await Task.detached(operation: { try fetchDays(until: today) }).value : nil
            if let fetched {
                days = fetched
                checked = Date.now.formatted(.dateTime.month().day().hour().minute())
            }
            if days.isEmpty {
                item.button?.title = "📡 …"
            } else {
                show(Grass(days: days, today: today), online: fetched != nil)
            }
        }
    }

    func show(_ grass: Grass, online: Bool) {
        item.button?.title = online ? grass.label : "📡 \(grass.count)"
        item.menu?.removeAllItems()
        addText("\(grass.stage.title)（\(grass.count)日連続）")
        addText(online ? "「\(grass.line)」" : "「圏外です。生きてます」")
        item.menu?.addItem(.separator())
        addText("今日の水やり　\(grass.today)回")
        if grass.ancestor > 0 { addText("🪦 先代の草　享年 \(grass.ancestor)日") }
        item.menu?.addItem(.separator())
        addText(online ? "最後に確認　\(checked)" : "\(checked) の草")
        addActions()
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
