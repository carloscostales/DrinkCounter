
import Foundation

struct LeaderboardFilter: Sendable {
    var startDate: Date?
    var endDate: Date?
    var drinkType: DrinkType?
    var userId: UUID?
    var groupId: UUID?

    static let empty = LeaderboardFilter(
        startDate: nil,
        endDate: nil,
        drinkType: nil,
        userId: nil,
        groupId: nil
    )
}
