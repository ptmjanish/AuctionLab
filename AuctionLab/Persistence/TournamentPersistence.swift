//
//  TournamentPersistence.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import Foundation
import SwiftData

@MainActor
final class TournamentPersistence {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }
    
    func toStruct(_ entity: TournamentEntity) -> Tournament { entityToStruct(entity) }

    func loadTournament(id: UUID) throws -> Tournament {
        let tid = id
        let descriptor = FetchDescriptor<TournamentEntity>(predicate: #Predicate { $0.id == tid })
        guard let entity = try context.fetch(descriptor).first else {
            throw NSError(domain: "TournamentPersistence", code: 404)
        }
        return entityToStruct(entity)
    }

    func saveTournament(_ tournament: Tournament) throws {
        let tid = tournament.id
        let descriptor = FetchDescriptor<TournamentEntity>(predicate: #Predicate { $0.id == tid })
        guard let entity = try context.fetch(descriptor).first else {
            throw NSError(domain: "TournamentPersistence", code: 404)
        }

        // Basic fields
        entity.name = tournament.name
        // rules already stored in entity fields, update if your UI allows editing rules later

        // Players
        for p in tournament.players {
            if let e = entity.players.first(where: { $0.id == p.id }) {
                e.name = p.name
                e.basePrice = p.basePrice
                e.roleRaw = p.role.rawValue
                e.soldToTeamId = p.soldToTeamId
                e.soldPrice = p.soldPrice
                e.imageData = p.imageData
            }
        }

        // Teams
        for t in tournament.teams {
            if let e = entity.teams.first(where: { $0.id == t.id }) {
                e.name = t.name
                e.totalBudget = t.totalBudget
                e.remainingBudget = t.remainingBudget
                e.maxPlayers = t.maxPlayers
                e.playerIds = t.players
                // e.logoData stays as is unless you update it elsewhere
            }
        }

        // AuctionState
        entity.auctionCurrentPlayerId = tournament.auctionState.currentPlayerId
        entity.auctionLeadingTeamId = tournament.auctionState.leadingTeamId
        entity.auctionCurrentBid = tournament.auctionState.currentBid

        let dto = AuctionStateDTO(
            currentPlayerId: tournament.auctionState.currentPlayerId,
            currentBid: tournament.auctionState.currentBid,
            leadingTeamId: tournament.auctionState.leadingTeamId,
            unsoldPool: Array(tournament.auctionState.unsoldPool),
            actionHistory: tournament.auctionState.actionHistory.map { $0.toDTO() }
        )

        let enc = JSONEncoder()
        entity.auctionUnsoldPoolData = try enc.encode(dto.unsoldPool)
        entity.auctionActionHistoryData = try enc.encode(dto.actionHistory)

        try context.save()
    }

    private func entityToStruct(_ entity: TournamentEntity) -> Tournament {
        let players: [Player] = entity.players.map { pe in
            Player(
                id: pe.id,
                name: pe.name,
                basePrice: pe.basePrice,
                role: PlayerRole(rawValue: pe.roleRaw) ?? .batter,
                imageData: pe.imageData,
                soldToTeamId: pe.soldToTeamId,
                soldPrice: pe.soldPrice
            )
        }

        let teams: [Team] = entity.teams.map { te in
            Team(
                id: te.id,
                name: te.name,
                totalBudget: te.totalBudget,
                remainingBudget: te.remainingBudget,
                maxPlayers: te.maxPlayers,
                players: te.playerIds,
                logoData: te.logoData
            )
        }

        // AuctionState decode
        let dec = JSONDecoder()
        let unsold: Set<UUID> = (try? dec.decode([UUID].self, from: entity.auctionUnsoldPoolData ?? Data())) .map(Set.init) ?? []
        let historyDTO: [AuctionActionDTO] = (try? dec.decode([AuctionActionDTO].self, from: entity.auctionActionHistoryData ?? Data())) ?? []

        let history: [AuctionAction] = historyDTO.map { $0.toDomain() }

        let auction = AuctionState(
            currentPlayerId: entity.auctionCurrentPlayerId,
            currentBid: entity.auctionCurrentBid,
            leadingTeamId: entity.auctionLeadingTeamId,
            unsoldPool: unsold,
            actionHistory: history
        )

        return Tournament(
            id: entity.id,
            name: entity.name,
            rules: entity.rules,
            players: players,
            teams: teams,
            auctionState: auction
        )
    }
}
