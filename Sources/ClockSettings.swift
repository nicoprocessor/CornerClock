import AppKit
import Combine

enum ClockFontDesign: String, CaseIterable {
    case system
    case rounded
    case monospaced

    var label: String {
        switch self {
        case .system: return "SF Pro"
        case .rounded: return "SF Rounded"
        case .monospaced: return "SF Mono"
        }
    }

    var descriptorDesign: NSFontDescriptor.SystemDesign? {
        switch self {
        case .system: return nil
        case .rounded: return .rounded
        case .monospaced: return .monospaced
        }
    }
}

enum HorizontalAnchor {
    case leading
    case center
    case trailing
}

enum VerticalAnchor {
    case top
    case bottom
}

enum ClockPosition: String, CaseIterable {
    case topLeft
    case topCenter
    case topRight
    case bottomLeft
    case bottomCenter
    case bottomRight

    var label: String {
        switch self {
        case .topLeft: return NSLocalizedString("position.topLeft", comment: "")
        case .topCenter: return NSLocalizedString("position.topCenter", comment: "")
        case .topRight: return NSLocalizedString("position.topRight", comment: "")
        case .bottomLeft: return NSLocalizedString("position.bottomLeft", comment: "")
        case .bottomCenter: return NSLocalizedString("position.bottomCenter", comment: "")
        case .bottomRight: return NSLocalizedString("position.bottomRight", comment: "")
        }
    }

    var horizontalAnchor: HorizontalAnchor {
        switch self {
        case .topLeft, .bottomLeft: return .leading
        case .topCenter, .bottomCenter: return .center
        case .topRight, .bottomRight: return .trailing
        }
    }

    var verticalAnchor: VerticalAnchor {
        switch self {
        case .topLeft, .topCenter, .topRight: return .top
        case .bottomLeft, .bottomCenter, .bottomRight: return .bottom
        }
    }

    var marginHint: String {
        switch self {
        case .topLeft: return NSLocalizedString("hint.topLeft", comment: "")
        case .topCenter: return NSLocalizedString("hint.topCenter", comment: "")
        case .topRight: return NSLocalizedString("hint.topRight", comment: "")
        case .bottomLeft: return NSLocalizedString("hint.bottomLeft", comment: "")
        case .bottomCenter: return NSLocalizedString("hint.bottomCenter", comment: "")
        case .bottomRight: return NSLocalizedString("hint.bottomRight", comment: "")
        }
    }
}

enum SettingsKeys {
    static let isEnabled = "isEnabled"
    static let use24Hour = "use24Hour"
    static let showSeconds = "showSeconds"
    static let showDate = "showDate"
    static let showWeekday = "showWeekday"
    static let customFormat = "customFormat"
    static let fontDesign = "fontDesign"
    static let fontSize = "fontSize"
    static let automaticTextColor = "automaticTextColor"
    static let textColorHex = "textColorHex"
    static let showBackground = "showBackground"
    static let backgroundColorHex = "backgroundColorHex"
    static let backgroundOpacity = "backgroundOpacity"
    static let cornerRadius = "cornerRadius"
    static let overApps = "overApps"
    static let hideNearMenuBar = "hideNearMenuBar"
    static let showOnAllDisplays = "showOnAllDisplays"
    static let clockPosition = "clockPosition"
    static let topMargin = "topMargin"
    static let bottomMargin = "bottomMargin"
    static let leftMargin = "leftMargin"
    static let rightMargin = "rightMargin"
    static let horizontalPadding = "horizontalPadding"
    static let verticalPadding = "verticalPadding"
    static let appLanguage = "appLanguage"
}

final class ClockSettings: ObservableObject {
    static let shared = ClockSettings()

    var onChange: (() -> Void)?

    private let store = UserDefaults.standard
    private var cachedPattern: String?
    private var cachedFormatter: DateFormatter?

    @Published var isEnabled: Bool {
        didSet { store.set(isEnabled, forKey: SettingsKeys.isEnabled); notifyChange() }
    }

    @Published var use24Hour: Bool {
        didSet { store.set(use24Hour, forKey: SettingsKeys.use24Hour); notifyChange() }
    }

    @Published var showSeconds: Bool {
        didSet { store.set(showSeconds, forKey: SettingsKeys.showSeconds); notifyChange() }
    }

    @Published var showDate: Bool {
        didSet { store.set(showDate, forKey: SettingsKeys.showDate); notifyChange() }
    }

    @Published var showWeekday: Bool {
        didSet { store.set(showWeekday, forKey: SettingsKeys.showWeekday); notifyChange() }
    }

    @Published var customFormat: String {
        didSet { store.set(customFormat, forKey: SettingsKeys.customFormat); notifyChange() }
    }

    @Published var fontDesign: ClockFontDesign {
        didSet { store.set(fontDesign.rawValue, forKey: SettingsKeys.fontDesign); notifyChange() }
    }

    @Published var fontSize: Double {
        didSet { store.set(fontSize, forKey: SettingsKeys.fontSize); notifyChange() }
    }

    @Published var automaticTextColor: Bool {
        didSet { store.set(automaticTextColor, forKey: SettingsKeys.automaticTextColor); notifyChange() }
    }

    @Published var textColorHex: String {
        didSet { store.set(textColorHex, forKey: SettingsKeys.textColorHex); notifyChange() }
    }

    @Published var showBackground: Bool {
        didSet { store.set(showBackground, forKey: SettingsKeys.showBackground); notifyChange() }
    }

    @Published var backgroundColorHex: String {
        didSet { store.set(backgroundColorHex, forKey: SettingsKeys.backgroundColorHex); notifyChange() }
    }

    @Published var backgroundOpacity: Double {
        didSet { store.set(backgroundOpacity, forKey: SettingsKeys.backgroundOpacity); notifyChange() }
    }

    @Published var cornerRadius: Double {
        didSet { store.set(cornerRadius, forKey: SettingsKeys.cornerRadius); notifyChange() }
    }

    @Published var overApps: Bool {
        didSet { store.set(overApps, forKey: SettingsKeys.overApps); notifyChange() }
    }

    @Published var hideNearMenuBar: Bool {
        didSet { store.set(hideNearMenuBar, forKey: SettingsKeys.hideNearMenuBar); notifyChange() }
    }

    @Published var showOnAllDisplays: Bool {
        didSet { store.set(showOnAllDisplays, forKey: SettingsKeys.showOnAllDisplays); notifyChange() }
    }

    @Published var clockPosition: ClockPosition {
        didSet { store.set(clockPosition.rawValue, forKey: SettingsKeys.clockPosition); notifyChange() }
    }

    @Published var topMargin: Double {
        didSet { store.set(topMargin, forKey: SettingsKeys.topMargin); notifyChange() }
    }

    @Published var bottomMargin: Double {
        didSet { store.set(bottomMargin, forKey: SettingsKeys.bottomMargin); notifyChange() }
    }

    @Published var leftMargin: Double {
        didSet { store.set(leftMargin, forKey: SettingsKeys.leftMargin); notifyChange() }
    }

    @Published var rightMargin: Double {
        didSet { store.set(rightMargin, forKey: SettingsKeys.rightMargin); notifyChange() }
    }

    @Published var horizontalPadding: Double {
        didSet { store.set(horizontalPadding, forKey: SettingsKeys.horizontalPadding); notifyChange() }
    }

    @Published var verticalPadding: Double {
        didSet { store.set(verticalPadding, forKey: SettingsKeys.verticalPadding); notifyChange() }
    }

    @Published var appLanguage: String {
        didSet { store.set(appLanguage, forKey: SettingsKeys.appLanguage); notifyChange() }
    }

    private init() {
        store.register(defaults: [
            SettingsKeys.isEnabled: true,
            SettingsKeys.use24Hour: true,
            SettingsKeys.showSeconds: false,
            SettingsKeys.showDate: false,
            SettingsKeys.showWeekday: false,
            SettingsKeys.customFormat: "",
            SettingsKeys.fontDesign: ClockFontDesign.system.rawValue,
            SettingsKeys.fontSize: 13.0,
            SettingsKeys.automaticTextColor: false,
            SettingsKeys.textColorHex: "#FFFFFF",
            SettingsKeys.showBackground: true,
            SettingsKeys.backgroundColorHex: "#000000",
            SettingsKeys.backgroundOpacity: 0.35,
            SettingsKeys.cornerRadius: 6.0,
            SettingsKeys.overApps: true,
            SettingsKeys.hideNearMenuBar: true,
            SettingsKeys.showOnAllDisplays: true,
            SettingsKeys.clockPosition: ClockPosition.topRight.rawValue,
            SettingsKeys.topMargin: 0.0,
            SettingsKeys.bottomMargin: 6.0,
            SettingsKeys.leftMargin: 6.0,
            SettingsKeys.rightMargin: 4.0,
            SettingsKeys.horizontalPadding: 6.0,
            SettingsKeys.verticalPadding: 2.0,
            SettingsKeys.appLanguage: "system",
        ])

        isEnabled = store.bool(forKey: SettingsKeys.isEnabled)
        use24Hour = store.bool(forKey: SettingsKeys.use24Hour)
        showSeconds = store.bool(forKey: SettingsKeys.showSeconds)
        showDate = store.bool(forKey: SettingsKeys.showDate)
        showWeekday = store.bool(forKey: SettingsKeys.showWeekday)
        customFormat = store.string(forKey: SettingsKeys.customFormat) ?? ""
        fontDesign = ClockFontDesign(rawValue: store.string(forKey: SettingsKeys.fontDesign) ?? "") ?? .system
        fontSize = store.double(forKey: SettingsKeys.fontSize)
        automaticTextColor = store.bool(forKey: SettingsKeys.automaticTextColor)
        textColorHex = store.string(forKey: SettingsKeys.textColorHex) ?? "#FFFFFF"
        showBackground = store.bool(forKey: SettingsKeys.showBackground)
        backgroundColorHex = store.string(forKey: SettingsKeys.backgroundColorHex) ?? "#000000"
        backgroundOpacity = store.double(forKey: SettingsKeys.backgroundOpacity)
        cornerRadius = store.double(forKey: SettingsKeys.cornerRadius)
        overApps = store.bool(forKey: SettingsKeys.overApps)
        hideNearMenuBar = store.bool(forKey: SettingsKeys.hideNearMenuBar)
        showOnAllDisplays = store.bool(forKey: SettingsKeys.showOnAllDisplays)
        clockPosition = ClockPosition(rawValue: store.string(forKey: SettingsKeys.clockPosition) ?? "") ?? .topRight
        topMargin = store.double(forKey: SettingsKeys.topMargin)
        bottomMargin = store.double(forKey: SettingsKeys.bottomMargin)
        leftMargin = store.double(forKey: SettingsKeys.leftMargin)
        rightMargin = store.double(forKey: SettingsKeys.rightMargin)
        horizontalPadding = store.double(forKey: SettingsKeys.horizontalPadding)
        verticalPadding = store.double(forKey: SettingsKeys.verticalPadding)
        appLanguage = store.string(forKey: SettingsKeys.appLanguage) ?? "system"
    }

    var resolvedTextColor: NSColor {
        if automaticTextColor {
            return .labelColor
        }
        return NSColor(hex: textColorHex) ?? .labelColor
    }

    var resolvedBackgroundColor: NSColor {
        (NSColor(hex: backgroundColorHex) ?? .black).withAlphaComponent(backgroundOpacity)
    }

    var font: NSFont {
        let baseFont = NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .regular)
        guard let design = fontDesign.descriptorDesign else {
            return baseFont
        }
        let descriptor = baseFont.fontDescriptor.withDesign(design) ?? baseFont.fontDescriptor
        return NSFont(descriptor: descriptor, size: fontSize) ?? baseFont
    }

    var effectivePattern: String {
        let custom = customFormat.trimmingCharacters(in: .whitespacesAndNewlines)
        if !custom.isEmpty {
            return custom
        }

        var components: [String] = []
        if showDate {
            components.append(showWeekday ? "EEE d MMM" : "d MMM")
        }
        if use24Hour {
            components.append(showSeconds ? "HH:mm:ss" : "HH:mm")
        } else {
            components.append(showSeconds ? "h:mm:ss a" : "h:mm a")
        }
        return components.joined(separator: " ")
    }

    var displaysSeconds: Bool {
        if showSeconds {
            return true
        }

        var inQuote = false
        for character in effectivePattern {
            if character == "'" {
                inQuote.toggle()
            } else if !inQuote && (character == "s" || character == "S") {
                return true
            }
        }
        return false
    }

    func formatted(at date: Date) -> String {
        let pattern = effectivePattern
        if cachedPattern != pattern {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
            formatter.calendar = Calendar.current
            formatter.timeZone = TimeZone.current
            formatter.dateFormat = pattern
            cachedFormatter = formatter
            cachedPattern = pattern
        }
        return cachedFormatter?.string(from: date) ?? ""
    }

    private func notifyChange() {
        onChange?()
    }
}

extension NSColor {
    convenience init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") {
            value.removeFirst()
        }
        guard value.count == 6, let number = Int(value, radix: 16) else {
            return nil
        }
        self.init(
            srgbRed: CGFloat((number >> 16) & 0xFF) / 255.0,
            green: CGFloat((number >> 8) & 0xFF) / 255.0,
            blue: CGFloat(number & 0xFF) / 255.0,
            alpha: 1.0
        )
    }

    var hexString: String {
        guard let color = usingColorSpace(.sRGB) else {
            return "#FFFFFF"
        }
        let red = Int(round(color.redComponent * 255))
        let green = Int(round(color.greenComponent * 255))
        let blue = Int(round(color.blueComponent * 255))
        return String(format: "#%02X%02X%02X", red, green, blue)
    }
}
