import Supabase

protocol LeaderboardRepository {
    func fetchLeaderboard(filter: LeaderboardFilter) async throws -> [LeaderboardEntry]
}

final class SupabaseLeaderboardRepository: LeaderboardRepository {
    private let client = SupabaseClientStore.shared.client
    
    func fetchLeaderboard(filter: LeaderboardFilter) async throws -> [LeaderboardEntry] {
        let params = LeaderboardRPCParams(filter: filter)

        let dtos: [SupabaseLeaderboardEntryDTO] = try await client
            .rpc("drink_leaderboard", params: params)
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
