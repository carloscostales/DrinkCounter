import Foundation
import Combine

@MainActor
final class LeaderboardStore: ObservableObject {
    @Published private(set) var entries: [LeaderboardEntry] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?

    private let repository: LeaderboardRepository

    init(repository: LeaderboardRepository) {
        self.repository = repository
    }

    init() {
        self.repository = SupabaseLeaderboardRepository()
    }

    func load() async {
        isLoading = true
        error = nil

        do {
            entries = try await repository.fetchLeaderboard()
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
