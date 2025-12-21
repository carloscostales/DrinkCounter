//
//  DrinkEvent.swift
//  DrinkCounter
//
//  Created by Carlos Costales on 16/12/25.
//
import Foundation

// MARK: - Modelo de evento
struct DrinkEvent: Codable, Identifiable {
    let id: UUID
    let fecha: Date
    let tipo: DrinkType
    let origen: String   // "app" o "widget"

    // Modo grupo (online)
    let userId: UUID
    let groupId: String
}

/// Represents the type/category of a drink event.
///
/// NOTE: The raw string values must match the values expected by your backend (Supabase `drink_events.tipo`).
public enum DrinkType: String, Codable, CaseIterable, Sendable {
    case beer
    case wine
    case cocktail
    case water
    case coffee
    //case tea
    //case soda
    //case juice
    //case energy
    //case milk
    //case other
}
extension DrinkType {
    var icono: String {
        switch self {
        case .beer: return "🍺"
        case .wine: return "🍷"
        case .cocktail: return "🥃"
        case .water: return "💧"
        case .coffee: return "☕️"
        //case .soda: return "🥤"
        //case .juice: return "🧃"
        //case .tea: return "🫖"
        //case .energy: return "⚡️"
        //case .milk: return "🥛"
        //case .other: return "🍹"
        }
    }
}

extension DrinkEvent {
    func autorDisplay(currentUserId: UUID) -> String {
        userId == currentUserId ? "Yo" : userId.uuidString
    }
}
