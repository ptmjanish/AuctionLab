//
//  Player.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation
import AppKit

enum PlayerRole: String, CaseIterable, Codable, Identifiable {
    case batter = "Batter"
    case bowler = "Bowler"
    case wicketKeeper = "Wicket Keeper"
    case allRounder = "All-rounder"

    var id: String { rawValue }

    var short: String {
        switch self {
        case .batter: return "BAT"
        case .bowler: return "BOWL"
        case .wicketKeeper: return "WK"
        case .allRounder: return "AR"
        }
    }
}
struct Player: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var basePrice: Int

    // NEW (manual entry)
    var role: PlayerRole

    // Persistable image
    var imageData: Data? = nil

    var soldToTeamId: UUID? = nil
    var soldPrice: Int? = nil
    var isOwner: Bool = false
}



extension Player {
    var nsImage: NSImage? {
        guard let imageData else { return nil }
        return NSImage(data: imageData)
    }
}
