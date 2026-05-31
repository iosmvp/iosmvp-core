import SwiftUI

struct OfflineBannerView: View {
    let isOnline: Bool

    var body: some View {
        if !isOnline {
            HStack(spacing: 10) {
                Image(systemName: "wifi.slash")
                Text("You’re offline. Changes won’t sync.")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.thinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.separator.opacity(0.35), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}

#Preview {
    VStack {
        OfflineBannerView(isOnline: false)
        Spacer()
    }
    .padding()
}

