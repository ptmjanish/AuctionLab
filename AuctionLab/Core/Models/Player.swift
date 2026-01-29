//
//  Player.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

struct Player: Identifiable, Equatable {
    let id: UUID
    var name: String
    var basePrice: Int
    var soldToTeamId: UUID? = nil
    var soldPrice: Int? = nil
}
