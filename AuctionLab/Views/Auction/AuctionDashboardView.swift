//
//  AuctionDashboardView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct AuctionDashboardView: View {
    @EnvironmentObject private var store: TournamentStore
    let tournamentId: UUID

    var body: some View {
        if let tournament = store.tournaments.first(where: { $0.id == tournamentId }) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Auction: \(tournament.name)")
                    .font(.system(size: 28, weight: .black, design: .rounded))

                Text("Teams: \(tournament.teams.count)  •  Players: \(tournament.players.count)")
                    .foregroundStyle(.secondary)

                Divider()

                Text("Next: build the full gaming-level auction dashboard UI here.")
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(20)
        } else {
            Text("Tournament not found")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}