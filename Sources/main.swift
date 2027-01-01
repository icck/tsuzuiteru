import AppKit
import ServiceManagement
import UserNotifications

func localDate(_ date: Date) -> String {
    date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
}

@MainActor
final class App: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_: Notification) {
        item.button?.title = "🌱 …"
        item.menu = NSMenu()
        addActions()
        Task { await askToNag() }
        water()
        Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { _ in
            MainActor.assumeIsolated { self.water() }
        }
    }

    func water() {
        Task {
            let today = localDate(.now)
            guard let days = try? await Task.detached(operation: { try fetchDays(until: today) }).value else { return }
            let grass = Grass(days: days, today: today)
            show(grass)
            if grass.isThirsty && Calendar.current.component(.hour, from: .now) >= 20 { await nag(grass, on: today) }
        }
    }

    func show(_ grass: Grass) {
        item.button?.title = grass.label
        item.menu?.removeAllItems()
        addText("\(grass.stage.title)（\(grass.count)日連続）")
        addText("「\(grass.line)」")
        item.menu?.addItem(.separator())
        addText("今日の水やり　\(grass.today)回")
        if grass.ancestor > 0 { addText("🪦 先代の草　享年 \(grass.ancestor)日") }
        item.menu?.addItem(.separator())
        addActions()
    }

    @discardableResult
    func askToNag() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func nag(_ grass: Grass, on today: String) async {
        guard UserDefaults.standard.string(forKey: "nagged") != today, await askToNag() else { return }
        let content = UNMutableNotificationContent()
        content.title = "🥀 草、続いてる？"
        content.body = grass.lastWords
        content.sound = .default
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: today, content: content, trigger: nil))
        UserDefaults.standard.set(today, forKey: "nagged")
    }

    func addText(_ title: String) {
        item.menu?.addItem(withTitle: title, action: nil, keyEquivalent: "")
    }

    func addActions() {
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
