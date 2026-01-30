//
//  TournamentStore.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//


import Foundation
import SwiftUI
import Combine

@MainActor
final class TournamentStore: ObservableObject {
    @Published private(set) var tournaments: [Tournament] = []
    @Published var selectedTournamentId: UUID? = nil
    @Published var routeToOpen: WindowRoute? = nil

    func add(_ tournament: Tournament) {
        tournaments.insert(tournament, at: 0)
        selectedTournamentId = tournament.id
    }

    func delete(_ tournament: Tournament) {
        tournaments.removeAll { $0.id == tournament.id }
        if selectedTournamentId == tournament.id {
            selectedTournamentId = tournaments.first?.id
        }
    }
    
    func openWindow(_ route: WindowRoute) {
        routeToOpen = route
    }

    var selectedTournament: Tournament? {
        guard let id = selectedTournamentId else { return nil }
        return tournaments.first(where: { $0.id == id })
    }
    
    func update(_ tournament: Tournament) {
        guard let idx = tournaments.firstIndex(where: { $0.id == tournament.id }) else { return }
        tournaments[idx] = tournament
    }
}
