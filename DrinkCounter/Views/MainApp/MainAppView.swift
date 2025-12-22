import SwiftUI

struct MainAppView: View {
    @StateObject private var eventStore = EventStore.shared
    @StateObject private var authStore = AuthStore.shared
    @StateObject private var identityStore = IdentityStore.shared

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Bebidas", systemImage: "wineglass")
                }

            LeaderboardView()
                .tabItem {
                    Label("Clasificación", systemImage: "trophy")
                }
            SummaryView()
                .tabItem {
                    Label("Resumen", systemImage: "chart.bar")
                }

            AccountView()
                .tabItem {
                    Label("Cuenta", systemImage: "person.circle")
                }
        }
        .environmentObject(eventStore)
        .environmentObject(authStore)
        .environmentObject(identityStore)
    }
}
