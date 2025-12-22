import Foundation
import Combine
import WidgetKit
import Supabase

final class EventStore: ObservableObject {
    static let shared = EventStore()
    
    @Published private(set) var events: [DrinkEvent] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    private let identity = IdentityStore.shared
    private let supabase = SupabaseClientStore.shared.client

    private let defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")

    init() {
        cargar()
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
            fecha: Date(),
            tipo: tipo,
            origen: origen,
            userId: userId,
            groupId: groupId
        )

        events.append(event)
        persistir()

        // Insert remoto (modo grupo online - Supabase)
        Task {
            do {
                try await supabase
                    .from("drink_events")
                    .insert([
                        "id": event.id.uuidString,
                        "fecha": event.fecha.ISO8601Format(),
                        "tipo": event.tipo.rawValue,
                        "origen": event.origen,
                        "user_id": event.userId.uuidString,
                        "group_id": event.groupId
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
            .sorted { $0.fecha > $1.fecha }

        events = result
        persistir()
    }

    func cargar() {
        guard
            let data = defaults?.data(forKey: "eventos_cerveza"),
            let decoded = try? JSONDecoder().decode([DrinkEvent].self, from: data)
        else {
            events = []
            return
        }
        events = decoded.filter { $0.groupId == identity.groupId }
    }

    var total: Int {
        events.count
    }

    var porTipo: [DrinkType: Int] {
        Dictionary(grouping: events, by: { $0.tipo })
            .mapValues { $0.count }
    }

    var ordenados: [DrinkEvent] {
        events.sorted { $0.fecha > $1.fecha }
    }

    // MARK: - Persistence

    private func persistir() {
        let data = try? JSONEncoder().encode(events)
        defaults?.set(data, forKey: "eventos_cerveza")
        defaults?.set(Date(), forKey: "ultima_cerveza")
    }
    
    // MARK: - Última bebida

    var ultimaCerveza: Date? {
        events.max(by: { $0.fecha < $1.fecha })?.fecha
    }

    func textoUltimaCerveza(_ date: Date) -> String {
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
        isLoading = false
        error = nil
    }
}

