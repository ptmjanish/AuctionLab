//
//  AuctionViewModel.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import Foundation
import SwiftUI

@MainActor
class AuctionViewModel: ObservableObject {
    @Published var selectedPlayer: Player? = nil
    @Published var selectedOwner: Player? = nil
    @Published var currentBid: Int = 0
    @Published var unsoldPlayers: [Player] = []

    var playerManager: PlayerManagerViewModel

    var allPlayers: [Player] {
        playerManager.playersOnly()
    }

    init(playerManager: PlayerManagerViewModel) {
        self.playerManager = playerManager
        shufflePlayer()
    }

    func increaseBid(by amount: Int = 100) {
        guard let player = selectedPlayer else { return }
        currentBid += amount
        if currentBid < player.basePrice {
            currentBid = player.basePrice
        }
    }

    func decreaseBid(by amount: Int = 100) {
        guard let player = selectedPlayer else { return }
        currentBid = max(player.basePrice, currentBid - amount)
    }

    func selectOwner(_ owner: Player) {
        selectedOwner = owner
    }

    func finalizeSale() {
        guard let player = selectedPlayer,
              let owner = selectedOwner,
              currentBid <= owner.remainingBudget else { return }

        markPlayerAsSold(player, to: owner, for: currentBid)
    }

    func markPlayerAsSold(_ player: Player, to owner: Player, for price: Int) {
        player.soldTo = owner
        player.soldPrice = price
        owner.teamPlayers.append(player)
        owner.remainingBudget -= price

        // Remove from unsold list if present
        unsoldPlayers.removeAll(where: { $0.id == player.id })

        // Reset state
        selectedOwner = nil
        selectedPlayer = nil
//        shufflePlayer()
    }

    func markPlayerAsUnsold() {
        guard let player = selectedPlayer else { return }
        if !unsoldPlayers.contains(where: { $0.id == player.id }) {
            unsoldPlayers.append(player)
        }
        selectedOwner = nil
        selectedPlayer = nil
//        shufflePlayer()
    }

    func shufflePlayer() {
        // First priority: fresh players (not owner, not sold, not in unsoldPlayers)
        let freshPlayers = playerManager.players.filter { player in
            !player.isOwner &&
            player.soldTo == nil &&
            !unsoldPlayers.contains(where: { $0.id == player.id })
        }

        if let selected = freshPlayers.randomElement() {
            selectedPlayer = selected
            currentBid = selected.basePrice
            return
        }

        // Second priority: pick randomly from previously skipped (unsold) players
        if let selected = unsoldPlayers.randomElement() {
            selectedPlayer = selected
            currentBid = selected.basePrice

            // Remove from unsoldPlayers after selecting
            if let index = unsoldPlayers.firstIndex(where: { $0.id == selected.id }) {
                unsoldPlayers.remove(at: index)
            }
            return
        }

        // No players left to shuffle
        selectedPlayer = nil
        currentBid = 0
    }
    
    func playersToShuffle() -> [Player] {
        let freshPlayers = playerManager.players.filter { player in
            !player.isOwner &&
            player.soldTo == nil &&
            !unsoldPlayers.contains(where: { $0.id == player.id })
        }
        if !freshPlayers.isEmpty {
            return freshPlayers
        }
        return unsoldPlayers
    }

    

    func remainingPlayers(for owner: Player) -> Int {
        max(0, 10 - owner.teamPlayers.count)
    }

//    func maxAffordableBid(for owner: Player) -> Int {
//        let remaining = remainingPlayers(for: owner)
//        guard remaining > 0 else { return 0 }
//        return owner.remainingBudget - (remaining - 1) * playerManager.minimumBasePrice()
//    }

    func resetAuction() {
        selectedPlayer = nil
        selectedOwner = nil
        currentBid = 0
        unsoldPlayers = []
        shufflePlayer()
    }

    func isAuctionOver() -> Bool {
        playerManager.players.filter { !$0.isOwner && $0.soldTo == nil }.isEmpty
            && unsoldPlayers.isEmpty
    }
    
    func raiseBid(amount: Int, by owner: Player, isCustom: Bool = false) {
        guard let selected = selectedPlayer,let maximumAffordableBid = owner.maxAffordableBid,
              owner.isOwner,
              maximumAffordableBid >= currentBid + amount,
              !owner.teamPlayers.contains(where: { $0.id == selected.id }) else {
            return
        }
        if isCustom {
            currentBid = amount
        }
        else {
            currentBid += amount
        }
        
        selectedOwner = owner
    }

}



