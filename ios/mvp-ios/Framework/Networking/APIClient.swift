import Foundation

/// Framework HTTP transport — safe to replace on MVP Stack upgrades.
final class APIClient {
    static let shared = APIClient()

    private init() {}

    private var baseURL: String {
        Constants.apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func request(
        path: String,
        method: String,
        authorizationToken: String? = nil,
        body: Encodable? = nil
    ) async throws -> Data {
        guard baseURL.hasPrefix("http") else { throw APIError.notConfigured }
        guard let url = URL(string: "\(baseURL)\(path)") else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let authorizationToken {
            request.setValue("Bearer \(authorizationToken)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        if http.statusCode == 503 {
            throw APIError.serviceUnavailable
        }

        guard (200...299).contains(http.statusCode) else {
            var message: String?
            if let payload = try? JSONDecoder().decode([String: String].self, from: data) {
                message = payload["message"]
            }
            throw APIError.httpError(http.statusCode, message: message)
        }

        return data
    }
}

private struct AnyEncodable: Encodable {
    private let encodeFunc: (Encoder) throws -> Void

    init<T: Encodable>(_ value: T) { encodeFunc = value.encode }

    func encode(to encoder: Encoder) throws { try encodeFunc(encoder) }
}
