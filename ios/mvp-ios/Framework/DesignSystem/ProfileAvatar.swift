import SwiftUI

struct ProfileAvatar: View {
    let name: String
    var size: CGFloat = 72

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                LinearGradient(
                    colors: [Color.accentColor, Color.accentColor.opacity(0.62)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(Circle())
            .overlay(
                Circle()
                    .strokeBorder(Color(.systemBackground), lineWidth: max(2, size * 0.04))
            )
            .shadow(color: Color.accentColor.opacity(0.22), radius: size * 0.14, y: size * 0.06)
    }

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init)
        let joined = parts.joined()
        return joined.isEmpty ? "?" : joined.uppercased()
    }
}

#Preview {
    ProfileAvatar(name: "Elvis Owusu", size: 72)
        .padding()
}
