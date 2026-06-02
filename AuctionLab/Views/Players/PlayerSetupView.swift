//
//  PlayerSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI
import SwiftData

struct PlayerSetupView: View {
    @Environment(\.modelContext) private var context
    let tournamentId: UUID

    @State private var showAdd = false
    @State private var editingPlayer: Player? = nil
    @State private var showBulkPrice = false
    @State private var bulkPriceText = ""

    // Cache the loaded tournament struct for this screen
    @State private var tournament: Tournament? = nil

    var body: some View {
        Group {
            if let t = tournament {
                content(tournament: t)
            } else if tournamentEntity != nil {
                // entity exists but we haven’t converted yet (rare)
                ProgressView("Loading…")
                    .task { load() }
            } else {
                Text("Tournament not found")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .onAppear { load() }
        .onChange(of: tournamentId) { _, _ in load() }
    }

    // MARK: - SwiftData fetch

    private var tournamentEntity: TournamentEntity? {
        let id = tournamentId
        let descriptor = FetchDescriptor<TournamentEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return (try? context.fetch(descriptor))?.first
    }

    // MARK: - Load / Save

    @MainActor
    private func load() {
        guard let entity = tournamentEntity else {
            tournament = nil
            return
        }
        let persistence = TournamentPersistence(context: context)
        tournament = persistence.toStruct(entity) // expose helper, see below
    }

    @MainActor
    private func save(_ updated: Tournament) {
        do {
            let persistence = TournamentPersistence(context: context)
            try persistence.saveTournament(updated)
            tournament = updated
        } catch {
            print("❌ Save failed:", error)
        }
    }

    // MARK: - UI

    private func content(tournament: Tournament) -> some View {
        VStack(spacing: 12) {
            header(tournament: tournament)

            HStack(spacing: 12) {
                rulesCard(tournament: tournament)
                    .frame(width: 280)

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
                    save(updated)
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
                        save(updated)
                    }
                    editingPlayer = nil
                },
                onCancel: { editingPlayer = nil }
            )
        }
        .alert("Set base price for all players", isPresented: $showBulkPrice) {
            TextField("Amount", text: $bulkPriceText)
            Button("Cancel", role: .cancel) { }
            Button("Apply") {
                let cleaned = bulkPriceText
                    .replacingOccurrences(of: "₹", with: "")
                    .replacingOccurrences(of: ",", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                let minBase = tournament.rules.minBasePrice
                if let v = Int(cleaned), v >= minBase {
                    applyBulkBasePrice(v)
                }
            }
        } message: {
            Text("Minimum is ₹\(tournament.rules.minBasePrice). This overwrites every player's base price.")
        }    }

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
                bulkPriceText = "\(tournament.rules.minBasePrice)"
                showBulkPrice = true
            } label: {
                Label("Bulk Base Price", systemImage: "arrow.up.arrow.down.circle")
            }
            .buttonStyle(.bordered)

            Button {
                showAdd = true
            } label: {
                Label("Add Player", systemImage: "person.badge.plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
    }
    
    @MainActor
    private func applyBulkBasePrice(_ value: Int) {
        do {
            let persistence = TournamentPersistence(context: context)
            try persistence.setAllPlayersBasePrice(value)
            load() // refresh cached Tournament struct
        } catch {
            print("❌ Bulk base price update failed:", error)
        }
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

                    // Optional safety: also remove deleted players from team rosters
                    for i in updated.teams.indices {
                        let playerSet = Set(updated.players.map(\.id))
                        updated.teams[i].players = updated.teams[i].players.filter { playerSet.contains($0) }
                        if let ownerId = updated.teams[i].ownerPlayerId, !playerSet.contains(ownerId) {
                            updated.teams[i].ownerPlayerId = nil
                        }
                    }

                    save(updated)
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
