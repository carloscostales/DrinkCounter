import Foundation

struct LeaderboardRPCParams: Sendable {
    let p_start_date: String?
    let p_end_date: String?
    let p_drink_type: String?
    let p_user_id: UUID?
    let p_group_id: UUID?
}

nonisolated(unsafe) extension LeaderboardRPCParams: Encodable {}

extension LeaderboardRPCParams {
    nonisolated init(filter: LeaderboardFilter) {
        let formatter = ISO8601DateFormatter()

        self.p_start_date = filter.startDate.map { formatter.string(from: $0) }
        self.p_end_date   = filter.endDate.map { formatter.string(from: $0) }
        self.p_drink_type = filter.drinkType?.rawValue
        self.p_user_id    = filter.userId
        self.p_group_id   = filter.groupId
    }
}
