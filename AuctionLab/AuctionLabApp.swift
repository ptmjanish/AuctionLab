//
//  AuctionLabApp.swift
//  AuctionLab
//
//  Created by Mohammed Janish on 28/01/26.
//

import SwiftUI

@main
struct AuctionLabMacApp: App {
    @StateObject private var store = TournamentStore()

    var body: some Scene {
        WindowGroup("Tournaments") {
            RootView()
                .environmentObject(store)
        }

        WindowGroup("Auction", id: "auction", for: UUID.self) { tournamentId in
            if let id = tournamentId.wrappedValue {
                AuctionDashboardView(tournamentId: id)
                    .environmentObject(store)
            } else {
                Text("No tournament selected")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .defaultSize(width: 1200, height: 760)
    }
}

