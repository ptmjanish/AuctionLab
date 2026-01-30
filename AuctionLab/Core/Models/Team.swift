//
//  Team.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct Team: Identifiable, Equatable {
    let id: UUID
    var name: String
    var totalBudget: Int
    var remainingBudget: Int
    var maxPlayers: Int
    var players: [UUID] = []
    var ownerPlayerId: UUID? = nil
    var logoData: Data? = nil

    var playersLeft: Int { max(0, maxPlayers - players.count) }
}
