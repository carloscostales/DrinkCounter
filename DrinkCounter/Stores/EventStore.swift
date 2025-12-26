import Foundation
import Combine
import WidgetKit
import Supabase

final class EventStore: ObservableObject {
    static let shared = EventStore()
    
    @Published private(set) var events: [DrinkEvent] = []
    @Published private(set) var eventsMine: [DrinkEvent] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    
    private let identity = IdentityStore.shared
    private let supabase = SupabaseClientStore.shared.client
    private let defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")

    init() {
        load()
        Task {
            await fetchRemoteEvents()
        }
    }

    // MARK: - Public API

    func add(tipo: DrinkType, origen: String) {
        guard let userId = identity.userId else {
            print("❌ Missing identity: userId is nil; cannot add event")
            return
        }
        
        let groupId = identity.groupId
        let event = DrinkEvent(
            id: UUID(),
            date: Date(),
            type: tipo,
            origin: origen,
            userId: userId,
            groupId: groupId
        )

        events.append(event)
        recomputeDerivedState()
        persistir()

        // Insert remoto (modo grupo online - Supabase)
        Task {
            do {
                try await supabase
                    .from("drink_events")
                    .insert([
                        "id": event.id.uuidString,
                        "date": event.date.ISO8601Format(),
                        "type": event.type.rawValue,
                        "origin": event.origin,
                        "user_id": event.userId.uuidString,
                        "group_id": event.groupId.uuidString
                    ])
                    .execute()
            } catch {
                print("❌ Supabase insert error:", error)
            }
        }
    }

    // MARK: - Remote fetch (Supabase)

    @MainActor
    func fetchRemoteEvents() async {
        do {
            let response: [SupabaseDrinkEventDTO] = try await supabase
                .from("drink_events")
                .select()
                .eq("group_id", value: identity.groupId)
                .execute()
                .value

            let remoteEvents = response.compactMap { $0.toDrinkEvent() }

            merge(remoteEvents: remoteEvents)
        } catch {
            print("❌ Supabase fetch error:", error)
        }
    }

    private func merge(remoteEvents: [DrinkEvent]) {
        var merged = Dictionary(uniqueKeysWithValues: events.map { ($0.id, $0) })

        for event in remoteEvents {
            merged[event.id] = event
        }

        let result = Array(merged.values)
            .filter { $0.groupId == identity.groupId }
            .sorted { $0.date > $1.date }

        events = result
        recomputeDerivedState()
        persistir()
    }

    func load() {
        guard
            let data = defaults?.data(forKey: "drink_events"),
            let decoded = try? JSONDecoder().decode([DrinkEvent].self, from: data)
        else {
            events = []
            return
        }
        events = decoded.filter { $0.groupId == identity.groupId }
        recomputeDerivedState()
    }

    var total: Int {
        events.count
    }
    
    var totalMine: Int {
        events.count(where: { $0.userId == identity.userId })
    }

    var byType: [DrinkType: Int] {
        Dictionary(grouping: events, by: { $0.type })
            .mapValues { $0.count }
    }
    
    var byTypeMine: [DrinkType: Int] {
        Dictionary(grouping: eventsMine, by: { $0.type })
            .mapValues { $0.count }
    }

    var ordered: [DrinkEvent] {
        events.sorted { $0.date > $1.date }
    }

    // MARK: - Persistence

    private func persistir() {
        let data = try? JSONEncoder().encode(events)
        defaults?.set(data, forKey: "drink_events")
        defaults?.set(Date(), forKey: "last_drink")
    }
    
    // MARK: - Última bebida

    var lastDrink: Date? {
        events.max(by: { $0.date < $1.date })?.date
    }

    func lastDrinkText(_ date: Date) -> String {
        let minutos = Int(Date().timeIntervalSince(date) / 60)

        if minutos < 1 {
            return "justo ahora"
        } else if minutos < 60 {
            return "hace \(minutos) min"
        } else {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
    }
    // MARK: - Reset (logout)

    func reset() {
        events = []
        eventsMine = []
        isLoading = false
        error = nil
    }
    
    private func recomputeDerivedState() {
        guard let userId = identity.userId else {
            eventsMine = []
            return
        }

        eventsMine = events.filter { $0.userId == userId }
    }
}

