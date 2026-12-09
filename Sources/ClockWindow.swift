import AppKit

final class ClockView: NSView {
    private var text: String = ""
    private weak var settings: ClockSettings?

    override var isOpaque: Bool { false }

    init(settings: ClockSettings) {
        self.settings = settings
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    required init?(coder: NSCoder) {
        nil
    }

    func update(text: String, force: Bool = false) {
        if self.text != text {
            self.text = text
            needsDisplay = true
        } else if force {
            needsDisplay = true
        }
    }

    func measuredWindowSize() -> NSSize {
        guard let settings else {
            return NSSize(width: 80, height: 22)
        }
        let font = settings.font
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: settings.resolvedTextColor,
        ]
        let textSize = (stableText(for: text, font: font) as NSString).size(withAttributes: attributes)
        let horizontalPadding: CGFloat = settings.horizontalPadding
        let verticalPadding: CGFloat = settings.verticalPadding
        return NSSize(
            width: ceil(textSize.width) + horizontalPadding * 2,
            height: ceil(textSize.height) + verticalPadding * 2
        )
    }

    private func stableText(for text: String, font: NSFont) -> String {
        let digit = widestDigit(for: font)
        return text.map { $0.isNumber ? digit : String($0) }.joined()
    }

    private func widestDigit(for font: NSFont) -> String {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let candidates = Array("0123456789٠١٢٣٤٥٦٧٨٩")
        var widest = "8"
        var widestWidth: CGFloat = 0
        for candidate in candidates {
            let width = String(candidate).size(withAttributes: attributes).width
            if width > widestWidth {
                widestWidth = width
                widest = String(candidate)
            }
        }
        return widest
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let settings, !text.isEmpty else {
            return
        }

        if settings.showBackground {
            let rect = bounds.insetBy(dx: 0.5, dy: 0.5)
            let path = NSBezierPath(
                roundedRect: rect,
                xRadius: settings.cornerRadius,
                yRadius: settings.cornerRadius
            )
            settings.resolvedBackgroundColor.setFill()
            path.fill()
        }

        let attributes: [NSAttributedString.Key: Any] = [
            .font: settings.font,
            .foregroundColor: settings.resolvedTextColor,
        ]
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        let origin = NSPoint(
            x: (bounds.width - textSize.width) / 2,
            y: (bounds.height - textSize.height) / 2
        )
        attributedString.draw(at: origin)
    }
}

final class ClockPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init() {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        becomesKeyOnlyIfNeeded = true
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        isMovable = false
        isMovableByWindowBackground = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .ignoresCycle,
        ]
        level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue - 1)
    }
}

final class ClockWindowController {
    let screen: NSScreen
    let panel: ClockPanel
    private let settings: ClockSettings
    private let clockView: ClockView

    init(screen: NSScreen, settings: ClockSettings) {
        self.screen = screen
        self.settings = settings
        self.panel = ClockPanel()
        self.clockView = ClockView(settings: settings)
        panel.contentView = clockView
        refresh(force: true)
    }

    func refresh(force: Bool = false) {
        let text = settings.formatted(at: Date())
        clockView.update(text: text, force: force)
        let size = clockView.measuredWindowSize()
        if panel.frame.size != size {
            panel.setContentSize(size)
        }
        position()
    }

    func updateLevel() {
        if settings.overApps {
            panel.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue - 1)
        } else {
            panel.level = .normal
        }
    }

    func show() {
        position()
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
    }

    func close() {
        panel.orderOut(nil)
        panel.close()
    }

    private func position() {
        let screenFrame = screen.frame
        let size = panel.frame.size
        let originX: CGFloat

        switch settings.clockPosition.horizontalAnchor {
        case .leading:
            originX = screenFrame.minX + settings.leftMargin
        case .center:
            originX = screenFrame.midX - size.width / 2
        case .trailing:
            originX = screenFrame.maxX - size.width - settings.rightMargin
        }

        let originY: CGFloat
        switch settings.clockPosition.verticalAnchor {
        case .top:
            originY = screenFrame.maxY - size.height - settings.topMargin
        case .bottom:
            originY = screenFrame.minY + settings.bottomMargin
        }

        let origin = NSPoint(x: originX, y: originY)
        if panel.frame.origin != origin {
            panel.setFrameOrigin(origin)
        }
    }
}

final class ClockWindowManager {
    private let settings: ClockSettings
    private var controllers: [ClockWindowController] = []
    private var refreshTimer: Timer?
    private var hoverTimer: Timer?
    private var screenObserver: NSObjectProtocol?
    private var wantsVisibility = true

    init(settings: ClockSettings) {
        self.settings = settings
        settings.onChange = { [weak self] in
            self?.applySettings()
        }

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.rebuildWindows()
        }
    }

    deinit {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
    }

    func start() {
        rebuildWindows()
        scheduleNextRefresh()
        configureHoverTimer()
    }

    func stop() {
        refreshTimer?.invalidate()
        refreshTimer = nil
        hoverTimer?.invalidate()
        hoverTimer = nil
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }
        controllers.forEach { $0.close() }
        controllers.removeAll()
    }

    private func scheduleNextRefresh() {
        refreshTimer?.invalidate()

        let now = Date()
        let unit: TimeInterval = settings.displaysSeconds ? 1 : 60
        let nextBoundary = (floor(now.timeIntervalSince1970 / unit) + 1) * unit + 0.02
        let interval = max(0.05, nextBoundary - now.timeIntervalSince1970)

        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            guard let self else {
                return
            }
            self.refreshClock()
            self.scheduleNextRefresh()
        }
        timer.tolerance = 0.05
        RunLoop.main.add(timer, forMode: .common)
        refreshTimer = timer
    }

    private func configureHoverTimer() {
        let needsHoverTracking = settings.isEnabled && settings.hideNearMenuBar

        if needsHoverTracking, hoverTimer == nil {
            let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
                self?.updateVisibility()
            }
            timer.tolerance = 0.1
            RunLoop.main.add(timer, forMode: .common)
            hoverTimer = timer
        } else if !needsHoverTracking, hoverTimer != nil {
            hoverTimer?.invalidate()
            hoverTimer = nil
        }
    }

    private func rebuildWindows() {
        controllers.forEach { $0.close() }
        controllers.removeAll()

        let screens: [NSScreen]
        if settings.showOnAllDisplays {
            screens = NSScreen.screens
        } else if let main = NSScreen.main {
            screens = [main]
        } else {
            screens = []
        }

        controllers = screens.map { ClockWindowController(screen: $0, settings: settings) }
        controllers.forEach { $0.updateLevel() }
        refreshClock(force: true)
        wantsVisibility = false
        updateVisibility()
        configureHoverTimer()
    }

    private func applySettings() {
        controllers.forEach { $0.updateLevel() }

        let expectedScreenCount = settings.showOnAllDisplays ? NSScreen.screens.count : 1
        if controllers.count != expectedScreenCount {
            rebuildWindows()
            return
        }

        refreshClock(force: true)
        updateVisibility()
        scheduleNextRefresh()
        configureHoverTimer()
    }

    private func refreshClock(force: Bool = false) {
        controllers.forEach { $0.refresh(force: force) }
    }

    private func updateVisibility() {
        guard settings.isEnabled else {
            setWindowsVisible(false)
            return
        }

        guard settings.hideNearMenuBar else {
            setWindowsVisible(true)
            return
        }

        let mouseLocation = NSEvent.mouseLocation
        guard let hoveredScreen = NSScreen.screens.first(where: { NSMouseInRect(mouseLocation, $0.frame, false) }) else {
            setWindowsVisible(true)
            return
        }

        let excludedTop = screenMenuBarHeight(hoveredScreen)
        let inMenuBarArea = mouseLocation.y >= hoveredScreen.frame.maxY - excludedTop
        setWindowsVisible(!inMenuBarArea)
    }

    private func screenMenuBarHeight(_ screen: NSScreen) -> CGFloat {
        let visibleGap = screen.frame.maxY - screen.visibleFrame.maxY
        return max(24, visibleGap)
    }

    private func setWindowsVisible(_ visible: Bool) {
        guard visible != wantsVisibility else {
            return
        }
        wantsVisibility = visible
        for controller in controllers {
            if visible {
                controller.show()
            } else {
                controller.hide()
            }
        }
    }
}
