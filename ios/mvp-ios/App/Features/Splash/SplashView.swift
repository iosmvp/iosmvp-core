import SwiftUI

struct SplashView: View {
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 16) {
                BrandBanner(maxWidth: 300)

                Capsule()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 48, height: 3)
                    .overlay(
                        GeometryReader { geo in
                            Capsule()
                                .fill(Color.primary)
                                .frame(width: geo.size.width * progress)
                        }
                    )
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4)) { progress = 1 }
        }
    }
}

#Preview {
    SplashView()
}
