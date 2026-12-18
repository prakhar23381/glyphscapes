import AppKit
import ServiceManagement
import WebKit

// Shoreline Wallpaper: shows the Shoreline page (Resources/web/index.html, lite mode) behind the desktop
// icons on every screen. Lives in the menu bar; pauses whenever nobody can see it.

private final class DesktopWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class Controller: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var views: [(window: NSWindow, web: WKWebView)] = []
    private var statusItem: NSStatusItem!
    private let defaults = UserDefaults.standard

    private var userPaused = false
    private var screensAsleep = false
    private var locked = false
    private var saverRunning = false

    /// Animate only while the desktop (Finder) is the active app; otherwise hold the current frame.
    private var onlyWhenFocused: Bool {
        get { defaults.object(forKey: "onlyWhenFocused") as? Bool ?? false }
        set { defaults.set(newValue, forKey: "onlyWhenFocused") }
    }

    private var desktopFocused: Bool {
        NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
    }

    private var fps: Int {
        get { let v = defaults.integer(forKey: "fps"); return v == 0 ? 20 : v }
        set { defaults.set(newValue, forKey: "fps") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        rebuildWindows()

        NotificationCenter.default.addObserver(
            self, selector: #selector(rebuildWindows),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)

        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(self, selector: #selector(screensSlept), name: NSWorkspace.screensDidSleepNotification, object: nil)
        ws.addObserver(self, selector: #selector(screensWoke), name: NSWorkspace.screensDidWakeNotification, object: nil)
        ws.addObserver(self, selector: #selector(activeAppChanged), name: NSWorkspace.didActivateApplicationNotification, object: nil)

        let dn = DistributedNotificationCenter.default()
        dn.addObserver(self, selector: #selector(saverStarted), name: .init("com.apple.screensaver.didstart"), object: nil)
        dn.addObserver(self, selector: #selector(saverStopped), name: .init("com.apple.screensaver.didstop"), object: nil)
        dn.addObserver(self, selector: #selector(screenLocked), name: .init("com.apple.screenIsLocked"), object: nil)
        dn.addObserver(self, selector: #selector(screenUnlocked), name: .init("com.apple.screenIsUnlocked"), object: nil)
    }

    // MARK: windows

    @objc private func rebuildWindows() {
        for v in views { v.window.orderOut(nil); v.window.close() }
        views.removeAll()

        guard let page = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "web") else {
            NSLog("Shoreline: web/index.html missing from bundle")
            return
        }
        for screen in NSScreen.screens {
            let window = DesktopWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.setFrame(screen.frame, display: false)
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
            window.ignoresMouseEvents = true
            window.isOpaque = true
            window.hasShadow = false
            window.backgroundColor = .black
            window.isReleasedWhenClosed = false
            window.delegate = self

            let web = WKWebView(frame: NSRect(origin: .zero, size: screen.frame.size), configuration: WKWebViewConfiguration())
            web.autoresizingMask = [.width, .height]
            web.setValue(false, forKey: "drawsBackground")
            web.navigationDelegate = self
            window.contentView = web

            var c = URLComponents(url: page, resolvingAgainstBaseURL: false)!
            c.queryItems = [URLQueryItem(name: "lite", value: "1"), URLQueryItem(name: "fps", value: String(fps))]
            web.loadFileURL(c.url ?? page, allowingReadAccessTo: page.deletingLastPathComponent())

            window.orderBack(nil)
            views.append((window, web))
        }
        applyPause()
    }

    func windowDidChangeOcclusionState(_ notification: Notification) {
        applyPause()
    }

    private func applyPause() {
        let global = userPaused || screensAsleep || locked || saverRunning || (onlyWhenFocused && !desktopFocused)
        for v in views {
            let hidden = !v.window.occlusionState.contains(.visible)  // e.g. covered by a full-screen app
            v.web.evaluateJavaScript("window.shoreline && window.shoreline.pause(\(global || hidden))", completionHandler: nil)
        }
        statusItem?.button?.appearsDisabled = userPaused
    }

    @objc private func activeAppChanged() { applyPause() }
    @objc private func screensSlept() { screensAsleep = true; applyPause() }
    @objc private func screensWoke() { screensAsleep = false; applyPause() }
    @objc private func saverStarted() { saverRunning = true; applyPause() }
    @objc private func saverStopped() { saverRunning = false; applyPause() }
    @objc private func screenLocked() { locked = true; applyPause() }
    @objc private func screenUnlocked() { locked = false; applyPause() }

    // MARK: menu

    private func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "water.waves", accessibilityDescription: "Shoreline Wallpaper")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    @objc private func togglePause() {
        userPaused.toggle()
        applyPause()
    }

    @objc private func toggleOnlyWhenFocused() {
        onlyWhenFocused.toggle()
        applyPause()
    }

    @objc private func chooseFps(_ sender: NSMenuItem) {
        fps = sender.tag
        for v in views {
            v.web.evaluateJavaScript("window.shoreline && window.shoreline.setFps(\(fps))", completionHandler: nil)
        }
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() } else { try service.register() }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Couldn't change Open at Login"
            alert.informativeText = error.localizedDescription + "\n\nYou can add Shoreline Wallpaper manually in System Settings → General → Login Items."
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }
}

extension Controller: WKNavigationDelegate {
    // The page's pause API only exists once it has loaded: re-apply the current pause state then.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        applyPause()
    }
}

extension Controller: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let pause = NSMenuItem(title: userPaused ? "Resume" : "Pause", action: #selector(togglePause), keyEquivalent: "")
        pause.target = self
        menu.addItem(pause)

        let focus = NSMenuItem(title: "Animate Only When Desktop Is Active", action: #selector(toggleOnlyWhenFocused), keyEquivalent: "")
        focus.target = self
        focus.state = onlyWhenFocused ? .on : .off
        menu.addItem(focus)

        let rateItem = NSMenuItem(title: "Frame Rate", action: nil, keyEquivalent: "")
        let rates = NSMenu()
        for f in [15, 20, 30] {
            let item = NSMenuItem(title: "\(f) fps" + (f == 20 ? " (default)" : ""), action: #selector(chooseFps(_:)), keyEquivalent: "")
            item.target = self
            item.tag = f
            item.state = f == fps ? .on : .off
            rates.addItem(item)
        }
        rateItem.submenu = rates
        menu.addItem(rateItem)

        let login = NSMenuItem(title: "Open at Login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Shoreline Wallpaper", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }
}

// `ShorelineWallpaper --login on|off` toggles Open at Login without starting the wallpaper.
if let i = CommandLine.arguments.firstIndex(of: "--login"), i + 1 < CommandLine.arguments.count {
    let service = SMAppService.mainApp
    do {
        if CommandLine.arguments[i + 1] == "on" { try service.register() } else { try service.unregister() }
        let names: [SMAppService.Status: String] = [.notRegistered: "off", .enabled: "on", .requiresApproval: "needs approval in System Settings → General → Login Items", .notFound: "not found"]
        print("Open at Login: \(names[service.status] ?? "unknown")")
        exit(0)
    } catch {
        print("Open at Login failed: \(error.localizedDescription)")
        exit(1)
    }
}

let app = NSApplication.shared
let controller = Controller()
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()
