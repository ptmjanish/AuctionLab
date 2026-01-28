//
//  AuctionState.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import Foundation

struct AuctionState {
    var currentPlayerIndex: Int = 0
    var currentBid: Int = 0
    var selectedOwnerId: UUID? = nil
    var isAuctionActive: Bool = false
}
