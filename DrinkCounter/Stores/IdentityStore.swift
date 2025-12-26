import Foundation
import Combine
import Supabase

@MainActor
final class IdentityStore: ObservableObject {
    static let shared = IdentityStore()

    private let defaults: UserDefaults?
    private let userIdKey = "drinkcounter.userId"
    private let groupIdKey = "drinkcounter.groupId"

    private init() {
        self.defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")
    }

    // MARK: - User (derivado de Auth)

    var userId: UUID? {
        guard
            let string = defaults?.string(forKey: userIdKey),
            let uuid = UUID(uuidString: string)
        else {
            return nil
        }
        return uuid
    }

    func setUserId(_ id: UUID) {
        defaults?.set(id.uuidString, forKey: userIdKey)
    }

    func clearUser() {
        defaults?.removeObject(forKey: userIdKey)
    }

    // MARK: - Group (esto está bien)

    var groupId: UUID {
        if
            let stored = defaults?.string(forKey: groupIdKey),
            let uuid = UUID(uuidString: stored)
        {
            return uuid
        }

        let newGroupId = UUID()
        defaults?.set(newGroupId.uuidString, forKey: groupIdKey)
        return newGroupId
    }

    func joinGroup(id: String) {
        defaults?.set(id, forKey: groupIdKey)
    }

    func createNewGroup() -> String {
        let newGroupId = UUID().uuidString
        defaults?.set(newGroupId, forKey: groupIdKey)
        return newGroupId
    }

    // MARK: - Helpers

    func isCurrentUser(_ userId: UUID) -> Bool {
        return self.userId == userId
    }

    func isCurrentUser(_ userId: String) -> Bool {
        guard let uuid = UUID(uuidString: userId) else { return false }
        return self.userId == uuid
    }
}

