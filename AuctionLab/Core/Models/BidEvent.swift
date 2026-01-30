//
//  BidEvent.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct BidEvent {
    let playerId: UUID
    let teamId: UUID
    let previousBid: Int
    let newBid: Int
    let previousLeader: UUID?
}


extension BidEvent {
    func toDTO() -> BidEventDTO {
        .init(
            playerId: playerId,
            teamId: teamId,
            previousBid: previousBid,
            newBid: newBid,
            previousLeader: previousLeader
        )
    }
}

extension BidEventDTO {
    func toDomain() -> BidEvent {
        .init(
            playerId: playerId,
            teamId: teamId,
            previousBid: previousBid,
            newBid: newBid,
            previousLeader: previousLeader
        )
    }
}
