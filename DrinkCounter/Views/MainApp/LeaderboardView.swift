import SwiftUI

struct LeaderboardView: View {
    @StateObject private var store = LeaderboardStore()
    @EnvironmentObject private var identity: IdentityStore
    
    @State private var showingFilters = false

    private struct FilterChip: Hashable {
        enum Kind: Hashable {
            case drinkType
            case date
        }

        let text: String
        let icon: String?
        let kind: Kind
    }

    private var activeFilterChips: [FilterChip] {
        var chips: [FilterChip] = []

        if let type = store.filter.drinkType {
            chips.append(FilterChip(text: type.rawValue.capitalized, icon: type.icon, kind: .drinkType))
        }

        if let start = store.filter.startDate, let end = store.filter.endDate {
            let calendar = Calendar.current
            let now = Date()

            let startOfToday = calendar.startOfDay(for: now)
            let endOfToday = calendar.date(byAdding: .day, value: 1, to: startOfToday)

            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))
            let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek ?? now)

            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
            let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth ?? now)

            if start == startOfToday && end == endOfToday {
                chips.append(FilterChip(text: "Hoy", icon: "📅", kind: .date))
            } else if start == startOfWeek && end == endOfWeek {
                chips.append(FilterChip(text: "Semana", icon: "📅", kind: .date))
            } else if start == startOfMonth && end == endOfMonth {
                chips.append(FilterChip(text: "Mes", icon: "📅", kind: .date))
            } else {
                let formatter = DateFormatter()
                formatter.dateStyle = .short
                chips.append(FilterChip(text: "\(formatter.string(from: start))–\(formatter.string(from: end))", icon: "📅", kind: .date))
            }
        }

        return chips
    }
    
    private func removeFilter(for chip: FilterChip) {
        switch chip.kind {
        case .drinkType:
            store.filter.drinkType = nil
        case .date:
            store.filter.startDate = nil
            store.filter.endDate = nil
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                ZStack {
                    List {
                        if !activeFilterChips.isEmpty {
                            Section {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(activeFilterChips, id: \.self) { chip in
                                            HStack(spacing: 6) {
                                                if let icon = chip.icon {
                                                    Text(icon)
                                                }
                                                Text(chip.text)
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundStyle(.secondary)
                                            }
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(
                                                Capsule()
                                                    .fill(Color.accentColor.opacity(0.15))
                                            )
                                            .transition(.move(edge: .leading).combined(with: .opacity))
                                            .onTapGesture {
                                                withAnimation(.easeInOut(duration: 0.25)) {
                                                    removeFilter(for: chip)
                                                }
                                                Task { await store.load() }
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }

                        Section {
                            ForEach(Array(store.entries.enumerated()), id: \.element.id) { index, entry in
                                row(for: entry, rank: index + 1)
                            }
                        }
                    }

                    if store.isLoading {
                        Color.black.opacity(0.05)
                            .ignoresSafeArea()

                        ProgressView("Actualizando…")
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if let error = store.error {
                        VStack {
                            Text(error)
                                .foregroundStyle(.red)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .navigationTitle("Clasificación")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                LeaderboardFiltersView(
                    filter: $store.filter,
                    onApply: {
                        showingFilters = false
                        Task { await store.load() }
                    }
                )
            }
            .task {
                await store.load()
            }
        }
    }

    @ViewBuilder
    private func row(for entry: LeaderboardEntry, rank: Int) -> some View {
        HStack {
            Text(rankEmoji(rank))
                .frame(width: 30)

            Text(entry.authorDisplay(currentUserId: entry.userId))
                .font(.body)
                .lineLimit(1)

            Spacer()

            Text("\(entry.totalDrinks)")
                .bold()
        }
    }

    private func rankEmoji(_ rank: Int) -> String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "\(rank)"
        }
    }
}

#Preview {
    LeaderboardView()
}
