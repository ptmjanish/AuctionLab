//
//  AuctionLabApp.swift
//  AuctionLab
//
//  Created by Mohammed Janish on 28/01/26.
//

import SwiftUI
import Combine

@main
struct AuctionLabMacApp: App {
    @StateObject private var store = TournamentStore()

    var body: some Scene {
        WindowGroup("Tournaments") {
            RootView()
                .environmentObject(store)
        }

        WindowGroup(for: WindowRoute.self) { $route in
            switch route {
            case .teams(let id):
                TeamSetupView(tournamentId: id).environmentObject(store)
            case .players(let id):
                PlayerSetupView(tournamentId: id).environmentObject(store)
            case .auction(let id):
                AuctionDashboardView(tournamentId: id).environmentObject(store)
            case .none:
                Text("No window")
            }
        }
    }
}
