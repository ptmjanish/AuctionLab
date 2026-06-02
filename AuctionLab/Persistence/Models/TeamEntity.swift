//
//  TeamEntity.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//
//  Added: colorHex — persisted stable jersey color. Optional so existing
//  stored teams (created before this field) load fine as nil.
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

    var logoData: Data?
    var colorHex: String?

    var ownerPlayerId: UUID?
    var playerIds: [UUID] = []

    init(
        id: UUID = UUID(),
        name: String,
        totalBudget: Int,
        remainingBudget: Int,
        maxPlayers: Int,
        logoData: Data? = nil,
        colorHex: String? = nil
    ) {
        self.id = id
        self.name = name
        self.totalBudget = totalBudget
        self.remainingBudget = remainingBudget
        self.maxPlayers = maxPlayers
        self.logoData = logoData
        self.colorHex = colorHex
    }
}
