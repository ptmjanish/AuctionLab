//
//  Player.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import Foundation
import SwiftData
import UIKit

@Model
class Player: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var basePrice: Int
    var isOwner: Bool
    var remainingBudget: Int
    var imageData: Data?
    var soldPrice: Int?
    var teamName: String?

    // Relationships (one-to-many and optional one-to-one)
    @Relationship(deleteRule: .cascade) var teamPlayers: [Player] = [] // Only if isOwner == true
    @Relationship var soldTo: Player? // Which team owner bought this player

    init(
        id: UUID = UUID(),
        name: String,
        basePrice: Int,
        image: UIImage? = nil,
        isOwner: Bool = false,
        remainingBudget: Int = 10000,
        teamPlayers: [Player] = [],
        soldTo: Player? = nil,
        soldPrice: Int? = nil,
        teamName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.basePrice = basePrice
        self.isOwner = isOwner
        self.remainingBudget = remainingBudget
        self.teamPlayers = teamPlayers
        self.soldTo = soldTo
        self.soldPrice = soldPrice

        if let image {
            self.imageData = image.jpegData(compressionQuality: 0.8)
        }
        self.teamName = teamName
    }

    var image: UIImage? {
        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }
    
    var remainingPlayers: Int? {
        if self.isOwner {
            return max(0, 10 - teamPlayers.count)
        }
        return nil
    }
    
    var maxAffordableBid: Int? {
        guard isOwner, let remainingPlayers, remainingPlayers > 0 else {
            return nil
        }
        
        let minBid = 50
        let otherPlayersCount = remainingPlayers - 1 // Reserve for the remaining players after this bid
        let reservedBudget = otherPlayersCount * minBid
        
        let affordableBid = remainingBudget - reservedBudget
        return max(affordableBid, minBid) // Ensure it's at least the minimum bid
    }



    
}

