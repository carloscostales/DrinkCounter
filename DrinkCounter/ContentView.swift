import SwiftUI
import WidgetKit

struct ContentView: View {

    @ObservedObject private var auth = AuthStore.shared

    var body: some View {
        switch auth.state {
        case .loading:
            LoadingView()

        case .unauthenticated:
            LoginView()

        case .authenticated:
            MainAppView()

        case .error:
            LoginView()
        }
    }
}
