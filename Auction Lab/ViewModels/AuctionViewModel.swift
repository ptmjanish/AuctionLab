//
//  AuctionViewModel.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import Foundation
import SwiftUI

@MainActor
final class AuctionViewModel: ObservableObject {
    // Current round
    @Published var selectedPlayer: Player? = nil
    @Published var selectedOwner: Player? = nil          // who is currently bidding (last tap)
    @Published var leadingOwner: Player? = nil           // who is currently winning
    @Published var currentBid: Int = 0

    // De-prioritized pool (players who went unsold in a round)
    @Published var unsoldPlayers: [Player] = []

    let playerManager: PlayerManagerViewModel

    var allPlayers: [Player] { playerManager.playersOnly() }

    init(playerManager: PlayerManagerViewModel) {
        self.playerManager = playerManager
        // DO NOT shuffle here. Data might not be loaded yet.
        // Call shufflePlayer() from UI onAppear or after modelContext is set.
    }

    // MARK: - Round lifecycle

    func startBidding(for player: Player) {
        guard !player.isOwner, player.soldTo == nil else { return }
        selectedPlayer = player
        currentBid = max(player.basePrice, 0)
        selectedOwner = nil
        leadingOwner = nil
    }

    private func resetRound(keepUnsoldPool: Bool = true) {
        selectedPlayer = nil
        selectedOwner = nil
        leadingOwner = nil
        currentBid = 0
        // unsoldPlayers stays unless resetAuction() is called
        _ = keepUnsoldPool
    }

    // MARK: - Bid controls (buttons)

    func increaseBid(by amount: Int = 100) {
        guard let player = selectedPlayer else { return }
        let newBid = currentBid + amount
        currentBid = max(player.basePrice, newBid)
    }

    func decreaseBid(by amount: Int = 100) {
        guard let player = selectedPlayer else { return }
        currentBid = max(player.basePrice, currentBid - amount)
    }

    func selectOwner(_ owner: Player) {
        guard owner.isOwner else { return }
        selectedOwner = owner
    }

    // MARK: - Correct bidding (single source of truth)

    /// Validates and applies a bid.
    /// - amount: If isCustom = true, this is the absolute bid value. Else it's an increment.
    func raiseBid(amount: Int, by owner: Player, isCustom: Bool = false) {
        guard let player = selectedPlayer else { return }
        guard owner.isOwner else { return }
        guard player.soldTo == nil else { return } // can't bid on sold player

        // Optional team capacity rule (you used 10 elsewhere).
        // If you have maxPlayers per team stored somewhere, replace 10 with that.
        if owner.teamPlayers.count >= 10 { return }

        // Budget rule
        let maxAffordable = owner.maxAffordableBid ?? owner.remainingBudget
        guard maxAffordable > 0 else { return }

        let proposedBid: Int
        if isCustom {
            proposedBid = amount
        } else {
            proposedBid = currentBid + amount
        }

        // Must meet base price & exceed current bid
        guard proposedBid >= player.basePrice else { return }
        guard proposedBid > currentBid else { return }

        // Must fit budget / max affordable
        guard proposedBid <= maxAffordable else { return }
        guard proposedBid <= owner.remainingBudget else { return }

        // Apply bid
        currentBid = proposedBid
        selectedOwner = owner
        leadingOwner = owner
    }

    // MARK: - Sale / Unsold

    func finalizeSale() {
        guard let player = selectedPlayer else { return }

        // Sell to the LEADING owner (winner), not just whoever is currently selected.
        guard let winner = leadingOwner else { return }

        // Final validations (prevents double sell and budget going negative)
        guard player.soldTo == nil else { return }
        guard currentBid >= player.basePrice else { return }
        guard currentBid <= winner.remainingBudget else { return }

        // Commit
        markPlayerAsSold(player, to: winner, for: currentBid)
    }

    func markPlayerAsSold(_ player: Player, to owner: Player, for price: Int) {
        guard owner.isOwner else { return }
        guard !player.isOwner else { return }
        guard player.soldTo == nil else { return }
        guard price >= player.basePrice else { return }
        guard price <= owner.remainingBudget else { return }

        player.soldTo = owner
        player.soldPrice = price
        owner.teamPlayers.append(player)
        owner.remainingBudget -= price

        // Remove from unsold list if present
        unsoldPlayers.removeAll(where: { $0.id == player.id })

        // Reset round
        resetRound()

        // Optional: auto-shuffle next
        // shufflePlayer()
    }

    func markPlayerAsUnsold() {
        guard let player = selectedPlayer else { return }
        guard player.soldTo == nil else { return }

        if !unsoldPlayers.contains(where: { $0.id == player.id }) {
            unsoldPlayers.append(player)
        }

        resetRound()

        // Optional: auto-shuffle next
        // shufflePlayer()
    }

    // MARK: - Shuffle logic (correct + deterministic pools)

    func shufflePlayer() {
        // Priority 1: fresh players (not owner, not sold, not in unsold pool)
        let freshPlayers = playerManager.players.filter { p in
            !p.isOwner && p.soldTo == nil && !unsoldPlayers.contains(where: { $0.id == p.id })
        }

        if let selected = freshPlayers.randomElement() {
            startBidding(for: selected)
            return
        }

        // Priority 2: unsold pool
        if let selected = unsoldPlayers.randomElement() {
            startBidding(for: selected)

            // Remove from unsold pool after it gets a turn again
            unsoldPlayers.removeAll(where: { $0.id == selected.id })
            return
        }

        // No players left
        resetRound()
    }

    func playersToShuffle() -> [Player] {
        let freshPlayers = playerManager.players.filter { p in
            !p.isOwner && p.soldTo == nil && !unsoldPlayers.contains(where: { $0.id == p.id })
        }
        return freshPlayers.isEmpty ? unsoldPlayers : freshPlayers
    }

    // MARK: - Stats

    func remainingPlayers(for owner: Player) -> Int {
        max(0, 10 - owner.teamPlayers.count)
    }

    func resetAuction() {
        selectedPlayer = nil
        selectedOwner = nil
        leadingOwner = nil
        currentBid = 0
        unsoldPlayers = []
        shufflePlayer()
    }

    func isAuctionOver() -> Bool {
        playerManager.players.filter { !$0.isOwner && $0.soldTo == nil }.isEmpty
        && unsoldPlayers.isEmpty
    }
}



