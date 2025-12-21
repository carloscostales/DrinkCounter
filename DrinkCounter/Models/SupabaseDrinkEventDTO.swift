import Foundation

// MARK: - DTO para leer eventos desde Supabase
// Representa exactamente una fila de la tabla `drink_events`
struct SupabaseDrinkEventDTO: Decodable {
    let id: UUID
    let fecha: String
    let tipo: String
    let origen: String
    let user_id: UUID
    let group_id: String
}

// MARK: - Mapping a modelo de dominio
extension SupabaseDrinkEventDTO {
    func toDrinkEvent() -> DrinkEvent? {
        guard let date = ISO8601DateFormatter().date(from: fecha),
              let drinkType = DrinkType(rawValue: tipo)
        else {
            return nil
        }

        return DrinkEvent(
            id: id,
            fecha: date,
            tipo: drinkType,
            origen: origen,
            userId: user_id,
            groupId: group_id
        )
    }
}
