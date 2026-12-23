import AppKit
import ServiceManagement
import SwiftUI

/// A borderless floating window that never steals focus from Claude.
final class BuddyPanel: NSPanel {
    init(size: NSSize) {
        super.init(contentRect: NSRect(origin: .zero, size: size),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: false)
        isFloatingPanel = true
        level = .floating
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    }

    override var canBecomeKey: Bool { true }
}

/// Lets the very first click on Zip count, even when the window isn't focused.
final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let buddySize = NSSize(width: 240, height: 210)
    private var statusItem: NSStatusItem!
    private var panel: BuddyPanel!
    private let model = BuddyModel()
    private var hiddenByUser = false
    private var frontApp: NSRunningApplication?

    private var mode: ShowMode {
        get { ShowMode(rawValue: UserDefaults.standard.string(forKey: "showMode") ?? "") ?? .claudeOnly }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "showMode")
            refreshVisibility()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupPanel()
        setupStatusItem()
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(frontAppChanged(_:)),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )
        frontApp = NSWorkspace.shared.frontmostApplication
        refreshVisibility()
    }

    // MARK: - Buddy window

    private func setupPanel() {
        panel = BuddyPanel(size: buddySize)
        let host = FirstClickHostingView(rootView: BuddyView(model: model))
        host.frame = NSRect(origin: .zero, size: buddySize)
        panel.contentView = host

        model.panel = panel
        model.onMoved = { [weak self] in self?.savePosition() }
        model.onHide = { [weak self] in self?.hideForNow() }
        placePanel()
    }

    private func placePanel() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "buddyX") != nil {
            let origin = NSPoint(x: defaults.double(forKey: "buddyX"), y: defaults.double(forKey: "buddyY"))
            let frame = NSRect(origin: origin, size: buddySize)
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(frame) }) {
                panel.setFrameOrigin(origin)
                return
            }
        }
        resetPosition()
    }

    private func savePosition() {
        UserDefaults.standard.set(Double(panel.frame.origin.x), forKey: "buddyX")
        UserDefaults.standard.set(Double(panel.frame.origin.y), forKey: "buddyY")
    }

    @objc private func resetPosition() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        panel.setFrameOrigin(NSPoint(x: visible.maxX - buddySize.width - 20, y: visible.minY + 20))
        savePosition()
    }

    @objc private func frontAppChanged(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        if app.processIdentifier == ProcessInfo.processInfo.processIdentifier { return }
        frontApp = app
        hiddenByUser = false
        refreshVisibility()
    }

    private func refreshVisibility() {
        if !hiddenByUser && Matcher.shouldShow(for: frontApp, mode: mode) {
            showPanel()
        } else {
            panel.orderOut(nil)
        }
    }

    private func showPanel() {
        guard !panel.isVisible else { return }
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            self.panel.animator().alphaValue = 1
        }
        model.greet()
    }

    private func hideForNow() {
        hiddenByUser = true
        panel.orderOut(nil)
    }

    // MARK: - Menu bar

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let image = NSImage(systemSymbolName: "hare.fill", accessibilityDescription: "Giddyup") {
                image.isTemplate = true
                button.image = image
            } else {
                button.title = "🏇"
            }
        }
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(item("Crack the whip 🏇", #selector(whipFromMenu)))
        menu.addItem(item("Cheer Zip on 💖", #selector(cheerFromMenu)))
        menu.addItem(.separator())

        let header = NSMenuItem(title: "Show the buddy", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        for option in ShowMode.allCases {
            let entry = item("    " + option.title, #selector(pickMode(_:)))
            entry.representedObject = option.rawValue
            entry.state = option == mode ? .on : .off
            menu.addItem(entry)
        }
        menu.addItem(.separator())

        let sound = item("Whip sound", #selector(toggleSound))
        sound.state = model.soundOn ? .on : .off
        menu.addItem(sound)
        let login = item("Open at login", #selector(toggleLogin))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(item("Show buddy now", #selector(showNow)))
        menu.addItem(item("Reset buddy position", #selector(resetPosition)))
        menu.addItem(.separator())

        let count = NSMenuItem(title: "Whips cracked: \(model.whipCount)", action: nil, keyEquivalent: "")
        count.isEnabled = false
        menu.addItem(count)
        menu.addItem(NSMenuItem(title: "Quit Giddyup", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
        entry.target = self
        return entry
    }

    @objc private func whipFromMenu() {
        showPanel()
        model.whip()
    }

    @objc private func cheerFromMenu() {
        showPanel()
        model.cheer()
    }

    @objc private func showNow() {
        hiddenByUser = false
        showPanel()
    }

    @objc private func pickMode(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let picked = ShowMode(rawValue: raw) {
            mode = picked
        }
    }

    @objc private func toggleSound() {
        model.soundOn.toggle()
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.messageText = "Couldn't change Open at login"
            alert.informativeText = "\(error.localizedDescription)\n\nYou can add Giddyup yourself in System Settings > General > Login Items."
            alert.runModal()
        }
    }
}
