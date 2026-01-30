//
//  PlayerSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayerSetupView: View {
    @EnvironmentObject private var store: TournamentStore
    let tournamentId: UUID

    @State private var showAdd = false
    @State private var editingPlayer: Player? = nil

    var body: some View {
        Group {
            if let t = store.tournaments.first(where: { $0.id == tournamentId }) {
                content(tournament: t)
            } else {
                Text("Tournament not found")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minWidth: 900, minHeight: 600)
    }

    private func content(tournament: Tournament) -> some View {
        VStack(spacing: 12) {
            header(tournament: tournament)

            HStack(spacing: 12) {
                // left: rules summary
                rulesCard(tournament: tournament)
                    .frame(width: 280)

                // right: players list
                playersList(tournament: tournament)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .sheet(isPresented: $showAdd) {
            PlayerEditorView(
                mode: .add,
                minBasePrice: tournament.rules.minBasePrice,
                onSave: { newPlayer in
                    var updated = tournament
                    updated.players.append(newPlayer)
                    store.update(updated)
                    showAdd = false
                },
                onCancel: { showAdd = false }
            )
        }
        .sheet(item: $editingPlayer) { p in
            PlayerEditorView(
                mode: .edit(existing: p),
                minBasePrice: tournament.rules.minBasePrice,
                onSave: { updatedPlayer in
                    var updated = tournament
                    if let idx = updated.players.firstIndex(where: { $0.id == updatedPlayer.id }) {
                        updated.players[idx] = updatedPlayer
                        store.update(updated)
                    }
                    editingPlayer = nil
                },
                onCancel: { editingPlayer = nil }
            )
        }
    }

    private func header(tournament: Tournament) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Player Setup")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(tournament.name)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                showAdd = true
            } label: {
                Label("Add Player", systemImage: "person.badge.plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
    }

    private func rulesCard(tournament: Tournament) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rules")
                .font(.headline)

            ruleRow("Max Players", "\(tournament.rules.maxPlayers)")
            ruleRow("Current Players", "\(tournament.players.count)")
            ruleRow("Min Base", "₹\(tournament.rules.minBasePrice)")
            ruleRow("Opening Bid", "₹\(tournament.rules.openingBid)")
            ruleRow("Increment", "₹\(tournament.rules.bidIncrement)")

            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func ruleRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).monospacedDigit()
        }
        .font(.system(size: 13, weight: .semibold, design: .rounded))
    }

    private func playersList(tournament: Tournament) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Players")
                    .font(.headline)
                Spacer()
                Text("\(tournament.players.count)/\(tournament.rules.maxPlayers)")
                    .foregroundStyle(.secondary)
            }

            List {
                ForEach(tournament.players) { p in
                    HStack(spacing: 12) {
                        playerAvatar(p)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.name)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                            HStack(spacing: 8) {
                                Text("₹\(p.basePrice)")
                                    .foregroundStyle(.secondary)
                                rolePill(p.role)
                            }
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                        }

                        Spacer()

                        Button("Edit") { editingPlayer = p }
                            .buttonStyle(.borderless)
                    }
                    .padding(.vertical, 6)
                }
                .onDelete { indexSet in
                    var updated = tournament
                    updated.players.remove(atOffsets: indexSet)
                    store.update(updated)
                }
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func playerAvatar(_ p: Player) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.06))
                .frame(width: 42, height: 42)

            if let img = p.nsImage {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 42, height: 42)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Text(initials(p.name))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    private func rolePill(_ role: PlayerRole) -> some View {
        Text(role.short)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1))
    }

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}