import SwiftUI

struct AppTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house") }

            TodosView()
                .tabItem { Label("Todos", systemImage: "checklist") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }
        }
    }
}

#Preview {
    AppTabView()
}

