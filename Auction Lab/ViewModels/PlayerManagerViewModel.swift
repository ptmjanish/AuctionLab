//
//  PlayerManagerViewModel.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import Foundation
import SwiftData
import SwiftUI

@MainActor
class PlayerManagerViewModel: ObservableObject {
    @Published var players: [Player] = []
    private var context: ModelContext?
    private var didSetContext = false

    init() {}
    
    var owners: [Player] {
        players.filter { $0.isOwner }
    }
    
    var onlyPlayers: [Player] {
        players.filter { !$0.isOwner }
    }

    func setModelContext(_ context: ModelContext) {
        guard !didSetContext else { return }
        didSetContext = true
        self.context = context
        fetchPlayers()
    }

    // MARK: - Fetch Players
    func fetchPlayers() {
        guard let context = context else { return }
        do {
            let descriptor = FetchDescriptor<Player>()
            players = try context.fetch(descriptor)
        } catch {
            print("❌ Failed to fetch players: \(error)")
        }
    }

    // MARK: - Add Player or Owner
    func addPlayer(name: String, image: UIImage?, isOwner: Bool = false, teamName: String? = nil) {
        guard let context = context else { return }

        let newPlayer = Player(
            name: name,
            basePrice: 50,
            image: image,
            isOwner: isOwner,
            remainingBudget: isOwner ? 10000 : 0,
            teamName: teamName
        )

        context.insert(newPlayer)
        save()
        fetchPlayers()
    }

    // MARK: - Delete Player
    func deletePlayer(_ player: Player) {
        guard let context = context else { return }

        context.delete(player)
        save()
        fetchPlayers()
    }

    // MARK: - Sell Player to Owner
    func sellPlayer(_ player: Player, to owner: Player, for price: Int) {
        guard owner.isOwner,
              player.id != owner.id,
              let context = context
        else { return }

        player.soldTo = owner
        player.soldPrice = price

        // Add player to owner's team
        owner.teamPlayers.append(player)
        owner.remainingBudget -= price

        save()
        fetchPlayers()
    }
    
    // MARK: - Update all owners' budgets
    func resetOwnersBudget(to amount: Int = 10000) {
        guard let context = context else { return }
        
        for owner in players where owner.isOwner {
            owner.remainingBudget = amount
        }
        
        save()
        fetchPlayers()
    }


    // MARK: - Save Context
    private func save() {
        guard let context = context else { return }
        do {
            try context.save()
        } catch {
            print("❌ Failed to save context: \(error)")
        }
    }
    
//    func playersSold(to owner: Player) -> [Player] {
//        players.filter { $0.teamName == owner.teamName && $0.soldTo != nil }
//    }


    // MARK: - Filtered Lists
    func playersOnly() -> [Player] {
        players.filter { !$0.isOwner }
    }

    func ownersOnly() -> [Player] {
        players.filter { $0.isOwner }
    }

    func team(for owner: Player) -> [Player] {
        owner.teamPlayers
    }
}
