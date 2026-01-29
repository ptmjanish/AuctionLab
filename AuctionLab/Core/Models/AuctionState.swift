//
//  AuctionState.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct AuctionState {
    var currentPlayerId: UUID? = nil
    var currentBid: Int = 0
    var leadingTeamId: UUID? = nil
    var unsoldPool: Set<UUID> = []
    var actionHistory: [AuctionAction] = []
}
