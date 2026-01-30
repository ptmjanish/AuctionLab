//
//  AuctionDashboardViewModel.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import Foundation
import SwiftUI
import Combine

@MainActor
final class AuctionDashboardViewModel: ObservableObject {
    @Published private(set) var tournament: Tournament
    private(set) var engine: AuctionEngine

    // UI helpers
    @Published var searchText: String = ""

    // NEW: error banner
    @Published var bannerMessage: String? = nil
    @Published var bannerKind: BannerKind = .error
    @Published var stageStamp: StageStamp? = nil

    enum StageStamp: Equatable {
        case sold(team: String, price: Int)
        case unsold
    }

    enum BannerKind {
        case error
        case info
        case success
    }

    init(tournament: Tournament) {
        self.tournament = tournament
        self.engine = AuctionEngine(tournament: tournament)
    }

    private func sync() {
        tournament = engine.tournament
    }

    // MARK: - Computed state

    var currentPlayer: Player? {
        guard let id = tournament.auctionState.currentPlayerId else { return nil }
        return tournament.players.first(where: { $0.id == id })
    }

    var leadingTeam: Team? {
        guard let id = tournament.auctionState.leadingTeamId else { return nil }
        return tournament.teams.first(where: { $0.id == id })
    }

    var currentBid: Int { tournament.auctionState.currentBid }

    var filteredPlayerPool: [Player] {
        let unsold = tournament.players.filter { $0.soldToTeamId == nil }
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return unsold }
        return unsold.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var hasActivePlayer: Bool { tournament.auctionState.currentPlayerId != nil }
    var canSelectOrDrawNext: Bool { !hasActivePlayer }
    var canBid: Bool { hasActivePlayer }
    var canResolveRound: Bool { hasActivePlayer }
    
    func stampSold(teamName: String, price: Int) {
        stageStamp = .sold(team: teamName, price: price)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            stageStamp = nil
        }
    }

    func stampUnsold() {
        stageStamp = .unsold
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            stageStamp = nil
        }
    }

    // MARK: - Banner

    func showBanner(_ message: String, kind: BannerKind = .error, autoHide: Bool = true) {
        bannerKind = kind
        bannerMessage = message

        guard autoHide else { return }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            // only clear if still same message
            if bannerMessage == message { bannerMessage = nil }
        }
    }

    private func handle(_ error: Error) {
        if let e = error as? AuctionEngineError {
            showBanner(e.localizedDescription, kind: .error)
        } else {
            showBanner("Something went wrong.", kind: .error)
        }
    }

    // MARK: - Actions
    
    func replaceTournament(with t: Tournament) {
        self.tournament = t
        self.engine = AuctionEngine(tournament: t)
        self.searchText = ""
        self.bannerMessage = nil
    }

    func skipCurrentPlayer() {
        do { try engine.skipCurrentPlayer(); sync() }
        catch { handle(error) }
    }

    func selectPlayer(_ playerId: UUID) {
        do { try engine.selectPlayer(playerId); sync() }
        catch { handle(error) }
    }

    func drawNext() {
        do { try engine.drawNextPlayer(); sync() }
        catch { handle(error) }
    }

    func bid(teamId: UUID, amount: Int, isCustom: Bool) {
        do { try engine.placeBid(teamId: teamId, amount: amount, isCustom: isCustom); sync() }
        catch { handle(error) }
    }

    func undoBid() {
        do { try engine.undoLastBid(); sync() }
        catch { handle(error) }
    }

    func undoAction() {
        do { try engine.undoLastAction(); sync() }
        catch { handle(error) }
    }

    func sell() {
        do {
            let teamName = leadingTeam?.name ?? "Team"
            let price = currentBid
            try engine.finalizeSale()
            sync()
            stampSold(teamName: teamName, price: price)
        } catch { handle(error) }
    }

    func markUnsold() {
        do {
            try engine.markUnsold()
            sync()
            stampUnsold()
        } catch { handle(error) }
    }
}


extension AuctionDashboardViewModel {

    var pendingPlayers: [Player] {
        tournament.players.filter { $0.soldToTeamId == nil && !tournament.auctionState.unsoldPool.contains($0.id) }
    }

    var unsoldPlayers: [Player] {
        tournament.players.filter { tournament.auctionState.unsoldPool.contains($0.id) && $0.soldToTeamId == nil }
    }

    var soldPlayers: [Player] {
        tournament.players.filter { $0.soldToTeamId != nil }
    }

    func teamName(for teamId: UUID?) -> String? {
        guard let id = teamId else { return nil }
        return tournament.teams.first(where: { $0.id == id })?.name
    }
}
