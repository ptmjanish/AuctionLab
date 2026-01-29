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
