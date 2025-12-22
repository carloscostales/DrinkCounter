import Foundation

// MARK: - DTO para leer eventos desde Supabase
// Representa exactamente una fila de la tabla `drink_events`
struct SupabaseDrinkEventDTO: Decodable {
    let id: UUID
    let date: String
    let type: String
    let origin: String
    let user_id: UUID
    let group_id: String
}

// MARK: - Mapping a modelo de dominio
extension SupabaseDrinkEventDTO {
    func toDrinkEvent() -> DrinkEvent? {
        guard let date = ISO8601DateFormatter().date(from: date),
              let drinkType = DrinkType(rawValue: type)
        else {
            return nil
        }

        return DrinkEvent(
            id: id,
            date: date,
            type: drinkType,
            origin: origin,
            userId: user_id,
            groupId: group_id
        )
    }
}
