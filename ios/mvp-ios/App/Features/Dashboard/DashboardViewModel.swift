import Foundation
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var statusText = "Checking backend..."
    @Published var isLoading = false
    @Published var errorText: String?

    func refresh() async {
        isLoading = true
        errorText = nil
        defer { isLoading = false }

        do {
            let health = try await SessionAPI.shared.health()
            let me = try await SessionAPI.shared.me()
            AuthStateStore.shared.setUser(me.user)
            statusText = "Connected: \(health.message)"
        } catch {
            if case APIError.unauthorized = error {
                await AuthService.shared.handleUnauthorizedSession()
            }
            errorText = error.userFacingMessage
        }
    }
}

