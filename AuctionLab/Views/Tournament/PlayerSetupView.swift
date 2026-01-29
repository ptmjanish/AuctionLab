//
//  PlayerSetupView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//


import SwiftUI

struct PlayerSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TournamentStore
    @Environment(\.openWindow) private var openWindow

    let tournamentId: UUID

    @State private var tournament: Tournament?
    @State private var errorText: String?

    // Bulk add
    @State private var bulkText: String = ""
    @State private var basePriceMode: BasePriceMode = .minimum
    @State private var customBasePrice: Int = 100

    enum BasePriceMode: String, CaseIterable, Identifiable {
        case minimum = "Use Min Base Price"
        case opening = "Use Opening Bid"
        case custom = "Custom"
        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Group {
                if let tournament {
                    content(tournament)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .onAppear { loadTournament() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            footer
        }
        .frame(minWidth: 980, minHeight: 720)
        .background(background)
    }

    // MARK: - Header / Footer

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Player Setup")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text("Paste names, assign base prices, and keep moving.")
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            Button("Close") { dismiss() }
                .keyboardShortcut("w", modifiers: [.command])
                .buttonStyle(.bordered)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            Color.black.opacity(0.55)
                .overlay(Divider().overlay(Color.white.opacity(0.08)), alignment: .bottom)
        )
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button("Cancel") { dismiss() }
                .buttonStyle(.bordered)

            Spacer()

            if let errorText {
                Text(errorText).foregroundStyle(.red)
            }

            Button("Save") { savePlayers() }
                .keyboardShortcut("s", modifiers: [.command])
                .buttonStyle(.bordered)

            Button("Done") {
                savePlayers()
                if errorText == nil { dismiss() }
            }
            .buttonStyle(.bordered)

            Button {
                savePlayers()
                if errorText == nil {
                    openWindow(id: "auction", value: tournamentId)
                    dismiss()
                }
            } label: {
                Text("Save & Open Auction")
                    .fontWeight(.bold)
                    .padding(.horizontal, 14)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.black.opacity(0.55))
    }

    // MARK: - Content

    private func content(_ tournament: Tournament) -> some View {
        HStack(spacing: 16) {

            // Left: Bulk Add + Rules summary
            VStack(alignment: .leading, spacing: 14) {

                rulesCard(tournament)

                bulkAddCard(tournament)

                Spacer()

                tipCard(tournament)
            }
            .frame(width: 340)
            .padding(.top, 6)

            // Right: Player grid editor
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 14)], spacing: 14) {
                    ForEach(tournament.players.indices, id: \.self) { idx in
                        PlayerEditCard(
                            name: Binding(
                                get: { tournament.players[idx].name },
                                set: { updatePlayerName(at: idx, name: $0) }
                            ),
                            basePrice: Binding(
                                get: { tournament.players[idx].basePrice },
                                set: { updatePlayerBasePrice(at: idx, basePrice: $0) }
                            ),
                            minAllowed: effectiveMinAllowed(tournament),
                            onRemove: { removePlayer(at: idx) }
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

                ruleRow("Max Players", "\(tournament.rules.maxPlayers)")
                ruleRow("Current Players", "\(tournament.players.count)")
                ruleRow("Min Base Price", "₹\(tournament.rules.minBasePrice)")
                ruleRow("Opening Bid", "₹\(tournament.rules.openingBid)")
                ruleRow("Bid Increment", "₹\(tournament.rules.bidIncrement)")
            }
        }
    }

    private func bulkAddCard(_ tournament: Tournament) -> some View {
        card {
            VStack(alignment: .leading, spacing: 10) {
                Text("BULK ADD")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                Text("Paste names (one per line or comma-separated).")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))

                TextEditor(text: $bulkText)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 140)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Picker("Base price", selection: $basePriceMode) {
                    ForEach(BasePriceMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                if basePriceMode == .custom {
                    HStack {
                        Text("Custom Base")
                            .foregroundStyle(.white.opacity(0.8))
                        Spacer()
                        Stepper(value: $customBasePrice, in: 0...100_000, step: 10) {
                            Text("₹\(customBasePrice)")
                                .foregroundStyle(.white)
                                .monospacedDigit()
                        }
                    }
                }

                Button {
                    addBulkPlayers()
                } label: {
                    Label("Add Players", systemImage: "person.badge.plus")
                        .fontWeight(.bold)
                }
                .buttonStyle(.borderedProminent)
                .disabled(bulkText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private func tipCard(_ tournament: Tournament) -> some View {
        card {
            VStack(alignment: .leading, spacing: 8) {
                Text("TIP")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                Text("Base price is not the bid. It’s the entry point. Keep it realistic so bidding feels like a game, not a funeral.")
                    .foregroundStyle(.white.opacity(0.75))
                    .font(.footnote)

                Text("Effective minimum allowed: ₹\(effectiveMinAllowed(tournament))")
                    .foregroundStyle(.white.opacity(0.7))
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
        ZStack {
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.05, green: 0.10, blue: 0.18),
                    Color.black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.65)],
                center: .center,
                startRadius: 200,
                endRadius: 900
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Data ops

    private func loadTournament() {
        tournament = store.tournaments.first(where: { $0.id == tournamentId })
    }

    private func effectiveMinAllowed(_ t: Tournament) -> Int {
        max(t.rules.minBasePrice, t.rules.openingBid)
    }

    private func chosenBasePrice(for t: Tournament) -> Int {
        switch basePriceMode {
        case .minimum:
            return t.rules.minBasePrice
        case .opening:
            return t.rules.openingBid
        case .custom:
            return customBasePrice
        }
    }

    private func addBulkPlayers() {
        errorText = nil
        guard var t = tournament else { return }

        let maxAllowed = t.rules.maxPlayers
        if t.players.count >= maxAllowed {
            errorText = "Max players reached (\(maxAllowed))."
            return
        }

        // Split by newlines OR commas
        let raw = bulkText
            .replacingOccurrences(of: "\t", with: " ")
            .replacingOccurrences(of: ";", with: ",")
        let parts = raw
            .components(separatedBy: CharacterSet.newlines.union(CharacterSet(charactersIn: ",")))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if parts.isEmpty {
            errorText = "No valid names found."
            return
        }

        let base = max(chosenBasePrice(for: t), effectiveMinAllowed(t))

        var added = 0
        for name in parts {
            if t.players.count >= maxAllowed { break }
            if t.players.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) {
                continue // skip duplicates by name
            }
            t.players.append(Player(id: UUID(), name: name, basePrice: base))
            added += 1
        }

        tournament = t
        bulkText = ""
        errorText = added == 0 ? "No players added (duplicates or limit reached)." : nil
    }

    private func updatePlayerName(at index: Int, name: String) {
        guard var t = tournament else { return }
        guard t.players.indices.contains(index) else { return }
        t.players[index].name = name
        tournament = t
    }

    private func updatePlayerBasePrice(at index: Int, basePrice: Int) {
        guard var t = tournament else { return }
        guard t.players.indices.contains(index) else { return }
        t.players[index].basePrice = max(0, basePrice)
        tournament = t
    }

    private func removePlayer(at index: Int) {
        guard var t = tournament else { return }
        guard t.players.indices.contains(index) else { return }
        t.players.remove(at: index)
        tournament = t
    }

    private func savePlayers() {
        errorText = nil
        guard var t = tournament else { return }

        // Validation
        let names = t.players.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }
        if names.contains(where: { $0.isEmpty }) {
            errorText = "Player names cannot be empty."
            return
        }
        if Set(names.map { $0.lowercased() }).count != names.count {
            errorText = "Duplicate player names found."
            return
        }
        if t.players.count > t.rules.maxPlayers {
            errorText = "Too many players. Max is \(t.rules.maxPlayers)."
            return
        }

        let minAllowed = effectiveMinAllowed(t)
        if t.players.contains(where: { $0.basePrice < minAllowed }) {
            errorText = "Some players have base price below ₹\(minAllowed)."
            return
        }

        // Normalize names
        for i in t.players.indices {
            t.players[i].name = names[i]
        }

        store.update(t)
        dismiss()
    }
}

// MARK: - Player edit card

private struct PlayerEditCard: View {
    @Binding var name: String
    @Binding var basePrice: Int

    let minAllowed: Int
    let onRemove: () -> Void

    @State private var baseText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                TextField("Player Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 16, weight: .bold, design: .rounded))

                Button(role: .destructive) {
                    onRemove()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }

            HStack(spacing: 10) {
                Text("Base")
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 44, alignment: .leading)

                TextField("₹", text: Binding(
                    get: { baseText.isEmpty ? "\(basePrice)" : baseText },
                    set: { baseText = $0 }
                ))
                .textFieldStyle(.roundedBorder)
                .frame(width: 120)
                .onSubmit { applyBaseText() }

                Button("Apply") { applyBaseText() }
                    .buttonStyle(.bordered)

                Spacer()

                Text("Min: ₹\(minAllowed)")
                    .foregroundStyle(.white.opacity(0.65))
                    .font(.footnote)
            }

            if basePrice < minAllowed {
                Text("Base price is below minimum allowed.")
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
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

    private func applyBaseText() {
        let cleaned = baseText
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let val = Int(cleaned) {
            basePrice = max(0, val)
        }
        baseText = ""
    }
}
