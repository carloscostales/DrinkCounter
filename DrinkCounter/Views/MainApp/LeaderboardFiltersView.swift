import SwiftUI

struct LeaderboardFiltersView: View {
    @EnvironmentObject private var identity: IdentityStore

    @Binding var filter: LeaderboardFilter
    let onApply: () -> Void

    private enum ActivePreset {
        case today
        case week
        case month
        case none
    }

    private var activePreset: ActivePreset {
        let calendar = Calendar.current
        let now = Date()

        let startOfToday = calendar.startOfDay(for: now)
        let endOfToday = calendar.date(byAdding: .day, value: 1, to: startOfToday)

        if filter.startDate == startOfToday && filter.endDate == endOfToday {
            return .today
        }

        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek ?? now)

        if filter.startDate == startOfWeek && filter.endDate == endOfWeek {
            return .week
        }

        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
        let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth ?? now)

        if filter.startDate == startOfMonth && filter.endDate == endOfMonth {
            return .month
        }

        return .none
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Presets") {
                    Button {
                        let today = Calendar.current.startOfDay(for: Date())
                        filter.startDate = today
                        filter.endDate = Calendar.current.date(byAdding: .day, value: 1, to: today)
                    } label: {
                        Label("Hoy", systemImage: activePreset == .today ? "checkmark.circle.fill" : "circle")
                    }

                    Button {
                        let calendar = Calendar.current
                        let now = Date()
                        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))
                        filter.startDate = startOfWeek
                        filter.endDate = calendar.date(byAdding: .day, value: 7, to: startOfWeek ?? now)
                    } label: {
                        Label("Esta semana", systemImage: activePreset == .week ? "checkmark.circle.fill" : "circle")
                    }

                    Button {
                        let calendar = Calendar.current
                        let now = Date()
                        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
                        filter.startDate = startOfMonth
                        filter.endDate = calendar.date(byAdding: .month, value: 1, to: startOfMonth ?? now)
                    } label: {
                        Label("Este mes", systemImage: activePreset == .month ? "checkmark.circle.fill" : "circle")
                    }
                }

                Section("Tipo de bebida") {
                    Picker("Tipo", selection: $filter.drinkType) {
                        Text("Todas").tag(DrinkType?.none)

                        ForEach(DrinkType.allCases, id: \.self) { type in
                            Text(type.rawValue.capitalized)
                                .tag(DrinkType?.some(type))
                        }
                    }
                }

                Section("Fechas") {
                    DatePicker(
                        "Desde",
                        selection: Binding(
                            get: { filter.startDate ?? Date() },
                            set: { filter.startDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Hasta",
                        selection: Binding(
                            get: { filter.endDate ?? Date() },
                            set: { filter.endDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }
            }
            .navigationTitle("Filtros")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Aplicar", action: onApply)
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Limpiar") {
                        let calendar = Calendar.current
                        let now = Date()
                        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))
                        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek ?? now)

                        filter = .empty
                        filter.startDate = startOfWeek
                        filter.endDate = endOfWeek
                    }
                }
            }
        }
    }
}
