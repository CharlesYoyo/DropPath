import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var lastCopyDescription = L("menu.last.none")
    private var dropAssist: DropAssistController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        let item = NSStatusBar.system.statusItem(withLength: 32)
        statusItem = item
        guard let button = item.button else { return }
        let dropView = DropTargetView(frame: button.bounds)
        dropView.autoresizingMask = [.width, .height]
        dropView.onDrop = { [weak self] paths in
            self?.copyPaths(paths) ?? false
        }
        dropView.onClick = { [weak self] in self?.showMenu() }
        button.addSubview(dropView)
        let assist = DropAssistController()
        assist.onDrop = { [weak self] paths in self?.copyPaths(paths) ?? false }
        assist.statusButtonFrame = { [weak button] in
            guard let button, let window = button.window else { return nil }
            return window.convertToScreen(button.convert(button.bounds, to: nil))
        }
        assist.start()
        dropAssist = assist
    }

    private func copyPaths(_ paths: [String]) -> Bool {
        let success = PathPayload.copy(paths, to: .general)
        if success {
            lastCopyDescription = paths.count == 1
                ? L("menu.last.one", (paths[0] as NSString).lastPathComponent)
                : L("menu.last.many", paths.count)
        }
        return success
    }

    private func showMenu() {
        guard let item = statusItem, let button = item.button else { return }
        let menu = NSMenu()
        menu.addItem(withTitle: L("menu.title"), action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        let recent = menu.addItem(withTitle: lastCopyDescription, action: nil, keyEquivalent: "")
        recent.toolTip = lastCopyDescription
        menu.addItem(withTitle: L("menu.info.kinds"), action: nil, keyEquivalent: "")
        menu.addItem(withTitle: L("menu.info.lines"), action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        let assistItem = menu.addItem(withTitle: L("menu.zone"), action: #selector(toggleDropAssist), keyEquivalent: "")
        assistItem.target = self
        assistItem.state = dropAssist?.isEnabled == true ? .on : .off
        assistItem.toolTip = L("menu.zone.tip")
        let launchAtLogin = menu.addItem(withTitle: L("menu.login"), action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchAtLogin.target = self
        // Read the system on every opening so changes in System Settings are reflected here.
        switch SMAppService.mainApp.status {
        case .enabled:
            launchAtLogin.state = .on
            launchAtLogin.toolTip = L("menu.login.tip.on")
        case .requiresApproval:
            launchAtLogin.state = .mixed
            launchAtLogin.toolTip = L("menu.login.tip.pending")
            let approval = menu.addItem(withTitle: L("menu.login.approve"), action: #selector(openLoginItemsSettings), keyEquivalent: "")
            approval.target = self
        default:
            launchAtLogin.state = .off
            launchAtLogin.toolTip = L("menu.login.tip.off")
        }
        menu.addItem(.separator())
        let help = menu.addItem(withTitle: L("menu.help"), action: #selector(showHelp), keyEquivalent: "")
        help.target = self
        menu.addItem(withTitle: L("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        button.performClick(nil)
        item.menu = nil
    }

    @objc private func toggleDropAssist() {
        guard let dropAssist else { return }
        dropAssist.isEnabled.toggle()
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled, .requiresApproval:
                try service.unregister()
            default:
                try service.register()
                if service.status == .requiresApproval {
                    NSApp.activate(ignoringOtherApps: true)
                    let alert = NSAlert()
                    alert.messageText = L("login.approve.title")
                    alert.informativeText = L("login.approve.body")
                    alert.addButton(withTitle: L("button.openSettings"))
                    alert.addButton(withTitle: L("button.later"))
                    if alert.runModal() == .alertFirstButtonReturn {
                        openLoginItemsSettings()
                    }
                }
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = L("login.error.title")
            alert.informativeText = L("login.error.body", error.localizedDescription)
            alert.addButton(withTitle: L("button.ok"))
            alert.addButton(withTitle: L("button.openSettings"))
            if alert.runModal() == .alertSecondButtonReturn {
                openLoginItemsSettings()
            }
        }
    }

    @objc private func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    @objc private func showHelp() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = L("help.title")
        alert.informativeText = L("help.body")
        alert.addButton(withTitle: L("help.dismiss"))
        alert.runModal()
    }
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
