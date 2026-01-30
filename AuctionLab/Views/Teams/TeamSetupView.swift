//
//  TeamSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI
import PhotosUI
import SwiftData

struct TeamSetupView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var store: TournamentStore
    let tournamentId: UUID

    @State private var newName: String = ""

    // Per-team draft state (kept in the UI only)
    @State private var drafts: [UUID: TeamDraft] = [:]

    private var tournamentEntity: TournamentEntity? {
        let id = tournamentId
        let descriptor = FetchDescriptor<TournamentEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return (try? context.fetch(descriptor))?.first
    }
    
    var body: some View {
        Group {
            if let entity = tournamentEntity {
                let t = entityToTournament(entity)
                content(tournament: t)
                    .onAppear { hydrateDraftsIfNeeded(from: t) }
                    .onChange(of: t.teams.map(\.id)) { _, _ in hydrateDraftsIfNeeded(from: t) }
            } else {
                Text("Tournament not found")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minWidth: 820, minHeight: 520)
    }

    private func content(tournament: Tournament) -> some View {
        VStack(spacing: 12) {
            header(tournament: tournament)

            HStack(spacing: 12) {
                rulesCard(tournament: tournament)
                    .frame(width: 300)

                teamsCard(tournament: tournament)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .padding(.top, 10)
    }

    private func header(tournament: Tournament) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Team Setup")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(tournament.name)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private func rulesCard(tournament: Tournament) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rules")
                .font(.headline)

            ruleRow("Max Teams", "\(tournament.rules.maxTeams)")
            ruleRow("Current Teams", "\(tournament.teams.count)")
            ruleRow("Team Budget", "₹\(tournament.rules.maxTeamBudget)")
            ruleRow("Max Players/Team", "\(tournament.rules.maxPlayersPerTeam)")
            ruleRow("Owner can be player", tournament.rules.ownerCanBePlayer ? "Yes" : "No")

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

    private func teamsCard(tournament: Tournament) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Teams")
                    .font(.headline)
                Spacer()
                Text("\(tournament.teams.count)/\(tournament.rules.maxTeams)")
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                TextField("Team name", text: $newName)
                    .textFieldStyle(.roundedBorder)

                Button {
                    addTeam(tournament)
                } label: {
                    Label("Add", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canAddTeam(tournament))
            }

            List {
                ForEach(tournament.teams) { team in
                    TeamRow(
                        tournament: tournament,
                        team: team,
                        draft: Binding(
                            get: { drafts[team.id] ?? TeamDraft.defaults(for: tournament, team: team) },
                            set: { drafts[team.id] = $0 }
                        ),
                        onApply: { applyEdits(tournament: tournament, teamId: team.id) },
                        onDelete: { deleteTeam(tournament, teamId: team.id) }
                    )
                    .padding(.vertical, 6)
                }
                .onDelete { indexSet in
                    var updated = tournament
                    let deletingTeams = indexSet.map { updated.teams[$0] }
                    updated.teams.remove(atOffsets: indexSet)

                    // also delete linked owner players if any
                    for t in deletingTeams {
                        if let ownerId = t.ownerPlayerId {
                            updated.players.removeAll { $0.id == ownerId }
                        }
                    }

                    save(updated)
                }
            }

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

    private func canAddTeam(_ tournament: Tournament) -> Bool {
        tournament.teams.count < tournament.rules.maxTeams &&
        !newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func save(_ updated: Tournament) {
        do {
            let persistence = TournamentPersistence(context: context)
            try persistence.saveTournament(updated)
        } catch {
            print("Save failed:", error)
        }
    }

    private func addTeam(_ tournament: Tournament) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard tournament.teams.count < tournament.rules.maxTeams else { return }

        var updated = tournament
        let teamId = UUID()

        var team = Team(
            id: teamId,
            name: trimmed,
            totalBudget: updated.rules.maxTeamBudget,
            remainingBudget: updated.rules.maxTeamBudget,
            maxPlayers: updated.rules.maxPlayersPerTeam,
            players: []
        )
        team.logoData = nil
        team.ownerPlayerId = nil

        // If owner can be player, create placeholder owner draft defaults immediately
        updated.teams.append(team)
        save(updated)

        drafts[teamId] = TeamDraft.defaults(for: updated, team: team)
        newName = ""
    }

    private func deleteTeam(_ tournament: Tournament, teamId: UUID) {
        var updated = tournament

        if let team = updated.teams.first(where: { $0.id == teamId }),
           let ownerId = team.ownerPlayerId {
            updated.players.removeAll { $0.id == ownerId }
        }

        updated.teams.removeAll { $0.id == teamId }
        save(updated)
        drafts[teamId] = nil
    }

    private func hydrateDraftsIfNeeded(from tournament: Tournament) {
        // keep drafts for existing teams, create missing
        for team in tournament.teams {
            if drafts[team.id] == nil {
                drafts[team.id] = TeamDraft.defaults(for: tournament, team: team)
            }
        }
        // remove drafts for deleted teams
        let ids = Set(tournament.teams.map(\.id))
        drafts = drafts.filter { ids.contains($0.key) }
    }

    private func applyEdits(tournament: Tournament, teamId: UUID) {
        guard var updated = store.tournaments.first(where: { $0.id == tournament.id }) else { return }
        guard let idx = updated.teams.firstIndex(where: { $0.id == teamId }) else { return }
        guard let draft = drafts[teamId] else { return }

        // Update team fields
        updated.teams[idx].name = draft.teamName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? updated.teams[idx].name
            : draft.teamName.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.teams[idx].logoData = draft.logoData

        // Owner-as-player behavior
        if updated.rules.ownerCanBePlayer {
            let ownerName = draft.ownerName.trimmingCharacters(in: .whitespacesAndNewlines)

            // if owner name is empty, remove owner player if it exists
            if ownerName.isEmpty {
                if let ownerId = updated.teams[idx].ownerPlayerId {
                    // refund budget if owner was previously charged as a player
                    if let owner = updated.players.first(where: { $0.id == ownerId }),
                       let price = owner.soldPrice {
                        updated.teams[idx].remainingBudget += price
                    }

                    updated.players.removeAll { $0.id == ownerId }
                    updated.teams[idx].players.removeAll { $0 == ownerId }
                    updated.teams[idx].ownerPlayerId = nil
                }
                save(updated)
                return
            }

            // Decide owner price default (never blank)
            let minStart = max(updated.rules.minBasePrice, updated.rules.openingBid)
            let ownerPrice = max(draft.ownerPrice ?? minStart, minStart)

            // update existing owner player if any
            if let ownerId = updated.teams[idx].ownerPlayerId,
               let pIdx = updated.players.firstIndex(where: { $0.id == ownerId }) {

                // refund old then apply new (keeps remainingBudget correct)
                if let old = updated.players[pIdx].soldPrice {
                    updated.teams[idx].remainingBudget += old
                }

                updated.players[pIdx].name = ownerName
                updated.players[pIdx].basePrice = ownerPrice
                updated.players[pIdx].role = draft.ownerRole
                updated.players[pIdx].soldToTeamId = updated.teams[idx].id
                updated.players[pIdx].soldPrice = ownerPrice

                // charge new
                updated.teams[idx].remainingBudget -= ownerPrice

            } else {
                // create new owner player
                let ownerId = UUID()
                let owner = Player(id: ownerId,
                                   name: ownerName,
                                   basePrice: ownerPrice,
                                   role: draft.ownerRole,imageData: nil,
                                   soldToTeamId: updated.teams[idx].id,
                                   soldPrice: ownerPrice
                )
                updated.players.append(owner)
                updated.teams[idx].ownerPlayerId = ownerId
                updated.teams[idx].players.append(ownerId)
                updated.teams[idx].remainingBudget -= ownerPrice
            }
        }

        save(updated)
    }
    
    private func entityToTournament(_ entity: TournamentEntity) -> Tournament {
        TournamentPersistence(context: context).toStruct(entity)
    }
}

// MARK: - Team row

private struct TeamRow: View {
    let tournament: Tournament
    let team: Team

    @Binding var draft: TeamDraft

    let onApply: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            topRow

            // Editable block
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    TextField("Team name", text: $draft.teamName)
                        .textFieldStyle(.roundedBorder)

                    TeamLogoPicker(logoData: $draft.logoData)
                }

                if tournament.rules.ownerCanBePlayer {
                    ownerBlock
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )

            HStack {
                Button {
                    onApply()
                } label: {
                    Label("Apply", systemImage: "checkmark")
                }
                .buttonStyle(.borderedProminent)

                Spacer()

                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete Team", systemImage: "trash")
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var topRow: some View {
        HStack(spacing: 12) {
            TeamMiniBadge(logoData: team.logoData, name: team.name)

            VStack(alignment: .leading, spacing: 2) {
                Text(team.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))

                Text("Budget ₹\(team.remainingBudget) / ₹\(team.totalBudget) • Players \(team.players.count)/\(team.maxPlayers)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var ownerBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Owner as Player")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                TextField("Owner name", text: $draft.ownerName)
                    .textFieldStyle(.roundedBorder)

                Picker("Role", selection: $draft.ownerRole) {
                    ForEach(PlayerRole.allCases, id: \.self) { r in
                        Text(r.rawValue).tag(r)
                    }
                }
                .frame(width: 160)

                TextField("Price", text: $draft.ownerPriceText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 90)
            }

            Text("Owner price will be applied immediately as a pre-sold player to this team.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Draft model

private struct TeamDraft: Equatable {
    var teamName: String
    var logoData: Data?

    var ownerName: String
    var ownerRole: PlayerRole
    var ownerPriceText: String

    var ownerPrice: Int? {
        let cleaned = ownerPriceText
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Int(cleaned)
    }

    static func defaults(for tournament: Tournament, team: Team) -> TeamDraft {
        let minStart = max(tournament.rules.minBasePrice, tournament.rules.openingBid)

        // If owner exists already, hydrate it
        let owner: Player? = {
            guard let ownerId = team.ownerPlayerId else { return nil }
            return tournament.players.first(where: { $0.id == ownerId })
        }()

        return TeamDraft(
            teamName: team.name,
            logoData: team.logoData,
            ownerName: owner?.name ?? "",
            ownerRole: owner?.role ?? .allRounder,
            ownerPriceText: "\(owner?.soldPrice ?? minStart)"
        )
    }
}

// MARK: - Logo picker

private struct TeamLogoPicker: View {
    @Binding var logoData: Data?
    @State private var item: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            HStack(spacing: 8) {
                if let data = logoData, let img = NSImage(data: data) {
                    Image(nsImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 32, height: 32)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.07))
                        .frame(width: 32, height: 32)
                        .overlay(Image(systemName: "photo"))
                }

                Text("Logo")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
            }
        }
        .onChange(of: item) { _, newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self) {
                    await MainActor.run { logoData = data }
                }
            }
        }
        .buttonStyle(.bordered)
    }
}

private struct TeamMiniBadge: View {
    let logoData: Data?
    let name: String

    var body: some View {
        if let data = logoData, let img = NSImage(data: data) {
            Image(nsImage: img)
                .resizable()
                .scaledToFill()
                .frame(width: 28, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            Text(String(name.prefix(2)).uppercased())
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
