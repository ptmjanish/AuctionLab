//
//  TeamsSnapshotPopover.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import SwiftUI

struct TeamsSnapshotPopover: View {
    let tournament: Tournament
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            header

            Divider().opacity(0.4)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(tournament.teams) { team in
                        teamCard(team)
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Teams & Players")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Text("Current squad list")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
            }
            .buttonStyle(.plain)
        }
    }

    private func teamCard(_ team: Team) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                TeamBadge(team: team)

                VStack(alignment: .leading, spacing: 2) {
                    Text(team.name)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))

                    Text("₹\(team.remainingBudget) left • \(team.players.count)/\(team.maxPlayers) players")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            if team.players.isEmpty {
                Text("No players yet")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(playersForTeam(team), id: \.id) { p in
                        HStack(spacing: 8) {
                            Text(p.name)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .lineLimit(1)

                            Spacer()

//                            if let price = p.soldPrice {
//                                Text("₹\(price)")
//                                    .font(.system(size: 12, weight: .bold, design: .rounded))
//                                    .monospacedDigit()
//                                    .foregroundStyle(.secondary)
//                            }
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func playersForTeam(_ team: Team) -> [Player] {
        tournament.players
            .filter { $0.soldToTeamId == team.id || team.players.contains($0.id) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}

private struct TeamBadge: View {
    let team: Team

    var body: some View {
        Group {
            if let data = team.logoData, let img = NSImage(data: data) {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(String(team.name.prefix(2)).uppercased())
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white.opacity(0.10))
            }
        }
        .frame(width: 30, height: 30)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}
