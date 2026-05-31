import Foundation

#if canImport(Amplify)
import Amplify
import AWSCognitoAuthPlugin
#endif

@MainActor
final class AuthService {
    static let shared = AuthService()

    private init() {}

    func configureIfNeeded() {
        AmplifyBootstrap.configureIfNeeded()
    }

    func refreshAuthState() async {
        configureIfNeeded()
#if canImport(Amplify)
        do {
            let session = try await Amplify.Auth.fetchAuthSession()
            AuthStateStore.shared.setAuthenticated(session.isSignedIn)
            if session.isSignedIn {
                await refreshCurrentUser()
            }
        } catch {
            AuthStateStore.shared.setAuthenticated(false)
        }
#else
        AuthStateStore.shared.setAuthenticated(false)
#endif
    }

    func refreshCurrentUser() async {
        do {
            let me = try await SessionAPI.shared.me()
            AuthStateStore.shared.setUser(me.user)
        } catch {
            if case APIError.unauthorized = error {
                await handleUnauthorizedSession()
            }
        }
    }

    func handleUnauthorizedSession() async {
        await signOut()
    }

    func signUp(email: String, password: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        let options = AuthSignUpRequest.Options(userAttributes: [.init(.email, value: email)])
        _ = try await Amplify.Auth.signUp(username: email, password: password, options: options)
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    func confirmSignUp(email: String, code: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        _ = try await Amplify.Auth.confirmSignUp(for: email, confirmationCode: code)
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    func resendSignUpCode(email: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        _ = try await Amplify.Auth.resendSignUpCode(for: email)
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    func signIn(email: String, password: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        _ = try await Amplify.Auth.signIn(username: email, password: password)
        await refreshAuthState()
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    /// Sends a password reset code to the user's email (Cognito forgot password).
    func resetPassword(email: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        _ = try await Amplify.Auth.resetPassword(for: email)
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    /// Completes forgot password with the email code and new password.
    func confirmResetPassword(email: String, newPassword: String, code: String) async throws {
        configureIfNeeded()
#if canImport(Amplify)
        _ = try await Amplify.Auth.confirmResetPassword(
            for: email,
            with: newPassword,
            confirmationCode: code
        )
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }

    func signOut() async {
        configureIfNeeded()
#if canImport(Amplify)
        _ = await Amplify.Auth.signOut()
#endif
        AuthStateStore.shared.setAuthenticated(false)
        AuthStateStore.shared.setUser(nil)
    }
}

enum AuthSetupError: LocalizedError {
    case amplifyNotLinked

    var errorDescription: String? {
        switch self {
        case .amplifyNotLinked:
            return "Amplify Auth is not linked. Open ios/mvp-ios.xcodeproj, resolve Swift packages, and see START_HERE.md."
        }
    }
}
