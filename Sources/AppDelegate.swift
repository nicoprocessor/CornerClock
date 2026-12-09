import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let settings = ClockSettings.shared
    private var clockManager: ClockWindowManager?
    private var statusItem: NSStatusItem?
    private var settingsWindowController: SettingsWindowController?
    private var showClockMenuItem: NSMenuItem?
    private var launchAtLoginMenuItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        clockManager = ClockWindowManager(settings: settings)
        clockManager?.start()
        configureStatusItem()

        if CommandLine.arguments.contains("--settings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.openSettings()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        clockManager?.stop()
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = NSImage(
                systemSymbolName: "clock",
                accessibilityDescription: "CornerClock"
            )
            button.image?.isTemplate = true
        }

        let menu = NSMenu()
        menu.delegate = self

        let settingsItem = NSMenuItem(
            title: NSLocalizedString("menu.settings", comment: ""),
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        let showItem = NSMenuItem(
            title: NSLocalizedString("menu.showClock", comment: ""),
            action: #selector(toggleClock),
            keyEquivalent: ""
        )
        showItem.target = self
        menu.addItem(showItem)
        showClockMenuItem = showItem

        let loginItem = NSMenuItem(
            title: NSLocalizedString("menu.launchAtLogin", comment: ""),
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        loginItem.target = self
        menu.addItem(loginItem)
        launchAtLoginMenuItem = loginItem

        menu.addItem(.separator())

        let aboutItem = NSMenuItem(
            title: NSLocalizedString("menu.about", comment: ""),
            action: #selector(openAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: NSLocalizedString("menu.quit", comment: ""),
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        item.menu = menu
        statusItem = item
    }

    func menuWillOpen(_ menu: NSMenu) {
        showClockMenuItem?.state = settings.isEnabled ? .on : .off
        LoginItem.shared.refresh()
        launchAtLoginMenuItem?.state = LoginItem.shared.isEnabled ? .on : .off
    }

    @objc private func openSettings() {
        if settingsWindowController == nil {
            let controller = SettingsWindowController(
                settings: settings,
                loginItem: LoginItem.shared
            )
            controller.onClose = { [weak self] in
                self?.settingsWindowController = nil
            }
            settingsWindowController = controller
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindowController?.showWindow(nil)
        settingsWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc private func toggleClock() {
        settings.isEnabled.toggle()
    }

    @objc private func toggleLaunchAtLogin() {
        LoginItem.shared.setEnabled(!LoginItem.shared.isEnabled)
    }

    @objc private func openAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
