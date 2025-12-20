import Foundation
import Combine
import Supabase

@MainActor
final class AuthStore: ObservableObject {

    static let shared = AuthStore()

    @Published private(set) var userId: UUID?

    private let client = SupabaseClientStore.shared.client

    private init() {}

    func signInAnonymouslyIfNeeded() async {
        do {
            // Attempt to get the current session if available
            let currentSession = try await client.auth.session
            userId = currentSession.user.id
            try await client
                .from("drink_events")
                .insert([
                    "id": UUID().uuidString,
                    "fecha": Date().ISO8601Format(),
                    "tipo": "test",
                    "origen": "auth_test",
                    "user_id": userId?.uuidString,
                    "group_id": "test"
                ])
                .execute()
            return
        } catch {
            // If fetching the current session failed, try anonymous sign-in
            do {
                let anonSession = try await client.auth.signInAnonymously()
                userId = anonSession.user.id
                try await client
                    .from("drink_events")
                    .insert([
                        "id": UUID().uuidString,
                        "fecha": Date().ISO8601Format(),
                        "tipo": "test",
                        "origen": "auth_test",
                        "user_id": userId?.uuidString,
                        "group_id": "test"
                    ])
                    .execute()
            } catch {
                print("❌ Supabase auth error:", error)
            }
            return
        }
    }
}
