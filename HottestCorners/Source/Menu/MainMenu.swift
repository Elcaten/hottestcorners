import Cocoa
import ServiceManagement

final class MainMenu: NSMenu {

    init() {
        super.init(title: "MainMenu")

        ApplicationsList.shared.update()

        addTitleMenuItem()
        addSeparator()
        for command in [false, true] {
            for corner in Corner.allCases {
                addCornerMenuItem(trigger: CornerTrigger(corner: corner, command: command))
            }
            addSeparator()
        }
        addPauseItem()
        addSeparator()
        addLaunchAtLoginItem()
        addSeparator()
        addQuitItem()
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

// MARK: - Add methods

private extension MainMenu {

    func addTitleMenuItem() {
        let item = addItem(
            withTitle: "Hottest Corners",
            action: nil,
            keyEquivalent: ""
        )
        item.attributedTitle = NSAttributedString(
            string: "Speed up access to your apps",
            attributes: [.font: NSFont.systemFont(ofSize: 12.0)]
        )
    }

    func addCornerMenuItem(trigger: CornerTrigger) {
        let item = addItem(
            withTitle: trigger.menuTitle,
            action: nil,
            keyEquivalent: ""
        )
        setSubmenu(
            ApplicationsMenu(trigger: trigger),
            for: item
        )
    }

    func addPauseItem() {
        let item = addItem(
            withTitle: "Pause",
            action: #selector(togglePause(_:)),
            keyEquivalent: ""
        )
        item.target = self

        if UserDefaults.isPaused {
            item.state = .on
        } else {
            item.state = .off
        }
    }

    func addLaunchAtLoginItem() {
        let foundHelper = NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == Bundle.main.bundleIdentifier
        }
        let item = addItem(
            withTitle: "Launch at Login",
            action: #selector(toggleLaunchAtLogin(_:)),
            keyEquivalent: ""
        )
        item.target = self
        item.state = foundHelper ? .on : .off
    }

    func addQuitItem() {
        addItem(
            withTitle: "Quit Hottest Corners",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
    }

}

extension NSMenu {

    func addSeparator() {
        addItem(
            NSMenuItem.separator()
        )
    }

}

// MARK: - Menu actions

@objc
private extension MainMenu {

    func toggleLaunchAtLogin(_ sender: NSMenuItem) {
        guard let bundleName = Bundle.main.bundleIdentifier else { return }
        if sender.state == .on {
            SMLoginItemSetEnabled(bundleName as CFString, false)
            sender.state = .off
        } else {
            SMLoginItemSetEnabled(bundleName as CFString, true)
            sender.state = .on
        }
    }

    func togglePause(_ sender: NSMenuItem) {
        if sender.state == .on {
            UserDefaults.setPaused(false)
            sender.state = .off
        } else {
            UserDefaults.setPaused(true)
            sender.state = .on
        }
        StatusBarConfigurator.updateIcon()
    }

}

extension CornerTrigger {

    var menuTitle: String {
        let icon: String
        let title: String
        switch corner {
        case .lowerLeft:
            icon = "↙️"
            title = "Lower Left"
        case .upperLeft:
            icon = "↖️"
            title = "Upper Left"
        case .upperRight:
            icon = "↗️"
            title = "Upper Right"
        case .lowerRight:
            icon = "↘️"
            title = "Lower Right"
        }
        return (command ? "⌘ " : "") + icon + " " + (applicationName ?? title)
    }
}
