import Foundation

enum APIError: Error, LocalizedError {
    case notConfigured
    case invalidURL
    case invalidResponse
    case unauthorized
    case serviceUnavailable
    case httpError(Int, message: String?)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Backend URL is not configured. Run ./mvp deploy from the project root."
        case .invalidURL:
            return "Invalid backend URL."
        case .invalidResponse:
            return "Invalid response from server."
        case .unauthorized:
            return "You’re signed out. Please log in again."
        case .serviceUnavailable:
            return "Couldn’t reach the authentication service. Check your connection and try again."
        case .httpError(_, let message):
            if let message, !message.isEmpty {
                return UserFacingError.mapCognitoText(message) ?? message
            }
            return "Something went wrong talking to the server. Try again."
        case .decodingError:
            return "Failed to decode server response."
        }
    }
}

