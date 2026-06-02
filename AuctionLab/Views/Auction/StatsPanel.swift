//
//  StatsPanel.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 02/06/26.
//


//
//  StatsPanel.swift
//  Auction Lab
//
//  Collapsible left inspector for the auction dashboard.
//
//  Top — TEAMS: one expandable card per team. Collapsed shows name, color,
//  budget bar, leader badge. Expanded reveals:
//    • Remaining amount      → team.remainingBudget
//    • Players still required → team.playersLeft
//    • Max bid for a player   → remainingBudget − (playersLeft − 1) × minBid,
//                               where minBid = max(minBasePrice, openingBid),
//                               matching AuctionEngine.minimumStartBid.
//    • Squad roster (names + roles, NO prices)
//
//  Bottom — PLAYERS: segmented Pending / Unsold / Sold lists.
//
//  Read-only: this panel never mutates state. Bidding/selection happen in the
//  right strip and bottom console.
//
//  NOTE: team color currently falls back to an index-based jersey color. Once
//  `colorHex` is added to Team (next model step), swap `color(for:)` to read it.
//

import SwiftUI

struct StatsPanel: View {
    @ObservedObject var vm: AuctionDashboardViewModel

    @State private var expandedTeamID: UUID? = nil
    @State private var playerTab: PlayerTab = .pending

    enum PlayerTab: String, CaseIterable, Identifiable {
        case pending = "Pending", unsold = "Unsold", sold = "Sold"
        var id: String { rawValue }
    }

    // Effective per-player minimum, mirroring the engine.
    private var minBid: Int {
        max(vm.tournament.rules.minBasePrice, vm.tournament.rules.openingBid)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ---- Pools summary ----
                Text("Pools").sectionLabel().padding(.bottom, 8)
                HStack(spacing: 6) {
                    pool("Pending", vm.pendingPlayers.count)
                    pool("Unsold", vm.unsoldPlayers.count)
                    pool("Sold", vm.soldPlayers.count)
                }
                .padding(.bottom, 16)

                // ---- Teams ----
                Text("Teams & spend").sectionLabel().padding(.bottom, 8)
                VStack(spacing: 6) {
                    ForEach(vm.tournament.teams) { team in
                        teamCard(team)
                    }
                }
                .padding(.bottom, 18)

                // ---- Players ----
                Text("Players").sectionLabel().padding(.bottom, 8)
                playerSegment
                    .padding(.bottom, 8)
                playerList
            }
            .padding(13)
        }
        .background(LinearGradient(colors: [Color(hex: 0x0C2415), Color(hex: 0x081A0F)],
                                   startPoint: .top, endPoint: .bottom))
    }

    // MARK: - Pools

    private func pool(_ label: String, _ value: Int) -> some View {
        VStack(spacing: 1) {
            Text("\(value)").font(Theme.mono(17, .bold)).foregroundStyle(Theme.flood)
            Text(label).font(Theme.display(8, .semibold)).tracking(0.6)
                .textCase(.uppercase).foregroundStyle(Theme.text3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 9).fill(Color.white.opacity(0.04))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.line, lineWidth: 0.5)))
    }

    // MARK: - Team card

    private func teamCard(_ team: Team) -> some View {
        let isLeading = vm.tournament.auctionState.leadingTeamId == team.id
        let isOpen = expandedTeamID == team.id
        let spent = team.totalBudget - team.remainingBudget
        let frac = team.totalBudget > 0 ? CGFloat(team.remainingBudget) / CGFloat(team.totalBudget) : 0
        let accent = color(for: team)

        return VStack(alignment: .leading, spacing: 0) {
            // header (tappable)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    expandedTeamID = isOpen ? nil : team.id
                }
            } label: {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 8) {
                        Circle().fill(accent).frame(width: 9, height: 9)
                        Text(team.name)
                            .font(Theme.display(14, .semibold)).textCase(.uppercase)
                            .foregroundStyle(Theme.flood).lineLimit(1)
                        if isLeading {
                            Text("Lead").font(Theme.display(8, .bold)).tracking(0.6)
                                .padding(.horizontal, 6).padding(.vertical, 1)
                                .background(Theme.lime).foregroundStyle(Theme.turf800)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Theme.text3)
                            .rotationEffect(.degrees(isOpen ? 90 : 0))
                    }
                    // budget bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.1))
                            Capsule().fill(accent).frame(width: max(4, geo.size.width * frac))
                        }
                    }
                    .frame(height: 5)
                    HStack {
                        Text("\(team.playersLeft) slots")
                            .font(Theme.mono(10)).foregroundStyle(Theme.text2)
                        Spacer()
                        Text("\(Money.string(spent)) spent")
                            .font(Theme.mono(10, .bold)).foregroundStyle(Theme.lime)
                    }
                }
            }
            .buttonStyle(.plain)

            // detail
            if isOpen {
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing: 5) {
                        detailStat("Remaining", Money.string(team.remainingBudget), money: true)
                        detailStat("Need players", "\(team.playersLeft)", money: false)
                    }
                    detailStat("Max bid for a player", Money.string(maxBid(for: team)), money: true, wide: true)
                    roster(team)
                }
                .padding(.top, 9)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.04))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .strokeBorder(isLeading ? Theme.lime : Theme.line, lineWidth: isLeading ? 1 : 0.5)))
    }

    private func detailStat(_ label: String, _ value: String, money: Bool, wide: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(Theme.display(8, .semibold)).tracking(0.5)
                .textCase(.uppercase).foregroundStyle(Theme.text3)
            Text(value).font(Theme.mono(13, .bold))
                .foregroundStyle(money ? Theme.lime : Theme.flood)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(7)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x06140C).opacity(0.45))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.line, lineWidth: 0.5)))
    }

    // MARK: - Roster (names + roles, no prices)

    private func roster(_ team: Team) -> some View {
        let players = rosterPlayers(team)
        return VStack(alignment: .leading, spacing: 3) {
            Text("Squad (\(players.count))")
                .font(Theme.display(8, .semibold)).tracking(1)
                .textCase(.uppercase).foregroundStyle(Theme.text3)
                .padding(.top, 2)
            if players.isEmpty {
                Text("No players yet").font(Theme.body(11)).foregroundStyle(Theme.text3)
                    .padding(.vertical, 2)
            } else {
                ForEach(players) { p in
                    HStack(spacing: 7) {
                        Text(p.name).font(Theme.body(12)).foregroundStyle(Theme.text).lineLimit(1)
                        if p.isOwner {
                            Text("Owner").font(Theme.display(7, .bold)).tracking(0.5)
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Theme.flood.opacity(0.12)).foregroundStyle(Theme.flood)
                                .clipShape(RoundedRectangle(cornerRadius: 3))
                        }
                        Spacer(minLength: 4)
                        Text(p.role.short).font(Theme.display(8, .semibold)).tracking(0.5)
                            .textCase(.uppercase).foregroundStyle(Theme.text3)
                    }
                    .padding(.horizontal, 7).padding(.vertical, 4)
                    .background(RoundedRectangle(cornerRadius: 7).fill(Color.white.opacity(0.03)))
                }
            }
        }
    }

    // MARK: - Players section

    private var playerSegment: some View {
        HStack(spacing: 4) {
            ForEach(PlayerTab.allCases) { tab in
                Button {
                    playerTab = tab
                } label: {
                    Text(tab.rawValue)
                        .font(Theme.display(10, .semibold)).tracking(0.6).textCase(.uppercase)
                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                        .foregroundStyle(playerTab == tab ? Theme.turf800 : Theme.text2)
                        .background(RoundedRectangle(cornerRadius: 6)
                            .fill(playerTab == tab ? Theme.lime : Color.clear))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x06140C).opacity(0.4))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.line, lineWidth: 0.5)))
    }

    private var playerList: some View {
        let players = currentTabPlayers
        return VStack(spacing: 4) {
            if players.isEmpty {
                Text("None").font(Theme.body(11)).foregroundStyle(Theme.text3)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 6)
            } else {
                ForEach(players) { p in
                    HStack(spacing: 8) {
                        Text(initials(p.name))
                            .font(Theme.display(11, .bold)).foregroundStyle(Theme.text2)
                            .frame(width: 26, height: 26)
                            .background(RoundedRectangle(cornerRadius: 7).fill(Color.white.opacity(0.08)))
                        Text(p.name).font(Theme.body(13)).foregroundStyle(Theme.text).lineLimit(1)
                        Spacer(minLength: 4)
                        if playerTab == .sold, let price = p.soldPrice {
                            VStack(alignment: .trailing, spacing: 0) {
                                Text(Money.string(price)).font(Theme.mono(11, .bold)).foregroundStyle(Theme.lime)
                                if let name = vm.teamName(for: p.soldToTeamId) {
                                    Text(name).font(Theme.mono(9)).foregroundStyle(Theme.text3)
                                }
                            }
                        } else {
                            Text(p.role.short).font(Theme.display(9, .semibold)).tracking(0.5)
                                .textCase(.uppercase).foregroundStyle(Theme.text3)
                        }
                    }
                    .padding(.horizontal, 8).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.04))
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.line, lineWidth: 0.5)))
                }
            }
        }
    }

    // MARK: - Data helpers

    private var currentTabPlayers: [Player] {
        switch playerTab {
        case .pending: return vm.pendingPlayers
        case .unsold:  return vm.unsoldPlayers
        case .sold:    return vm.soldPlayers
        }
    }

    /// Roster in stable buy order; falls back to soldTo match.
    private func rosterPlayers(_ team: Team) -> [Player] {
        let byId = team.players.compactMap { id in
            vm.tournament.players.first(where: { $0.id == id })
        }
        if !byId.isEmpty { return byId }
        return vm.tournament.players.filter { $0.soldToTeamId == team.id }
    }

    /// Max a team can bid on one player while reserving the minimum for every
    /// other empty slot. Matches the engine's minimumStartBid flooring.
    private func maxBid(for team: Team) -> Int {
        let left = team.playersLeft
        guard left > 0 else { return 0 }
        let reserve = (left - 1) * minBid
        return max(minBid, team.remainingBudget - reserve)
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

    private func initials(_ name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined().uppercased()
    }
}
