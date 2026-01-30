//
//  AuctionDashboardView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//

import SwiftUI
import SwiftData

struct AuctionDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    let tournamentId: UUID

    @State private var showSkipConfirm = false
    @State private var showPlayersDrawer = false

    @StateObject private var vm: AuctionDashboardViewModel

    @State private var drawerMode: DrawerMode = .players
    enum DrawerMode { case players, teams }

    init(tournamentId: UUID) {
        self.tournamentId = tournamentId

        let dummyRules = TournamentRules(
            maxTeams: 2,
            maxPlayers: 10,
            maxPlayersPerTeam: 5,
            minBasePrice: 100,
            maxTeamBudget: 1000,
            ownerCanBePlayer: false,
            openingBid: 100,
            bidIncrement: 10
        )
        let dummy = Tournament(name: "Loading…", rules: dummyRules)
        _vm = StateObject(wrappedValue: AuctionDashboardViewModel(tournament: dummy))
    }

    var body: some View {
        ZStack {
            background

            GeometryReader { _ in
                ZStack {
                    HStack(spacing: 12) {

                        // STAGE
                        ZStack {
                            PlayerStageView(
                                player: vm.currentPlayer,
                                bid: vm.currentBid,
                                leadingTeamName: vm.leadingTeam?.name
                            )

                            if let stamp = vm.stageStamp {
                                StageStampOverlay(stamp: stamp)
                                    .transition(.scale.combined(with: .opacity))
                                    .zIndex(10)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: vm.stageStamp)

                        // TEAMS
                        TeamBoardView(
                            teams: vm.tournament.teams,
                            leadingTeamId: vm.tournament.auctionState.leadingTeamId,
                            canBid: vm.canBid,
                            onBid: { teamId, amount, isCustom in
                                vm.bid(teamId: teamId, amount: amount, isCustom: isCustom)
                            }
                        )
                        .frame(width: 360)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    // Drawer trigger
                    VStack {
                        HStack {
                            Spacer()
                            Button {
                                withAnimation(.easeOut(duration: 0.22)) {
                                    showPlayersDrawer.toggle()
                                }
                            } label: {
                                Label("Players", systemImage: "list.bullet.rectangle")
                            }
                            .buttonStyle(.bordered)
                        }
                        Spacer()
                    }
                    .padding(.top, 8)
                    .padding(.trailing, 18)

                    // Drawer overlay
                    if showPlayersDrawer {
                        HStack {
                            Spacer()
                            VStack(spacing: 10) {
                                Picker("", selection: $drawerMode) {
                                    Text("Players").tag(DrawerMode.players)
                                    Text("Teams").tag(DrawerMode.teams)
                                }
                                .pickerStyle(.segmented)
                                .padding(.horizontal, 6)

                                Group {
                                    switch drawerMode {
                                    case .players:
                                        PlayersDrawerView(
                                            vm: vm,
                                            onSelect: { id in
                                                vm.selectPlayer(id)
                                                withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false }
                                            },
                                            onClose: {
                                                withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false }
                                            }
                                        )
                                    case .teams:
                                        TeamsDrawerView(
                                            tournament: vm.tournament,
                                            onClose: {
                                                withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false }
                                            }
                                        )
                                    }
                                }
                            }
                            .frame(width: 420)
                            .padding(.trailing, 16)
                        }
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                        .zIndex(50)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 8)
            }
        }
        // TOP BAR
        .safeAreaInset(edge: .top) {
            VStack(spacing: 10) {
                AuctionTopBarView(
                    title: vm.tournament.name,
                    currentPlayerName: vm.currentPlayer?.name,
                    leadingTeamName: vm.leadingTeam?.name,
                    bid: vm.currentBid
                )
                .padding(.horizontal, 16)
                .padding(.top, 10)

                if let msg = vm.bannerMessage {
                    AuctionBannerView(message: msg, kind: vm.bannerKind) {
                        vm.bannerMessage = nil
                    }
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .padding(.bottom, 6)
            .background(Color.clear)
        }
        // BOTTOM CONSOLE
        .safeAreaInset(edge: .bottom) {
            BidConsoleView(
                bidIncrement: vm.tournament.rules.bidIncrement,
                canDrawNext: vm.canSelectOrDrawNext,
                canResolveRound: vm.canResolveRound,
                onDrawNext: vm.drawNext,
                onSkip: { showSkipConfirm = true },
                onUndoBid: vm.undoBid,
                onUndoAction: vm.undoAction,
                onUnsold: vm.markUnsold,
                onSell: vm.sell
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }

        // ✅ SOURCE OF TRUTH: SwiftData
        .task {
            let persistence = TournamentPersistence(context: modelContext)
            vm.setPersistence(persistence)

            do {
                let loaded = try persistence.loadTournament(id: tournamentId)
                vm.replaceTournament(with: loaded)

                // If nothing on stage, start
                if vm.tournament.auctionState.currentPlayerId == nil {
                    vm.drawNext()
                }

                // Save ALL actions, including undo, bid, draw, sell, unsold etc.
                vm.onTournamentChanged = { updated in
                    do { try persistence.saveTournament(updated) }
                    catch { print("❌ Auction save failed:", error) }
                }

            } catch {
                vm.showBanner("Tournament not found in storage.", kind: .error, autoHide: false)
                print("❌ loadTournament failed:", error)
            }
        }

        .confirmationDialog(
            "Skip this player?",
            isPresented: $showSkipConfirm,
            titleVisibility: .visible
        ) {
            Button("Skip Player (No marking)", role: .destructive) { vm.skipCurrentPlayer() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will clear the stage without marking Sold/Unsold. Use it only if you really mean to bypass the round.")
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black, Color(red: 0.05, green: 0.10, blue: 0.18), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color.white.opacity(0.06), Color.black.opacity(0.8)],
                center: .center,
                startRadius: 200,
                endRadius: 900
            )
        }
        .ignoresSafeArea()
    }
}
