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

        // Players (UPSERT + DELETE)
        let incomingPlayerIds = Set(tournament.players.map(\.id))
        var existingPlayersById: [UUID: PlayerEntity] = Dictionary(
            uniqueKeysWithValues: entity.players.map { ($0.id, $0) }
        )

        // delete removed
        for old in entity.players where !incomingPlayerIds.contains(old.id) {
            context.delete(old)
        }
        entity.players.removeAll { !incomingPlayerIds.contains($0.id) }

        // upsert current
        for p in tournament.players {
            let pe: PlayerEntity
            if let existing = existingPlayersById[p.id] {
                pe = existing
            } else {
                pe = PlayerEntity(
                    id: p.id,
                    name: p.name,
                    basePrice: p.basePrice,
                    roleRaw: p.role.rawValue,
                    imageData: p.imageData
                )
                entity.players.append(pe)
                existingPlayersById[p.id] = pe
            }

            pe.name = p.name
            pe.basePrice = p.basePrice
            pe.roleRaw = p.role.rawValue
            pe.imageData = p.imageData
            pe.soldToTeamId = p.soldToTeamId
            pe.soldPrice = p.soldPrice
            pe.isOwner = p.isOwner
        }

        // Teams (UPSERT + DELETE)
        let incomingTeamIds = Set(tournament.teams.map(\.id))
        var existingTeamsById: [UUID: TeamEntity] = Dictionary(
            uniqueKeysWithValues: entity.teams.map { ($0.id, $0) }
        )

        // delete removed
        for old in entity.teams where !incomingTeamIds.contains(old.id) {
            context.delete(old)
        }
        entity.teams.removeAll { !incomingTeamIds.contains($0.id) }

        // upsert current
        for t in tournament.teams {
            let te: TeamEntity
            if let existing = existingTeamsById[t.id] {
                te = existing
            } else {
                te = TeamEntity(
                    id: t.id,
                    name: t.name,
                    totalBudget: t.totalBudget,
                    remainingBudget: t.remainingBudget,
                    maxPlayers: t.maxPlayers,
                    logoData: t.logoData
                )
                entity.teams.append(te)
                existingTeamsById[t.id] = te
            }

            te.name = t.name
            te.totalBudget = t.totalBudget
            te.remainingBudget = t.remainingBudget
            te.maxPlayers = t.maxPlayers
            te.logoData = t.logoData
            te.playerIds = t.players
            te.ownerPlayerId = t.ownerPlayerId   // <-- YOU WERE NOT SAVING THIS
            te.colorHex = t.colorHex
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
                soldPrice: pe.soldPrice,
                isOwner: pe.isOwner
            )
        }

        let teams: [Team] = entity.teams.map { te in
            var team = Team(
                id: te.id,
                name: te.name,
                totalBudget: te.totalBudget,
                remainingBudget: te.remainingBudget,
                maxPlayers: te.maxPlayers,
                players: te.playerIds,
                logoData: te.logoData
            )
            team.ownerPlayerId = te.ownerPlayerId   // ✅ important
            team.colorHex = te.colorHex
            return team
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


@MainActor
extension TournamentPersistence {

    func setAllPlayersBasePrice(_ newPrice: Int) throws {
        let players = try context.fetch(FetchDescriptor<PlayerEntity>())
        for p in players {
            p.basePrice = newPrice
        }
        try context.save()
    }
}
