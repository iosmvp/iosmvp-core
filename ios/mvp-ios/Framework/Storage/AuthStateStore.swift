import Foundation
import Combine

@MainActor
final class AuthStateStore: ObservableObject {
    static let shared = AuthStateStore()

    @Published private(set) var isAuthenticated = false
    @Published private(set) var currentUser: User?

    private init() {}

    func setAuthenticated(_ value: Bool) {
        isAuthenticated = value
    }

    func setUser(_ user: User?) {
        currentUser = user
    }
}

