import Foundation

struct HealthResponse: Codable {
    let message: String
    let requestId: String
}

struct User: Codable, Identifiable, Equatable {
    let id: String
    let email: String
    let name: String?
    let authProvider: String?
    let createdAt: String

    private var isSyntheticSocialEmail: Bool {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return normalized.hasSuffix("@users.google.com") || normalized.hasSuffix("@users.signin.apple")
    }

    var authProviderLabel: String? {
        if let authProvider, !authProvider.isEmpty {
            return authProvider.capitalized
        }
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized.hasSuffix("@users.google.com") { return "Google" }
        if normalized.hasSuffix("@users.signin.apple") { return "Apple" }
        return nil
    }

    /// Real mailbox for UI — hides internal Cognito social-login addresses.
    var displayEmail: String? {
        guard !isSyntheticSocialEmail else { return nil }
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var displayName: String {
        if let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let displayEmail { return displayEmail }
        if let authProviderLabel { return "Signed in with \(authProviderLabel)" }
        return "Account"
    }
}

struct MeResponse: Codable {
    let user: User
}

/// Framework session endpoints — safe to replace on MVP Stack upgrades.
final class SessionAPI {
    static let shared = SessionAPI()

    private init() {}

    func health() async throws -> HealthResponse {
        let data = try await APIClient.shared.request(path: "/health", method: "GET")
        do { return try JSONDecoder().decode(HealthResponse.self, from: data) }
        catch { throw APIError.decodingError }
    }

    func me() async throws -> MeResponse {
        let token = try await AuthTokenProvider.shared.bearerToken()
        let data = try await APIClient.shared.request(path: "/me", method: "GET", authorizationToken: token)
        do { return try JSONDecoder().decode(MeResponse.self, from: data) }
        catch { throw APIError.decodingError }
    }
}
