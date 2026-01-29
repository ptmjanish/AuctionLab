//
//  AuctionWindowHost.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct AuctionWindowHost: View {
    @EnvironmentObject private var store: TournamentStore
    @Environment(\.dismissWindow) private var dismissWindow

    // Receives tournamentId from openWindow(value:)
    @State private var tournamentId: UUID?

    var body: some View {
        Group {
            if let id = tournamentId {
                AuctionDashboardView(tournamentId: id)
            } else {
                VStack(spacing: 12) {
                    Text("No tournament selected")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Button("Close Window") {
                        dismissWindow()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onOpenURL { url in
            // Optional: support deep links later
            _ = url
        }
    }
}