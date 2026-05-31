import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var mode: Mode = .login
    @Published var email = ""
    @Published var password = ""
    @Published var verificationCode = ""
    @Published var pendingVerificationEmail: String?
    @Published var pendingVerificationPassword: String?
    @Published var pendingResetEmail: String?
    @Published var isLoading = false
    @Published var errorText: String?
    @Published var infoText: String?

    enum Mode {
        case login
        case register
        case verifyEmail
        case forgotPassword
        case resetPassword
    }

    var canSubmit: Bool {
        switch mode {
        case .login, .register:
            let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
            return !trimmedEmail.isEmpty && !trimmedPassword.isEmpty
        case .verifyEmail, .resetPassword:
            let trimmedCode = verificationCode.trimmingCharacters(in: .whitespacesAndNewlines)
            if mode == .resetPassword {
                let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
                return !trimmedCode.isEmpty && !trimmedPassword.isEmpty
            }
            return !trimmedCode.isEmpty
        case .forgotPassword:
            return !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    func submit() async {
        isLoading = true
        errorText = nil
        infoText = nil
        defer { isLoading = false }

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            switch mode {
            case .login:
                try await AuthService.shared.signIn(email: trimmedEmail, password: trimmedPassword)
            case .register:
                try await AuthService.shared.signUp(email: trimmedEmail, password: trimmedPassword)
                pendingVerificationEmail = trimmedEmail
                pendingVerificationPassword = trimmedPassword
                mode = .verifyEmail
                infoText = "We sent a 6‑digit code to \(trimmedEmail)."
                verificationCode = ""
            case .verifyEmail:
                let code = verificationCode.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let pendingEmail = pendingVerificationEmail,
                      let pendingPassword = pendingVerificationPassword else {
                    throw AuthFlowError.missingPendingVerification
                }
                guard !code.isEmpty else { throw AuthFlowError.missingVerificationCode }

                try await AuthService.shared.confirmSignUp(email: pendingEmail, code: code)
                try await AuthService.shared.signIn(email: pendingEmail, password: pendingPassword)
            case .forgotPassword:
                try await AuthService.shared.resetPassword(email: trimmedEmail)
                pendingResetEmail = trimmedEmail
                mode = .resetPassword
                password = ""
                verificationCode = ""
                infoText = "We sent a reset code to \(trimmedEmail)."
            case .resetPassword:
                let code = verificationCode.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let resetEmail = pendingResetEmail else {
                    throw AuthFlowError.missingResetContext
                }
                guard !code.isEmpty else { throw AuthFlowError.missingVerificationCode }

                try await AuthService.shared.confirmResetPassword(
                    email: resetEmail,
                    newPassword: trimmedPassword,
                    code: code
                )
                try await AuthService.shared.signIn(email: resetEmail, password: trimmedPassword)
            }
        } catch {
            errorText = error.userFacingMessage
        }
    }

    func resendCode() async {
        errorText = nil
        infoText = nil

        isLoading = true
        defer { isLoading = false }

        do {
            switch mode {
            case .verifyEmail:
                guard let email = pendingVerificationEmail else {
                    errorText = AuthFlowError.missingPendingVerification.localizedDescription
                    return
                }
                try await AuthService.shared.resendSignUpCode(email: email)
                infoText = "A new code was sent to \(email)."
            case .resetPassword:
                guard let email = pendingResetEmail else {
                    errorText = AuthFlowError.missingResetContext.localizedDescription
                    return
                }
                try await AuthService.shared.resetPassword(email: email)
                infoText = "A new reset code was sent to \(email)."
            default:
                return
            }
        } catch {
            errorText = error.userFacingMessage
        }
    }

    func startForgotPassword() {
        mode = .forgotPassword
        password = ""
        verificationCode = ""
        pendingResetEmail = nil
        errorText = nil
        infoText = nil
    }

    func backToLogin() {
        mode = .login
        password = ""
        verificationCode = ""
        pendingVerificationEmail = nil
        pendingVerificationPassword = nil
        pendingResetEmail = nil
        errorText = nil
        infoText = nil
    }
}

enum AuthFlowError: LocalizedError {
    case missingVerificationCode
    case missingPendingVerification
    case missingResetContext

    var errorDescription: String? {
        switch self {
        case .missingVerificationCode:
            return "Enter the verification code from your email."
        case .missingPendingVerification:
            return "Missing verification context. Go back and create your account again."
        case .missingResetContext:
            return "Missing reset context. Request a new reset code from the login screen."
        }
    }
}
