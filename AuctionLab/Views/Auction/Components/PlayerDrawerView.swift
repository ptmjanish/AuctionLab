//
//  PlayerDrawerView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayerDrawerView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case pending = "Pending"
        case unsold = "Unsold"
        case sold = "Sold"
        var id: String { rawValue }
    }

    let tournament: Tournament
    @Binding var searchText: String

    /// If nil: selection disabled (e.g. stage already has a player)
    let onSelect: ((UUID) -> Void)?

    @State private var tab: Tab = .pending

    var body: some View {
        VStack(spacing: 12) {
            header

            Picker("", selection: $tab) {
                ForEach(Tab.allCases) { t in
                    Text(t.rawValue).tag(t)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            list
        }
        .padding(.top, 10)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Players")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Spacer()

            TextField("Search", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 260)
        }
        .padding(.horizontal, 16)
    }

    private var list: some View {
        let players = filteredPlayers()

        return List {
            ForEach(players) { p in
                Button {
                    onSelect?(p.id)
                } label: {
                    row(p)
                }
                .buttonStyle(.plain)
                .disabled(onSelect == nil) // stage must be empty
            }
        }
        .listStyle(.inset)
    }

    private func filteredPlayers() -> [Player] {
        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        let base: [Player] = {
            switch tab {
            case .pending:
                // unsold & unsoldPool removed, not sold
                return tournament.players.filter { p in
                    p.soldToTeamId == nil && !tournament.auctionState.unsoldPool.contains(p.id)
                }
            case .unsold:
                return tournament.players.filter { p in
                    p.soldToTeamId == nil && tournament.auctionState.unsoldPool.contains(p.id)
                }
            case .sold:
                return tournament.players.filter { $0.soldToTeamId != nil }
            }
        }()

        guard !search.isEmpty else { return base.sorted { $0.name < $1.name } }
        return base.filter { $0.name.localizedCaseInsensitiveContains(search) }
            .sorted { $0.name < $1.name }
    }

    private func row(_ p: Player) -> some View {
        HStack(spacing: 12) {
            avatar(p)

            VStack(alignment: .leading, spacing: 3) {
                Text(p.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))

                HStack(spacing: 8) {
                    rolePill(p.role)

                    Text("Base ₹\(p.basePrice)")
                        .foregroundStyle(.secondary)

                    if let sold = p.soldPrice, let teamId = p.soldToTeamId,
                       let team = tournament.teams.first(where: { $0.id == teamId }) {
                        Text("Sold ₹\(sold) • \(team.name)")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.system(size: 12, weight: .medium, design: .rounded))
            }

            Spacer()

            if onSelect != nil && (tab == .pending || tab == .unsold) {
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }

    private func avatar(_ p: Player) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.06))
                .frame(width: 46, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )

            if let img = p.nsImage {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 46, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Text(initials(p.name))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }

    private func rolePill(_ role: PlayerRole) -> some View {
        Text(role.short)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}