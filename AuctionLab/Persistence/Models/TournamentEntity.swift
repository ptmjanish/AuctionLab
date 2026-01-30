//
//  TournamentEntity.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import Foundation
import SwiftData

@Model
final class TournamentEntity {
    @Attribute(.unique) var id: UUID
    var name: String

    // Rules
    var maxTeams: Int
    var maxPlayers: Int
    var maxPlayersPerTeam: Int
    var minBasePrice: Int
    var maxTeamBudget: Int
    var ownerCanBePlayer: Bool
    var openingBid: Int
    var bidIncrement: Int
    
    // Auction state (persisted)
    var auctionCurrentPlayerId: UUID?
    var auctionLeadingTeamId: UUID?
    var auctionCurrentBid: Int

    // Store sets/history as JSON blobs
    var auctionUnsoldPoolData: Data?
    var auctionActionHistoryData: Data?

    // Relationships
    @Relationship(deleteRule: .cascade) var teams: [TeamEntity] = []
    @Relationship(deleteRule: .cascade) var players: [PlayerEntity] = []

    init(
        id: UUID = UUID(),
        name: String,
        rules: TournamentRules
    ) {
        self.id = id
        self.name = name

        self.maxTeams = rules.maxTeams
        self.maxPlayers = rules.maxPlayers
        self.maxPlayersPerTeam = rules.maxPlayersPerTeam
        self.minBasePrice = rules.minBasePrice
        self.maxTeamBudget = rules.maxTeamBudget
        self.ownerCanBePlayer = rules.ownerCanBePlayer
        self.openingBid = rules.openingBid
        self.bidIncrement = rules.bidIncrement
        
        self.auctionCurrentPlayerId = nil
        self.auctionLeadingTeamId = nil
        self.auctionCurrentBid = 0
        self.auctionUnsoldPoolData = nil
        self.auctionActionHistoryData = nil
    }

    var rules: TournamentRules {
        TournamentRules(
            maxTeams: maxTeams,
            maxPlayers: maxPlayers,
            maxPlayersPerTeam: maxPlayersPerTeam,
            minBasePrice: minBasePrice,
            maxTeamBudget: maxTeamBudget,
            ownerCanBePlayer: ownerCanBePlayer,
            openingBid: openingBid,
            bidIncrement: bidIncrement
        )
    }
}
