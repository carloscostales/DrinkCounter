import Supabase

protocol LeaderboardRepository {
    func fetchLeaderboard() async throws -> [LeaderboardEntry]
}

final class SupabaseLeaderboardRepository: LeaderboardRepository {
    private let client = SupabaseClientStore.shared.client

    func fetchLeaderboard() async throws -> [LeaderboardEntry] {
        let dtos: [SupabaseLeaderboardEntryDTO] = try await client
            .from("drink_leaderboard")
            .select()
            .execute()
            .value

        return dtos.map {
            LeaderboardEntry(
                userId: $0.user_id,
                totalDrinks: $0.total_drinks
            )
        }
    }
}
