//
//  TeamSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI
import SwiftData
import PhotosUI

struct TeamSetupView: View {
    @Environment(\.modelContext) private var context
    let tournamentId: UUID

    @State private var newName: String = ""
    @State private var drafts: [UUID: TeamDraft] = [:]

    @Query private var results: [TournamentEntity]

    init(tournamentId: UUID) {
        self.tournamentId = tournamentId
        _results = Query(filter: #Predicate<TournamentEntity> { $0.id == tournamentId })
    }

    private var entity: TournamentEntity? { results.first }

    var body: some View {
        Group {
            if let entity = entity {
                content(entity: entity)
                    .onAppear { hydrateDraftsIfNeeded(from: entity) }
                    .onChange(of: entity.teams.map(\.id)) { _, _ in
                        hydrateDraftsIfNeeded(from: entity)
                    }
            } else {
                Text("Tournament not found")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minWidth: 820, minHeight: 520)
    }

    private func content(entity: TournamentEntity) -> some View {
        VStack(spacing: 12) {
            header(entity: entity)

            HStack(spacing: 12) {
                rulesCard(entity: entity)
                    .frame(width: 300)

                teamsCard(entity: entity)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .padding(.top, 10)
    }

    private func header(entity: TournamentEntity) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Team Setup")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(entity.name)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private func rulesCard(entity: TournamentEntity) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rules")
                .font(.headline)

            ruleRow("Max Teams", "\(entity.maxTeams)")
            ruleRow("Current Teams", "\(entity.teams.count)")
            ruleRow("Team Budget", "₹\(entity.maxTeamBudget)")
            ruleRow("Max Players/Team", "\(entity.maxPlayersPerTeam)")
            ruleRow("Owner can be player", entity.ownerCanBePlayer ? "Yes" : "No")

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

    private func teamsCard(entity: TournamentEntity) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Teams")
                    .font(.headline)
                Spacer()
                Text("\(entity.teams.count)/\(entity.maxTeams)")
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                TextField("Team name", text: $newName)
                    .textFieldStyle(.roundedBorder)

                Button {
                    addTeam(to: entity)
                } label: {
                    Label("Add", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canAddTeam(entity))
            }

            List {
                ForEach(entity.teams) { team in
                    TeamRowEntity(
                        tournament: entity,
                        team: team,
                        draft: Binding(
                            get: { drafts[team.id] ?? TeamDraft.defaults(for: entity, team: team) },
                            set: { drafts[team.id] = $0 }
                        ),
                        onApply: { applyEdits(tournament: entity, team: team) },
                        onDelete: { deleteTeam(tournament: entity, team: team) }
                    )
                    .padding(.vertical, 6)
                }
                .onDelete { indexSet in
                    for idx in indexSet {
                        let team = entity.teams[idx]
                        deleteTeam(tournament: entity, team: team)
                    }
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

    private func canAddTeam(_ entity: TournamentEntity) -> Bool {
        entity.teams.count < entity.maxTeams &&
        !newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func addTeam(to entity: TournamentEntity) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard entity.teams.count < entity.maxTeams else { return }

        let newIndex = entity.teams.count
        let team = TeamEntity(
            id: UUID(),
            name: trimmed,
            totalBudget: entity.maxTeamBudget,
            remainingBudget: entity.maxTeamBudget,
            maxPlayers: entity.maxPlayersPerTeam,
            logoData: nil,
            colorHex: Theme.teamColorHex(forIndex: newIndex)
        )

        entity.teams.append(team)

        do { try context.save() }
        catch { print("Save failed:", error) }

        drafts[team.id] = TeamDraft.defaults(for: entity, team: team)
        newName = ""
    }
    
    private func deleteTeam(tournament: TournamentEntity, team: TeamEntity) {
        tournament.teams.removeAll { $0.id == team.id }
        context.delete(team) // optional but good if not cascaded automatically

        do { try context.save() }
        catch { print("Save failed:", error) }

        drafts[team.id] = nil
    }

    private func hydrateDraftsIfNeeded(from tournament: TournamentEntity) {
        for team in tournament.teams {
            if drafts[team.id] == nil {
                drafts[team.id] = TeamDraft.defaults(for: tournament, team: team)
            }
        }
        let ids = Set(tournament.teams.map(\.id))
        drafts = drafts.filter { ids.contains($0.key) }
    }

    private func applyEdits(tournament: TournamentEntity, team: TeamEntity) {
        let ownerName = drafts[team.id]?.ownerName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        // If owner name cleared -> remove owner player
        if ownerName.isEmpty {
            if let ownerId = team.ownerPlayerId,
               let owner = tournament.players.first(where: { $0.id == ownerId }) {

                // Refund if you had charged
                if let price = owner.soldPrice {
                    team.remainingBudget += price
                }

                // Remove from team + tournament
                team.playerIds.removeAll { $0 == ownerId }
                tournament.players.removeAll { $0.id == ownerId }
                team.ownerPlayerId = nil
            }

            try? context.save()
            return
        }

        // Owner exists -> create or update
        let minStart = max(tournament.minBasePrice, tournament.openingBid)
        let ownerPrice = max(drafts[team.id]?.ownerPrice ?? minStart, minStart)
        let ownerRole = drafts[team.id]?.ownerRole ?? .allRounder

        if let ownerId = team.ownerPlayerId,
           let owner = tournament.players.first(where: { $0.id == ownerId }) {

            // Refund old
            if let old = owner.soldPrice {
                team.remainingBudget += old
            }

            // Update player
            owner.name = ownerName
            owner.basePrice = ownerPrice
            owner.roleRaw = ownerRole.rawValue
            owner.soldToTeamId = team.id
            owner.soldPrice = ownerPrice
            owner.isOwner = true

            // Charge new
            team.remainingBudget -= ownerPrice

            // Ensure player is included in team list
            if !team.playerIds.contains(ownerId) {
                team.playerIds.append(ownerId)
            }

        } else {
            // Create new owner player
            let ownerId = UUID()
            let owner = PlayerEntity(
                id: ownerId,
                name: ownerName,
                basePrice: ownerPrice,
                roleRaw: ownerRole.rawValue,
                imageData: nil
            )
            owner.soldToTeamId = team.id
            owner.soldPrice = ownerPrice
            owner.isOwner = true

            tournament.players.append(owner)
            team.ownerPlayerId = ownerId
            team.playerIds.append(ownerId)

            team.remainingBudget -= ownerPrice
        }

        try? context.save()
    }
}

// MARK: - Team row

private struct TeamRowEntity: View {
    let tournament: TournamentEntity
    let team: TeamEntity

    @Binding var draft: TeamDraft
    let onApply: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            topRow

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    TextField("Team name", text: $draft.teamName)
                        .textFieldStyle(.roundedBorder)

                    TeamLogoPicker(logoData: $draft.logoData)
                }

                if tournament.ownerCanBePlayer {
                    ownerBlock
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.08), lineWidth: 1))

            HStack {
                Button { onApply() } label: { Label("Apply", systemImage: "checkmark") }
                    .buttonStyle(.borderedProminent)

                Spacer()

                Button(role: .destructive) { onDelete() } label: { Label("Delete Team", systemImage: "trash") }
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

                Text("Budget ₹\(team.remainingBudget) / ₹\(team.totalBudget) • Players \(team.playerIds.count)/\(team.maxPlayers)")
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

    static func defaults(for tournament: TournamentEntity, team: TeamEntity) -> TeamDraft {
        let minStart = max(tournament.minBasePrice, tournament.openingBid)

        // If you have ownerPlayerId/playerIds on TeamEntity, use them.
        // Otherwise just keep it empty until you add owner-player persistence.
        let ownerName = ""
        let ownerRole: PlayerRole = .allRounder
        let ownerPrice = minStart

        return TeamDraft(
            teamName: team.name,
            logoData: team.logoData,
            ownerName: ownerName,
            ownerRole: ownerRole,
            ownerPriceText: "\(ownerPrice)"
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
