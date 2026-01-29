//
//  AuctionAction.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

enum AuctionAction {
    case drawPlayer(previousPlayerId: UUID?)
    case placeBid(BidEvent)
    case finalizeSale(playerId: UUID, teamId: UUID, price: Int)
    case markUnsold(playerId: UUID)
}
