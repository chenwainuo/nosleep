import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let toggleItem = NSMenuItem(title: "Disable Sleep", action: #selector(toggle), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        let menu = NSMenu()
        menu.delegate = self
        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        refresh()
    }

    // Re-read the real state every time the menu opens (in case it was changed from Terminal).
    func menuWillOpen(_ menu: NSMenu) { refresh() }

    private func isSleepDisabled() -> Bool {
        let out = run("/usr/bin/pmset", ["-g"]).output
        for line in out.split(separator: "\n") {
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if parts.count >= 2, parts[0] == "SleepDisabled" { return parts[1] == "1" }
        }
        return false
    }

    private func refresh() {
        let disabled = isSleepDisabled()
        toggleItem.state = disabled ? .on : .off
        let symbol = disabled ? "cup.and.saucer.fill" : "moon.zzz"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: disabled ? "Sleep disabled" : "Sleep enabled")
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.toolTip = disabled ? "Sleep is DISABLED (pmset disablesleep 1)" : "Sleep is enabled"
    }

    @objc private func toggle() {
        let newValue = isSleepDisabled() ? "0" : "1"

        // 1) Try passwordless sudo (works if the optional sudoers rule is installed).
        if run("/usr/bin/sudo", ["-n", "/usr/bin/pmset", "-a", "disablesleep", newValue]).status != 0 {
            // 2) Fall back to the standard macOS admin password prompt.
            let src = "do shell script \"/usr/bin/pmset -a disablesleep \(newValue)\" with administrator privileges"
            var err: NSDictionary?
            NSAppleScript(source: src)?.executeAndReturnError(&err)
        }
        refresh()
    }

    @discardableResult
    private func run(_ path: String, _ args: [String]) -> (status: Int32, output: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = Pipe()
        do { try p.run() } catch { return (-1, "") }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(data: data, encoding: .utf8) ?? "")
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory) // menu bar only, no Dock icon
app.run()
