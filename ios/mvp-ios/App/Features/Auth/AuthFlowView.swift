import SwiftUI

struct AuthFlowView: View {
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    brandMark
                    header
                    card {
                        fields
                        messages
                        primaryButton
                        secondaryActions
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
            .frame(maxWidth: .infinity)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }

    // MARK: - Brand mark

    private var brandMark: some View {
        BrandBanner(maxWidth: 240, centered: true)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(.title, design: .rounded).weight(.semibold))
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Card

    private func card(@ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) { content() }
            .padding(16)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(.separator).opacity(0.4), lineWidth: 0.5)
            )
    }

    // MARK: - Fields

    @ViewBuilder
    private var fields: some View {
        switch viewModel.mode {
        case .login, .register:
            inputField(placeholder: "Email", text: $viewModel.email, icon: "envelope")
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            inputField(placeholder: "Password", text: $viewModel.password, icon: "lock", secure: true)
                .textContentType(viewModel.mode == .login ? .password : .newPassword)

            if viewModel.mode == .login {
                Button {
                    viewModel.startForgotPassword()
                } label: {
                    Text("Forgot password?")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }

        case .forgotPassword:
            inputField(placeholder: "Email", text: $viewModel.email, icon: "envelope")
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

        case .verifyEmail, .resetPassword:
            VStack(alignment: .leading, spacing: 2) {
                Text("Email")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(displayEmail)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.bottom, 4)

            inputField(
                placeholder: viewModel.mode == .resetPassword ? "Reset code" : "6-digit code",
                text: $viewModel.verificationCode,
                icon: "number"
            )
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            if viewModel.mode == .resetPassword {
                inputField(placeholder: "New password", text: $viewModel.password, icon: "lock", secure: true)
                    .textContentType(.newPassword)
            }
        }
    }

    @ViewBuilder
    private func inputField(
        placeholder: String,
        text: Binding<String>,
        icon: String,
        secure: Bool = false
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .frame(width: 20)

            if secure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .padding(13)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Messages

    @ViewBuilder
    private var messages: some View {
        if let info = viewModel.infoText {
            Label(info, systemImage: "info.circle")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        if let error = viewModel.errorText {
            Label(error, systemImage: "exclamationmark.circle.fill")
                .font(.footnote)
                .foregroundStyle(.red)
        }
    }

    // MARK: - Primary button

    private var primaryButton: some View {
        Button {
            Task { await viewModel.submit() }
        } label: {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else {
                    Text(primaryTitle)
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .disabled(viewModel.isLoading || !viewModel.canSubmit)
    }

    // MARK: - Secondary actions

    @ViewBuilder
    private var secondaryActions: some View {
        switch viewModel.mode {
        case .login:
            Button {
                viewModel.mode = .register
                viewModel.errorText = nil
                viewModel.infoText = nil
            } label: {
                Text("New here? Create an account")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)

        case .register:
            Button {
                viewModel.mode = .login
                viewModel.errorText = nil
                viewModel.infoText = nil
            } label: {
                Text("Already have an account? Log in")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)

        case .verifyEmail, .resetPassword:
            HStack {
                Button {
                    Task { await viewModel.resendCode() }
                } label: {
                    Text("Resend code")
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isLoading)

                Spacer()

                Button {
                    viewModel.backToLogin()
                } label: {
                    Text("Back to login")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

        case .forgotPassword:
            Button {
                viewModel.backToLogin()
            } label: {
                Text("Back to login")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Helpers

    private var displayEmail: String {
        viewModel.pendingResetEmail
            ?? viewModel.pendingVerificationEmail
            ?? viewModel.email
    }

    private var title: String {
        switch viewModel.mode {
        case .login: return "Welcome back"
        case .register: return "Create account"
        case .verifyEmail: return "Verify email"
        case .forgotPassword: return "Forgot password?"
        case .resetPassword: return "Set new password"
        }
    }

    private var subtitle: String {
        switch viewModel.mode {
        case .login: return "Log in to continue."
        case .register: return "Start with email + password. You'll verify your email next."
        case .verifyEmail: return "Enter the 6-digit code we sent to your email."
        case .forgotPassword: return "Enter your email and we'll send a reset code."
        case .resetPassword: return "Enter the code from your email and choose a new password."
        }
    }

    private var primaryTitle: String {
        switch viewModel.mode {
        case .login: return "Log in"
        case .register: return "Create account"
        case .verifyEmail: return "Verify & continue"
        case .forgotPassword: return "Send reset code"
        case .resetPassword: return "Reset password"
        }
    }
}

#Preview {
    AuthFlowView()
}
