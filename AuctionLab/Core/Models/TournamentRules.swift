//
//  TournamentRules.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct TournamentRules {
    var maxTeams: Int
    var maxPlayers: Int
    var maxPlayersPerTeam: Int
    var minBasePrice: Int
    var maxTeamBudget: Int
    var ownerCanBePlayer: Bool

    // NEW:
    var openingBid: Int
    var bidIncrement: Int
}
