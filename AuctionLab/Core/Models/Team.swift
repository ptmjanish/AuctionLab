//
//  Team.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//
//  Added: colorHex — stable stored jersey color ("#RRGGBB"). Defaulted at
//  team creation (TeamSetupView) from Theme.teamColorHex(forIndex:). Views
//  read it via Color(hexString:), falling back to an index color if nil.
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
    var colorHex: String? = nil

    var playersLeft: Int { max(0, maxPlayers - players.count) }
}
