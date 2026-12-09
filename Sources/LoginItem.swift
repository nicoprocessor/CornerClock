import Combine
import Foundation
import ServiceManagement

final class LoginItem: ObservableObject {
    static let shared = LoginItem()

    @Published private(set) var isEnabled: Bool
    @Published private(set) var errorMessage: String?

    private init() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func refresh() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }
}
