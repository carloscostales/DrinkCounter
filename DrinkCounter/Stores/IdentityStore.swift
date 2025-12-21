import Foundation

// MARK: - Identidad de usuario y grupo
final class IdentityStore {

    static let shared = IdentityStore()

    private let defaults: UserDefaults?

    private let userIdKey = "drinkcounter.userId"
    private let groupIdKey = "drinkcounter.groupId"

    private init() {
        // Usamos App Group para que en el futuro widget y app compartan identidad
        self.defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")
    }

    // MARK: - User

    var userId: UUID {
        if let existingString = defaults?.string(forKey: userIdKey),
           let existing = UUID(uuidString: existingString) {
            return existing
        }

        let newId = UUID()
        defaults?.set(newId.uuidString, forKey: userIdKey)
        return newId
    }

    // MARK: - Group

    var groupId: String {
        if let existing = defaults?.string(forKey: groupIdKey) {
            return existing
        }

        // Por ahora: grupo local por defecto
        let newGroupId = UUID().uuidString
        defaults?.set(newGroupId, forKey: groupIdKey)
        return newGroupId
    }

    // MARK: - Debug / Future

    func resetGroup() {
        let newGroupId = UUID().uuidString
        defaults?.set(newGroupId, forKey: groupIdKey)
    }
    
    // MARK: - Group management (local)

    func createNewGroup() -> String {
        let newGroupId = UUID().uuidString
        defaults?.set(newGroupId, forKey: groupIdKey)
        return newGroupId
    }

    func joinGroup(id: String) {
        defaults?.set(id, forKey: groupIdKey)
    }
    
    func isCurrentUser(_ userId: UUID) -> Bool {
        return self.userId == userId
    }
    
    func isCurrentUser(_ userId: String) -> Bool {
        guard let uuid = UUID(uuidString: userId) else { return false }
        return self.userId == uuid
    }
}

