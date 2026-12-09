import AppKit
import SwiftUI

final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    var onClose: (() -> Void)?

    init(settings: ClockSettings, loginItem: LoginItem) {
        let rootView = SettingsView(settings: settings, loginItem: loginItem)
        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = NSLocalizedString("settings.title", comment: "")
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.setContentSize(NSSize(width: 560, height: 700))
        window.minSize = NSSize(width: 540, height: 480)
        window.isReleasedWhenClosed = false
        window.center()
        super.init(window: window)
        window.delegate = self
    }

    required init?(coder: NSCoder) {
        nil
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.onClose?()
        }
    }
}

private struct SettingsView: View {
    @ObservedObject var settings: ClockSettings
    @ObservedObject var loginItem: LoginItem

    @State private var showRestartAlert = false

    var body: some View {
        Form {
            Section {
                Picker("settings.appLanguage", selection: language) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            } header: {
                Text("section.language")
            } footer: {
                Text("language.footer")
            }

            Section {
                Toggle("settings.use24Hour", isOn: $settings.use24Hour)
                Toggle("settings.showSeconds", isOn: $settings.showSeconds)
                Toggle("settings.showDate", isOn: $settings.showDate)
                Toggle("settings.showWeekday", isOn: $settings.showWeekday)
                    .disabled(!settings.showDate)
                TextField(
                    "settings.customFormat",
                    text: $settings.customFormat,
                    prompt: Text(verbatim: "EEE d MMM HH:mm")
                )
                Text(String(
                    format: NSLocalizedString("settings.activeFormat", comment: ""),
                    settings.effectivePattern
                ))
                .font(.caption)
                .foregroundStyle(.secondary)
            } header: {
                Text("section.dateTime")
            } footer: {
                Text("settings.customFormatFooter")
            }

            Section {
                Picker("settings.anchor", selection: $settings.clockPosition) {
                    ForEach(ClockPosition.allCases, id: \.self) { position in
                        Text(position.label).tag(position)
                    }
                }
                ValueSlider(title: "settings.topMargin", value: $settings.topMargin, range: 0...100, suffix: "pt")
                ValueSlider(title: "settings.bottomMargin", value: $settings.bottomMargin, range: 0...100, suffix: "pt")
                ValueSlider(title: "settings.leftMargin", value: $settings.leftMargin, range: 0...100, suffix: "pt")
                ValueSlider(title: "settings.rightMargin", value: $settings.rightMargin, range: 0...100, suffix: "pt")
                Text(settings.clockPosition.marginHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("section.position")
            } footer: {
                Text("settings.marginsFooter")
            }

            Section {
                Picker("settings.font", selection: $settings.fontDesign) {
                    ForEach(ClockFontDesign.allCases, id: \.self) { design in
                        Text(design.label).tag(design)
                    }
                }
                ValueSlider(title: "settings.size", value: $settings.fontSize, range: 10...32, suffix: "pt")
                Toggle("settings.automaticTextColor", isOn: $settings.automaticTextColor)
                ColorPicker("settings.textColor", selection: textColor, supportsOpacity: false)
                    .disabled(settings.automaticTextColor)
                Toggle("settings.background", isOn: $settings.showBackground)
                ColorPicker("settings.backgroundColor", selection: backgroundColor, supportsOpacity: false)
                    .disabled(!settings.showBackground)
                ValueSlider(
                    title: "settings.opacity",
                    value: $settings.backgroundOpacity,
                    range: 0.05...1,
                    quantize: 0.01,
                    display: { "\(Int(($0 * 100).rounded()))%" }
                )
                .disabled(!settings.showBackground)
                ValueSlider(title: "settings.cornerRadius", value: $settings.cornerRadius, range: 0...16, suffix: "pt")
                    .disabled(!settings.showBackground)
                ValueSlider(title: "settings.horizontalPadding", value: $settings.horizontalPadding, range: 0...40, suffix: "pt")
                ValueSlider(title: "settings.verticalPadding", value: $settings.verticalPadding, range: 0...20, suffix: "pt")
            } header: {
                Text("section.appearance")
            } footer: {
                Text("settings.paddingFooter")
            }

            Section {
                Toggle("settings.overApps", isOn: $settings.overApps)
                Toggle("settings.hideNearMenuBar", isOn: $settings.hideNearMenuBar)
                Toggle("settings.showOnAllDisplays", isOn: $settings.showOnAllDisplays)
            } header: {
                Text("section.behavior")
            } footer: {
                Text("settings.behaviorFooter")
            }

            Section {
                Toggle("settings.launchAtLogin", isOn: launchAtLogin)
                if let error = loginItem.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } header: {
                Text("section.startup")
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 540, minHeight: 480)
        .onAppear {
            loginItem.refresh()
        }
        .alert("language.restartTitle", isPresented: $showRestartAlert) {
            Button("language.restartNow") {
                relaunchApp()
            }
            Button("language.later", role: .cancel) {}
        } message: {
            Text("language.restartMessage")
        }
    }

    private var language: Binding<AppLanguage> {
        Binding(
            get: { AppLanguage(rawValue: settings.appLanguage) ?? .system },
            set: { newValue in
                settings.appLanguage = newValue.rawValue
                AppLanguage.apply(newValue)
                showRestartAlert = true
            }
        )
    }

    private var textColor: Binding<Color> {
        Binding(
            get: { Color(nsColor: NSColor(hex: settings.textColorHex) ?? .white) },
            set: { settings.textColorHex = NSColor($0).hexString }
        )
    }

    private var backgroundColor: Binding<Color> {
        Binding(
            get: { Color(nsColor: NSColor(hex: settings.backgroundColorHex) ?? .black) },
            set: { settings.backgroundColorHex = NSColor($0).hexString }
        )
    }

    private var launchAtLogin: Binding<Bool> {
        Binding(
            get: { loginItem.isEnabled },
            set: { loginItem.setEnabled($0) }
        )
    }
}

private func relaunchApp() {
    let path = Bundle.main.bundlePath
    let pid = ProcessInfo.processInfo.processIdentifier
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/sh")
    process.arguments = [
        "-c",
        "while kill -0 \(pid) 2>/dev/null; do sleep 0.1; done; open \"\(path)\""
    ]
    try? process.run()
    NSApp.terminate(nil)
}

private struct ValueSlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>
    var quantize: Double? = 1
    var suffix: String?
    var display: ((Double) -> String)?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: sliderValue, in: range)
        }
    }

    private var sliderValue: Binding<Double> {
        Binding(
            get: { value },
            set: { newValue in
                if let quantize {
                    value = (newValue / quantize).rounded() * quantize
                } else {
                    value = newValue
                }
            }
        )
    }

    private var valueText: String {
        if let display {
            return display(value)
        }
        return "\(Int(value.rounded()))\(suffix.map { " \($0)" } ?? "")"
    }
}
