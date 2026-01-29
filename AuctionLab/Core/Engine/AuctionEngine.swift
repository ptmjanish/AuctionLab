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
        }
    }
}


/// Tournament, Player, Team, AuctionState are expected.
/// If yours differ slightly, adjust names/fields accordingly.
final class AuctionEngine {

    private(set) var tournament: Tournament

    init(tournament: Tournament) {
        self.tournament = tournament
        validateRules()
    }

    // MARK: - Public API

    /// Picks the next player to auction using tournament's remaining pool.
    /// Priority: fresh unsold players not in unsoldPool, then unsoldPool.
    func drawNextPlayer() throws {
        let state = tournament.auctionState

        // Snapshot for undo
        pushAction(.drawPlayer(previousPlayerId: state.currentPlayerId))
        pushAction(.drawPlayer(
            previousPlayerId: state.currentPlayerId
        ))

        let nextId: UUID?

        let fresh = tournament.players
            .filter { $0.soldToTeamId == nil }
            .map(\.id)
            .filter { !tournament.auctionState.unsoldPool.contains($0) }

        if let pick = fresh.randomElement() {
            nextId = pick
        } else if let pick = tournament.auctionState.unsoldPool.randomElement() {
            nextId = pick
            tournament.auctionState.unsoldPool.remove(pick) // give it a chance now
        } else {
            nextId = nil
        }

        tournament.auctionState.currentPlayerId = nextId
        tournament.auctionState.leadingTeamId = nil
        tournament.auctionState.currentBid = 0

        if let id = nextId, let player = playerById(id) {
            tournament.auctionState.currentBid = minimumStartBid(for: player)
        }
    }

    /// Places a bid for the current player.
    /// - isCustom: if true, `amount` is the absolute bid; else it's an increment.
    func placeBid(teamId: UUID, amount: Int, isCustom: Bool) throws {
        guard let playerId = tournament.auctionState.currentPlayerId else {
            throw AuctionEngineError.playerNotSelected
        }
        guard let player = playerById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard player.soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }
        guard let teamIndex = teamIndexById(teamId) else { throw AuctionEngineError.teamNotFound }

        // must have slots
        if tournament.teams[teamIndex].playersLeft <= 0 {
            throw AuctionEngineError.teamNoSlots
        }

        let current = tournament.auctionState.currentBid
        let proposed: Int = isCustom ? amount : (current + amount)

        let minStart = minimumStartBid(for: player)

        // min bid rule
        if proposed < minStart {
            throw AuctionEngineError.bidTooLow(min: minStart)
        }

        // must increase
        if proposed <= current {
            throw AuctionEngineError.bidMustIncrease(current: current)
        }

        // increment rule: (proposed - minStart) must be multiple of increment
        let step = tournament.rules.bidIncrement
        if step > 0 {
            let delta = proposed - minStart
            if delta % step != 0 {
                throw AuctionEngineError.bidNotIncrement(step: step)
            }
        }

        // budget rule
        if proposed > tournament.teams[teamIndex].remainingBudget {
            throw AuctionEngineError.teamNoBudget
        }

        // record action for undo
        let event = BidEvent(
            playerId: playerId,
            teamId: teamId,
            previousBid: current,
            newBid: proposed,
            previousLeader: tournament.auctionState.leadingTeamId
        )
        pushAction(.placeBid(event))

        // apply
        tournament.auctionState.currentBid = proposed
        tournament.auctionState.leadingTeamId = teamId
    }

    /// Undo the last bid (only). This skips over non-bid actions.
    func undoLastBid() throws {
        // Find last bid action
        guard let idx = tournament.auctionState.actionHistory.lastIndex(where: {
            if case .placeBid = $0 { return true }
            return false
        }) else {
            throw AuctionEngineError.noBidToUndo
        }

        let action = tournament.auctionState.actionHistory.remove(at: idx)
        revert(action)
    }

    /// Undo the very last action (bid/sale/unsold/draw).
    func undoLastAction() throws {
        guard let action = tournament.auctionState.actionHistory.popLast() else {
            throw AuctionEngineError.nothingToUndo
        }
        revert(action)
    }

    /// Finalizes the current player sale to leading team at currentBid.
    func finalizeSale() throws {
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

        // Apply sale
        tournament.players[playerIndex].soldToTeamId = teamId
        tournament.players[playerIndex].soldPrice = price

        tournament.teams[teamIndex].players.append(playerId)
        tournament.teams[teamIndex].remainingBudget -= price

        // Reset round state
        tournament.auctionState.currentPlayerId = nil
        tournament.auctionState.leadingTeamId = nil
        tournament.auctionState.currentBid = 0
    }

    /// Marks the current player as unsold for later.
    func markUnsold() throws {
        guard let playerId = tournament.auctionState.currentPlayerId else {
            throw AuctionEngineError.playerNotSelected
        }
        guard let player = playerById(playerId) else { throw AuctionEngineError.playerNotFound }
        guard player.soldToTeamId == nil else { throw AuctionEngineError.playerAlreadySold }

        pushAction(.markUnsold(playerId: playerId))

        tournament.auctionState.unsoldPool.insert(playerId)

        // Reset round state
        tournament.auctionState.currentPlayerId = nil
        tournament.auctionState.leadingTeamId = nil
        tournament.auctionState.currentBid = 0
    }

    // MARK: - Internal helpers

    private func pushAction(_ action: AuctionAction) {
        tournament.auctionState.actionHistory.append(action)
    }

    private func revert(_ action: AuctionAction) {
        switch action {
        case .drawPlayer(let previousPlayerId):
            tournament.auctionState.currentPlayerId = previousPlayerId
//            tournament.auctionState.currentBid = previousBid
//            tournament.auctionState.leadingTeamId = previousLeader

        case .placeBid(let event):
            // restore bid and leader
            tournament.auctionState.currentPlayerId = event.playerId
            tournament.auctionState.currentBid = event.previousBid
            tournament.auctionState.leadingTeamId = event.previousLeader

        case .finalizeSale(let playerId, let teamId, let price):
            // revert player sale fields
            if let pIdx = playerIndexById(playerId) {
                tournament.players[pIdx].soldToTeamId = nil
                tournament.players[pIdx].soldPrice = nil
            }

            // revert team roster and budget
            if let tIdx = teamIndexById(teamId) {
                tournament.teams[tIdx].players.removeAll(where: { $0 == playerId })
                tournament.teams[tIdx].remainingBudget += price
            }

            // restore round to that player (as if sale never happened)
            tournament.auctionState.currentPlayerId = playerId
            tournament.auctionState.currentBid = price
            tournament.auctionState.leadingTeamId = teamId

        case .markUnsold(let playerId):
            tournament.auctionState.unsoldPool.remove(playerId)

            // restore round to that player (as if unsold never happened)
            if let p = playerById(playerId) {
                tournament.auctionState.currentPlayerId = playerId
                tournament.auctionState.currentBid = minimumStartBid(for: p)
                tournament.auctionState.leadingTeamId = nil
            } else {
                tournament.auctionState.currentPlayerId = nil
                tournament.auctionState.currentBid = 0
                tournament.auctionState.leadingTeamId = nil
            }
        }
    }

    private func validateRules() {
        let r = tournament.rules
        if r.bidIncrement <= 0 {
            // allow 0? no. it's a rules field, keep it sane.
            fatalError(AuctionEngineError.tournamentMisconfigured("bidIncrement must be > 0").localizedDescription)
        }
        if r.openingBid < 0 {
            fatalError(AuctionEngineError.tournamentMisconfigured("openingBid must be >= 0").localizedDescription)
        }
        if r.maxPlayersPerTeam <= 0 {
            fatalError(AuctionEngineError.tournamentMisconfigured("maxPlayersPerTeam must be > 0").localizedDescription)
        }
        // You can add more here.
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
