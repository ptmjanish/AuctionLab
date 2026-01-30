//
//  PlayerEntity.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import Foundation
import SwiftData

@Model
final class PlayerEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var basePrice: Int
    var roleRaw: String

    var imageData: Data?

    var soldToTeamId: UUID?
    var soldPrice: Int?
    
    var isOwner: Bool = false

    init(
        id: UUID = UUID(),
        name: String,
        basePrice: Int,
        roleRaw: String,
        imageData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.basePrice = basePrice
        self.roleRaw = roleRaw
        self.imageData = imageData
    }
}
