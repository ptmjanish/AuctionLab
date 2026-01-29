//
//  Tournament.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct Tournament: Identifiable {
    let id: UUID
    var name: String
    var rules: TournamentRules
    var players: [Player]
    var teams: [Team]
    var auctionState: AuctionState

    init(
        id: UUID = UUID(),
        name: String,
        rules: TournamentRules,
        players: [Player] = [],
        teams: [Team] = [],
        auctionState: AuctionState = AuctionState()
    ) {
        self.id = id
        self.name = name
        self.rules = rules
        self.players = players
        self.teams = teams
        self.auctionState = auctionState
    }
}
