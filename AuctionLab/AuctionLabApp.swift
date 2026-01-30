//
//  AuctionLabApp.swift
//  AuctionLab
//
//  Created by Mohammed Janish on 28/01/26.
//

import SwiftUI
import Combine
import SwiftData

@main
struct AuctionLabMacApp: App {
    private var container: ModelContainer = {
        let schema = Schema([
            TournamentEntity.self,
            PlayerEntity.self,
            TeamEntity.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: [config])
    }()
    
    @StateObject private var store = TournamentStore()

    var body: some Scene {
        WindowGroup("Tournaments") {
            RootView()
                .environmentObject(store)
        }
        .modelContainer(container)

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
        .environmentObject(store)
        .modelContainer(container)
    }
}
