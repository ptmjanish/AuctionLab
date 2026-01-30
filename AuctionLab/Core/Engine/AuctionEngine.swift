//
//  AuctionEngine.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import Foundation

enum AuctionEngineError: Error, LocalizedError {
    case tournamentMisconfigured(String)
    case playerNotSelected
    case teamNotFound
    case playerNotFound
    case playerAlreadySold
    case bidTooLow(min: Int)
    case bidNotIncrement(step: Int)
    case bidMustIncrease(current: Int)
    case teamNoBudget
    case teamNoSlots
    case noLeadingTeam
    case nothingToUndo
    case noBidToUndo
    case roundActiveMustResolve   // NEW: staged player must be resolved before draw/select

    var errorDescription: String? {
        switch self {
        case .tournamentMisconfigured(let msg): return "Tournament misconfigured: \(msg)"
        case .playerNotSelected: return "No current player selected."
        case .teamNotFound: return "Team not found."
        case .playerNotFound: return "Player not found."
        case .playerAlreadySold: return "Player already sold."
        case .bidTooLow(let min): return "Bid too low. Minimum is ₹\(min)."
        case .bidNotIncrement(let step): return "Bid must be in increments of ₹\(step)."
        case .bidMustIncrease(let current): return "Bid must be greater than current bid ₹\(current)."
        case .teamNoBudget: return "Team does not have enough budget."
        case .teamNoSlots: return "Team has no slots left."
        case .noLeadingTeam: return "No leading team to finalize."
        case .nothingToUndo: return "Nothing to undo."
        case .noBidToUndo: return "No bid to undo."
        case .roundActiveMustResolve: return "Resolve current player first (Sell/Unsold) or Skip manually."
        }
    }
}

/// Tournament, Player, Team, AuctionState are expected.
/// If yours differ slightly, adjust names/fields accordingly.
final class AuctionEngine {

    private(set) var tournament: Tournament

    init(tournament: Tournament) {
        self.tournament = tournament
        try? validateRules() // don’t crash the app; errors will surface when used
    }

    // MARK: - Public API

    /// Picks the next player to auction using tournament's remaining pool.
    /// Priority: fresh unsold players not in unsoldPool, then unsoldPool.
    func drawNextPlayer() throws {
        let state = tournament.auctionState

        pushAction(.drawPlayer(
            previousPlayerId: state.currentPlayerId,
            previousBid: state.currentBid,
            previousLeader: state.leadingTeamId
        ))
        try validateRules()

        // Enforce: must resolve current staged player first
        if tournament.auctionState.currentPlayerId != nil {
            throw AuctionEngineError.roundActiveMustResolve
        }

        snapshotStage()

        // ✅ owner players should NEVER be in draw pool
        let ownerIds = Set(tournament.teams.compactMap(\.ownerPlayerId))

        let candidatesFresh = tournament.players
            .filter { $0.soldToTeamId == nil }          // not sold
            .filter { !ownerIds.contains($0.id) }       // not an owner player
            .map(\.id)
            .filter { !tournament.auctionState.unsoldPool.contains($0) } // not in unsold retry pool

        let nextId: UUID?

        if let pick = candidatesFresh.randomElement() {
            nextId = pick
        } else {
            // Also sanitize unsoldPool so it doesn't contain owners
            let retryPool = tournament.auctionState.unsoldPool.subtracting(ownerIds)

            if let pick = retryPool.randomElement() {
                nextId = pick
                tournament.auctionState.unsoldPool.remove(pick) // give it a chance now
            } else {
                nextId = nil
            }
        }

        setStage(playerId: nextId)
    }

    /// Manually select a player from pool (allowed only when no active round).
    /// Starts immediately at minimum bid.
    func selectPlayer(_ playerId: UUID) throws {
        try validateRules()

        if tournament.auctionState.currentPlayerId != nil {
            throw AuctionEngineError.roundActiveMustResolve
        }

        snapshotStage()

        guard let p = playerById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard p.soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }

        tournament.auctionState.unsoldPool.remove(playerId)
        setStage(playerId: playerId)
    }

    /// Skip current player WITHOUT marking sold/unsold.
    /// Must be manually confirmed in UI (you already do that).
    func skipCurrentPlayer() throws {
        try validateRules()

        guard tournament.auctionState.currentPlayerId != nil else { return }

        snapshotStage()
        setStage(playerId: nil) // clears stage
    }

    /// Places a bid for the current player.
    /// - isCustom: if true, `amount` is the absolute bid; else it's an increment.
    func placeBid(teamId: UUID, amount: Int, isCustom: Bool) throws {
        try validateRules()

        guard let playerId = tournament.auctionState.currentPlayerId else {
            throw AuctionEngineError.playerNotSelected
        }
        guard let player = playerById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard player.soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }
        guard let teamIndex = teamIndexById(teamId) else { throw AuctionEngineError.teamNotFound }

        if tournament.teams[teamIndex].playersLeft <= 0 {
            throw AuctionEngineError.teamNoSlots
        }

        let current = tournament.auctionState.currentBid
        let proposed: Int = isCustom ? amount : (current + amount)

        let minStart = minimumStartBid(for: player)

        if proposed < minStart {
            throw AuctionEngineError.bidTooLow(min: minStart)
        }
        if proposed <= current {
            throw AuctionEngineError.bidMustIncrease(current: current)
        }

        let step = tournament.rules.bidIncrement
        if step > 0 {
            let delta = proposed - minStart
            if delta % step != 0 {
                throw AuctionEngineError.bidNotIncrement(step: step)
            }
        }

        if proposed > tournament.teams[teamIndex].remainingBudget {
            throw AuctionEngineError.teamNoBudget
        }

        let event = BidEvent(
            playerId: playerId,
            teamId: teamId,
            previousBid: current,
            newBid: proposed,
            previousLeader: tournament.auctionState.leadingTeamId
        )
        pushAction(.placeBid(event))

        tournament.auctionState.currentBid = proposed
        tournament.auctionState.leadingTeamId = teamId
    }

    /// Undo last bid ONLY (must be the last action).
    func undoLastBid() throws {
        guard let last = tournament.auctionState.actionHistory.last else {
            throw AuctionEngineError.noBidToUndo
        }
        guard case .placeBid = last else {
            throw AuctionEngineError.noBidToUndo
        }
        let action = tournament.auctionState.actionHistory.removeLast()
        revert(action)
    }

    /// Undo the very last action (bid/sale/unsold/stage change).
    func undoLastAction() throws {
        guard let action = tournament.auctionState.actionHistory.popLast() else {
            throw AuctionEngineError.nothingToUndo
        }
        revert(action)
    }

    /// Finalizes the current player sale to leading team at currentBid.
    func finalizeSale() throws {
        try validateRules()

        guard let playerId = tournament.auctionState.currentPlayerId else {
            throw AuctionEngineError.playerNotSelected
        }
        guard let playerIndex = playerIndexById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard tournament.players[playerIndex].soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }

        guard let teamId = tournament.auctionState.leadingTeamId else {
            throw AuctionEngineError.noLeadingTeam
        }
        guard let teamIndex = teamIndexById(teamId) else { throw AuctionEngineError.teamNotFound }

        let price = tournament.auctionState.currentBid
        let player = tournament.players[playerIndex]
        let minStart = minimumStartBid(for: player)
        if price < minStart { throw AuctionEngineError.bidTooLow(min: minStart) }

        if price > tournament.teams[teamIndex].remainingBudget { throw AuctionEngineError.teamNoBudget }
        if tournament.teams[teamIndex].playersLeft <= 0 { throw AuctionEngineError.teamNoSlots }

        pushAction(.finalizeSale(playerId: playerId, teamId: teamId, price: price))

        tournament.players[playerIndex].soldToTeamId = teamId
        tournament.players[playerIndex].soldPrice = price

        tournament.teams[teamIndex].players.append(playerId)
        tournament.teams[teamIndex].remainingBudget -= price

        setStage(playerId: nil)
    }

    /// Marks the current player as unsold for later.
    func markUnsold() throws {
        try validateRules()

        guard let playerId = tournament.auctionState.currentPlayerId else {
            throw AuctionEngineError.playerNotSelected
        }
        guard let player = playerById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard player.soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }

        pushAction(.markUnsold(playerId: playerId))

        tournament.auctionState.unsoldPool.insert(playerId)
        setStage(playerId: nil)
    }

    // MARK: - Stage helpers

    private func snapshotStage() {
        let s = tournament.auctionState
        pushAction(.setStage(
            previousPlayerId: s.currentPlayerId,
            previousBid: s.currentBid,
            previousLeader: s.leadingTeamId,
            previousUnsoldPool: s.unsoldPool
        ))
    }

    private func setStage(playerId: UUID?) {
        tournament.auctionState.currentPlayerId = playerId
        tournament.auctionState.leadingTeamId = nil
        tournament.auctionState.currentBid = 0

        if let id = playerId, let p = playerById(id) {
            tournament.auctionState.currentBid = minimumStartBid(for: p)
        }
    }

    // MARK: - Internal helpers

    private func pushAction(_ action: AuctionAction) {
        tournament.auctionState.actionHistory.append(action)
    }

    private func revert(_ action: AuctionAction) {
        switch action {
        case .setStage(let prevPlayer, let prevBid, let prevLeader, let prevUnsold):
            tournament.auctionState.currentPlayerId = prevPlayer
            tournament.auctionState.currentBid = prevBid
            tournament.auctionState.leadingTeamId = prevLeader
            tournament.auctionState.unsoldPool = prevUnsold

        case .placeBid(let event):
            tournament.auctionState.currentPlayerId = event.playerId
            tournament.auctionState.currentBid = event.previousBid
            tournament.auctionState.leadingTeamId = event.previousLeader

        case .finalizeSale(let playerId, let teamId, let price):
            if let pIdx = playerIndexById(playerId) {
                tournament.players[pIdx].soldToTeamId = nil
                tournament.players[pIdx].soldPrice = nil
            }
            if let tIdx = teamIndexById(teamId) {
                tournament.teams[tIdx].players.removeAll(where: { $0 == playerId })
                tournament.teams[tIdx].remainingBudget += price
            }

            // Restore stage to the player
            tournament.auctionState.currentPlayerId = playerId
            tournament.auctionState.currentBid = price
            tournament.auctionState.leadingTeamId = teamId

        case .markUnsold(let playerId):
            tournament.auctionState.unsoldPool.remove(playerId)

            if let p = playerById(playerId) {
                tournament.auctionState.currentPlayerId = playerId
                tournament.auctionState.currentBid = minimumStartBid(for: p)
                tournament.auctionState.leadingTeamId = nil
            } else {
                setStage(playerId: nil)
            }
        case .drawPlayer(previousPlayerId: let previousPlayerId, previousBid: let previousBid, previousLeader: let previousLeader):
            tournament.auctionState.currentPlayerId = previousPlayerId
            tournament.auctionState.currentBid = previousBid
            tournament.auctionState.leadingTeamId = previousLeader
        }
    }

    private func validateRules() throws {
        let r = tournament.rules
        if r.bidIncrement <= 0 { throw AuctionEngineError.tournamentMisconfigured("bidIncrement must be > 0") }
        if r.openingBid < 0 { throw AuctionEngineError.tournamentMisconfigured("openingBid must be >= 0") }
        if r.maxPlayersPerTeam <= 0 { throw AuctionEngineError.tournamentMisconfigured("maxPlayersPerTeam must be > 0") }
    }

    private func minimumStartBid(for player: Player) -> Int {
        max(player.basePrice, tournament.rules.minBasePrice, tournament.rules.openingBid)
    }

    private func playerById(_ id: UUID) -> Player? {
        tournament.players.first(where: { $0.id == id })
    }

    private func playerIndexById(_ id: UUID) -> Int? {
        tournament.players.firstIndex(where: { $0.id == id })
    }

    private func teamIndexById(_ id: UUID) -> Int? {
        tournament.teams.firstIndex(where: { $0.id == id })
    }
}
