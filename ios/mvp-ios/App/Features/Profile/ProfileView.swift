import SwiftUI

struct ProfileView: View {
    @StateObject private var auth = AuthStateStore.shared

    var body: some View {
        NavigationStack {
            List {
                if let user = auth.currentUser {
                    Section {
                        profileHero(user)
                            .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
                            .listRowBackground(Color.clear)
                    }

                    Section("Account") {
                        LabeledContent("Display name", value: user.displayName)

                        if let email = user.displayEmail {
                            LabeledContent("Email", value: email)
                        }

                        if let provider = user.authProviderLabel {
                            LabeledContent("Sign-in method") {
                                Label(provider, systemImage: signInIcon(for: provider))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if let memberSince = formattedMemberSince(user.createdAt) {
                            LabeledContent("Member since", value: memberSince)
                        }

                        LabeledContent("User ID") {
                            Text(user.id)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                } else {
                    Section {
                        ContentUnavailableView(
                            "Not signed in",
                            systemImage: "person.crop.circle",
                            description: Text("Your account details appear here after login.")
                        )
                        .listRowBackground(Color.clear)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        Task { await AuthService.shared.signOut() }
                    } label: {
                        Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    @ViewBuilder
    private func profileHero(_ user: User) -> some View {
        VStack(spacing: 14) {
            ProfileAvatar(name: user.displayName, size: 88)

            VStack(spacing: 6) {
                Text(user.displayName)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)

                if let email = user.displayEmail {
                    Text(email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else if let provider = user.authProviderLabel {
                    Text("Signed in with \(provider)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Text("Active")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color.green.opacity(0.14))
                .foregroundStyle(.green)
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
    }

    private func signInIcon(for provider: String) -> String {
        switch provider.lowercased() {
        case "apple": return "apple.logo"
        case "google": return "g.circle.fill"
        default: return "person.crop.circle"
        }
    }

    private func formattedMemberSince(_ iso: String) -> String? {
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = parser.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) else {
            return nil
        }
        return date.formatted(.dateTime.month(.wide).year())
    }
}

#Preview {
    ProfileView()
}
