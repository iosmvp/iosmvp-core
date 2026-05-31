import SwiftUI

struct AppRootView: View {
    @StateObject private var auth = AuthStateStore.shared
    /// Stay on splash until auth is resolved — avoids a flash of AuthFlowView for returning users.
    @State private var isBootstrapping = true

    var body: some View {
        Group {
            if isBootstrapping {
                SplashView()
            } else if auth.isAuthenticated {
                AppTabView()
            } else {
                AuthFlowView()
            }
        }
        .task {
            async let minimumSplash: Void = {
                try? await Task.sleep(nanoseconds: 700_000_000)
            }()
            await AuthService.shared.refreshAuthState()
            _ = await minimumSplash
            isBootstrapping = false
        }
    }
}

#Preview {
    AppRootView()
}
