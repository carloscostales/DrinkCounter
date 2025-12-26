//
//  LeaderboardEntry.swift
//  DrinkCounter
//
//  Created by Carlos Costales on 22/12/25.
//

import Foundation

struct LeaderboardEntry: Identifiable, Equatable {
    let userId: UUID
    let totalDrinks: Int

    var id: UUID { userId }
}

struct SupabaseLeaderboardEntryDTO: Decodable {
    let user_id: UUID
    let total_drinks: Int
}

extension LeaderboardEntry {
    func authorDisplay(currentUserId: UUID) -> String {
        userId == currentUserId ? "Yo" : userId.uuidString
    }
}
