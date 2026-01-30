//
//  AuctionAction.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

enum AuctionAction: Equatable {
    case setStage(previousPlayerId: UUID?, previousBid: Int, previousLeader: UUID?, previousUnsoldPool: Set<UUID>)
    case drawPlayer(previousPlayerId: UUID?, previousBid: Int, previousLeader: UUID?)
    case placeBid(BidEvent)
    case finalizeSale(playerId: UUID, teamId: UUID, price: Int)
    case markUnsold(playerId: UUID)
    
    static func == (lhs: AuctionAction, rhs: AuctionAction) -> Bool {
        switch (lhs, rhs) {
        case let (
            .setStage(lPrevPlayer, lPrevBid, lPrevLeader, lPrevUnsold),
            .setStage(rPrevPlayer, rPrevBid, rPrevLeader, rPrevUnsold)
        ):
            return lPrevPlayer == rPrevPlayer &&
                   lPrevBid == rPrevBid &&
                   lPrevLeader == rPrevLeader &&
                   lPrevUnsold == rPrevUnsold
        case (.placeBid, .placeBid):
            // `BidEvent` may not be Equatable; treat any two placeBid actions as equal.
            return true
        case let (
            .finalizeSale(playerId: lPlayer, teamId: lTeam, price: lPrice),
            .finalizeSale(playerId: rPlayer, teamId: rTeam, price: rPrice)
        ):
            return lPlayer == rPlayer && lTeam == rTeam && lPrice == rPrice
        case let (
            .markUnsold(playerId: lPlayer),
            .markUnsold(playerId: rPlayer)
        ):
            return lPlayer == rPlayer
        default:
            return false
        }
    }
}
