import Foundation

#if canImport(Amplify)
import Amplify
#endif

#if canImport(AuthenticationServices)
import AuthenticationServices
#endif

/// Maps Cognito, Amplify, and network errors to copy suitable for UI labels and alerts.
enum UserFacingError {
    static func message(for error: Error) -> String {
        #if canImport(AuthenticationServices)
        if let authError = error as? ASAuthorizationError {
            switch authError.code {
            case .canceled:
                return "Sign in with Apple was cancelled."
            case .invalidResponse:
                return "Sign in with Apple returned an invalid response. Try again."
            case .notHandled:
                return "Sign in with Apple couldn't be completed. Try again."
            case .failed:
                return "Sign in with Apple failed. Try again."
            default:
                return "Sign in with Apple failed. Try again."
            }
        }
        #endif

        if let localized = error as? LocalizedError,
           let description = localized.errorDescription?.trimmingCharacters(in: .whitespacesAndNewlines),
           !description.isEmpty,
           !looksLikeRawServiceError(description) {
            return description
        }

        let combined = collectErrorText(from: error)
        if let mapped = mapCognitoText(combined) {
            return mapped
        }

        if let urlMessage = mapURLError(from: error) {
            return urlMessage
        }

        let fallback = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        return sanitizeFallback(fallback)
    }

    // MARK: - Cognito exception names (AWS __type / message substrings)

    static func mapCognitoText(_ text: String) -> String? {
        let haystack = text.lowercased()

        for (needles, message) in cognitoRules {
            if needles.contains(where: { haystack.contains($0) }) {
                return message
            }
        }

        return nil
    }

    private static let cognitoRules: [([String], String)] = [
        (
            ["usernotconfirmedexception", "user is not confirmed", "user not confirmed"],
            "Your email isn't verified yet. Enter the code from your inbox or request a new one."
        ),
        (
            ["notauthorizedexception", "incorrect username or password", "incorrect email or password", "invalid login"],
            "Incorrect email or password."
        ),
        (
            ["usernameexistsexception", "user already exists", "account with the given email already exists", "aliasexistsexception"],
            "An account with this email already exists. Try logging in instead."
        ),
        (
            ["invalidpasswordexception", "password did not conform", "password does not conform", "invalid password"],
            "Password doesn't meet requirements. Use at least 8 characters with upper, lower, and a number."
        ),
        (
            ["codemismatchexception", "invalid verification code", "code mismatch"],
            "That verification code isn't correct. Check your email and try again."
        ),
        (
            ["expiredcodeexception", "code expired", "verification code expired"],
            "That code has expired. Request a new one and try again."
        ),
        (
            ["usernotfoundexception", "user does not exist", "user not found"],
            "No account found with this email. Create an account or check the address."
        ),
        (
            [
                "limitexceededexception",
                "toomanyrequestsexception",
                "toomanyfailedattemptsexception",
                "attempt limit exceeded",
                "too many requests",
                "too many attempts",
            ],
            "Too many attempts. Wait a few minutes and try again."
        ),
        (
            ["passwordresetrequiredexception", "password reset required"],
            "You need to reset your password before signing in."
        ),
        (
            ["invalidparameterexception", "validation error"],
            "Some account details aren't valid. Check your email and password and try again."
        ),
        (
            ["invalididentitytoken", "invalid apple identity token", "invalid google identity token"],
            "Sign-in couldn't be verified. Try again or use email and password."
        ),
        (
            ["apple sign-in is not configured", "google sign-in is not configured"],
            "Social sign-in isn't set up on the server yet. Run ./mvp deploy or use email and password."
        ),
        (
            ["could not register apple user", "could not register google user", "apple sign-in failed", "google sign-in failed"],
            "Social sign-in failed. Try again or use email and password."
        ),
        (
            ["session expired", "session has expired", "token expired", "refresh token has expired"],
            "Your session expired. Please sign in again."
        ),
        (
            ["signed out", "user is not authenticated", "not authenticated"],
            "You're signed out. Please log in again."
        ),
    ]

    // MARK: - Error chain walking

    private static func collectErrorText(from error: Error) -> String {
        var parts: [String] = []
        var seen = Set<ObjectIdentifier>()

        func walk(_ error: Error) {
            let boxed = error as NSError
            let key = ObjectIdentifier(boxed)
            guard seen.insert(key).inserted else { return }

            parts.append(String(describing: error))
            parts.append(error.localizedDescription)

            if let localized = error as? LocalizedError {
                if let description = localized.errorDescription {
                    parts.append(description)
                }
                if let recovery = localized.recoverySuggestion {
                    parts.append(recovery)
                }
                if let reason = localized.failureReason {
                    parts.append(reason)
                }
            }

            let userInfo = boxed.userInfo
            for key in ["message", "__type", "ErrorType", "RecoverySuggestion", "NSLocalizedFailureReason"] {
                if let value = userInfo[key] as? String {
                    parts.append(value)
                }
            }

            if let underlying = userInfo[NSUnderlyingErrorKey] as? Error {
                walk(underlying)
            }
        }

        walk(error)
        return parts.joined(separator: " ")
    }

    // MARK: - Network

    private static func mapURLError(from error: Error) -> String? {
        if let urlError = error as? URLError {
            return mapURLErrorCode(urlError.code)
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return mapURLErrorCode(URLError.Code(rawValue: nsError.code))
        }
        return mapURLErrorText(error.localizedDescription)
    }

    private static func mapURLErrorText(_ text: String) -> String? {
        let lower = text.lowercased()
        if lower.contains("offline") || lower.contains("not connected") || lower.contains("network connection was lost") {
            return "You're offline. Check your connection and try again."
        }
        if lower.contains("timed out") || lower.contains("timeout") {
            return "The request timed out. Try again."
        }
        return nil
    }

    private static func mapURLErrorCode(_ code: URLError.Code) -> String {
        switch code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return "You're offline. Check your connection and try again."
        case .timedOut:
            return "The request timed out. Try again."
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return "Couldn't reach the server. Check your connection and try again."
        case .cancelled:
            return "The request was cancelled."
        default:
            return "A network error occurred. Try again."
        }
    }

    // MARK: - Sanitize

    private static func looksLikeRawServiceError(_ text: String) -> Bool {
        let lower = text.lowercased()
        let markers = [
            "exception",
            "autherror",
            "aws ",
            "cognito",
            "error 0.",
            "com.amazon",
            "com.aws",
            "failed with status",
            "http 4",
            "http 5",
            "__type",
        ]
        return markers.contains(where: { lower.contains($0) })
    }

    private static func sanitizeFallback(_ text: String) -> String {
        guard !text.isEmpty else {
            return "Something went wrong. Please try again."
        }

        if looksLikeRawServiceError(text) {
            return "Something went wrong. Please try again."
        }

        var cleaned = text
        for prefix in ["AuthError: ", "The operation couldn't be completed. "] {
            if cleaned.hasPrefix(prefix) {
                cleaned = String(cleaned.dropFirst(prefix.count))
            }
        }

        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Something went wrong. Please try again." : cleaned
    }
}

extension Error {
    var userFacingMessage: String {
        UserFacingError.message(for: self)
    }
}
