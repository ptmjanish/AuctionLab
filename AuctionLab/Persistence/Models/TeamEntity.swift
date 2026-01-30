//
//  TeamEntity.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import Foundation
import SwiftData

@Model
final class TeamEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var totalBudget: Int
    var remainingBudget: Int
    var maxPlayers: Int

    // Optional logo
    var logoData: Data?

    // Store player ids (simple)
    var ownerPlayerId: UUID?
    var playerIds: [UUID] = []

    init(
        id: UUID = UUID(),
        name: String,
        totalBudget: Int,
        remainingBudget: Int,
        maxPlayers: Int,
        logoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.totalBudget = totalBudget
        self.remainingBudget = remainingBudget
        self.maxPlayers = maxPlayers
        self.logoData = logoData
    }
}
