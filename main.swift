// StackClock — a menu bar clock with the hour on top and the minutes below.
// It wakes up once a minute, on the minute; the rest of the time it sleeps.

import AppKit
import ServiceManagement

/// Menu strings: Italian if it is the user's first language, English otherwise.
private enum L10n {
    static let italian = Locale.preferredLanguages.first?.hasPrefix("it") ?? false
    static let launchAtLogin = italian ? "Avvia al login" : "Launch at Login"
    static let quit = italian ? "Esci" : "Quit"
    static let loginErrorTitle = italian ? "Non riesco a cambiare l'avvio al login"
                                         : "Couldn't change Launch at Login"
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var timer: Timer?
    private let dateItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let loginItem = NSMenuItem(title: L10n.launchAtLogin, action: #selector(toggleLogin), keyEquivalent: "")

    private let hourFmt = DateFormatter()
    private let minuteFmt = DateFormatter()
    private let longFmt = DateFormatter()

    func applicationDidFinishLaunching(_ note: Notification) {
        configureFormatters()

        let menu = NSMenu()
        menu.delegate = self
        dateItem.isEnabled = false
        menu.addItem(dateItem)
        menu.addItem(.separator())
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(NSMenuItem(title: L10n.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu

        // Re-align after sleep, a clock change, a time-zone change or a locale change.
        // Some of these notifications can arrive off the main thread: always hop to main.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.refresh() }
        for name in [Notification.Name.NSSystemClockDidChange,
                     .NSSystemTimeZoneDidChange,
                     NSLocale.currentLocaleDidChangeNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                NSTimeZone.resetSystemTimeZone()   // the system zone is cached per process
                self?.configureFormatters()
                self?.refresh()
            }
        }

        refresh()
    }

    /// Follows the system 12/24-hour setting; autoupdating zone and locale.
    private func configureFormatters() {
        let hourTemplate = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? "HH"
        let twelveHour = hourTemplate.contains("h") || hourTemplate.contains("K")
        for f in [hourFmt, minuteFmt, longFmt] {
            f.locale = .autoupdatingCurrent
            f.timeZone = .autoupdatingCurrent
        }
        hourFmt.dateFormat = twelveHour ? "h" : "HH"
        minuteFmt.dateFormat = "mm"
        longFmt.setLocalizedDateFormatFromTemplate("EEEEdMMMMyyyyjmm")
    }

    private func refresh() {
        let now = Date()
        let h = hourFmt.string(from: now), m = minuteFmt.string(from: now)
        item.button?.image = render(h, m)
        item.button?.setAccessibilityLabel("\(h):\(m)")
        schedule(after: now)
    }

    /// One non-repeating timer, set to the next minute: no drift.
    private func schedule(after now: Date) {
        timer?.invalidate()
        let secs = now.timeIntervalSinceReferenceDate
        let next = Date(timeIntervalSinceReferenceDate: (floor(secs / 60) + 1) * 60 + 0.05)
        let t = Timer(fire: next, interval: 0, repeats: false) { [weak self] _ in self?.refresh() }
        t.tolerance = 0.5
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    /// Draws the two lines as a template image, so macOS tints it for light and dark menu bars.
    private func render(_ top: String, _ bottom: String) -> NSImage {
        // NSStatusBar reports 22 pt on every Mac, notch or not; the image is centred in the bar.
        let height = NSStatusBar.system.thickness
        let fontSize = floor(height * 0.42)                // 9 pt on a 22 pt bar
        let font = NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .semibold)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.black]

        let a = NSAttributedString(string: top, attributes: attrs)
        let b = NSAttributedString(string: bottom, attributes: attrs)
        let width = ceil(max(a.size().width, b.size().width))
        let lineH = font.ascender - font.descender
        let gap: CGFloat = -1                              // tight lines
        let block = lineH * 2 + gap
        let y0 = floor((height - block) / 2)

        let img = NSImage(size: NSSize(width: width, height: height), flipped: false) { _ in
            a.draw(at: NSPoint(x: (width - a.size().width) / 2, y: y0 + lineH + gap))
            b.draw(at: NSPoint(x: (width - b.size().width) / 2, y: y0))
            return true
        }
        img.isTemplate = true
        return img
    }

    // MARK: menu

    func menuWillOpen(_ menu: NSMenu) {
        let text = longFmt.string(from: Date())
        dateItem.title = text.prefix(1).uppercased() + text.dropFirst()
        switch SMAppService.mainApp.status {
        case .enabled: loginItem.state = .on
        case .requiresApproval: loginItem.state = .mixed
        default: loginItem.state = .off
        }
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default:
                try service.register()
                if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = L10n.loginErrorTitle
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
