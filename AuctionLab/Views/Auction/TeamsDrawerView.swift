//
//  TeamsDrawerView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct TeamsDrawerView: View {
    let tournament: Tournament
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            header

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(tournament.teams) { team in
                        // Precompute roster outside the card body to avoid heavy inference inside ViewBuilder
                        let roster = rosterPlayers(for: team, in: tournament)
                        TeamRosterCard(
                            team: team,
                            roster: roster
                        )
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(14)
        .frame(minWidth: 360, idealWidth: 380, maxWidth: 420)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 12)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("TEAMS")
                    .font(.caption.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.65))

                Text("Rosters • budgets • slots")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: 34, height: 34)
                    .contentShape(Rectangle()) // full tap area
            }
            .buttonStyle(.plain)
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
    }

    // MARK: - Pure helpers (keeps compiler happy)

    private func rosterPlayers(for team: Team, in tournament: Tournament) -> [Player] {
        let ids = Set(team.players)
        // Keep order stable as per team's `players` list (if you care about buy order)
        return team.players.compactMap { id in
            tournament.players.first(where: { $0.id == id })
        }
    }
}

private struct TeamRosterCard: View {
    let team: Team
    let roster: [Player]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header

            if roster.isEmpty {
                emptyState
            } else {
                rosterList
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(team.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Balance ₹\(team.remainingBudget) • Slots \(team.playersLeft)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
                    .monospacedDigit()
            }
            Spacer()
        }
    }

    private var emptyState: some View {
        Text("No players yet")
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.55))
            .padding(.vertical, 6)
    }

    private var rosterList: some View {
        VStack(spacing: 8) {
            ForEach(roster) { p in
                TeamRosterRow(player: p)
            }
        }
    }
}

private struct TeamRosterRow: View {
    let player: Player

    var body: some View {
        HStack(spacing: 10) {
            avatar

            VStack(alignment: .leading, spacing: 2) {
                Text(player.name)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(player.role.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))

                    if let price = player.soldPrice {
                        Text("• ₹\(price)")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                            .monospacedDigit()
                    }
                }
            }

            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var avatar: some View {
        Circle()
            .fill(Color.white.opacity(0.10))
            .frame(width: 28, height: 28)
            .overlay(
                Text(String(player.name.prefix(1)).uppercased())
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
            )
    }
}
