import ScreenSaver
import WebKit

/// Screen saver that hosts the Shoreline canvas page (Resources/web/index.html) in a WKWebView.
@objc(ShorelineView)
final class ShorelineView: ScreenSaverView {
    private var web: WKWebView?

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        animationTimeInterval = 1.0  // the page animates itself; animateOneFrame stays idle

        let web = WKWebView(frame: bounds, configuration: WKWebViewConfiguration())
        web.autoresizingMask = [.width, .height]
        web.setValue(false, forKey: "drawsBackground")
        addSubview(web)
        self.web = web

        let bundle = Bundle(for: ShorelineView.self)
        if let page = bundle.url(forResource: "index", withExtension: "html", subdirectory: "web") {
            var url = page
            if isPreview, var c = URLComponents(url: page, resolvingAgainstBaseURL: false) {
                c.queryItems = [URLQueryItem(name: "fps", value: "30")]  // small preview tile in System Settings
                url = c.url ?? page
            }
            web.loadFileURL(url, allowingReadAccessTo: page.deletingLastPathComponent())
        }

        // Since macOS 14 the legacyScreenSaver host can keep running (and animating) after the saver is
        // dismissed. Pause on "willstop" and quit the host shortly after, as other third-party savers do.
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(saverWillStop),
            name: NSNotification.Name("com.apple.screensaver.willstop"), object: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    deinit {
        DistributedNotificationCenter.default().removeObserver(self)
    }

    override func startAnimation() {
        super.startAnimation()
        setPaused(false)
    }

    override func stopAnimation() {
        super.stopAnimation()
        setPaused(true)
    }

    override func draw(_ rect: NSRect) {
        NSColor.black.setFill()
        rect.fill()
    }

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }

    @objc private func saverWillStop() {
        setPaused(true)
        guard !isPreview else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { exit(0) }
    }

    private func setPaused(_ paused: Bool) {
        web?.evaluateJavaScript("window.shoreline && window.shoreline.pause(\(paused))", completionHandler: nil)
    }
}
