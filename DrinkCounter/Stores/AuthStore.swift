import Foundation
import Combine
import Supabase

@MainActor
final class AuthStore: ObservableObject {
    static let shared = AuthStore()

    @Published private(set) var userId: UUID?
    @Published private(set) var state: AuthState = .loading

    var email: String? {
        switch state {
        case .authenticated:
            return client.auth.currentUser?.email
        default:
            return nil
        }
    }

    var isAnonymous: Bool {
        client.auth.currentUser?.isAnonymous ?? false
    }

    private let client = SupabaseClientStore.shared.client

    private init() {
        Task {
            await loadInitialSession()
        }
    }

    
    func signInAnonymouslyIfNeeded() async {
        do {
            // Attempt to get the current session if available
            let currentSession = try await client.auth.session
            userId = currentSession.user.id
            return
        } catch {
            // If fetching the current session failed, try anonymous sign-in
            do {
                let anonSession = try await client.auth.signInAnonymously()
                userId = anonSession.user.id
            } catch {
                print("❌ Supabase auth error:", error)
            }
            return
        }
    }
    
    // MARK: - Session bootstrap

    func loadInitialSession() async {
        do {
            let session = try await client.auth.session
            state = .authenticated(userId: session.user.id.uuidString)
        } catch {
            state = .unauthenticated
        }
    }

    // MARK: - Login

    func signIn(email: String, password: String) async {
        state = .loading
        do {
            let session = try await client.auth.signIn(
                email: email,
                password: password
            )
            state = .authenticated(userId: session.user.id.uuidString)
            IdentityStore.shared.setUserId(session.user.id)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    // MARK: - Register
    
    func signUp(email: String, password: String) async {
        state = .loading
        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password
            )

            // Caso 1: hay sesión (email confirmation OFF)
            if let session = response.session {
                state = .authenticated(userId: session.user.id.uuidString)
                return
            }

            // Caso 2: no hay sesión (email confirmation ON)
            // El usuario existe pero no está logueado
            state = .unauthenticated

        } catch {
            state = .error(error.localizedDescription)
        }
    }

    // MARK: - Logout

    func signOut() async {
        do {
            try await client.auth.signOut()
            IdentityStore.shared.clearUser()
            state = .unauthenticated
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func logout() async throws {
        try await client.auth.signOut()
        
        IdentityStore.shared.clearUser()
        EventStore.shared.reset()
        
        state = .unauthenticated
    }
}
