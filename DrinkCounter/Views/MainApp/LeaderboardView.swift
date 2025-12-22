//
//  LeaderboardView.swift
//  DrinkCounter
//
//  Created by Carlos Costales on 22/12/25.
//

import SwiftUI

struct LeaderboardView: View {
    @StateObject private var store = LeaderboardStore()
    @EnvironmentObject private var identity: IdentityStore

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading {
                    ProgressView("Cargando ranking…")
                } else if let error = store.error {
                    Text(error)
                        .foregroundStyle(.red)
                } else {
                    List {
                        ForEach(Array(store.entries.enumerated()), id: \.element.id) { index, entry in
                            row(for: entry, rank: index + 1)
                        }
                    }
                }
            }
            .navigationTitle("Clasificación")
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

            Text(entry.userId == identity.userId ? "Yo" : entry.userId.uuidString)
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
