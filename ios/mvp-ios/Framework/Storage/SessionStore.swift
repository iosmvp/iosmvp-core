import Foundation
import Combine

// Deprecated: kept for compatibility with earlier scaffold.
// Auth is now Cognito (Amplify) and state is tracked in `AuthStateStore`.
@MainActor
final class SessionStore: ObservableObject {
    static let shared = SessionStore()
    private init() {}

    var isAuthenticated: Bool { false }
    var currentUser: User? { nil }

    func signOut() {}
}

