//
//  TeamSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//


import SwiftUI

struct TeamSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TournamentStore

    let tournamentId: UUID

    @State private var tournament: Tournament?
    @State private var errorText: String?

    var body: some View {
        VStack(spacing: 0) {
            header

            if let tournament {
                content(tournament)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(background)
                    .onAppear { loadTournament() }
            }

            footer
        }
        .frame(minWidth: 900, minHeight: 650)
        .background(background)
    }

    // MARK: - Header / Footer

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Team Setup")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text("Configure teams for your tournament. Keep it fast, keep it clean.")
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            Button("Close") { dismiss() }
                .buttonStyle(.bordered)
        }
        .padding(16)
        .background(Color.black.opacity(0.55))
    }

    private var footer: some View {
        HStack {
            Button("Cancel") { dismiss() }
                .buttonStyle(.bordered)

            Spacer()

            if let errorText {
                Text(errorText)
                    .foregroundStyle(.red)
            }

            Button {
                saveAndContinue()
            } label: {
                Text("Save Teams")
                    .fontWeight(.bold)
                    .padding(.horizontal, 14)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color.black.opacity(0.55))
    }

    // MARK: - Main content

    private func content(_ tournament: Tournament) -> some View {
        HStack(spacing: 16) {

            // Left: rules summary + quick actions
            VStack(alignment: .leading, spacing: 14) {
                rulesCard(tournament)

                HStack(spacing: 10) {
                    Button {
                        autoGenerateTeams()
                    } label: {
                        Label("Auto-generate", systemImage: "sparkles")
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        addTeam()
                    } label: {
                        Label("Add Team", systemImage: "plus")
                    }
                    .buttonStyle(.bordered)
                    .disabled((tournament.teams.count) >= tournament.rules.maxTeams)
                }

                Spacer()

                hintCard(tournament)
            }
            .frame(width: 320)
            .padding(.leading, 16)
            .padding(.vertical, 16)

            // Right: team editor grid
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 14)], spacing: 14) {
                    ForEach(tournament.teams.indices, id: \.self) { idx in
                        TeamEditCard(
                            name: Binding(
                                get: { tournament.teams[idx].name },
                                set: { newName in updateTeamName(at: idx, name: newName) }
                            ),
                            budget: Binding(
                                get: { tournament.teams[idx].totalBudget },
                                set: { newBudget in updateTeamBudget(at: idx, budget: newBudget) }
                            ),
                            maxPlayers: tournament.rules.maxPlayersPerTeam,
                            isRemovable: tournament.teams.count > 2,
                            onRemove: { removeTeam(at: idx) }
                        )
                    }
                }
                .padding(16)
            }
        }
    }

    // MARK: - Cards

    private func rulesCard(_ tournament: Tournament) -> some View {
        card {
            VStack(alignment: .leading, spacing: 10) {
                Text("TOURNAMENT RULES")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                Text(tournament.name)
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Divider().overlay(Color.white.opacity(0.12))

                ruleRow("Max Teams", "\(tournament.rules.maxTeams)")
                ruleRow("Max Players/Team", "\(tournament.rules.maxPlayersPerTeam)")
                ruleRow("Default Budget", "₹\(tournament.rules.maxTeamBudget)")
            }
        }
    }

    private func hintCard(_ tournament: Tournament) -> some View {
        card {
            VStack(alignment: .leading, spacing: 8) {
                Text("TIP")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                Text("You can rename teams later, but budgets and team count should be final before the auction starts.")
                    .foregroundStyle(.white.opacity(0.75))
                    .font(.footnote)
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
            )
    }

    private func ruleRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Text(value)
                .foregroundStyle(.white)
                .monospacedDigit()
        }
        .font(.subheadline)
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.05, green: 0.10, blue: 0.18),
                Color.black
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    // MARK: - Data ops

    private func loadTournament() {
        tournament = store.tournaments.first(where: { $0.id == tournamentId })

        // If no teams exist, auto-create immediately
        if var t = tournament, t.teams.isEmpty {
            t.teams = defaultTeams(for: t)
            tournament = t
        }
    }

    private func defaultTeams(for t: Tournament) -> [Team] {
        let count = max(2, min(t.rules.maxTeams, t.rules.maxTeams))
        return (0..<count).map { i in
            Team(
                id: UUID(),
                name: "Team \(i + 1)",
                totalBudget: t.rules.maxTeamBudget,
                remainingBudget: t.rules.maxTeamBudget,
                maxPlayers: t.rules.maxPlayersPerTeam,
                players: []
            )
        }
    }

    private func autoGenerateTeams() {
        guard var t = tournament else { return }
        let count = max(2, t.rules.maxTeams)
        t.teams = (0..<count).map { i in
            Team(
                id: UUID(),
                name: "Team \(i + 1)",
                totalBudget: t.rules.maxTeamBudget,
                remainingBudget: t.rules.maxTeamBudget,
                maxPlayers: t.rules.maxPlayersPerTeam,
                players: []
            )
        }
        tournament = t
    }

    private func addTeam() {
        guard var t = tournament else { return }
        guard t.teams.count < t.rules.maxTeams else { return }

        let new = Team(
            id: UUID(),
            name: "Team \(t.teams.count + 1)",
            totalBudget: t.rules.maxTeamBudget,
            remainingBudget: t.rules.maxTeamBudget,
            maxPlayers: t.rules.maxPlayersPerTeam,
            players: []
        )
        t.teams.append(new)
        tournament = t
    }

    private func removeTeam(at index: Int) {
        guard var t = tournament else { return }
        guard t.teams.indices.contains(index) else { return }
        t.teams.remove(at: index)
        tournament = t
    }

    private func updateTeamName(at index: Int, name: String) {
        guard var t = tournament else { return }
        guard t.teams.indices.contains(index) else { return }
        t.teams[index].name = name
        tournament = t
    }

    private func updateTeamBudget(at index: Int, budget: Int) {
        guard var t = tournament else { return }
        guard t.teams.indices.contains(index) else { return }

        let clamped = max(0, budget)
        t.teams[index].totalBudget = clamped
        // Keep remainingBudget in sync for a new tournament (no auction started yet)
        t.teams[index].remainingBudget = clamped

        tournament = t
    }

    private func saveAndContinue() {
        errorText = nil
        guard var t = tournament else { return }

        // Validation
        let names = t.teams.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }
        if names.contains(where: { $0.isEmpty }) {
            errorText = "Team names cannot be empty."
            return
        }
        if Set(names).count != names.count {
            errorText = "Team names must be unique."
            return
        }
        if t.teams.count < 2 {
            errorText = "At least 2 teams are required."
            return
        }
        if t.teams.count > t.rules.maxTeams {
            errorText = "Too many teams. Max is \(t.rules.maxTeams)."
            return
        }
        if t.teams.contains(where: { $0.totalBudget <= 0 }) {
            errorText = "Each team must have a budget greater than 0."
            return
        }

        // Normalize names
        for i in t.teams.indices {
            t.teams[i].name = names[i]
        }

        store.update(t)
        dismiss()
    }
}

// MARK: - Team edit card

private struct TeamEditCard: View {
    @Binding var name: String
    @Binding var budget: Int

    let maxPlayers: Int
    let isRemovable: Bool
    let onRemove: () -> Void

    @State private var budgetText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                TextField("Team Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 16, weight: .bold, design: .rounded))

                if isRemovable {
                    Button(role: .destructive) {
                        onRemove()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                }
            }

            HStack(spacing: 10) {
                Text("Budget")
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 60, alignment: .leading)

                TextField("₹", text: Binding(
                    get: { budgetText.isEmpty ? "\(budget)" : budgetText },
                    set: { budgetText = $0 }
                ))
                .textFieldStyle(.roundedBorder)
                .frame(width: 120)
                .onSubmit {
                    applyBudgetText()
                }

                Button("Apply") { applyBudgetText() }
                    .buttonStyle(.bordered)

                Spacer()

                Text("Max Players: \(maxPlayers)")
                    .foregroundStyle(.white.opacity(0.7))
                    .font(.footnote)
            }

            // Simple neon-ish divider
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)

            Text("Tip: Keep budgets consistent unless you want chaos.")
                .foregroundStyle(.white.opacity(0.55))
                .font(.footnote)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private func applyBudgetText() {
        let cleaned = budgetText
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let val = Int(cleaned) {
            budget = max(0, val)
        }
        budgetText = ""
    }
}