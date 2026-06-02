//
//  AuctionDashboardView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//

//
//  Restructured layout (Option B):
//    ┌───────────────────────────────────────────────┐
//    │ top bar  [▤ Stats]            PLAYER LEAD BID   │
//    ├──────────┬──────────────────────────┬──────────┤
//    │ Stats    │        PLAYER STAGE       │  Bid     │
//    │ panel    │        (fills)            │  strip   │
//    │ (toggle) │                           │          │
//    ├──────────┴──────────────────────────┴──────────┤
//    │ Draw   Undo  Undo            Unsold   Sell       │
//    └───────────────────────────────────────────────┘
//
//  • Left StatsPanel is collapsible (hidden by default), toggled from the top bar.
//  • Stage fills the center.
//  • The old 360pt TeamBoardView in the main row is replaced by a compact
//    BidStripView (pick team → +inc / +inc×5 / custom), included below.
//  • Bottom console keeps Draw / Undo / Unsold / Sell (unchanged wiring).
//  • The right PLAYERS quick-pick drawer is kept as before.
//

import SwiftUI
import SwiftData

struct AuctionDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    let tournamentId: UUID

    @State private var showSkipConfirm = false
    @State private var showPlayersDrawer = false
    @State private var drawerMode: DrawerMode = .players
    @State private var showTeamsPopover = false
    @State private var showStats = false              // left panel hidden by default

    @StateObject private var vm: AuctionDashboardViewModel

    enum DrawerMode { case players, teams }

    init(tournamentId: UUID) {
        self.tournamentId = tournamentId
        let dummyRules = TournamentRules(
            maxTeams: 2, maxPlayers: 10, maxPlayersPerTeam: 5,
            minBasePrice: 100, maxTeamBudget: 1000, ownerCanBePlayer: false,
            openingBid: 100, bidIncrement: 10
        )
        let dummy = Tournament(name: "Loading…", rules: dummyRules)
        _vm = StateObject(wrappedValue: AuctionDashboardViewModel(tournament: dummy))
    }

    var body: some View {
        ZStack {
            background

            // Main row: [stats panel] [stage] [bid strip]
            HStack(spacing: 0) {

                // LEFT: collapsible stats panel
                if showStats {
                    StatsPanel(vm: vm)
                        .frame(width: 248)
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(Theme.line2).frame(width: 0.5)
                        }
                        .transition(.move(edge: .leading))
                }

                // CENTER: stage fills remaining space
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
                .padding(12)
                .animation(.spring(response: 0.35, dampingFraction: 0.65), value: vm.stageStamp)

                // RIGHT: compact bid strip
                BidStripView(
                    teams: vm.tournament.teams,
                    leadingTeamId: vm.tournament.auctionState.leadingTeamId,
                    canBid: vm.canBid,
                    bidIncrement: vm.tournament.rules.bidIncrement,
                    teamColor: { color(for: $0) },
                    onBid: { teamId, amount, isCustom in
                        vm.bid(teamId: teamId, amount: amount, isCustom: isCustom)
                    }
                )
                .frame(width: 196)
                .overlay(alignment: .leading) {
                    Rectangle().fill(Theme.line).frame(width: 0.5)
                }
            }
            .animation(.easeInOut(duration: 0.22), value: showStats)

            // Right-side quick-pick drawer (kept)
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

                        switch drawerMode {
                        case .players:
                            PlayersDrawerView(
                                vm: vm,
                                onSelect: { id in
                                    vm.selectPlayer(id)
                                    withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false }
                                },
                                onClose: { withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false } }
                            )
                        case .teams:
                            TeamsDrawerView(
                                tournament: vm.tournament,
                                onClose: { withAnimation(.easeOut(duration: 0.18)) { showPlayersDrawer = false } }
                            )
                        }
                    }
                    .frame(width: 420)
                    .padding(.trailing, 16)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .zIndex(50)
            }
        }
        // TOP BAR
        .safeAreaInset(edge: .top) {
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    // Stats panel toggle
                    Button {
                        withAnimation(.easeInOut(duration: 0.22)) { showStats.toggle() }
                    } label: {
                        Label("Stats", systemImage: "sidebar.left")
                    }
                    .buttonStyle(.bordered)
                    .tint(showStats ? Theme.lime : nil)

                    AuctionTopBarView(
                        title: vm.tournament.name,
                        currentPlayerName: vm.currentPlayer?.name,
                        leadingTeamName: vm.leadingTeam?.name,
                        bid: vm.currentBid,
                        onShowTeams: { showTeamsPopover = true }
                    )
                    .popover(isPresented: $showTeamsPopover, arrowEdge: .top) {
                        TeamsSnapshotPopover(tournament: vm.tournament,
                                             onClose: { showTeamsPopover = false })
                            .frame(width: 420, height: 520).padding(14)
                    }

                    // Players quick-pick drawer toggle
                    Button {
                        withAnimation(.easeOut(duration: 0.22)) { showPlayersDrawer.toggle() }
                    } label: {
                        Label("Players", systemImage: "list.bullet.rectangle")
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)

                if let msg = vm.bannerMessage {
                    AuctionBannerView(message: msg, kind: vm.bannerKind) { vm.bannerMessage = nil }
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
        // SOURCE OF TRUTH: SwiftData
        .task {
            let persistence = TournamentPersistence(context: modelContext)
            vm.setPersistence(persistence)
            do {
                let loaded = try persistence.loadTournament(id: tournamentId)
                vm.replaceTournament(with: loaded)
                if vm.tournament.auctionState.currentPlayerId == nil { vm.drawNext() }
                vm.onTournamentChanged = { updated in
                    do { try persistence.saveTournament(updated) }
                    catch { print("❌ Auction save failed:", error) }
                }
            } catch {
                vm.showBanner("Tournament not found in storage.", kind: .error, autoHide: false)
                print("❌ loadTournament failed:", error)
            }
        }
        .confirmationDialog("Skip this player?", isPresented: $showSkipConfirm, titleVisibility: .visible) {
            Button("Skip Player (No marking)", role: .destructive) { vm.skipCurrentPlayer() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will clear the stage without marking Sold/Unsold.")
        }
    }

    private func color(for team: Team) -> Color {
        if let hex = team.colorHex, let c = Color(hexString: hex) {
            return c
        }
        // fallback for teams created before colorHex existed
        if let idx = vm.tournament.teams.firstIndex(where: { $0.id == team.id }) {
            return Theme.teamColor(forIndex: idx)
        }
        return Theme.lime
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Theme.turf900, Theme.turf800, Theme.turf900],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Theme.lime.opacity(0.05), .clear],
                           center: .init(x: 0.5, y: 0.2), startRadius: 120, endRadius: 700)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Compact bid strip (replaces the 360pt TeamBoardView in the main row)

struct BidStripView: View {
    let teams: [Team]
    let leadingTeamId: UUID?
    let canBid: Bool
    let bidIncrement: Int
    let teamColor: (Team) -> Color
    /// onBid(teamId, amount, isCustom)
    let onBid: (UUID, Int, Bool) -> Void

    @State private var selectedTeamId: UUID? = nil
    @State private var customText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Bidding team").sectionLabel()

            ForEach(teams) { team in
                pickRow(team)
            }

            Text("Raise").sectionLabel().padding(.top, 6)

            VStack(spacing: 6) {
                incButton(bidIncrement)
                incButton(bidIncrement * 5)
            }

            HStack(spacing: 6) {
                TextField("Custom", text: $customText)
                    .textFieldStyle(.plain)
                    .font(Theme.mono(13, .bold)).foregroundStyle(Theme.lime)
                    .padding(.horizontal, 10).frame(height: 36)
                    .background(RoundedRectangle(cornerRadius: 9).fill(Theme.turf800)
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.line, lineWidth: 0.5)))
                Button("Bid") { applyCustom() }
                    .buttonStyle(StripBidButton(filled: false))
            }
            .opacity(canBid && selectedTeamId != nil ? 1 : 0.45)

            Spacer()
        }
        .padding(11)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.white.opacity(0.04))
        .onChange(of: leadingTeamId) { _, new in
            // keep selection sensible: default to the leader if nothing chosen
            if selectedTeamId == nil { selectedTeamId = new }
        }
    }

    private func pickRow(_ team: Team) -> some View {
        let isSel = selectedTeamId == team.id
        let isLead = leadingTeamId == team.id
        return Button {
            selectedTeamId = team.id
        } label: {
            HStack(spacing: 8) {
                Circle().fill(teamColor(team)).frame(width: 9, height: 9)
                Text(team.name).font(Theme.display(13, .semibold)).textCase(.uppercase)
                    .foregroundStyle(Theme.flood).lineLimit(1)
                Spacer(minLength: 4)
                Text(Money.string(team.remainingBudget)).font(Theme.mono(10)).foregroundStyle(Theme.text2)
            }
            .padding(.horizontal, 9).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 9).fill(Color.white.opacity(isSel ? 0.06 : 0.03))
                .overlay(RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(isSel ? Theme.flood : (isLead ? Theme.lime : Theme.line),
                                  lineWidth: isSel ? 1 : 0.5)))
        }
        .buttonStyle(.plain)
        .disabled(!canBid)
    }

    private func incButton(_ amount: Int) -> some View {
        Button {
            guard let id = selectedTeamId else { return }
            onBid(id, amount, false)
        } label: {
            Text("+\(Money.string(amount))").frame(maxWidth: .infinity)
        }
        .buttonStyle(StripBidButton(filled: true))
        .disabled(!canBid || selectedTeamId == nil)
        .opacity(canBid && selectedTeamId != nil ? 1 : 0.45)
    }

    private func applyCustom() {
        guard let id = selectedTeamId else { return }
        let cleaned = customText
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let v = Int(cleaned) { onBid(id, v, true) }
        customText = ""
    }
}

private struct StripBidButton: ButtonStyle {
    let filled: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(filled ? Theme.mono(14, .bold) : Theme.display(12, .bold))
            .textCase(filled ? nil : .uppercase)
            .foregroundStyle(Theme.lime)
            .padding(.horizontal, filled ? 0 : 13)
            .frame(height: filled ? 42 : 36)
            .background(RoundedRectangle(cornerRadius: 9).fill(Theme.lime.opacity(filled ? 0.1 : 0.06))
                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.limeDim, lineWidth: 0.5)))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}
