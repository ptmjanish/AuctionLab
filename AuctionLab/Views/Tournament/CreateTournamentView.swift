//
//  CreateTournamentView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//


import SwiftUI
import SwiftData

struct CreateTournamentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TournamentStore

    // Basics
    @State private var name: String = "CCL Season 2"

    // Rules
    @State private var maxTeams: Int = 3
    @State private var maxPlayers: Int = 60
    @State private var maxPlayersPerTeam: Int = 10

    @State private var maxTeamBudget: Int = 10000
    @State private var minBasePrice: Int = 100
    @State private var openingBid: Int = 100
    @State private var bidIncrement: Int = 10

    @State private var ownerCanBePlayer: Bool = false

    // Simple error display
    @State private var errorText: String? = nil

    var body: some View {
        VStack(spacing: 0) {

            header

            ScrollView {
                VStack(spacing: 16) {

                    sectionCard(title: "Tournament") {
                        labeledField("Name", text: $name)
                    }

                    sectionCard(title: "Counts") {
                        stepperRow("Teams", value: $maxTeams, range: 2...20)
                        stepperRow("Players", value: $maxPlayers, range: 10...500)
                        stepperRow("Max players per team", value: $maxPlayersPerTeam, range: 1...50)
                    }

                    sectionCard(title: "Money Rules") {
                        moneyStepper("Team budget", value: $maxTeamBudget, range: 1000...1_000_000, step: 500)
                        moneyStepper("Min base price", value: $minBasePrice, range: 0...100_000, step: 10)
                        moneyStepper("Opening bid", value: $openingBid, range: 0...100_000, step: 10)
                        moneyStepper("Bid increment", value: $bidIncrement, range: 1...10_000, step: 1)

                        hintRow(text: "Effective minimum for a player = max(player base price, min base price, opening bid).")
                    }

                    sectionCard(title: "Owner Rules") {
                        Toggle("Owner can also be a player", isOn: $ownerCanBePlayer)
                            .toggleStyle(.switch)
                    }

                    if let errorText {
                        Text(errorText)
                            .foregroundStyle(.red)
                            .padding(.top, 8)
                    }
                }
                .padding(16)
            }

            footer
        }
        .frame(minWidth: 720, minHeight: 680)
        .background(background)
    }

    // MARK: - UI building blocks

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Create Tournament")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("Set the rules first. Your future self will thank you.")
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

            Button {
                createTournament()
            } label: {
                Text("Create")
                    .fontWeight(.bold)
                    .padding(.horizontal, 14)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color.black.opacity(0.55))
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.65))

            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private func labeledField(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 140, alignment: .leading)

            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func stepperRow(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 180, alignment: .leading)

            Spacer()

            Stepper(value: value, in: range) {
                Text("\(value.wrappedValue)")
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
        }
    }

    private func moneyStepper(_ title: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 180, alignment: .leading)

            Spacer()

            Stepper(value: value, in: range, step: step) {
                Text("₹\(value.wrappedValue)")
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
        }
        .onChange(of: value.wrappedValue) { _, _ in
            // keep openingBid >= minBasePrice? not strictly, but nicer defaults
            if title == "Min base price", openingBid < minBasePrice {
                openingBid = minBasePrice
            }
        }
    }

    private func hintRow(text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.55))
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

    // MARK: - Create

    private func createTournament() {
        errorText = nil

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { errorText = "Tournament name cannot be empty."; return }

        guard maxTeams >= 2 else { errorText = "Teams must be at least 2."; return }
        guard maxPlayers >= maxTeams else { errorText = "Players must be >= number of teams."; return }
        guard maxPlayersPerTeam >= 1 else { errorText = "Max players per team must be at least 1."; return }

        guard bidIncrement > 0 else { errorText = "Bid increment must be > 0."; return }
        guard maxTeamBudget > 0 else { errorText = "Team budget must be > 0."; return }

        if maxPlayersPerTeam * maxTeams > maxPlayers {
            errorText = "Not enough players for the configured teams and max players per team."
            return
        }

        let rules = TournamentRules(
            maxTeams: maxTeams,
            maxPlayers: maxPlayers,
            maxPlayersPerTeam: maxPlayersPerTeam,
            minBasePrice: minBasePrice,
            maxTeamBudget: maxTeamBudget,
            ownerCanBePlayer: ownerCanBePlayer,
            openingBid: openingBid,
            bidIncrement: bidIncrement
        )

        let entity = TournamentEntity(name: trimmed, rules: rules)
        context.insert(entity)

        do {
            try context.save()

            // select the newly created tournament in RootView
            store.selectedTournamentId = entity.id

            dismiss()
        } catch {
            errorText = "Failed to save tournament: \(error.localizedDescription)"
        }
    }
}
