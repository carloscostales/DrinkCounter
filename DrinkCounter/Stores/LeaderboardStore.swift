import Foundation
import Combine

@MainActor
final class LeaderboardStore: ObservableObject {
    @Published var entries: [LeaderboardEntry] = []
    @Published var filter: LeaderboardFilter = .empty

    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    
    private let identity = IdentityStore.shared
    private let repository: LeaderboardRepository

    init(
            repository: LeaderboardRepository
        ) {
            self.repository = repository
        }

    init() {
        self.repository = SupabaseLeaderboardRepository()
    }

    func load() async {
        isLoading = true
        error = nil
        filter.groupId = identity.groupId
        do {
            entries = try await repository.fetchLeaderboard(filter: filter)
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
