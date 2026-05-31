import Foundation

#if canImport(Amplify)
import Amplify
import AWSCognitoAuthPlugin
#if canImport(AWSPluginsCore)
import AWSPluginsCore
#endif
#endif

// Cognito bearer token provider (used for API Gateway JWT authorizer).
final class AuthTokenProvider {
    static let shared = AuthTokenProvider()

    private init() {}

    /// Returns a Cognito JWT suitable for API Gateway JWT authorizer.
    func bearerToken() async throws -> String {
#if canImport(Amplify)
        AmplifyBootstrap.configureIfNeeded()

        let session = try await Amplify.Auth.fetchAuthSession()
        guard session.isSignedIn else { throw APIError.unauthorized }

        guard let cognitoSession = session as? AuthCognitoTokensProvider else {
            throw APIError.invalidResponse
        }

        let tokens = try cognitoSession.getCognitoTokens().get()
        // API Gateway JWT authorizer accepts Cognito JWTs; ID token is usually best for audience/clientId checks.
        return tokens.idToken
#else
        throw AuthSetupError.amplifyNotLinked
#endif
    }
}
